// Valoración de un anuncio PARA UN USUARIO: sus filtros, su presupuesto y sus pesos.
// La usan la app (lista de viviendas) y el servidor (elegir las N mejores nuevas de un escaneo),
// así que la fórmula vive en un solo sitio. La nota de zona sale del motor de barrios (ranking.ts).
import { costeCompra, esJoven, GASTOS } from './coste'
import { calcula, type Barrio, type Fila, type Pesos } from './ranking'

export type Conservacion = 'reformar' | 'actualizar' | 'buena' | 'reformado' | 'nueva' | 'desconocido'

export interface FiltrosEscaneo {
  precio_max_portal: number
  hab_min: number
  tipo: 'ambos' | 'piso' | 'casa'
  m2_min: number
  banos_min: number
  exterior: boolean
  ascensor_o_bajo: boolean
  garaje: boolean
  excluir_reformar: boolean
}

export interface Ajustes {
  nombre: string
  // conAval: tope con un aval (Finanzas, «máximo con aval»); entre el máximo y él, la vivienda no se descarta. null = sin aval
  presupuesto: { ideal: number, objetivo: number, maximo: number, conAval?: number | null }
  reforma_tope_m2: number
  webs: string[]
  filtros: FiltrosEscaneo
  pesos: Pesos | null // null = los de serie (pesos.json)
  nacimiento: string | null // perfil (privado): la edad decide el tipo reducido de ITP/AJD de jóvenes
}

// Lo que la app necesita de un anuncio (sale de la tabla anuncio; ver server/utils/viviendas.ts)
export interface ModeloAnuncio {
  // en_cola → generando → generado | no_se_puede | bloqueado (ver scripts/modelo.mjs)
  estado: 'en_cola' | 'generando' | 'generado' | 'no_se_puede' | 'bloqueado'
  slug: string | null // carpeta modelos/<slug>/ si se generó alguna vez (sigue valiendo mientras se regenera)
  motivo: string | null // no_se_puede/bloqueado: por qué; generando: lo que está haciendo
  paso: number | null // generando: 1–MODELO_PASOS
  fecha: string | null
  parado: boolean // en_cola/generando sin señales del subagente: se cortó
}

export const MODELO_PASOS = 8

/** Tiene un modelo que pasear (aunque se esté regenerando). */
export const tieneModelo = (a: { modelo: ModeloAnuncio | null }) => !!a.modelo?.slug && a.modelo.estado !== 'no_se_puede'
/** Su modelo está en la cola o generándose ahora. */
export const modeloEnCurso = (a: { modelo: ModeloAnuncio | null }) =>
  (a.modelo?.estado === 'en_cola' || a.modelo?.estado === 'generando') && !a.modelo.parado

/** Igual que en scripts/modelo.mjs: sin señales en este tiempo, el subagente se cortó. */
export function modeloParado(estado: string | null, latido: Date | null, ahora = Date.now()): boolean {
  if (estado !== 'en_cola' && estado !== 'generando') return false
  const max = (estado === 'en_cola' ? 2 : 20) * 60_000
  return !latido || ahora - latido.getTime() > max
}

export interface AnuncioApp {
  clave: string
  fuente: string
  id: string
  url: string | null
  img: string | null
  titulo: string
  tipo: string | null
  categoria: 'piso' | 'casa' | 'otro'
  obra_nueva: boolean
  precio_mas_iva: boolean | null // obra nueva: el precio del anuncio es sin IVA
  regimen: string | null
  zona_portal: string | null
  calle: string | null
  barrio: string | null
  barrios_posibles: string[]
  barrio_metodo: string | null
  precio: number | null
  m2: number | null
  hab: number | null
  hab_opciones: number[] | null
  banos: number | null
  planta: string | null
  exterior: number | null
  ascensor: number | null
  garaje: string | null
  estado: Conservacion
  marcas: string[]
  alarmas: string[]
  // cochera: lo que suma la cochera que se paga aparte (su precio + impuestos), si el usuario puso su precio
  coste: { compra: number | null, impuestos: string | null, reforma_estimada: number | null, cochera?: number | null, total: number | null }
  estado_anuncio: 'activo' | 'retirado'
  primera_vez: string
  ultima_vez: string
  retirado_desde: string | null
  ultima_revision: string | null
  dudas: number
  telefono: string | null
  anunciante: string | null
  promocion: string | null // obra nueva: título de la promoción
  unidad: string | null // obra nueva: el piso en la tabla de la promoción («ESC1.PRIMERO B»)
  plano: string | null
  /** Modelo 3D de este anuncio: generado (carpeta modelos/<slug>/) o intentado sin éxito (motivo). */
  modelo: ModeloAnuncio | null
  historial_precio: { fecha: string, precio: number }[]
}

// Alarmas que descartan siempre (brain/wiki/calidad/criterio-evaluacion.md §3): no dependen del usuario.
export const DESCARTA: Record<string, string> = {
  no_hipotecable: 'El anuncio dice que no es hipotecable',
  rustica: 'Suelo rústico, proindiviso o parcelación (difícil o imposible hipotecar)',
  nuda_propiedad: 'Nuda propiedad o usufructo: no se puede vivir en ella',
  ocupada: 'Vivienda ocupada',
  subasta: 'Subasta o venta de crédito',
  alquilada: 'Alquilada con inquilinos',
  derecho_superficie: 'Derecho de superficie, no propiedad plena',
  fuera_de_cordoba: 'Fuera de Córdoba capital'
}

const miles = (n: number) => new Intl.NumberFormat('es-ES', { maximumFractionDigits: 0 }).format(n)

// Exterior = espacio al aire libre propio para los gatos: terraza, azotea, patio o jardín. NO cuentan el balcón ni el
// «exterior» de los portales (piso que da a la calle). Decisión del usuario 2026-12-03.
// - El usuario lo ha marcado a mano mirando las fotos → manda lo suyo.
// - El anuncio menciona terraza/azotea/patio/jardín → sí.
// - Casa sin mención → «revisar» (casi todas lo tienen, pero lo confirma el usuario); piso sin mención → no.
export type Exterior = 'si' | 'no' | 'revisar'
export const MARCAS_EXTERIOR = ['+terraza', '+azotea', '+patio', '+jardin']
export function exteriorDe(a: Pick<AnuncioApp, 'marcas' | 'categoria'>, manual?: boolean | null): Exterior {
  if (manual != null) return manual ? 'si' : 'no'
  if (a.marcas.some(m => MARCAS_EXTERIOR.includes(m))) return 'si'
  return a.categoria === 'casa' ? 'revisar' : 'no'
}
export const tieneExterior = (a: Pick<AnuncioApp, 'marcas' | 'categoria'>, manual?: boolean | null) => exteriorDe(a, manual) === 'si'
// Lo que el usuario ha marcado a mano en la vivienda y manda sobre lo que dice el anuncio (null = no lo ha tocado).
// garajePrecio: precio de la cochera cuando se paga aparte; vacío = ya va incluida en el precio del anuncio.
export interface Manual { exterior?: boolean | null, garaje?: boolean | null, garajePrecio?: number | null }

// Cochera: con precio puesto, la tiene (se compra aparte); si no, la que marque el usuario; si no ha dicho nada,
// incluida o mencionada en el anuncio («opcional» = se vende aparte y sin precio no cuenta)
export const tieneGaraje = (a: Pick<AnuncioApp, 'garaje'>, m: Manual = {}) =>
  m.garajePrecio ? true : m.garaje != null ? m.garaje : a.garaje === 'incluido' || a.garaje === 'mencionado'

// Coste de la compra PARA ESTE COMPRADOR: los impuestos dependen de su edad (tipo reducido de jóvenes), y la cochera que
// se paga aparte entra en la misma compra (mismo impuesto, cuenta para el límite de 150.000 €) y se suma al coste.
// La compra (sin gastos) se reparte entre vivienda y cochera en proporción a su precio.
export function conCoste(a: AnuncioApp, joven: boolean, garajePrecio?: number | null): AnuncioApp {
  if (!a.precio) return a
  const garaje = garajePrecio && garajePrecio > 0 ? garajePrecio : 0
  const c = costeCompra(a.precio + garaje, a.obra_nueva, a.precio_mas_iva, joven)
  const cochera = garaje ? Math.round((c.compra - GASTOS) * garaje / (a.precio + garaje)) : null
  return { ...a, coste: { ...a.coste, compra: c.compra - (cochera ?? 0), impuestos: c.impuestos, cochera, total: c.compra + (a.coste.reforma_estimada ?? 0) } }
}
// Obra nueva sin dato de ascensor: se da por accesible. El CTE (DB-SUA 9.1.1) obliga a poner ascensor en los edificios
// de viviendas nuevos donde haya que subir más de dos plantas, y en la práctica las promociones en bloque lo llevan.
export const esAccesible = (a: Pick<AnuncioApp, 'ascensor' | 'planta' | 'categoria' | 'obra_nueva'>) =>
  a.ascensor === 1 || /bajo/i.test(a.planta ?? '') || a.categoria === 'casa' || (a.obra_nueva && a.ascensor == null)

// ok: hasta el objetivo; justo: hasta el máximo; aval: hasta el máximo con aval (solo si lo tiene); fuera: por encima
export type NivelCoste = 'ok' | 'justo' | 'aval' | 'fuera'

export interface Evaluacion {
  motivos: string[] // por qué se descarta (alarmas, no vivienda, filtros del usuario)
  triaje: 'candidata' | 'descartada'
  nivel: NivelCoste | null // coste con todo frente a SU presupuesto
  deshabilitada: boolean // coste con todo por encima de su máximo
}

export function evalua(a: AnuncioApp, aj: Ajustes, manual: Manual = {}): Evaluacion {
  const F = aj.filtros
  const P = aj.presupuesto
  const motivos = a.alarmas.filter(x => DESCARTA[x]).map(x => DESCARTA[x]!)
  if (a.categoria === 'otro') motivos.push('No es una vivienda')
  if (!a.precio) motivos.push('Sin precio')
  // Filtros del usuario. Dato ausente = no descarta.
  if (F.hab_min > 1 && a.hab != null && a.hab < F.hab_min) motivos.push(`Fuera de tus filtros: menos de ${F.hab_min} dormitorios`)
  if (F.tipo !== 'ambos' && (F.tipo === 'casa') !== (a.categoria === 'casa')) motivos.push(`Fuera de tus filtros: ${F.tipo === 'casa' ? 'solo casas' : 'solo pisos'}`)
  if (F.m2_min && a.m2 != null && a.m2 < F.m2_min) motivos.push(`Fuera de tus filtros: menos de ${F.m2_min} m²`)
  if (F.banos_min > 1 && a.banos != null && a.banos < F.banos_min) motivos.push(`Fuera de tus filtros: menos de ${F.banos_min} baños`)
  // «Por revisar» no descarta: espera a que el usuario lo mire
  if (F.exterior && exteriorDe(a, manual.exterior) === 'no') motivos.push('Fuera de tus filtros: sin terraza, azotea ni patio')
  if (F.ascensor_o_bajo && !esAccesible(a)) motivos.push('Fuera de tus filtros: sin ascensor ni bajo')
  if (F.garaje && !tieneGaraje(a, manual)) motivos.push('Fuera de tus filtros: sin cochera')
  if (F.excluir_reformar && a.estado === 'reformar') motivos.push('Fuera de tus filtros: para reformar')
  const total = a.coste.total
  const conAval = P.conAval != null && P.conAval > P.maximo ? P.conAval : null
  const nivel: NivelCoste | null = total == null ? null : total <= P.objetivo ? 'ok' : total <= P.maximo ? 'justo' : conAval != null && total <= conAval ? 'aval' : 'fuera'
  const deshabilitada = nivel === 'fuera'
  if (deshabilitada) motivos.push(`Se sale de tu presupuesto: más de ${miles(conAval ?? P.maximo)} € con todo${conAval ? ' (tu máximo con aval)' : ''}`)
  return { motivos, triaje: motivos.length ? 'descartada' : 'candidata', nivel, deshabilitada }
}

const lineal = (v: number, a: number, va: number, b: number, vb: number) => va + (vb - va) * Math.min(1, Math.max(0, (v - a) / (b - a)))

export function notaDinero(total: number | null, t: { ideal: number, objetivo: number, maximo: number }) {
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

export interface Motor {
  pesos: Pesos
  presupuesto: Ajustes['presupuesto']
  // Lo que el usuario exige en sus filtros no puntúa: todas las que quedan lo tienen (decisión del usuario 2026-12-03)
  exige: { garaje: boolean, exterior: boolean }
  piso: Map<string, Fila>
  casa: Map<string, Fila>
  rPiso: Rango
  rCasa: Rango
}

export function creaMotor(barrios: Barrio[], pesos: Pesos, presupuesto: Ajustes['presupuesto'], filtros?: Pick<FiltrosEscaneo, 'garaje' | 'exterior'>): Motor {
  const fp = calcula(barrios, pesos, 'piso')
  const fc = calcula(barrios, pesos, 'casa')
  return {
    pesos, presupuesto,
    exige: { garaje: !!filtros?.garaje, exterior: !!filtros?.exterior },
    piso: new Map(fp.map(f => [f.nombre, f])),
    casa: new Map(fc.map(f => [f.nombre, f])),
    rPiso: rango(fp),
    rCasa: rango(fc.filter(f => f.nota != null))
  }
}

export interface Notas {
  notaZona: number | null
  notaZonaRel: number | null
  notaDinero: number
  notaExtras: number
  nota: number
}

// La zona se reescala 0-100 dentro de su tipo (peor barrio 0, mejor 100): las notas de barrio van de ~50 a ~77
// y, sin reescalar, el dinero (0-100) se comería a la zona y siempre ganaría lo barato de las afueras.
// El dinero se mide contra el presupuesto DEL USUARIO.
export function puntua(a: AnuncioApp, m: Motor, manual: Manual = {}): Notas {
  const p = m.pesos.vivienda
  const nombres = a.barrio ? [a.barrio] : a.barrios_posibles
  const usaCasa = a.categoria === 'casa' && nombres.some(n => m.casa.has(n))
  const mapa = usaCasa ? m.casa : m.piso
  const r = usaCasa ? m.rCasa : m.rPiso
  const posibles = nombres.map(n => mapa.get(n)).filter((f): f is Fila => !!f)
  const notaZona = posibles.length ? posibles.reduce((s, f) => s + f.nota, 0) / posibles.length : null
  const notaZonaRel = notaZona == null ? null : Math.max(0, Math.min(100, (100 * (notaZona - r.min)) / (r.max - r.min || 1)))
  const d = p.extras_detalle
  const wGaraje = m.exige.garaje ? 0 : d.garaje
  const wExterior = m.exige.exterior ? 0 : d.exterior
  const totalExtras = wGaraje + wExterior + d.casa + d.accesible || 1
  const notaExtras = 100 * ((tieneGaraje(a, manual) ? wGaraje : 0) + (tieneExterior(a, manual.exterior) ? wExterior : 0) + (a.categoria === 'casa' ? d.casa : 0) + (esAccesible(a) ? d.accesible : 0)) / totalExtras
  const nd = notaDinero(a.coste.total, m.presupuesto)
  const suma = p.zona + p.dinero + p.extras || 1
  // Sin barrio conocido, la zona cuenta como 50 (neutra)
  const nota = (p.zona * (notaZonaRel ?? 50) + p.dinero * nd + p.extras * notaExtras) / suma
  return { notaZona, notaZonaRel, notaDinero: nd, notaExtras, nota: Math.round(nota * 10) / 10 }
}

export type Valorada = AnuncioApp & Evaluacion & Notas

// manual: lo que el usuario marcó a mano en la vivienda (exterior, cochera y su precio si va aparte)
export function valora(anuncio: AnuncioApp, aj: Ajustes, m: Motor, manual: Manual = {}): Valorada {
  const a = conCoste(anuncio, esJoven(aj.nacimiento), manual.garajePrecio)
  return { ...a, ...evalua(a, aj, manual), ...puntua(a, m, manual) }
}

// Respuesta de /api/viviendas: anuncios agrupados en las viviendas del usuario y cambios recientes
export interface ViviendaApp {
  id: number
  marca: 'favorita' | 'visitada' | 'descartada' | null
  nota: string | null
  principal: string | null // anuncio elegido por el usuario para dar la cara; null = el activo más barato
  exterior: boolean | null // terraza/azotea/patio/jardín marcado a mano por el usuario; null = no lo ha mirado
  garaje: boolean | null // cochera marcada a mano por el usuario; null = la que diga el anuncio
  garajePrecio: number | null // precio de la cochera si se paga aparte (se suma al coste); null = incluida en el precio
  anuncios: AnuncioApp[]
}

export interface CambioApp { clave: string, tipo: string, fecha: string, antes: unknown, despues: unknown }
