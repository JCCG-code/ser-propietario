// Escaneos que hace la extensión de Chrome («Escanear»). Flujo por web:
//   POST /api/escaneos                → crea el escaneo y devuelve los filtros del usuario
//   PATCH /api/escaneos/:id           → progreso y latido; responde si hay que parar
//   POST /api/escaneos/:id/listado    → todo lo leído en el listado: guarda las nuevas que pasan los filtros del usuario,
//                                       actualiza las guardadas que salen y devuelve qué fotos huellar y qué guardados abrir
//   POST /api/escaneos/:id/huellas    → huellas de las fotos: fotos iguales = mismo piso
//   POST /api/escaneos/:id/revision   → guardados que no salieron en el listado, abiertos uno a uno (vivo / retirado / no se sabe)
//   POST /api/escaneos/:id/fin        → cierre
// Solo se retira un anuncio si al abrirlo la web dice que ya no está, y solo se abren si el listado se leyó entero.
import { execFile } from 'node:child_process'
import { promisify } from 'node:util'
import { and, eq, inArray, isNull, sql } from 'drizzle-orm'
import { costeCompra } from '../../shared/utils/coste'
import { barrioPorCoordenadas, type FilaAnuncio, type ItemLeido } from './normaliza'

type Escaneo = typeof tablas.escaneo.$inferSelect
type Resumen = Record<string, number>

const suma = (r: Resumen, k: string, n = 1) => {
  r[k] = (r[k] ?? 0) + n
}

export async function escaneoPorId(id: number) {
  const [e] = await useDb().select().from(tablas.escaneo).where(eq(tablas.escaneo.id, id))
  if (!e) throw createError({ statusCode: 404, statusMessage: 'Escaneo no encontrado' })
  return e
}

export async function anotaResumen(e: Escaneo, r: Resumen, extra: Partial<typeof tablas.escaneo.$inferInsert> = {}) {
  const total = { ...(e.resumen ?? {}) }
  for (const [k, v] of Object.entries(r)) total[k] = (total[k] ?? 0) + v
  await useDb().update(tablas.escaneo).set({ resumen: total, latido: new Date(), ...extra }).where(eq(tablas.escaneo.id, e.id))
}

// Anuncio ya guardado que se ha vuelto a ver (en un listado o abriéndolo): precio, reaparición, latido.
async function visto(e: Escaneo, viejo: FilaAnuncio & { clave: string }, nuevo: { precio: number | null, fila?: FilaAnuncio }, r: Resumen, revisado: boolean) {
  const db = useDb()
  const ahora = new Date()
  const cambios: Partial<typeof tablas.anuncio.$inferInsert> = { ultimaVez: ahora, dudas: 0 }
  if (revisado) cambios.ultimaRevision = ahora
  if (nuevo.fila) {
    // Datos frescos del listado (sin tocar la fecha de alta ni el estado)
    const { clave: _c, primeraVez: _p, estado: _e, retiradoDesde: _r, ...resto } = nuevo.fila
    Object.assign(cambios, resto)
    // Lo que se leyó abriendo la ficha (idealista: baños, ubicación, cochera, extras) no viene en el listado:
    // no se borra al refrescar con el listado.
    if (resto.banos == null && viejo.banos != null) cambios.banos = viejo.banos
    if (resto.garaje == null && viejo.garaje != null) cambios.garaje = viejo.garaje
    const extrasFicha = (viejo.marcas ?? []).filter(m => m.startsWith('+') && !(resto.marcas ?? []).includes(m))
    if (extrasFicha.length) cambios.marcas = [...(resto.marcas ?? []), ...extrasFicha]
    if (resto.lat == null && viejo.lat != null) {
      Object.assign(cambios, { lat: viejo.lat, lon: viejo.lon, barrio: viejo.barrio, barriosPosibles: viejo.barriosPosibles, barrioMetodo: viejo.barrioMetodo })
    }
    // Fotos distintas: hay que volver a calcular sus huellas
    if (JSON.stringify(resto.imgs ?? []) !== JSON.stringify(viejo.imgs ?? [])) cambios.huellas = null
  }
  if (nuevo.precio != null && viejo.precio != null && nuevo.precio !== viejo.precio) {
    if (!nuevo.fila) {
      const c = costeCompra(nuevo.precio, !!viejo.obraNueva, viejo.precioMasIva)
      Object.assign(cambios, { precio: nuevo.precio, compra: c.compra, impuestos: c.impuestos })
    }
    await db.insert(tablas.cambio).values({ anuncioClave: viejo.clave, escaneoId: e.id, tipo: 'precio', antes: { precio: viejo.precio }, despues: { precio: nuevo.precio } })
    suma(r, nuevo.precio < viejo.precio ? 'bajadas' : 'subidas')
  }
  if (viejo.estado === 'retirado') {
    Object.assign(cambios, { estado: 'activo', retiradoDesde: null })
    await db.insert(tablas.cambio).values({ anuncioClave: viejo.clave, escaneoId: e.id, tipo: 'reaparecido', antes: { retirado_desde: viejo.retiradoDesde }, despues: { precio: nuevo.precio } })
    suma(r, 'reaparecidas')
  }
  await db.update(tablas.anuncio).set(cambios).where(eq(tablas.anuncio.clave, viejo.clave))
}

export interface MetaListado { total_portal?: number | null, paginas?: number | null, completo?: boolean, errores?: string[] }

export async function procesaListado(e: Escaneo, items: ItemLeido[], meta: MetaListado) {
  const db = useDb()
  const r: Resumen = { leidos: items.length }
  const filas = new Map<string, FilaAnuncio>()
  for (const it of items) {
    if (it?.id == null) continue
    const f = normaliza(e.fuente, it)
    filas.set(f.clave!, f)
  }
  const claves = [...filas.keys()]
  const guardados = claves.length ? await db.select().from(tablas.anuncio).where(inArray(tablas.anuncio.clave, claves)) : []
  const porClave = new Map(guardados.map(g => [g.clave, g]))

  // Ya guardados que salen en el listado (gratis): precio y reapariciones
  for (const g of guardados) {
    const f = filas.get(g.clave)!
    await visto(e, g, { precio: f.precio ?? null, fila: f }, r, true)
    suma(r, 'ya_guardadas')
  }

  // Nuevos: se guardan todos los que pasan los filtros del usuario (leer el listado no cuesta nada: decisión del usuario 2026-12-03).
  const nuevasClaves: string[] = []
  {
    const [u] = await db.select().from(tablas.usuario).where(eq(tablas.usuario.id, e.usuarioId))
    const aj = await ajustesDeUsuario(u!)
    const motor = motorDe(aj)
    const candidatas: { fila: FilaAnuncio, nota: number }[] = []
    for (const [clave, f] of filas) {
      if (porClave.has(clave)) continue
      const v = valora(aApp(filaComoSelect(f), []), aj, motor)
      if (v.triaje === 'descartada') {
        suma(r, v.motivos.some(m => m.startsWith('Fuera de tus filtros') || m.startsWith('Se sale')) ? 'fuera_de_filtros' : 'descartadas')
        continue
      }
      candidatas.push({ fila: f, nota: v.nota })
    }
    const elegidas = candidatas
    if (elegidas.length) {
      await db.transaction(async (tx) => {
        for (let i = 0; i < elegidas.length; i += 200) {
          const trozo = elegidas.slice(i, i + 200)
          await tx.insert(tablas.anuncio).values(trozo.map(x => x.fila)).onConflictDoNothing()
          await tx.insert(tablas.cambio).values(trozo.map(x => ({ anuncioClave: x.fila.clave!, escaneoId: e.id, tipo: 'nuevo', despues: { precio: x.fila.precio } })))
        }
      })
      nuevasClaves.push(...elegidas.map(x => x.fila.clave!))
    }
    r.nuevas = elegidas.length
  }

  await anotaResumen(e, r, {
    totalPortal: meta.total_portal ?? null,
    paginas: meta.paginas ?? null,
    leidos: items.length,
    completo: meta.completo ?? null,
    errores: meta.errores ?? []
  })
  if (nuevasClaves.length) await trasAlta(nuevasClaves)
  // Fotos pendientes de huella, y guardados de esta web que no han salido en el listado (para abrirlos uno a uno).
  // Si el listado no se leyó entero (error o corte), no se abre nada: faltar en él no significaría nada.
  const negra = (await db.select().from(tablas.listaNegra).where(eq(tablas.listaNegra.usuarioId, e.usuarioId))).map(x => x.anuncioClave)
  // Se abren también las que no tienen baños o no tienen barrio exacto ni coordenadas (idealista no da ni lo uno ni lo
  // otro en el listado; la ficha sí) y no las que ya están fuera de los filtros del usuario (descartadas: no hace falta
  // seguirlas). Si el listado no se leyó entero, solo esas que falta completar.
  const [u] = await db.select().from(tablas.usuario).where(eq(tablas.usuario.id, e.usuarioId))
  const aj = await ajustesDeUsuario(u!)
  const motor = motorDe(aj)
  const activas = await db.select().from(tablas.anuncio).where(and(eq(tablas.anuncio.fuente, e.fuente), eq(tablas.anuncio.estado, 'activo')))
  // Con lo que el usuario marcó a mano: si dijo que tiene cochera o patio, se sigue aunque el anuncio no lo diga
  const manuales = await manualesDe(e.usuarioId)
  const objetivos = activas
    .filter(a => !negra.includes(a.clave) && (incompleta(a) || (meta.completo && !filas.has(a.clave))))
    .filter(a => incompleta(a) || !valora(aApp(a, []), aj, motor, manuales.get(a.clave)).motivos.some(m => m.startsWith('Fuera de tus filtros')))
    .map(a => ({ clave: a.clave, id: a.idPortal, url: a.url, precio: a.precio }))
  return { ...r, huellas: await sinHuellas(e.fuente), objetivos }
}

// Le falta algo que solo da la ficha: baños, o ubicación cuando la zona del portal no basta para saber el barrio
const incompleta = (a: { banos: number | null, barrio: string | null, lat: number | null }) => a.banos == null || (a.barrio == null && a.lat == null)

// Al abrir la ficha, el lector puede traer datos que el listado no da (idealista: baños, ubicación, cochera, extras).
export interface ResultadoRevision { clave: string, estado: 'vivo' | 'retirado' | 'desconocido', precio?: number | null, motivo?: string, banos?: number | null, garaje?: string | null, marcas?: string[], lat?: number | null, lon?: number | null }

export async function procesaRevision(e: Escaneo, resultados: ResultadoRevision[]) {
  const db = useDb()
  const r: Resumen = {}
  const claves = resultados.map(x => x.clave)
  const guardados = claves.length ? await db.select().from(tablas.anuncio).where(inArray(tablas.anuncio.clave, claves)) : []
  const porClave = new Map(guardados.map(g => [g.clave, g]))
  const ahora = new Date()
  for (const x of resultados) {
    const g = porClave.get(x.clave)
    if (!g) continue
    suma(r, 'revisadas')
    if (x.estado === 'vivo') {
      await visto(e, g, { precio: x.precio ?? null }, r, true)
      suma(r, 'vivas')
      const ficha: Partial<typeof tablas.anuncio.$inferInsert> = {}
      if (x.banos != null && x.banos !== g.banos) ficha.banos = x.banos
      if (x.garaje && x.garaje !== g.garaje) ficha.garaje = x.garaje === 'no' ? null : x.garaje
      const extra = (x.marcas ?? []).filter(m => m.startsWith('+') && !g.marcas.includes(m))
      if (extra.length) ficha.marcas = [...g.marcas, ...extra]
      // Ubicación de la ficha (en idealista, aproximada ±250 m): da el barrio exacto si cae dentro de uno.
      // Si cae fuera de todos, se queda el barrio (o los posibles) que dio la zona del portal.
      if (typeof x.lat === 'number' && typeof x.lon === 'number' && (x.lat !== g.lat || x.lon !== g.lon)) {
        Object.assign(ficha, { lat: x.lat, lon: x.lon })
        const b = barrioPorCoordenadas(x.lat, x.lon)
        if (b.barrio) Object.assign(ficha, { barrio: b.barrio, barriosPosibles: [b.barrio], barrioMetodo: `${b.metodo} de la ficha` })
      }
      if (Object.keys(ficha).length) {
        await db.update(tablas.anuncio).set(ficha).where(eq(tablas.anuncio.clave, g.clave))
        suma(r, 'fichas_completadas')
      }
    } else if (x.estado === 'retirado') {
      if (g.estado !== 'retirado') {
        await db.update(tablas.anuncio).set({ estado: 'retirado', retiradoDesde: ahora, ultimaRevision: ahora, dudas: 0 }).where(eq(tablas.anuncio.clave, g.clave))
        await db.insert(tablas.cambio).values({ anuncioClave: g.clave, escaneoId: e.id, tipo: 'retirado', antes: { precio: g.precio }, despues: { motivo: x.motivo ?? null } })
        suma(r, 'retiradas')
      } else {
        await db.update(tablas.anuncio).set({ ultimaRevision: ahora, dudas: 0 }).where(eq(tablas.anuncio.clave, g.clave))
        suma(r, 'siguen_retiradas')
      }
    } else {
      // «No se sabe» (captcha, página rara, error): no cambia nada, solo cuenta dudas seguidas
      await db.update(tablas.anuncio).set({ dudas: sql`${tablas.anuncio.dudas} + 1`, ultimaRevision: ahora }).where(eq(tablas.anuncio.clave, g.clave))
      suma(r, 'no_se_sabe')
    }
  }
  await anotaResumen(e, r)
  return r
}

// Una fila de inserción con los valores por defecto de la tabla, para valorarla antes de guardarla.
function filaComoSelect(f: FilaAnuncio): typeof tablas.anuncio.$inferSelect {
  const ahora = new Date()
  return {
    url: null, img: null, titulo: null, tipo: null, regimen: null, zonaPortal: null, calle: null, lat: null, lon: null,
    barrio: null, barrioMetodo: null, precio: null, precioMasIva: null, m2: null, hab: null, habOpciones: null, banos: null,
    planta: null, exterior: null, ascensor: null, garaje: null, compra: null, impuestos: null, reformaEstimada: null,
    promocion: null, unidad: null, plano: null, telefono: null, anunciante: null, imgs: [], huellas: null, retiradoDesde: null, ultimaRevision: null,
    obraNueva: false, barriosPosibles: [], marcas: [], alarmas: [], estado: 'activo', primeraVez: ahora, ultimaVez: ahora, dudas: 0,
    ...f
  } as typeof tablas.anuncio.$inferSelect
}

// Tras guardar anuncios nuevos: vivienda propia para cada usuario y posibles duplicados.
async function trasAlta(claves: string[]) {
  for (const u of await usuarios()) {
    await aseguraViviendas(u.id)
    await buscaDuplicados(u.id, claves)
  }
}

type Fila = typeof tablas.anuncio.$inferSelect

// Distancia aproximada en metros entre dos anuncios con coordenadas (null si falta alguna)
export function metros(x: { lat: number | null, lon: number | null }, y: { lat: number | null, lon: number | null }) {
  if (x.lat == null || x.lon == null || y.lat == null || y.lon == null) return null
  const dy = (x.lat - y.lat) * 111320
  const dx = (x.lon - y.lon) * 111320 * Math.cos((x.lat * Math.PI) / 180)
  return Math.hypot(dx, dy)
}
const sinTildes = (s: string | null | undefined) => (s ?? '').normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim()
const mismoSitio = (x: Fila, y: Fila) => (x.barrio && x.barrio === y.barrio) || x.barriosPosibles.some(b => y.barriosPosibles.includes(b))
const eur = (n: number) => `${n.toLocaleString('es-ES')} €`
const cerca = (a: number, b: number, tol: number) => Math.abs(a - b) <= tol * Math.max(a, b)

// ¿El piso anunciado en otra web es de la misma promoción que esta fila de obranuevaencordoba?
// Por el título de la promoción (fotocasa lo da), o por estar a menos de 300 m (o en el mismo barrio sin coordenadas).
function mismaPromocion(piso: Fila, fila: Fila) {
  const [a, b] = [sinTildes(piso.promocion), sinTildes(fila.promocion)]
  if (a && b) return a.includes(b) || b.includes(a)
  const d = metros(piso, fila)
  return d != null ? d < 300 : !!mismoSitio(piso, fila)
}

// Sugerencias de «misma casa» que el usuario confirma o rechaza (las fotos iguales van aparte: procesaHuellas):
// · Entre webs: mismo barrio (o barrios posibles en común), mismos dormitorios, mismos m² redondeados
//   (1 m² de diferencia ya es otra vivienda: decisión del usuario 2026-12-03) y precio ±1 %.
// · Piso de obra nueva frente a su fila en la tabla de una promoción de obranuevaencordoba: misma promoción,
//   mismos dormitorios, precio ±1 % (si alguna fila tiene el precio exacto, solo esas) y los m² más parecidos (las
//   webs dan unas veces construidos y otras útiles). Se busca en las dos direcciones: piso nuevo y fila nueva.
//   Si dos filas encajan casi igual (menos de 1 m² de diferencia), se sugieren las dos y elige el usuario.
// · Dentro de la misma web (anunciantes que publican el mismo piso dos veces con datos distintos): mismo precio
//   exacto, mismos dormitorios, a menos de 500 m y m² dentro de ±10 % (no en obra nueva). O vuelto a publicar (uno retirado).
export async function buscaDuplicados(usuarioId: number, nuevas: string[]) {
  const db = useDb()
  const todos = await db.select().from(tablas.anuncio)
  const miembros = new Map((await db.select().from(tablas.viviendaAnuncio).where(eq(tablas.viviendaAnuncio.usuarioId, usuarioId))).map(m => [m.anuncioClave, m.viviendaId]))
  const negra = new Set((await db.select().from(tablas.listaNegra).where(eq(tablas.listaNegra.usuarioId, usuarioId))).map(x => x.anuncioClave))
  const set = new Set(nuevas)
  const pares: { a: string, b: string, motivo: string }[] = []
  const par = (x: Fila, y: Fila, motivo: string) => {
    const [a, b] = [x.clave, y.clave].sort() as [string, string]
    pares.push({ a, b, motivo })
  }
  const filas = todos.filter(t => t.unidad)
  // Obra nueva: las filas de su promoción que mejor encajan con un piso de otra web
  const filasDe = (piso: Fila) => {
    if (!piso.precio || piso.unidad) return []
    const dif = (f: Fila) => (f.m2 && piso.m2 ? Math.abs(f.m2 - piso.m2) : 0)
    const difPrecio = (f: Fila) => Math.abs(f.precio! - piso.precio!)
    const ok = filas.filter(f => f.fuente !== piso.fuente && !negra.has(f.clave) && f.hab === piso.hab && f.precio && cerca(f.precio, piso.precio!, 0.01) && mismaPromocion(piso, f))
    if (!ok.length) return []
    // Manda el precio (si hay filas con el precio exacto, solo esas) y luego los m² más parecidos
    const minPrecio = Math.min(...ok.map(difPrecio))
    const mejores = ok.filter(f => difPrecio(f) === minPrecio).sort((a, b) => dif(a) - dif(b))
    return mejores.filter(f => dif(f) - dif(mejores[0]!) < 1)
  }
  const parObra = (piso: Fila, f: Fila, varias: boolean) =>
    par(piso, f, `Piso ${f.unidad} de la promoción ${f.promocion ?? ''}: ${f.hab} dorm.${f.m2 ? ` · ${Math.round(f.m2)} m²` : ''} · ${eur(f.precio!)}${varias ? ' (encajan varios pisos: elige el tuyo)' : ''}`)
  for (const x of todos.filter(t => set.has(t.clave) && !negra.has(t.clave))) {
    // Obra nueva, en las dos direcciones: piso nuevo frente a las filas de su promoción, y fila nueva frente a los
    // pisos ya guardados de otras webs (si la promoción llegó después que el piso, también se empareja)
    if (!x.unidad) {
      const ok = filasDe(x)
      for (const f of ok) parObra(x, f, ok.length > 1)
    } else {
      for (const piso of todos.filter(t => !t.unidad && t.obraNueva && t.fuente !== x.fuente && !negra.has(t.clave))) {
        const ok = filasDe(piso)
        if (ok.some(f => f.clave === x.clave)) parObra(piso, x, ok.length > 1)
      }
    }
    for (const y of todos) {
      if (y.clave === x.clave || (set.has(y.clave) && y.clave < x.clave) || negra.has(y.clave)) continue
      if (x.unidad || y.unidad) continue // las filas de promociones solo se emparejan arriba
      if (miembros.get(x.clave) != null && miembros.get(x.clave) === miembros.get(y.clave)) continue
      if (!x.precio || !y.precio || x.hab !== y.hab) continue
      if (y.fuente !== x.fuente) {
        if (!x.m2 || !y.m2 || !mismoSitio(x, y)) continue
        if (!cerca(x.precio, y.precio, 0.01) || Math.round(x.m2) !== Math.round(y.m2)) continue
        par(x, y, `${x.barrio ?? x.barriosPosibles.join('/')} · ${x.hab ?? '?'} dorm. · ${Math.round(x.m2)} m² · ${eur(x.precio)} y ${eur(y.precio)}`)
      } else if (x.estado === 'retirado' || y.estado === 'retirado') {
        if (!x.m2 || !y.m2 || !mismoSitio(x, y) || !cerca(x.precio, y.precio, 0.01) || Math.round(x.m2) !== Math.round(y.m2)) continue
        par(x, y, `Posible anuncio vuelto a publicar: ${x.hab} dorm. · ${Math.round(x.m2)} m² · ${eur(x.precio)}`)
      } else {
        // Obra nueva no: los pisos de una promoción comparten coordenadas y a menudo precio
        const d = x.obraNueva || y.obraNueva ? null : metros(x, y)
        if (x.precio !== y.precio || d == null || d > 500 || !x.m2 || !y.m2 || !cerca(x.m2, y.m2, 0.1)) continue
        par(x, y, `Mismo anunciante o mismo piso publicado dos veces en ${NOMBRE_WEB[x.fuente] ?? x.fuente}: ${eur(x.precio)} · ${x.hab} dorm. · ${Math.round(x.m2)} y ${Math.round(y.m2)} m² · a ${Math.round(d)} m`)
      }
    }
  }
  // Una pareja puede salir dos veces (piso y fila nuevos en la misma tanda): una sola sugerencia
  const unicos = [...new Map(pares.map(p => [`${p.a}|${p.b}`, p])).values()]
  if (unicos.length) await db.insert(tablas.duplicado).values(unicos.map(p => ({ usuarioId, ...p }))).onConflictDoNothing()
}

// --- Fotos iguales ---
// La extensión calcula una huella (dHash de 64 bits, en hexadecimal) de cada foto del listado. Dos fotos con huellas
// a ≤ 6 bits de distancia son la misma foto (aunque cambie el tamaño o la compresión).
export function distanciaHuella(a: string, b: string) {
  let x = BigInt(`0x${a}`) ^ BigInt(`0x${b}`)
  let n = 0
  while (x) {
    n += Number(x & 1n)
    x >>= 1n
  }
  return n
}
export function fotosIguales(a: string[], b: string[]) {
  let n = 0
  for (const x of a) if (b.some(y => distanciaHuella(x, y) <= 6)) n++
  return n
}

// Huellas recién calculadas. Segunda mano: con 2 o más fotos iguales (o 1 si alguno solo tiene una) son el mismo
// piso → se juntan solas en una vivienda para cada usuario (salvo que el usuario ya dijera que no son la misma).
// Obra nueva: las promociones repiten las mismas imágenes en todos sus pisos, así que no se junta nada.
export async function procesaHuellas(e: Escaneo, huellas: { clave: string, huellas: string[] }[]) {
  const db = useDb()
  const r: Resumen = {}
  for (const h of huellas) {
    await db.update(tablas.anuncio).set({ huellas: h.huellas }).where(eq(tablas.anuncio.clave, h.clave))
  }
  suma(r, 'fotos_comparadas', huellas.length)
  const todos = (await db.select().from(tablas.anuncio)).filter(a => a.huellas?.length && !a.obraNueva && !a.unidad)
  const nuevas = new Set(huellas.map(h => h.clave))
  const parejas: [Fila, Fila, number][] = []
  for (const x of todos.filter(t => nuevas.has(t.clave))) {
    for (const y of todos) {
      if (y.clave === x.clave || (nuevas.has(y.clave) && y.clave < x.clave)) continue
      const n = fotosIguales(x.huellas!, y.huellas!)
      if (n >= 2 || (n >= 1 && Math.min(x.huellas!.length, y.huellas!.length) === 1)) parejas.push([x, y, n])
    }
  }
  for (const u of await usuarios()) {
    const decididas = new Set((await db.select().from(tablas.duplicado).where(and(eq(tablas.duplicado.usuarioId, u.id), eq(tablas.duplicado.estado, 'rechazado'))))
      .map(d => `${d.a}|${d.b}`))
    for (const [x, y, n] of parejas) {
      const [a, b] = [x.clave, y.clave].sort() as [string, string]
      if (decididas.has(`${a}|${b}`)) continue
      const juntadas = await juntaViviendas(u.id, a, b)
      if (!juntadas) continue
      await db.insert(tablas.duplicado).values({ usuarioId: u.id, a, b, tipo: 'fotos', estado: 'confirmado', motivo: `${n} ${n === 1 ? 'foto igual' : 'fotos iguales'}` })
        .onConflictDoUpdate({ target: [tablas.duplicado.usuarioId, tablas.duplicado.a, tablas.duplicado.b], set: { tipo: 'fotos', estado: 'confirmado', motivo: sql`excluded.motivo` } })
      if (u.id === e.usuarioId) suma(r, 'juntadas_por_fotos')
    }
  }
  await anotaResumen(e, r)
  return r
}

// Anuncios de esta web con fotos pero sin huellas (los recién guardados y los antiguos), para que la extensión las calcule
export async function sinHuellas(fuente: string) {
  return useDb().select({ clave: tablas.anuncio.clave, imgs: tablas.anuncio.imgs }).from(tablas.anuncio)
    .where(and(eq(tablas.anuncio.fuente, fuente), isNull(tablas.anuncio.huellas), sql`cardinality(${tablas.anuncio.imgs}) > 0`, sql`not ${tablas.anuncio.obraNueva}`))
}

export async function cierraEscaneo(e: Escaneo, estado: string, errores: string[] = []) {
  const db = useDb()
  await db.update(tablas.escaneo).set({ estado, fin: new Date(), errores: [...e.errores, ...errores] })
    .where(and(eq(tablas.escaneo.id, e.id), eq(tablas.escaneo.estado, 'en_curso')))
  if (await tandaAcabada(e.tanda)) {
    void guardaCopia(e.tanda)
  }
}

// Una tanda acaba cuando la extensión ya no va a abrir más webs: todas las del usuario cerradas, o se paró (detenido o
// captcha). Entre una web y la siguiente no hay ninguna «en curso», así que eso solo no basta.
async function tandaAcabada(tanda: string) {
  const filas = await useDb().select({ estado: tablas.escaneo.estado, usuarioId: tablas.escaneo.usuarioId })
    .from(tablas.escaneo).where(eq(tablas.escaneo.tanda, tanda))
  if (!filas.length || filas.some(f => f.estado === 'en_curso')) return false
  if (filas.some(f => f.estado === 'detenido' || f.estado === 'captcha')) return true
  const [u] = await useDb().select({ webs: tablas.usuario.webs }).from(tablas.usuario).where(eq(tablas.usuario.id, filas[0]!.usuarioId))
  return filas.length >= (u?.webs.length ?? 0)
}

// Escaneos sin latido desde hace más de 2 minutos: la extensión se cerró o se perdió.
export async function marcaInterrumpidos() {
  const db = useDb()
  const viejos = await db.update(tablas.escaneo).set({ estado: 'interrumpido', fin: new Date() })
    .where(and(eq(tablas.escaneo.estado, 'en_curso'), sql`${tablas.escaneo.latido} < now() - interval '2 minutes'`))
    .returning({ tanda: tablas.escaneo.tanda })
  for (const t of new Set(viejos.map(v => v.tanda))) void guardaCopia(t)
}

// Al acabar una tanda: volcado de la base de datos a data/viviendas/db.sql y commit de ese fichero solo.
async function guardaCopia(tanda: string) {
  if (process.env.SER_SIN_COPIA) return // pruebas: sin volcado ni commit
  const ex = promisify(execFile)
  try {
    const filas = await useDb().select().from(tablas.escaneo).where(eq(tablas.escaneo.tanda, tanda))
    const r: Resumen = {}
    for (const f of filas) for (const [k, v] of Object.entries(f.resumen ?? {})) suma(r, k, v)
    const linea = [`${r.nuevas ?? 0} nuevas`, r.bajadas && `${r.bajadas} bajadas`, r.subidas && `${r.subidas} subidas`, r.retiradas && `${r.retiradas} retiradas`, r.reaparecidas && `${r.reaparecidas} reaparecidas`, r.juntadas_por_fotos && `${r.juntadas_por_fotos} juntadas por fotos`].filter(Boolean).join(', ')
    await ex('node', ['scripts/db.mjs', 'dump'], { cwd: process.cwd() })
    await ex('git', ['add', '--', 'data/viviendas/db.sql'], { cwd: process.cwd() })
    const { stdout } = await ex('git', ['diff', '--cached', '--name-only', '--', 'data/viviendas/db.sql'], { cwd: process.cwd() })
    if (stdout.trim()) {
      await ex('git', ['commit', '-m', `escaneo: ${new Date().toISOString().slice(0, 10)} — ${linea}`, '--', 'data/viviendas/db.sql'], { cwd: process.cwd() })
    }
  } catch (err) {
    console.error('[escaneo] No se pudo guardar la copia de la base de datos:', err)
  }
}
