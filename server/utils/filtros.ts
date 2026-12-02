// Filtros de /scan-living que se editan desde la app. Se guardan en data/viviendas/fuentes.json.
export interface Filtros {
  precio_max_portal: number
  hab_min: number
  max_por_escaneo: number
  tipo: 'ambos' | 'piso' | 'casa'
  m2_min: number
  banos_min: number
  coste_max_total: number
  exterior: boolean
  ascensor_o_bajo: boolean
  garaje: boolean
  excluir_reformar: boolean
}

export const FILTROS_DEFECTO: Filtros = {
  precio_max_portal: 225000, hab_min: 2, max_por_escaneo: 10, tipo: 'ambos', m2_min: 0, banos_min: 1,
  coste_max_total: 240000, exterior: false, ascensor_o_bajo: false, garaje: false, excluir_reformar: false
}

export function validaFiltros(v: Record<string, unknown>): Filtros {
  const entero = (k: string, min: number, max: number) => {
    const n = Math.round(Number(v[k]))
    if (!Number.isFinite(n) || n < min || n > max) throw createError({ statusCode: 400, statusMessage: `${k} fuera de rango (${min}–${max})` })
    return n
  }
  const tipo = v.tipo === 'piso' || v.tipo === 'casa' ? v.tipo : 'ambos'
  return {
    precio_max_portal: entero('precio_max_portal', 50000, 400000),
    hab_min: entero('hab_min', 1, 4),
    max_por_escaneo: entero('max_por_escaneo', 1, 100),
    tipo,
    m2_min: entero('m2_min', 0, 400),
    banos_min: entero('banos_min', 1, 4),
    coste_max_total: entero('coste_max_total', 100000, 240000),
    exterior: v.exterior === true,
    ascensor_o_bajo: v.ascensor_o_bajo === true,
    garaje: v.garaje === true,
    excluir_reformar: v.excluir_reformar === true
  }
}
