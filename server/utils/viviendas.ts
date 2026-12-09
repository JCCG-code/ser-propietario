// Lectura de viviendas para un usuario: anuncios (comunes) agrupados en SUS viviendas, con sus marcas,
// el historial de cada anuncio, los duplicados pendientes de decidir y lo que cambió en el último escaneo.
import { and, desc, eq, inArray, isNull, or, sql } from 'drizzle-orm'

type FilaAnuncio = typeof tablas.anuncio.$inferSelect
const iso = (d: Date | null) => (d ? d.toISOString() : null)

export function aApp(r: FilaAnuncio, historial: { fecha: string, precio: number }[]): AnuncioApp {
  return {
    clave: r.clave,
    fuente: r.fuente,
    id: r.idPortal,
    url: r.url,
    img: r.img,
    titulo: tituloLegible(r),
    tipo: tipoLegible(r.tipo),
    categoria: r.categoria as AnuncioApp['categoria'],
    obra_nueva: r.obraNueva,
    precio_mas_iva: r.precioMasIva,
    regimen: r.regimen,
    zona_portal: r.zonaPortal,
    calle: r.calle,
    barrio: r.barrio,
    barrios_posibles: r.barriosPosibles,
    barrio_metodo: r.barrioMetodo,
    precio: r.precio,
    m2: r.m2,
    hab: r.hab,
    hab_opciones: r.habOpciones,
    banos: r.banos,
    planta: r.planta,
    exterior: r.exterior,
    ascensor: r.ascensor,
    garaje: r.garaje,
    estado: r.conservacion as Conservacion,
    marcas: r.marcas,
    alarmas: r.alarmas,
    coste: {
      compra: r.compra,
      impuestos: r.impuestos,
      reforma_estimada: r.reformaEstimada,
      total: r.compra == null ? null : r.compra + (r.reformaEstimada ?? 0)
    },
    estado_anuncio: r.estado as AnuncioApp['estado_anuncio'],
    primera_vez: r.primeraVez.toISOString(),
    ultima_vez: r.ultimaVez.toISOString(),
    retirado_desde: iso(r.retiradoDesde),
    ultima_revision: iso(r.ultimaRevision),
    dudas: r.dudas,
    telefono: r.telefono,
    anunciante: r.anunciante,
    promocion: r.promocion,
    unidad: r.unidad,
    plano: planosLocales().get(r.clave) ?? r.plano,
    modelo: r.modeloEstado
      ? {
          estado: r.modeloEstado as ModeloAnuncio['estado'],
          slug: r.modelo,
          motivo: r.modeloMotivo,
          paso: r.modeloPaso,
          fecha: iso(r.modeloFecha),
          parado: modeloParado(r.modeloEstado, r.modeloLatido)
        }
      : null,
    historial_precio: historial
  }
}

// Cada anuncio pertenece a una vivienda de cada usuario. Los que aún no la tienen (recién escaneados)
// reciben una vivienda propia; al confirmar un duplicado se juntan.
export async function aseguraViviendas(usuarioId: number) {
  const db = useDb()
  const sueltos = await db.select({ clave: tablas.anuncio.clave }).from(tablas.anuncio)
    .leftJoin(tablas.viviendaAnuncio, and(eq(tablas.viviendaAnuncio.anuncioClave, tablas.anuncio.clave), eq(tablas.viviendaAnuncio.usuarioId, usuarioId)))
    .where(isNull(tablas.viviendaAnuncio.viviendaId))
  if (!sueltos.length) return
  await db.transaction(async (tx) => {
    const nuevas = await tx.insert(tablas.vivienda).values(sueltos.map(() => ({ usuarioId }))).returning({ id: tablas.vivienda.id })
    await tx.insert(tablas.viviendaAnuncio).values(sueltos.map((s, i) => ({ usuarioId, anuncioClave: s.clave, viviendaId: nuevas[i]!.id })))
  })
}

export async function listaViviendas(usuarioId: number) {
  await aseguraViviendas(usuarioId)
  const db = useDb()
  const [anuncios, miembros, viviendas, historial, duplicados, analisis, [tanda], negra] = await Promise.all([
    db.select().from(tablas.anuncio),
    db.select().from(tablas.viviendaAnuncio).where(eq(tablas.viviendaAnuncio.usuarioId, usuarioId)),
    db.select().from(tablas.vivienda).where(eq(tablas.vivienda.usuarioId, usuarioId)),
    db.select().from(tablas.cambio).orderBy(tablas.cambio.fecha),
    db.select().from(tablas.duplicado).where(and(eq(tablas.duplicado.usuarioId, usuarioId),
      or(eq(tablas.duplicado.estado, 'pendiente'), and(eq(tablas.duplicado.tipo, 'fotos'), eq(tablas.duplicado.estado, 'confirmado'))))),
    db.select().from(tablas.analisis).where(eq(tablas.analisis.usuarioId, usuarioId)),
    db.select({ tanda: tablas.escaneo.tanda, inicio: sql<Date>`min(${tablas.escaneo.inicio})` }).from(tablas.escaneo)
      .groupBy(tablas.escaneo.tanda).orderBy(desc(sql`min(${tablas.escaneo.inicio})`)).limit(1),
    db.select().from(tablas.listaNegra).where(eq(tablas.listaNegra.usuarioId, usuarioId))
  ])
  const enNegra = new Set(negra.map(x => x.anuncioClave))
  const precios = new Map<string, { fecha: string, precio: number }[]>()
  const recientes: CambioApp[] = []
  const desde = tanda?.inicio ? new Date(tanda.inicio).getTime() : Infinity
  for (const c of historial) {
    const p = (c.despues as { precio?: number } | null)?.precio
    if ((c.tipo === 'nuevo' || c.tipo === 'precio') && p != null) {
      const h = precios.get(c.anuncioClave) ?? []
      h.push({ fecha: c.fecha.toISOString(), precio: p })
      precios.set(c.anuncioClave, h)
    }
    if (c.fecha.getTime() >= desde) recientes.push({ clave: c.anuncioClave, tipo: c.tipo, fecha: c.fecha.toISOString(), antes: c.antes, despues: c.despues })
  }
  // Los de la lista negra del usuario no existen para él
  const porClave = new Map(anuncios.filter(a => !enNegra.has(a.clave)).map(a => [a.clave, aApp(a, precios.get(a.clave) ?? [])]))
  const grupos = new Map<number, AnuncioApp[]>()
  for (const m of miembros) {
    const a = porClave.get(m.anuncioClave)
    if (a) grupos.set(m.viviendaId, [...(grupos.get(m.viviendaId) ?? []), a])
  }
  return {
    viviendas: viviendas.filter(v => grupos.has(v.id)).map<ViviendaApp>(v => ({
      id: v.id,
      marca: v.marca as ViviendaApp['marca'],
      nota: v.nota,
      principal: v.principal,
      exterior: v.exterior,
      garaje: v.garaje,
      garajePrecio: v.garajePrecio,
      anuncios: grupos.get(v.id)!
    })),
    // Sugerencias pendientes y las parejas que se juntaron solas por fotos iguales
    duplicados: duplicados.filter(d => !enNegra.has(d.a) && !enNegra.has(d.b))
      .map(d => ({ id: d.id, a: d.a, b: d.b, motivo: d.motivo, tipo: d.tipo as 'misma' | 'fotos', estado: d.estado as 'pendiente' | 'confirmado' })),
    analisis: Object.fromEntries(analisis.map(x => [x.anuncioClave, x.datos])),
    cambios: recientes,
    ultimaTanda: tanda ? { id: tanda.tanda, inicio: new Date(tanda.inicio).toISOString() } : null
  }
}

// Lo que el usuario marcó a mano (exterior, cochera) en la vivienda de cada anuncio, por clave
export async function manualesDe(usuarioId: number) {
  const filas = await useDb().select({ clave: tablas.viviendaAnuncio.anuncioClave, exterior: tablas.vivienda.exterior, garaje: tablas.vivienda.garaje, garajePrecio: tablas.vivienda.garajePrecio })
    .from(tablas.viviendaAnuncio)
    .innerJoin(tablas.vivienda, eq(tablas.vivienda.id, tablas.viviendaAnuncio.viviendaId))
    .where(eq(tablas.viviendaAnuncio.usuarioId, usuarioId))
  return new Map<string, Manual>(filas.map(f => [f.clave, { exterior: f.exterior, garaje: f.garaje, garajePrecio: f.garajePrecio }]))
}

// Une las viviendas de dos anuncios (duplicado confirmado o fotos iguales). Conserva la marca y junta las notas.
// La vivienda que se vacía no se borra (queda sin anuncios y no se lista): así «Deshacer» puede devolverlo todo.
// Devuelve false si ya estaban juntos.
export async function juntaViviendas(usuarioId: number, a: string, b: string) {
  await aseguraViviendas(usuarioId)
  const filas = await useDb().select().from(tablas.viviendaAnuncio)
    .where(and(eq(tablas.viviendaAnuncio.usuarioId, usuarioId), inArray(tablas.viviendaAnuncio.anuncioClave, [a, b])))
  const va = filas.find(f => f.anuncioClave === a)?.viviendaId
  const vb = filas.find(f => f.anuncioClave === b)?.viviendaId
  if (!va || !vb || va === vb) return false
  await juntaIds(usuarioId, [va, vb])
  return true
}

// Junta varias viviendas en la primera: todos sus anuncios pasan a ella, con la marca más fuerte y las notas juntas.
export async function juntaIds(usuarioId: number, ids: number[]) {
  const db = useDb()
  const [destino, ...resto] = ids
  if (destino == null || !resto.length) return
  await db.transaction(async (tx) => {
    const vs = await tx.select().from(tablas.vivienda).where(and(eq(tablas.vivienda.usuarioId, usuarioId), inArray(tablas.vivienda.id, ids)))
    if (vs.length !== ids.length) throw createError({ statusCode: 404, statusMessage: 'Vivienda no encontrada' })
    const marcas = vs.map(v => v.marca).filter(Boolean) as string[]
    // favorita o visitada gana a descartada: si alguna te interesaba, mejor no perderla
    const marca = ['visitada', 'favorita', 'descartada'].find(m => marcas.includes(m)) ?? null
    const nota = vs.map(v => v.nota).filter(Boolean).join('\n\n') || null
    // Exterior y cochera marcados a mano: si en alguna dijiste que sí, sí; si solo dijiste que no, no
    const aMano = (xs: (boolean | null)[]) => xs.includes(true) ? true : xs.includes(false) ? false : null
    const exterior = aMano(vs.map(v => v.exterior))
    const garaje = aMano(vs.map(v => v.garaje))
    // Precio de la cochera aparte: el de la vivienda que queda y, si no tenía, el de otra
    const garajePrecio = [...vs].sort((x, y) => Number(y.id === destino) - Number(x.id === destino)).find(v => v.garajePrecio)?.garajePrecio ?? null
    await tx.update(tablas.vivienda).set({ marca, nota, exterior, garaje, garajePrecio }).where(eq(tablas.vivienda.id, destino))
    await tx.update(tablas.viviendaAnuncio).set({ viviendaId: destino })
      .where(and(eq(tablas.viviendaAnuncio.usuarioId, usuarioId), inArray(tablas.viviendaAnuncio.viviendaId, resto)))
    // Sugerencias pendientes entre anuncios que ya están en la misma vivienda: resueltas
    const claves = (await tx.select().from(tablas.viviendaAnuncio).where(and(eq(tablas.viviendaAnuncio.usuarioId, usuarioId), eq(tablas.viviendaAnuncio.viviendaId, destino))))
      .map(m => m.anuncioClave)
    await tx.update(tablas.duplicado).set({ estado: 'confirmado' }).where(and(eq(tablas.duplicado.usuarioId, usuarioId), eq(tablas.duplicado.estado, 'pendiente'),
      inArray(tablas.duplicado.a, claves), inArray(tablas.duplicado.b, claves)))
  })
}

// Saca un anuncio de su vivienda a una propia. Esa pareja (y la de los demás anuncios de la vivienda) queda como
// «no son la misma casa» para que no se vuelva a sugerir ni a juntar por fotos. Devuelve el id de la vivienda nueva.
export async function separaAnuncio(usuarioId: number, clave: string) {
  const db = useDb()
  const [m] = await db.select().from(tablas.viviendaAnuncio).where(and(eq(tablas.viviendaAnuncio.usuarioId, usuarioId), eq(tablas.viviendaAnuncio.anuncioClave, clave)))
  if (!m) throw createError({ statusCode: 404, statusMessage: 'Anuncio no encontrado' })
  const otros = (await db.select().from(tablas.viviendaAnuncio).where(and(eq(tablas.viviendaAnuncio.usuarioId, usuarioId), eq(tablas.viviendaAnuncio.viviendaId, m.viviendaId))))
    .map(x => x.anuncioClave).filter(c => c !== clave)
  if (!otros.length) return m.viviendaId
  const [nueva] = await db.insert(tablas.vivienda).values({ usuarioId }).returning({ id: tablas.vivienda.id })
  await db.update(tablas.viviendaAnuncio).set({ viviendaId: nueva!.id }).where(and(eq(tablas.viviendaAnuncio.usuarioId, usuarioId), eq(tablas.viviendaAnuncio.anuncioClave, clave)))
  await db.update(tablas.vivienda).set({ principal: null }).where(and(eq(tablas.vivienda.id, m.viviendaId), eq(tablas.vivienda.principal, clave)))
  for (const o of otros) {
    const [a, b] = [clave, o].sort() as [string, string]
    await db.insert(tablas.duplicado).values({ usuarioId, a, b, motivo: 'Separadas a mano', estado: 'rechazado' })
      .onConflictDoUpdate({ target: [tablas.duplicado.usuarioId, tablas.duplicado.a, tablas.duplicado.b], set: { estado: 'rechazado' } })
  }
  return nueva!.id
}

// Deshacer: devuelve las viviendas a un estado anterior (qué anuncios tenía cada una, su marca, nota y principal)
export interface EstadoVivienda { id: number, claves: string[], marca: string | null, nota: string | null, principal: string | null, exterior?: boolean | null, garaje?: boolean | null, garajePrecio?: number | null }
export async function restauraViviendas(usuarioId: number, estados: EstadoVivienda[]) {
  const db = useDb()
  await db.transaction(async (tx) => {
    for (const v of estados) {
      const [x] = await tx.select().from(tablas.vivienda).where(and(eq(tablas.vivienda.id, v.id), eq(tablas.vivienda.usuarioId, usuarioId)))
      if (!x) throw createError({ statusCode: 404, statusMessage: 'Vivienda no encontrada' })
      await tx.update(tablas.vivienda).set({ marca: v.marca, nota: v.nota, principal: v.principal, exterior: v.exterior ?? null, garaje: v.garaje ?? null, garajePrecio: v.garajePrecio ?? null }).where(eq(tablas.vivienda.id, v.id))
      if (v.claves.length) {
        await tx.update(tablas.viviendaAnuncio).set({ viviendaId: v.id })
          .where(and(eq(tablas.viviendaAnuncio.usuarioId, usuarioId), inArray(tablas.viviendaAnuncio.anuncioClave, v.claves)))
      }
    }
  })
}
