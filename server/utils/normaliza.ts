// Normaliza lo que lee la extensión (un «item» por anuncio, con el formato común de extension/lectores)
// a una fila de la tabla anuncio: barrio del motor, tipo, estado de conservación, coste según las reglas
// de Córdoba y alarmas. Nada de aquí depende del usuario: sus filtros y su presupuesto se aplican al leer
// (shared/utils/valora.ts).
import ranking from '../../data/processed/barrios/ranking.json'
import access from '../../data/processed/barrios/access.json'
import zonasIdealista from '../../data/processed/barrios/zonas_idealista.json'
import poligonos from '../../data/processed/barrios/poligonos.json'

export interface ItemLeido {
  id: string
  url: string | null
  img?: string | null
  titulo?: string | null
  tipo?: string | null
  zona?: string | null
  calle?: string | null
  lat?: number | null
  lon?: number | null
  precio?: number | null
  precio_mas_iva?: boolean | null
  m2?: number | null
  hab?: number | null
  hab_opciones?: number[] | null
  banos?: number | null
  planta?: string | null
  exterior?: number | null
  ascensor?: number | null
  garaje?: string | null
  antiguedad_cod?: number | null
  conservacion_cod?: number | null
  obra_nueva?: number | boolean | null
  regimen?: string | null
  marcas?: string[]
  promocion?: string | null // obra nueva: título de la promoción
  unidad?: string | null // obra nueva: nombre del piso en la tabla de la promoción («ESC1.PRIMERO B»)
  plano?: string | null
  telefono?: string | null
  anunciante?: string | null
  imgs?: string[]
}

// --- Reglas de la app para Córdoba capital (no son ajustes del usuario) ---
export const GASTOS = 2000 // notaría, registro, gestoría, tasación [E]
// Reforma orientativa por estado (€/m² construido) [E] — brain/calidad/07-costes-reforma.md
export const REFORMA_M2: Record<string, number> = { reformar: 650, actualizar: 250, buena: 80, reformado: 0, nueva: 0, desconocido: 150 }

export function costeCompra(precio: number, obraNueva: boolean, masIva: boolean | null | undefined) {
  if (obraNueva) {
    const base = masIva || masIva == null ? precio : precio / 1.10
    const ajd = base * 1.10 <= 150000 ? 0.003 : 0.012 // 0,3 % menor de 35 y ≤150k (art. 50 Tributos Cedidos Andalucía)
    return { compra: Math.round(base * 1.10 + base * ajd + GASTOS), impuestos: 'IVA 10 % + AJD' }
  }
  const itp = precio <= 150000 ? 0.035 : 0.07
  return { compra: Math.round(precio * (1 + itp) + GASTOS), impuestos: `ITP ${(itp * 100).toFixed(1).replace('.', ',')} %` }
}

const sinTildes = (s: string | null | undefined) => (s ?? '').normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()

export function categoria(tipo: string | null | undefined): 'piso' | 'casa' | 'otro' {
  const t = sinTildes(tipo)
  if (['casa', 'chalet', 'house', 'adosad', 'pareado', 'cortijo', 'finca'].some(w => t.includes(w))) return 'casa'
  if (['garaje', 'parking', 'local', 'oficina', 'trastero', 'terreno', 'solar', 'nave'].some(w => t.includes(w))) return 'otro'
  return 'piso'
}

export function conservacion(it: ItemLeido) {
  const m = it.marcas ?? []
  if (it.obra_nueva) return 'nueva'
  const c = it.conservacion_cod
  if (c === 4 || m.includes('+reformar')) return 'reformar'
  if (c === 8 || m.includes('+reformado')) return 'reformado'
  // fotocasa: antigüedad 7 (50–70 años) o más → probablemente hay que actualizar instalaciones
  if (c === 1 || c === 2 || c === 3) return (it.antiguedad_cod ?? 0) >= 7 ? 'actualizar' : 'buena'
  return 'desconocido'
}

// --- Barrio ---
type Anillo = [number, number][]
const POLIS = poligonos as unknown as Record<string, Anillo[]>
const LUGARES = (access as { lugares: Record<string, { lat: number, lon: number }> }).lugares
const NOMBRES = (ranking as { nombre: string }[]).map(r => r.nombre)
const PEDANIAS = ['El Higuerón', 'Villarubia', 'Alcolea'].filter(n => LUGARES[n]).map(n => [n, LUGARES[n]!.lat, LUGARES[n]!.lon] as const)
const SUBZONAS: Record<string, string[]> = {}
for (const [b, z] of Object.entries((zonasIdealista as { barrio_a_subzona: Record<string, string> }).barrio_a_subzona)) (SUBZONAS[z] ??= []).push(b)

function dentro(lon: number, lat: number, anillo: Anillo) {
  let si = false
  for (let i = 0, j = anillo.length - 1; i < anillo.length; j = i++) {
    const [xi, yi] = anillo[i]!
    const [xj, yj] = anillo[j]!
    if ((yi > lat) !== (yj > lat) && lon < ((xj - xi) * (lat - yi)) / (yj - yi) + xi) si = !si
  }
  return si
}

export function barrioPorCoordenadas(lat: number | null | undefined, lon: number | null | undefined): { barrio: string | null, metodo: string | null } {
  if (lat == null || lon == null) return { barrio: null, metodo: null }
  for (const [n, anillos] of Object.entries(POLIS)) {
    if (anillos.some(a => dentro(lon, lat, a))) return { barrio: n, metodo: 'coordenadas' }
  }
  for (const [n, la, lo] of PEDANIAS) {
    if (((la - lat) * 111) ** 2 + ((lo - lon) * 88) ** 2 <= 2.5 ** 2) return { barrio: n, metodo: 'coordenadas (pedanía)' }
  }
  return { barrio: null, metodo: 'coordenadas fuera de barrio' }
}

// Texto de zona del portal → barrio(s) del motor. Si la subzona agrupa varios barrios, devuelve la lista.
export function barrioPorZona(zona: string | null | undefined): { barrio: string | null, posibles: string[] } {
  const z = sinTildes(zona)
  if (!z) return { barrio: null, posibles: [] }
  const exacto = NOMBRES.find(n => sinTildes(n) === z)
  if (exacto) return { barrio: exacto, posibles: [exacto] }
  for (const [sz, bs] of Object.entries(SUBZONAS)) {
    if (sinTildes(sz) === z) return { barrio: bs.length === 1 ? bs[0]! : null, posibles: bs }
  }
  const contenido = NOMBRES.find(n => n.length > 5 && z.includes(sinTildes(n)))
  if (contenido) return { barrio: contenido, posibles: [contenido] }
  if (z.includes('villarrubia')) return { barrio: 'Villarubia', posibles: ['Villarubia'] }
  return { barrio: null, posibles: [] }
}

export type FilaAnuncio = typeof import('../db/schema').anuncio.$inferInsert

export function normaliza(fuente: string, it: ItemLeido): FilaAnuncio {
  const marcas = [...new Set(it.marcas ?? [])]
  const alarmas = marcas.filter(m => !m.startsWith('+'))
  const obraNueva = !!it.obra_nueva || sinTildes(it.tipo).includes('obra nueva')
  const cat = categoria(it.tipo)
  let { barrio, metodo } = barrioPorCoordenadas(it.lat, it.lon)
  let posibles = barrio ? [barrio] : []
  if (!barrio) {
    const z = barrioPorZona(it.zona ?? it.titulo)
    barrio = z.barrio
    posibles = z.posibles
    metodo ??= barrio ? 'zona del anuncio' : posibles.length ? 'zona del anuncio (varios barrios posibles)' : 'sin barrio'
  }
  const estado = conservacion(it)
  const m2 = it.m2 ?? null
  const precio = it.precio ?? null
  const coste = precio ? costeCompra(precio, obraNueva, it.precio_mas_iva) : null
  const titulo = it.titulo || `${it.tipo || 'Vivienda'} en ${it.calle ? `${it.calle}, ` : ''}${it.zona ?? ''}`.trim()
  return {
    clave: `${fuente}:${it.id}`,
    fuente,
    idPortal: String(it.id),
    url: it.url,
    img: it.img ?? null,
    titulo,
    tipo: it.tipo ?? null,
    categoria: cat,
    obraNueva,
    regimen: it.regimen ?? null,
    zonaPortal: it.zona ?? null,
    calle: it.calle ?? null,
    lat: it.lat ?? null,
    lon: it.lon ?? null,
    barrio,
    barriosPosibles: posibles,
    barrioMetodo: metodo,
    precio,
    precioMasIva: it.precio_mas_iva ?? null,
    m2,
    hab: it.hab ?? null,
    habOpciones: it.hab_opciones ?? null,
    banos: it.banos ?? null,
    planta: it.planta ?? null,
    exterior: it.exterior ?? null,
    ascensor: it.ascensor ?? null,
    garaje: it.garaje ?? (marcas.includes('+garaje') ? 'mencionado' : null),
    conservacion: estado,
    marcas,
    alarmas,
    compra: coste?.compra ?? null,
    impuestos: coste?.impuestos ?? null,
    reformaEstimada: m2 ? Math.round((REFORMA_M2[estado] ?? 0) * m2) : null,
    promocion: it.promocion ?? null,
    unidad: it.unidad ?? null,
    plano: it.plano ?? null,
    telefono: it.telefono ? it.telefono.replace(/[^\d+]/g, '') || null : null,
    anunciante: it.anunciante ?? null,
    imgs: (it.imgs ?? (it.img ? [it.img] : [])).filter(Boolean).slice(0, 5)
  }
}
