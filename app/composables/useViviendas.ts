// Viviendas del usuario (anuncios agrupados), valoradas con SUS ajustes y SUS pesos del motor.

export type Marca = 'favorita' | 'visitada' | 'descartada'

export interface Analisis {
  clave: string
  fecha: string
  veredicto: 'verde' | 'amarillo' | 'rojo' | 'condicionado'
  titular: string
  resumen: string
  elementos?: { grupo: string, elemento: string, nota: string, porque: string }[]
  reforma?: { partidas: { partida: string, min: number, max: number }[], total_min: number, total_max: number }
  coste_total?: { min: number, max: number }
  preguntas?: string[]
  a_favor?: string[]
  en_contra?: string[]
}

// Sugerencia de «misma casa» (pendiente) o pareja que se juntó sola por fotos iguales (tipo fotos, confirmada)
export interface Duplicado { id: number, a: string, b: string, motivo: string, tipo: 'misma' | 'fotos', estado: 'pendiente' | 'confirmado' }

export interface ViviendaValorada {
  id: number
  marca: Marca | null
  nota: string | null
  anuncios: Valorada[]
  principal: Valorada // el anuncio activo más barato (el que da la cara en la lista)
  retirada: boolean // todos sus anuncios están retirados
  cambios: CambioApp[] // los de la última tanda de escaneos
  duplicados: Duplicado[] // sugerencias pendientes que la afectan
  porFotos: Duplicado[] // anuncios que se juntaron solos por fotos iguales
  principalElegido: boolean // el usuario eligió qué anuncio da la cara
  exterior: boolean | null // terraza/azotea/patio/jardín marcado a mano (null = no lo ha mirado)
  exteriorEstado: Exterior // sí / no / por revisar (casa cuyo anuncio no lo menciona)
  garaje: boolean | null // cochera marcada a mano (null = la que diga el anuncio)
  garajePrecio: number | null // precio de la cochera si se paga aparte (ya sumado al coste); null = incluida en el precio
  conGaraje: boolean // tiene cochera: con precio aparte, lo marcado a mano o, si no, lo que dice el anuncio principal
  analisis: Analisis | null
}

interface Respuesta {
  viviendas: ViviendaApp[]
  duplicados: Duplicado[]
  analisis: Record<string, Analisis>
  cambios: CambioApp[]
  ultimaTanda: { id: string, inicio: string } | null
}

export function useViviendas() {
  const { data, status, refresh } = useFetch<Respuesta>('/api/viviendas', {
    key: 'viviendas',
    default: () => ({ viviendas: [], duplicados: [], analisis: {}, cambios: [], ultimaTanda: null })
  })
  const { yo } = useYo()
  const { barrios, pesos } = useBarrios()

  const viviendas = computed<ViviendaValorada[]>(() => {
    if (!yo.value || !data.value) return []
    const aj: Ajustes = { ...yo.value, pesos: pesos.value }
    const motor = creaMotor(barrios, pesos.value, aj.presupuesto, aj.filtros)
    const cambios = new Map<string, CambioApp[]>()
    for (const c of data.value.cambios) cambios.set(c.clave, [...(cambios.get(c.clave) ?? []), c])
    return data.value.viviendas.map((v) => {
      const anuncios = v.anuncios.map(a => valora(a, aj, motor, v))
      const activos = anuncios.filter(a => a.estado_anuncio === 'activo')
      const orden = (xs: Valorada[]) => [...xs].sort((a, b) => (a.precio ?? Infinity) - (b.precio ?? Infinity))
      const elegido = v.principal ? anuncios.find(a => a.clave === v.principal) : undefined
      const principal = elegido ?? orden(activos)[0] ?? orden(anuncios)[0]!
      const claves = new Set(anuncios.map(a => a.clave))
      return {
        id: v.id,
        marca: v.marca,
        nota: v.nota,
        anuncios: orden(anuncios),
        principal,
        retirada: !activos.length,
        cambios: anuncios.flatMap(a => cambios.get(a.clave) ?? []),
        duplicados: data.value!.duplicados.filter(d => d.estado === 'pendiente' && (claves.has(d.a) || claves.has(d.b))),
        porFotos: data.value!.duplicados.filter(d => d.tipo === 'fotos' && d.estado === 'confirmado' && claves.has(d.a) && claves.has(d.b)),
        principalElegido: !!elegido,
        exterior: v.exterior,
        // Si algún anuncio de la vivienda lo menciona, vale para todos
        exteriorEstado: anuncios.some(a => exteriorDe(a, v.exterior) === 'si') ? 'si' as const : exteriorDe(principal, v.exterior),
        garaje: v.garaje,
        garajePrecio: v.garajePrecio,
        conGaraje: tieneGaraje(principal, v),
        analisis: anuncios.map(a => data.value!.analisis[a.clave]).find(Boolean) ?? null
      }
    })
  })

  const porClave = computed(() => {
    const m = new Map<string, ViviendaValorada>()
    for (const v of viviendas.value) for (const a of v.anuncios) m.set(a.clave, v)
    return m
  })

  const { hecho } = useDeshacer()
  const post = (url: string, body: object) => $fetch<Record<string, unknown>>(url, { method: 'POST', body })

  // Estado de unas viviendas (sus anuncios, marca, nota y principal) para poder deshacer
  function estadoDe(ids: number[]) {
    return (data.value?.viviendas ?? []).filter(v => ids.includes(v.id))
      .map(v => ({ id: v.id, claves: v.anuncios.map(a => a.clave), marca: v.marca, nota: v.nota, principal: v.principal, exterior: v.exterior, garaje: v.garaje, garajePrecio: v.garajePrecio }))
  }
  const idDe = (clave: string) => porClave.value.get(clave)?.id
  const restaura = (antes: ReturnType<typeof estadoDe>) => post('/api/viviendas/restaurar', { viviendas: antes })

  async function marcar(id: number, cambio: { marca?: Marca | null, nota?: string | null, exterior?: boolean | null, garaje?: boolean | null, garajePrecio?: number | null }) {
    const v = data.value?.viviendas.find(x => x.id === id)
    const antes = v ? { marca: v.marca, nota: v.nota, exterior: v.exterior, garaje: v.garaje, garajePrecio: v.garajePrecio } : null
    // Al momento: data es superficial (Nuxt 4), hay que sustituirla entera para que se repinte; el servidor confirma
    if (data.value) data.value = { ...data.value, viviendas: data.value.viviendas.map(x => x.id === id ? { ...x, ...cambio } : x) }
    try {
      await $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: cambio })
    } catch (e) {
      await refresh() // falló: volver a lo que diga el servidor
      throw e
    }
    if (cambio.marca !== undefined && antes) {
      const texto = cambio.marca ? `Marcada: ${({ favorita: 'me interesa', visitada: 'visitada', descartada: 'descartada' } as const)[cambio.marca]}` : 'Marca quitada'
      hecho({
        texto,
        deshacer: () => $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: { marca: antes.marca } }),
        rehacer: () => $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: { marca: cambio.marca } })
      })
    }
    if (cambio.exterior !== undefined && antes) {
      hecho({
        texto: cambio.exterior === true ? 'Marcada: con terraza o patio' : cambio.exterior === false ? 'Marcada: sin terraza ni patio' : 'Exterior por revisar',
        deshacer: () => $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: { exterior: antes.exterior } }),
        rehacer: () => $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: { exterior: cambio.exterior } })
      })
    }
    if (cambio.garaje !== undefined && antes) {
      hecho({
        texto: cambio.garaje === true ? 'Marcada: con cochera' : cambio.garaje === false ? 'Marcada: sin cochera' : 'Cochera: la que diga el anuncio',
        deshacer: () => $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: { garaje: antes.garaje } }),
        rehacer: () => $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: { garaje: cambio.garaje } })
      })
    }
    if (cambio.garajePrecio !== undefined && antes) {
      hecho({
        texto: cambio.garajePrecio ? `Cochera aparte: ${cambio.garajePrecio.toLocaleString('es-ES')} €` : 'Cochera incluida en el precio',
        deshacer: () => $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: { garajePrecio: antes.garajePrecio } }),
        rehacer: () => $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: { garajePrecio: cambio.garajePrecio } })
      })
    }
  }

  async function juntar(ids: number[]) {
    const antes = estadoDe(ids)
    const hacer = () => post('/api/viviendas/juntar', { ids })
    await hacer()
    await refresh()
    hecho({ texto: `Juntadas ${ids.length} viviendas en una`, deshacer: () => restaura(antes), rehacer: hacer })
  }

  async function separar(clave: string) {
    const antes = estadoDe([idDe(clave)!].filter(Boolean))
    const hacer = () => post('/api/viviendas/separar', { clave })
    await hacer()
    await refresh()
    hecho({ texto: 'Anuncio separado en su propia tarjeta', deshacer: () => restaura(antes), rehacer: hacer })
  }

  // Eliminar = lista negra (solo de este usuario). Sacar los devuelve a su vivienda.
  async function eliminar(claves: string[]) {
    const meter = () => post('/api/lista-negra', { claves, accion: 'meter' })
    const sacar = () => post('/api/lista-negra', { claves, accion: 'sacar' })
    await meter()
    await refresh()
    hecho({ texto: claves.length === 1 ? 'Anuncio eliminado (lista negra)' : `${claves.length} anuncios eliminados (lista negra)`, deshacer: sacar, rehacer: meter })
  }
  async function sacarDeNegra(claves: string[]) {
    const meter = () => post('/api/lista-negra', { claves, accion: 'meter' })
    const sacar = () => post('/api/lista-negra', { claves, accion: 'sacar' })
    await sacar()
    await Promise.all([refresh(), refreshNuxtData('lista-negra')])
    hecho({ texto: 'Sacado de la lista negra', deshacer: meter, rehacer: sacar })
  }

  async function elegirPrincipal(id: number, clave: string | null) {
    const antes = data.value?.viviendas.find(v => v.id === id)?.principal ?? null
    const poner = (p: string | null) => () => $fetch(`/api/viviendas/${id}`, { method: 'PATCH', body: { principal: p } })
    await poner(clave)()
    await refresh()
    hecho({ texto: clave ? 'Anuncio principal cambiado' : 'Principal: el más barato', deshacer: poner(antes), rehacer: poner(clave) })
  }

  // Una sugerencia o varias del mismo anuncio de enfrente (una por cada anuncio de esta vivienda): se deciden juntas.
  // Confirmar una basta (al juntar, las demás parejas quedan en la misma vivienda y se resuelven solas).
  async function decideDuplicado(dd: Duplicado | Duplicado[], accion: 'confirmar' | 'rechazar') {
    const grupo = Array.isArray(dd) ? dd : [dd]
    const d = grupo[0]!
    const antes = estadoDe([...new Set(grupo.flatMap(x => [idDe(x.a), idDe(x.b)]))].filter((x): x is number => x != null))
    let rechazadas: number[] = []
    const hacer = async () => {
      const r = await post(`/api/duplicados/${d.id}`, { accion })
      rechazadas = (r.rechazadas as number[] | undefined) ?? []
      if (accion === 'rechazar') for (const x of grupo.slice(1)) await post(`/api/duplicados/${x.id}`, { accion })
    }
    await hacer()
    await refresh()
    hecho({
      texto: accion === 'confirmar' ? 'Juntadas: es la misma casa' : 'No es la misma: no se volverá a sugerir',
      deshacer: async () => {
        for (const id of [...grupo.map(x => x.id), ...rechazadas]) await post(`/api/duplicados/${id}`, { accion: 'pendiente' })
        if (accion === 'confirmar') await restaura(antes)
      },
      rehacer: hacer
    })
  }

  return { viviendas, porClave, datos: data, status, refresh, marcar, juntar, separar, eliminar, sacarDeNegra, elegirPrincipal, decideDuplicado }
}
