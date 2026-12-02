// Tipos y valoración de las viviendas (anuncios). La nota de la zona viene del motor (ranking.ts).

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

export interface Anuncio {
  clave: string
  fuente: string
  id: string
  url: string
  img: string | null
  titulo: string
  tipo: string | null
  categoria: 'piso' | 'casa' | 'otro'
  obra_nueva: boolean
  regimen: string | null
  zona_portal: string | null
  calle: string | null
  barrio: string | null
  barrios_posibles: string[]
  barrio_metodo: string | null
  en_ranking: boolean
  precio: number | null
  m2: number | null
  hab: number | null
  hab_opciones: number[] | null
  banos: number | null
  planta: string | null
  exterior: number | null
  ascensor: number | null
  garaje: string | null
  estado: 'reformar' | 'actualizar' | 'buena' | 'reformado' | 'nueva' | 'desconocido'
  marcas: string[]
  alarmas: string[]
  coste: { compra: number | null, impuestos: string | null, reforma_estimada: number | null, total: number | null, nivel: 'ok' | 'justo' | 'fuera' | null }
  triaje: 'candidata' | 'descartada'
  motivos: string[]
  estado_anuncio: 'activo' | 'retirado'
  primera_vez: string
  ultima_vez: string
  retirado_desde?: string
  historial_precio: { fecha: string, precio: number }[]
  duplicados: string[]
  analisis: Analisis | null
  resumen: string | null
}

export interface ResumenScan {
  actualizado: string
  fuentes: Record<string, { fecha: string, total_portal: number | null, leidos: number, completo: boolean, errores: string[] }>
  total: number
  activos: number
  candidatas: number
}

export interface Valorada extends Anuncio {
  notaZona: number | null
  notaZonaRel: number | null
  notaDinero: number
  notaExtras: number
  nota: number
  tieneExterior: boolean
  tieneGaraje: boolean
}

export const FUENTES: Record<string, string> = { idealista: 'idealista', fotocasa: 'fotocasa', obranuevaencordoba: 'Obra nueva en Córdoba' }

export const ESTADO: Record<Anuncio['estado'], string> = {
  reformar: 'Para reformar', actualizar: 'Para actualizar', buena: 'Buen estado', reformado: 'Reformada', nueva: 'Obra nueva', desconocido: 'Estado sin indicar'
}

export const MARCA: Record<string, { label: string, icon: string }> = {
  '+terraza': { label: 'Terraza', icon: 'i-lucide-sun' },
  '+patio': { label: 'Patio', icon: 'i-lucide-flower-2' },
  '+balcon': { label: 'Balcón', icon: 'i-lucide-panel-top' },
  '+jardin': { label: 'Jardín', icon: 'i-lucide-trees' },
  '+garaje': { label: 'Cochera', icon: 'i-lucide-car' },
  '+trastero': { label: 'Trastero', icon: 'i-lucide-package' },
  '+piscina': { label: 'Piscina', icon: 'i-lucide-waves' },
  'vpo': { label: 'VPO (requisitos)', icon: 'i-lucide-landmark' },
  'cooperativa': { label: 'Cooperativa', icon: 'i-lucide-users' }
}

const lineal = (v: number, a: number, va: number, b: number, vb: number) => va + (vb - va) * Math.min(1, Math.max(0, (v - a) / (b - a)))

export function notaDinero(total: number | null, t: PesosVivienda['dinero_tramos']) {
  if (total == null) return 0
  if (total <= t.ideal) return 100
  if (total <= t.objetivo) return lineal(total, t.ideal, 100, t.objetivo, 60)
  return lineal(total, t.objetivo, 60, t.maximo, 0)
}

export interface Rango { min: number, max: number }
export const rango = (filas: Fila[]): Rango => {
  const n = filas.map(f => f.nota)
  return { min: Math.min(...n), max: Math.max(...n) }
}

// La zona se reescala 0-100 dentro de su tipo (peor barrio 0, mejor 100): las notas de barrio van de ~50 a ~77
// y, sin reescalar, el dinero (0-100) se comería a la zona y siempre ganaría lo barato de las afueras.
export function valora(a: Anuncio, pesos: Pesos, piso: Map<string, Fila>, casa: Map<string, Fila>, rPiso: Rango, rCasa: Rango): Valorada {
  const p = pesos.vivienda
  const nombres = a.barrio ? [a.barrio] : a.barrios_posibles
  const usaCasa = a.categoria === 'casa' && nombres.some(n => casa.has(n))
  const mapa = usaCasa ? casa : piso
  const r = usaCasa ? rCasa : rPiso
  const posibles = nombres.map(n => mapa.get(n)).filter((f): f is Fila => !!f)
  const notaZona = posibles.length ? posibles.reduce((s, f) => s + f.nota, 0) / posibles.length : null
  const notaZonaRel = notaZona == null ? null : Math.max(0, Math.min(100, (100 * (notaZona - r.min)) / (r.max - r.min || 1)))
  const tieneExterior = a.exterior === 1 || a.marcas.some(m => ['+terraza', '+patio', '+balcon', '+jardin'].includes(m)) || a.categoria === 'casa'
  const tieneGaraje = a.garaje === 'incluido' || (a.garaje === 'mencionado')
  const accesible = a.ascensor === 1 || /bajo/i.test(a.planta ?? '') || a.categoria === 'casa'
  const d = p.extras_detalle
  const totalExtras = d.garaje + d.exterior + d.casa + d.accesible || 1
  const notaExtras = 100 * ((tieneGaraje ? d.garaje : 0) + (tieneExterior ? d.exterior : 0) + (a.categoria === 'casa' ? d.casa : 0) + (accesible ? d.accesible : 0)) / totalExtras
  const nd = notaDinero(a.coste.total, p.dinero_tramos)
  const suma = p.zona + p.dinero + p.extras || 1
  // Sin barrio conocido, la zona cuenta como 50 (neutra)
  const nota = (p.zona * (notaZonaRel ?? 50) + p.dinero * nd + p.extras * notaExtras) / suma
  return { ...a, notaZona, notaZonaRel, notaDinero: nd, notaExtras, nota: Math.round(nota * 10) / 10, tieneExterior, tieneGaraje }
}

export const COLOR_VEREDICTO = { verde: 'success', amarillo: 'warning', rojo: 'error', condicionado: 'info' } as const
export const TEXTO_VEREDICTO = { verde: 'Bien construida', amarillo: 'Reformable', rojo: 'A evitar', condicionado: 'Depende de una inspección' } as const
