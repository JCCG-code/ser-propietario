// Recalcula el ranking de barrios en el navegador con los mismos criterios que
// tools/barrios/score.py. Los subíndices (0–100) vienen ya calculados en ranking.json.

export interface Barrio {
  nombre: string
  tipo: string
  distrito: string
  zona_idealista: string
  eur_m2: number
  coste_75m2: number
  nota_piso: number
  nota_casa: number | null
  construccion: number
  precio: number
  seguridad: number
  acceso: number
  vida: number
  ruido: number
  servicios: number
  verde: number
  riesgo_inundable: number
  riesgo_suelo_rustico: number
  penalizacion: number
  inund_t100: number
  inund_t500: number
  suelo_rustico: number | null
  andar_min: number
  via_min: number // minutos en coche a la vía rápida más cercana
  via: string // cuál: «Ronda Oeste» o «autovía» (A-4 / A-45)
  anio_mediano: number
  pre1940: number
  p1940_59: number
  p1960_79: number
  p1980_2005: number
  post2006: number
  unifamiliar: number
  viviendas: number
}

export type Criterio = 'construccion' | 'precio' | 'seguridad' | 'acceso' | 'vida'
export type SubVida = 'ruido' | 'servicios' | 'verde'

export interface Pesos {
  principal: Record<Criterio, number>
  vida_resto: Record<SubVida, number>
  bonus_casa_max: number
  penalizaciones: { inundable_max: number, suelo_rustico_max: number }
  vivienda: PesosVivienda
}

export interface PesosVivienda {
  zona: number
  dinero: number
  extras: number
  extras_detalle: { garaje: number, exterior: number, casa: number, accesible: number }
  dinero_tramos: { ideal: number, objetivo: number, maximo: number }
}

export interface Fila extends Barrio {
  slug: string
  nota: number
  puesto: number
  puestoOriginal: number
  resta: number
  vidaRecalc: number
}

export const CRITERIOS: { key: Criterio, label: string, ayuda: string, icon: string }[] = [
  { key: 'construccion', label: 'Construcción', icon: 'i-lucide-brick-wall', ayuda: 'De qué época son los edificios del barrio (Catastro). Los recientes suelen estar mejor aislados y construidos.' },
  { key: 'precio', label: 'Precio', icon: 'i-lucide-euro', ayuda: 'Cuánto cuesta el metro cuadrado en la zona (idealista). Más barato = más nota.' },
  { key: 'seguridad', label: 'Seguridad', icon: 'i-lucide-shield', ayuda: 'Si el barrio está en el mapa oficial de zonas desfavorecidas de la Junta.' },
  { key: 'acceso', label: 'Acceso', icon: 'i-lucide-route', ayuda: 'Minutos andando a las Tendillas y en coche hasta la vía rápida más cercana: Ronda Oeste (túnel de los Omeyas) o autovía (A-4, A-45).' },
  { key: 'vida', label: 'Resto de vida', icon: 'i-lucide-trees', ayuda: 'Ruido (bares y avenidas cerca), servicios (súper, farmacia, centro de salud) y árboles.' }
]

export const SUBVIDA: { key: SubVida, label: string }[] = [
  { key: 'ruido', label: 'Tranquilidad (poco ruido)' },
  { key: 'servicios', label: 'Servicios cerca' },
  { key: 'verde', label: 'Árboles y parques' }
]

export function slugify(s: string) {
  return s.normalize('NFD').replace(/[\u0300-\u036F]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')
}

function normaliza<K extends string>(w: Record<K, number>): Record<K, number> {
  const total = Object.values<number>(w).reduce((a, b) => a + b, 0) || 1
  return Object.fromEntries(Object.entries<number>(w).map(([k, v]) => [k, v / total])) as Record<K, number>
}

export function calcula(barrios: Barrio[], pesos: Pesos, modo: 'piso' | 'casa', base?: Pesos): Fila[] {
  // Solo los criterios actuales (pesos guardados antes de v5 pueden traer «aparcamiento», ya retirado)
  const wp = normaliza(Object.fromEntries(CRITERIOS.map(c => [c.key, pesos.principal[c.key] ?? 0])) as Record<Criterio, number>)
  const wv = normaliza(pesos.vida_resto)
  const orig = barrios.filter(b => modo === 'piso' || b.nota_casa !== null)
  const puestoOrig = new Map((base ? calcula(barrios, base, modo) : []).map(f => [f.nombre, f.puesto]))

  const filas = orig.map((b) => {
    const vida = wv.ruido * b.ruido + wv.servicios * b.servicios + wv.verde * b.verde
    const sub: Record<Criterio, number> = { ...b, vida }
    const suma = (Object.keys(wp) as Criterio[]).reduce((s, k) => s + wp[k] * sub[k], 0)
    const resta = pesos.penalizaciones.inundable_max * b.riesgo_inundable / 100
      + pesos.penalizaciones.suelo_rustico_max * b.riesgo_suelo_rustico / 100
    const bonus = modo === 'casa' ? pesos.bonus_casa_max * b.unifamiliar / 100 : 0
    return { ...b, slug: slugify(b.nombre), vidaRecalc: Math.round(vida), resta: Math.round(resta * 10) / 10, nota: Math.round((suma - resta + bonus) * 10) / 10, puesto: 0, puestoOriginal: puestoOrig.get(b.nombre) ?? 0 }
  })
  filas.sort((a, b) => b.nota - a.nota)
  filas.forEach((f, i) => {
    f.puesto = i + 1
    if (!base) f.puestoOriginal = f.puesto
  })
  return filas
}
