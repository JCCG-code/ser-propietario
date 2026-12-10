// Cuánto se puede permitir el comprador: cuatro cifras de «coste con todo» (compra + impuestos + gastos + reforma),
// como las del presupuesto de Ajustes. Reglas: brain/wiki/finanzas/01-reglas-de-los-bancos.md y 04-gastos-de-vivir-y-de-la-casa.md
// ([E] = decisión de la app). Los DATOS son del usuario y privados: tabla perfil, fuera del volcado de Git.
// Común a la app (cálculo en vivo) y al servidor (limpieza de lo que se guarda).
import { costeCompra, edad, esJoven } from './coste'

// --- Datos que pone el usuario ---

export type Periodo = 'mensual' | 'trimestral' | 'semestral' | 'anual' | 'puntual'
export const PERIODOS: { value: Periodo, label: string, meses: number }[] = [
  { value: 'mensual', label: 'Al mes', meses: 1 },
  { value: 'trimestral', label: 'Cada 3 meses', meses: 3 },
  { value: 'semestral', label: 'Cada 6 meses', meses: 6 },
  { value: 'anual', label: 'Al año', meses: 12 },
  { value: 'puntual', label: 'Una vez', meses: 0 }
]

export type Contrato = 'indefinido' | 'funcionario' | 'temporal' | 'autonomo' | 'pensionista' | 'sin_ingresos'
export const CONTRATOS: { value: Contrato, label: string }[] = [
  { value: 'indefinido', label: 'Indefinido' },
  { value: 'funcionario', label: 'Funcionario' },
  { value: 'temporal', label: 'Temporal' },
  { value: 'autonomo', label: 'Autónomo' },
  { value: 'pensionista', label: 'Pensionista' },
  { value: 'sin_ingresos', label: 'Sin ingresos' }
]

/** Ingreso o gasto. Importes en NETO (lo que llega o sale de la cuenta), por periodo. */
export interface Partida {
  id: string
  nombre: string
  importe: number // por periodo; en los ingresos variables, lo habitual
  periodo: Periodo
  variable: boolean // ingresos que cambian (comisiones, horas extra…): el banco solo cuenta su mínimo
  minimo: number | null // ingresos variables: lo que cobras seguro, por periodo
  desde: string | null // AAAA-MM (puntual: el mes en que llega o se paga)
  hasta: string | null // AAAA-MM, último mes
}

/** Préstamo que ya se paga (coche, estudios…): el banco lo cuenta como deuda. */
export interface Prestamo { id: string, nombre: string, cuota: number, hasta: string | null }

/** Quien compra y firma la hipoteca. */
export interface Titular {
  id: string
  nombre: string
  nacimiento: string | null // AAAA-MM-DD; el del primer titular es el del perfil (Ajustes → Sobre ti)
  contrato: Contrato
  antiguedad: number | null // meses en el empleo actual (autónomo: de alta)
  ingresos: Partida[]
  gastos: Partida[] // los que ya tiene y seguirá teniendo
  prestamos: Prestamo[]
  ahorros: number // lo que puede dedicar a la compra
  bruto: number | null // ingresos BRUTOS al año (límite del aval ICO); null = sin indicar
  patrimonio: number | null // patrimonio neto: ahorros, coche, otros bienes, menos deudas (límite del aval ICO)
}

/** Quien avala la hipoteca: responde si el titular no paga, pero no es dueño. */
export interface Avalista {
  id: string
  nombre: string
  edad: number | null
  ingresos: number // estables al mes (nómina o pensión)
  deudas: number // cuotas que ya paga al mes
  patrimonio: number // lo que tiene pagado y sin cargas (su casa, por ejemplo)
  morosidad: boolean // impagos o ficheros de morosos
}

export interface DatosFinanzas {
  titulares: Titular[]
  nuevos: Partida[] // gastos nuevos al independizarse (de la casa, no de cada titular)
  casa: { comunidad: number, seguroHogar: number, seguroVida: number } // comunidad al mes; seguros al año
  familia: { activo: boolean, importe: number, cuota: number, hasta: string | null } // préstamo de la familia
  aval: { activo: boolean, avalistas: Avalista[] }
  // Requisitos de los avales públicos (Junta e ICO) que no salen de lo demás; null = sin contestar
  publicos: { primeraVivienda: boolean | null, andalucia: boolean | null, residencia: boolean | null, menores: number }
  hipoteca: { tin: number | null, anos: number | null } // null = el valor por defecto de la app
  reforma: { prevista: number | null, prestamo: boolean, tin: number, anos: number } // prevista null = mediana de tu lista
  fechaCompra: string | null // AAAA-MM: cuándo quieres comprar (marca en la gráfica y cifras de ese mes); null = hoy
}

// --- Reglas de la app ---

// brain/wiki/finanzas/01: 80 % del precio; plazo 30 años, acabar antes de los 75; tipo fijo de mercado (revisado 2026-12-09)
export const HIPOTECA = { tin: 2.8, anos: 30, edadFin: 75, plazoMin: 5 }
export type Nivel = 'ideal' | 'objetivo' | 'maximo' | 'aval'
// Diseño acordado con el usuario (2026-12-09) [E]: esfuerzo = (cuota + deudas) / ingresos; colchón en meses de gastos;
// ideal y objetivo aguantan perder lo variable; el aval (prudente) financia hasta el 100 % sin sumar ingresos.
export const NIVELES_FINANZAS: Record<Nivel, { esfuerzo: number, colchon: number, imprevistos: number, variable: boolean, financiacion: number }> = {
  ideal: { esfuerzo: 0.25, colchon: 6, imprevistos: 0.15, variable: false, financiacion: 0.8 },
  objetivo: { esfuerzo: 0.30, colchon: 6, imprevistos: 0, variable: false, financiacion: 0.8 },
  maximo: { esfuerzo: 0.35, colchon: 3, imprevistos: 0, variable: true, financiacion: 0.8 },
  aval: { esfuerzo: 0.35, colchon: 3, imprevistos: 0, variable: true, financiacion: 1 }
}
// IBI de Córdoba: 0,5081 % del valor catastral [F]; sin él, valor catastral ≈ 50 % del precio [E] (brain/wiki/finanzas/04)
export const IBI = { tipo: 0.005081, valorCatastral: 0.5 }
export const CASA_POR_DEFECTO = { comunidad: 40, seguroHogar: 265, seguroVida: 200 } // [E]/[F] brain/wiki/finanzas/04 §2
// Gastos nuevos al independizarse, una persona, al mes [E] (brain/wiki/finanzas/04 §1)
export const NUEVOS_POR_DEFECTO: { id: string, nombre: string, importe: number, guia: string }[] = [
  { id: 'luz', nombre: 'Luz', importe: 60, guia: '45–85 € (factura media de un hogar: 66–86 €, OCU/CNMC)' },
  { id: 'agua', nombre: 'Agua', importe: 18, guia: '10–25 € (media de España: 218 €/año)' },
  { id: 'internet', nombre: 'Internet y móvil', importe: 40, guia: '30–55 € (media: 435 €/año)' },
  { id: 'comida', nombre: 'Comida y limpieza', importe: 250, guia: '200–300 € por persona (INE, EPF 2025)' },
  { id: 'mascotas', nombre: 'Mascotas', importe: 0, guia: 'Un gato ≈ 80 €/mes (OCU: 986 €/año)' }
]
// Préstamo personal para la reforma [E], sin fuente: lo corrige el usuario con la oferta que tenga
export const REFORMA_PRESTAMO = { tin: 7, anos: 8 }
// Subida anual del precio de la vivienda en Córdoba capital [F] Tinsa 2.º trim. 2026 (brain/wiki/finanzas/05). Fija: es un dato
// con fuente, no una opinión del usuario. Se revisa cada trimestre.
export const SUBIDA_PRECIOS = 0.08
export const MESES_PROYECCION = 36
// Avales públicos [F] brain/wiki/finanzas/03 (leído 2026-12-09). No se combinan entre sí: la app usa el mejor que cumplas.
export const AVAL_JUNTA = { edadMax: 40, precioMax: 295240 } // Garantía Vivienda Andalucía: hasta 40 años incluidos
export const IPREM_ANUAL = 8400 // 600 €/mes × 14 (2026)
export const AVAL_ICO = {
  edadMax: 35, // no haber cumplido 36 en la firma (familias con menores a cargo, sin límite)
  precioMax: 225000, // Andalucía
  brutoPorComprador: 4.5 * IPREM_ANUAL, // Córdoba: 37.800 € brutos al año por comprador
  brutoPorMenor: 0.3 * IPREM_ANUAL,
  patrimonioMax: 150000, // neto, por comprador
  compradoresMax: 2,
  hasta: '2027-12' // préstamos firmados hasta el 31/12/2027
}
// Examen del avalista (prudente) [E]: su esfuerzo con tu cuota y su edad al acabar la hipoteca
export const AVAL = { esfuerzo: 0.35, edadFin: 80 }

// --- Por defecto y limpieza (lo que se guarda pasa siempre por aquí) ---

export const nuevoId = () => Math.random().toString(36).slice(2, 10)

export const partidaNueva = (nombre = '', o: Partial<Partida> = {}): Partida =>
  ({ id: nuevoId(), nombre, importe: 0, periodo: 'mensual', variable: false, minimo: null, desde: null, hasta: null, ...o })

export const titularNuevo = (nombre: string): Titular =>
  ({ id: nuevoId(), nombre, nacimiento: null, contrato: 'indefinido', antiguedad: null, ingresos: [partidaNueva('Nómina')], gastos: [], prestamos: [], ahorros: 0, bruto: null, patrimonio: null })

export const avalistaNuevo = (nombre = ''): Avalista =>
  ({ id: nuevoId(), nombre, edad: null, ingresos: 0, deudas: 0, patrimonio: 0, morosidad: false })

export function finanzasPorDefecto(): DatosFinanzas {
  return {
    titulares: [{ ...titularNuevo('Tú'), id: 't1', ingresos: [partidaNueva('Nómina', { id: 'i1' })] }],
    nuevos: NUEVOS_POR_DEFECTO.map(n => partidaNueva(n.nombre, { id: n.id, importe: n.importe })),
    casa: { ...CASA_POR_DEFECTO },
    familia: { activo: false, importe: 0, cuota: 0, hasta: null },
    aval: { activo: false, avalistas: [] },
    publicos: { primeraVivienda: null, andalucia: null, residencia: null, menores: 0 },
    hipoteca: { tin: null, anos: null },
    reforma: { prevista: null, prestamo: false, ...REFORMA_PRESTAMO },
    fechaCompra: null
  }
}

type Obj = Record<string, unknown>
const esObj = (v: unknown): v is Obj => !!v && typeof v === 'object' && !Array.isArray(v)
const num = (v: unknown, min: number, max: number, def = 0) => {
  const n = typeof v === 'number' ? v : typeof v === 'string' && v.trim() ? Number(v) : Number.NaN
  return Number.isFinite(n) ? Math.min(max, Math.max(min, n)) : def
}
const numONulo = (v: unknown, min: number, max: number) => {
  if (v == null || v === '') return null
  const n = num(v, min, max, Number.NaN)
  return Number.isNaN(n) ? null : n
}
const txt = (v: unknown, def = '', max = 60) => (typeof v === 'string' ? v.trim().slice(0, max) : def)
const mes = (v: unknown) => (typeof v === 'string' && /^\d{4}-(0[1-9]|1[0-2])$/.test(v) ? v : null)
const id = (v: unknown, def: string) => (typeof v === 'string' && /^[\w-]{1,40}$/.test(v) ? v : def)
const lista = <T>(v: unknown, f: (x: Obj, i: number) => T, max = 30): T[] => (Array.isArray(v) ? v.filter(esObj).slice(0, max).map(f) : [])
const una = <T extends string>(v: unknown, vale: readonly { value: T }[], def: T): T => (vale.some(x => x.value === v) ? v as T : def)
const nacimientoValido = (v: unknown) => {
  if (typeof v !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(v) || Number.isNaN(Date.parse(v))) return null
  const e = edad(v)
  return e >= 18 && e <= 100 ? v : null
}

function limpiaPartida(x: Obj, i: number): Partida {
  const variable = x.variable === true
  return {
    id: id(x.id, `p${i}`),
    nombre: txt(x.nombre),
    importe: num(x.importe, 0, 1e6),
    periodo: una(x.periodo, PERIODOS, 'mensual'),
    variable,
    minimo: variable ? numONulo(x.minimo, 0, 1e6) : null,
    desde: mes(x.desde),
    hasta: mes(x.hasta)
  }
}

/** Datos de Finanzas válidos a partir de cualquier cosa (lo que llega a la API o lo guardado). */
export function limpiaFinanzas(v: unknown): DatosFinanzas {
  const d = finanzasPorDefecto()
  if (!esObj(v)) return d
  const titulares = lista(v.titulares, (t, i): Titular => ({
    id: id(t.id, `t${i + 1}`),
    nombre: txt(t.nombre, i ? `Titular ${i + 1}` : 'Tú'),
    nacimiento: nacimientoValido(t.nacimiento),
    contrato: una(t.contrato, CONTRATOS, 'indefinido'),
    antiguedad: numONulo(t.antiguedad, 0, 720),
    ingresos: lista(t.ingresos, limpiaPartida),
    gastos: lista(t.gastos, limpiaPartida),
    prestamos: lista(t.prestamos, (p, j): Prestamo => ({ id: id(p.id, `d${j}`), nombre: txt(p.nombre), cuota: num(p.cuota, 0, 1e5), hasta: mes(p.hasta) })),
    ahorros: num(t.ahorros, 0, 1e8),
    bruto: numONulo(t.bruto, 0, 1e7),
    patrimonio: numONulo(t.patrimonio, -1e8, 1e9)
  }), 4)
  const familia = esObj(v.familia) ? v.familia : {}
  const aval = esObj(v.aval) ? v.aval : {}
  const casa = esObj(v.casa) ? v.casa : {}
  const hip = esObj(v.hipoteca) ? v.hipoteca : {}
  const ref = esObj(v.reforma) ? v.reforma : {}
  const pub = esObj(v.publicos) ? v.publicos : {}
  const sino = (x: unknown) => (typeof x === 'boolean' ? x : null)
  return {
    titulares: titulares.length ? titulares : d.titulares,
    nuevos: Array.isArray(v.nuevos) ? lista(v.nuevos, limpiaPartida) : d.nuevos,
    casa: {
      comunidad: num(casa.comunidad, 0, 2000, d.casa.comunidad),
      seguroHogar: num(casa.seguroHogar, 0, 10000, d.casa.seguroHogar),
      seguroVida: num(casa.seguroVida, 0, 10000, d.casa.seguroVida)
    },
    familia: { activo: familia.activo === true, importe: num(familia.importe, 0, 1e7), cuota: num(familia.cuota, 0, 1e5), hasta: mes(familia.hasta) },
    aval: {
      activo: aval.activo === true,
      avalistas: lista(aval.avalistas, (a, i): Avalista => ({
        id: id(a.id, `a${i}`),
        nombre: txt(a.nombre),
        edad: numONulo(a.edad, 18, 100),
        ingresos: num(a.ingresos, 0, 1e6),
        deudas: num(a.deudas, 0, 1e6),
        patrimonio: num(a.patrimonio, 0, 1e8),
        morosidad: a.morosidad === true
      }), 4)
    },
    publicos: { primeraVivienda: sino(pub.primeraVivienda), andalucia: sino(pub.andalucia), residencia: sino(pub.residencia), menores: num(pub.menores, 0, 10) },
    hipoteca: { tin: numONulo(hip.tin, 0, 15), anos: numONulo(hip.anos, 5, 40) },
    reforma: {
      prevista: numONulo(ref.prevista, 0, 1e6),
      prestamo: ref.prestamo === true,
      tin: num(ref.tin, 0, 25, REFORMA_PRESTAMO.tin),
      anos: num(ref.anos, 1, 15, REFORMA_PRESTAMO.anos)
    },
    fechaCompra: mes(v.fechaCompra)
  }
}

// --- Cálculo ---

/** Cuota mensual de un préstamo (sistema francés). */
export function cuotaHipoteca(prestamo: number, tin: number, anos: number) {
  if (prestamo <= 0 || anos <= 0) return 0
  const i = tin / 100 / 12
  const n = anos * 12
  return i === 0 ? prestamo / n : prestamo * i / (1 - (1 + i) ** -n)
}

/** Préstamo máximo con esa cuota mensual. */
export function prestamoPorCuota(cuota: number, tin: number, anos: number) {
  if (cuota <= 0 || anos <= 0) return 0
  const i = tin / 100 / 12
  const n = anos * 12
  return i === 0 ? cuota * n : cuota * (1 - (1 + i) ** -n) / i
}

export const mesDe = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`
const activa = (p: { desde?: string | null, hasta?: string | null }, m: string) => (!p.desde || p.desde <= m) && (!p.hasta || p.hasta >= m)

/** Lo que una partida supone al mes en el mes m (AAAA-MM). Lo puntual no cuenta al mes. */
export function alMes(p: Partida, m: string, como: 'habitual' | 'minimo' | 'fijo' = 'habitual') {
  const meses = PERIODOS.find(x => x.value === p.periodo)?.meses ?? 1
  if (!meses || !activa(p, m)) return 0
  if (p.variable && como === 'fijo') return 0
  if (p.variable && como === 'minimo') return (p.minimo ?? 0) / meses
  return p.importe / meses
}

export const mediana = (xs: number[]) => {
  if (!xs.length) return 0
  const s = [...xs].sort((a, b) => a - b)
  const m = Math.floor(s.length / 2)
  return s.length % 2 ? s[m]! : (s[m - 1]! + s[m]!) / 2
}

/** Los números del mes: lo que cuenta el banco y lo que te queda de verdad. */
export interface Mensual {
  mes: string
  ingresosBanco: number // fijos + variables por su mínimo (máximo y aval)
  ingresosFijos: number // sin nada variable (ideal y objetivo: aguantan perderlo)
  ingresosHabituales: number // con lo variable habitual (lo que te queda de verdad)
  gastos: number // los que sigues teniendo + los nuevos al independizarte (sin la casa ni las deudas)
  deudas: number // cuotas de préstamos, del préstamo familiar y del de la reforma
  deudasDetalle: { nombre: string, cuota: number }[]
  ahorros: number // de los titulares + préstamo familiar
  tin: number
  anos: number // plazo de la hipoteca, recortado por la edad
  plazoRecortado: boolean
  edadMayor: number | null
  joven: boolean // tipo reducido de ITP/AJD (primer titular menor de 35)
  reforma: number // la prevista
  reformaDeAhorros: number // 0 si va con préstamo
}

export function mensualDe(d: DatosFinanzas, reforma: number, hoy = new Date()): Mensual {
  const m = mesDe(hoy)
  const suma = (ps: Partida[], como: 'habitual' | 'minimo' | 'fijo') => ps.reduce((s, p) => s + alMes(p, m, como), 0)
  const ingresos = d.titulares.flatMap(t => t.ingresos)
  const edades = d.titulares.map(t => (t.nacimiento ? edad(t.nacimiento, hoy) : null)).filter((e): e is number => e != null)
  const edadMayor = edades.length ? Math.max(...edades) : null
  const anosQuiere = d.hipoteca.anos ?? HIPOTECA.anos
  const anos = edadMayor == null ? anosQuiere : Math.max(HIPOTECA.plazoMin, Math.min(anosQuiere, HIPOTECA.edadFin - edadMayor))
  const deudasDetalle = d.titulares.flatMap(t => t.prestamos).filter(p => activa(p, m) && p.cuota > 0).map(p => ({ nombre: p.nombre || 'Préstamo', cuota: p.cuota }))
  if (d.familia.activo && d.familia.cuota > 0 && activa(d.familia, m)) deudasDetalle.push({ nombre: 'Préstamo de la familia', cuota: d.familia.cuota })
  if (d.reforma.prestamo && reforma > 0) deudasDetalle.push({ nombre: 'Préstamo de la reforma', cuota: cuotaHipoteca(reforma, d.reforma.tin, d.reforma.anos) })
  return {
    mes: m,
    ingresosBanco: suma(ingresos, 'minimo'),
    ingresosFijos: suma(ingresos, 'fijo'),
    ingresosHabituales: suma(ingresos, 'habitual'),
    gastos: suma(d.titulares.flatMap(t => t.gastos), 'habitual') + suma(d.nuevos, 'habitual'),
    deudas: deudasDetalle.reduce((s, x) => s + x.cuota, 0),
    deudasDetalle,
    ahorros: d.titulares.reduce((s, t) => s + t.ahorros, 0) + (d.familia.activo ? d.familia.importe : 0),
    tin: d.hipoteca.tin ?? HIPOTECA.tin,
    anos,
    plazoRecortado: anos < anosQuiere,
    edadMayor,
    joven: esJoven(d.titulares[0]?.nacimiento, hoy),
    reforma,
    reformaDeAhorros: d.reforma.prestamo ? 0 : reforma
  }
}

/** Gastos de tener la casa, al mes (el banco no los cuenta; tú los pagas). */
export const gastosCasa = (d: DatosFinanzas, precio: number) =>
  d.casa.comunidad + (d.casa.seguroHogar + d.casa.seguroVida) / 12 + IBI.tipo * IBI.valorCatastral * precio / 12

export interface Mejora { texto: string, coste: number }

export interface Cifra {
  nivel: Nivel
  coste: number // compra + impuestos + gastos + reforma prevista
  precio: number // precio de compra
  impuestos: string
  impuestosYGastos: number
  prestamo: number
  cuota: number
  ingresos: number // los que cuentan en este nivel
  esfuerzo: number | null // (cuota + deudas) / ingresos; null sin ingresos
  entrada: number // precio − préstamo
  reforma: number // la que sale de tus ahorros
  imprevistos: number
  colchon: number
  ahorroNecesario: number
  gastosCasa: number // al mes
  quedaAlMes: number // ingresos habituales − gastos − casa − deudas − cuota
  limita: 'cuota' | 'ahorro'
  falta: number // > 0: ni sin comprar nada llegas (reforma + colchón superan tus ahorros)
  mejoras: Mejora[]
}

interface Ajuste { ahorro?: number, ingresos?: number, deudas?: number, anos?: number, financiacion?: number, precioMax?: number }

function cifraPara(nivel: Nivel, d: DatosFinanzas, m: Mensual, a: Ajuste = {}): Cifra {
  const n = NIVELES_FINANZAS[nivel]
  const fin = a.financiacion ?? n.financiacion
  const anos = a.anos ?? m.anos
  const ingresos = (n.variable ? m.ingresosBanco : m.ingresosFijos) + (a.ingresos ?? 0)
  const deudas = Math.max(0, m.deudas - (a.deudas ?? 0))
  const ahorros = m.ahorros + (a.ahorro ?? 0)
  const tope = prestamoPorCuota(n.esfuerzo * ingresos - deudas, m.tin, anos)
  const imprevistos = m.reforma * n.imprevistos
  const evalua = (precio: number) => {
    const prestamo = Math.min(fin * precio, tope)
    const cuota = cuotaHipoteca(prestamo, m.tin, anos)
    const c = costeCompra(precio, false, null, m.joven)
    const casa = gastosCasa(d, precio)
    const colchon = n.colchon * (m.gastos + casa + deudas + cuota)
    const impuestosYGastos = c.compra - precio
    const necesario = precio - prestamo + impuestosYGastos + m.reformaDeAhorros + imprevistos + colchon
    return { precio, prestamo, cuota, c, casa, colchon, impuestosYGastos, necesario }
  }
  // El ahorro necesario crece con el precio: búsqueda binaria del mayor precio que cabe
  let lo = 0
  let hi = Math.min(5e6, a.precioMax ?? 5e6)
  const cero = evalua(0)
  const falta = Math.max(0, cero.necesario - ahorros)
  if (!falta) {
    while (hi - lo > 50) {
      const mid = (lo + hi) / 2
      if (evalua(mid).necesario <= ahorros) lo = mid
      else hi = mid
    }
    if (a.precioMax != null && evalua(a.precioMax).necesario <= ahorros) lo = a.precioMax // el tope del aval, justo
  }
  const r = evalua(falta ? 0 : Math.floor(lo / 1000) * 1000)
  return {
    nivel,
    coste: r.precio ? r.c.compra + m.reforma : 0,
    precio: r.precio,
    impuestos: r.c.impuestos,
    impuestosYGastos: r.impuestosYGastos, // sin llegar (precio 0): los gastos fijos de notaría, registro y gestoría
    prestamo: r.prestamo,
    cuota: r.cuota,
    ingresos,
    esfuerzo: ingresos > 0 ? (r.cuota + deudas) / ingresos : null,
    entrada: r.precio - r.prestamo,
    reforma: m.reformaDeAhorros,
    imprevistos,
    colchon: r.colchon,
    ahorroNecesario: r.precio ? r.necesario : cero.necesario,
    gastosCasa: r.casa,
    quedaAlMes: m.ingresosHabituales - m.gastos - r.casa - deudas - r.cuota,
    // Lo frena la cuota si el banco ya no le prestaría más (el préstamo está en su tope y no en el % del precio)
    limita: r.precio > 0 && tope < fin * (r.precio + 1000) ? 'cuota' : 'ahorro',
    falta,
    mejoras: []
  }
}

const redondea = (x: number) => Math.floor(x / 1000) * 1000

function mejorasDe(c: Cifra, d: DatosFinanzas, m: Mensual): Mejora[] {
  const xs: Mejora[] = []
  const prueba = (texto: string, a: Ajuste) => {
    const otra = cifraPara(c.nivel, d, m, a).coste
    if (redondea(otra) > redondea(c.coste)) xs.push({ texto, coste: otra })
  }
  if (c.limita === 'ahorro') {
    prueba('Con 10.000 € más de ahorro', { ahorro: 10000 })
    if (c.nivel !== 'aval' && !d.aval.activo && !viasPublicas(d, new Date()).length) prueba('Con un aval (de tu familia o público), que deja financiar hasta el 100 % del precio', { financiacion: 1 })
  } else {
    prueba('Con 200 €/mes más de ingresos', { ingresos: 200 })
    const mayor = [...m.deudasDetalle].sort((x, y) => y.cuota - x.cuota)[0]
    if (mayor) prueba(`Sin «${mayor.nombre}» (${Math.round(mayor.cuota)} €/mes)`, { deudas: mayor.cuota })
    const masAnos = Math.min(35, m.edadMayor == null ? 35 : HIPOTECA.edadFin - m.edadMayor)
    if (masAnos > m.anos) prueba(`A ${masAnos} años en vez de ${m.anos} (algunos bancos lo dan)`, { anos: masAnos })
  }
  return xs.slice(0, 3)
}

export type ColorSemaforo = 'verde' | 'ambar' | 'rojo'
export interface Semaforo { color: ColorSemaforo, motivos: string[] }

/** Examen prudente de los avalistas (el banco los estudia juntos): con la cuota y el préstamo de la cifra con aval. */
export function examinaAval(avs: Avalista[], c: Pick<Cifra, 'cuota' | 'prestamo' | 'precio'>, anos: number): Semaforo {
  const ingresos = avs.reduce((s, a) => s + a.ingresos, 0)
  const deudas = avs.reduce((s, a) => s + a.deudas, 0)
  const patrimonio = avs.reduce((s, a) => s + a.patrimonio, 0)
  const edades = avs.map(a => a.edad).filter((e): e is number => e != null)
  const rojo: string[] = []
  const ambar: string[] = []
  if (!avs.length) rojo.push('No has añadido a nadie')
  if (avs.some(a => a.morosidad)) rojo.push('Alguien tiene impagos o está en ficheros de morosos: el banco lo rechaza')
  if (ingresos - deudas < c.cuota) rojo.push('Sus ingresos, quitando sus deudas, no alcanzan para pagar tu cuota')
  if (patrimonio <= 0) rojo.push('No tiene patrimonio libre de cargas (por ejemplo, una casa pagada)')
  if (!rojo.length) {
    if (deudas + c.cuota > AVAL.esfuerzo * ingresos) ambar.push(`Tu cuota más sus deudas pasa del ${AVAL.esfuerzo * 100} % de sus ingresos: depende del banco`)
    const avalado = c.prestamo - NIVELES_FINANZAS.maximo.financiacion * c.precio
    if (avalado > 0 && patrimonio < avalado) ambar.push('Su patrimonio libre es menor que la parte que avala: depende del banco')
    if (edades.length && Math.min(...edades) + anos > AVAL.edadFin) ambar.push(`Tendría ${Math.min(...edades) + anos} años al acabar la hipoteca: depende del banco (con buena pensión y patrimonio, algunos aceptan)`)
    if (!edades.length) ambar.push('Falta su edad: el aval dura toda la hipoteca')
  }
  if (rojo.length) return { color: 'rojo', motivos: rojo }
  if (ambar.length) return { color: 'ambar', motivos: ambar }
  return { color: 'verde', motivos: ['Cumple lo que mira el banco: ingresos para tu cuota, patrimonio libre y edad'] }
}

export interface Aviso { tipo: 'aviso' | 'info', texto: string }

export interface ResultadoFinanzas {
  mensual: Mensual
  cifras: { ideal: Cifra, objetivo: Cifra, maximo: Cifra }
  // La mejor cifra con aval (público o familiar) y por qué camino; null = ni avalistas ni aval público que cumplas
  aval: { cifra: Cifra, via: ViaAval, semaforo: Semaforo | null, publicos: AvalesPublicos } | null
  avisos: Aviso[]
}

/** Las cuatro cifras de hoy (la proyección en el tiempo es otra cosa). reforma: la prevista, ya resuelta. */
export function calculaFinanzas(d: DatosFinanzas, reforma: number, hoy = new Date()): ResultadoFinanzas {
  const m = mensualDe(d, reforma, hoy)
  const cifra = (n: Nivel) => {
    const c = cifraPara(n, d, m)
    return { ...c, mejoras: c.falta ? [] : mejorasDe(c, d, m) }
  }
  const cifras = { ideal: cifra('ideal'), objetivo: cifra('objetivo'), maximo: cifra('maximo') }
  const mejor = mejorAval(d, m, hoy)
  const aval: ResultadoFinanzas['aval'] = mejor
    ? { cifra: { ...mejor.cifra, mejoras: mejor.cifra.falta ? [] : mejorasDe(mejor.cifra, d, m) }, via: mejor.via, semaforo: mejor.semaforo, publicos: avalesPublicos(d, hoy) }
    : null
  return { mensual: m, cifras, aval, avisos: avisosDe(d, m, cifras.maximo) }
}

// --- Avales públicos (Junta e ICO) ---

export type ViaAval = 'junta' | 'ico' | 'familiar'
export const NOMBRE_AVAL: Record<ViaAval, string> = { junta: 'aval de la Junta', ico: 'aval ICO', familiar: 'aval de tu familia' }
export interface Requisito { texto: string, ok: boolean | null } // null = falta el dato
export interface AvalPublico { cumple: boolean | null, requisitos: Requisito[], precioMax: number }
export type AvalesPublicos = Record<'junta' | 'ico', AvalPublico>

const todos = (xs: (boolean | null)[]) => (xs.some(x => x === false) ? false : xs.some(x => x == null) ? null : true)

/** ¿Cumples los requisitos de cada aval público en esa fecha (la de la firma)? El precio se mira aparte. */
export function avalesPublicos(d: DatosFinanzas, fecha = new Date()): AvalesPublicos {
  const p = d.publicos
  const ts = d.titulares
  const edades = ts.map(t => (t.nacimiento ? edad(t.nacimiento, fecha) : null))
  const edadMax = (max: number) => todos(edades.map(e => (e == null ? null : e <= max)))
  const comun: Requisito[] = [
    { texto: 'Primera vivienda: no tienes otra en propiedad', ok: p.primeraVivienda }
  ]
  const juntaReq: Requisito[] = [
    { texto: `${ts.length > 1 ? 'Todos los compradores tienen' : 'Tienes'} ${AVAL_JUNTA.edadMax} años o menos`, ok: edadMax(AVAL_JUNTA.edadMax) },
    ...comun,
    { texto: 'Empadronado en Andalucía', ok: p.andalucia }
  ]
  const brutos = ts.map(t => t.bruto)
  const limiteBruto = AVAL_ICO.brutoPorComprador * ts.length + AVAL_ICO.brutoPorMenor * p.menores
  const sumaBruto = brutos.every(b => b != null) ? brutos.reduce((s, b) => s! + b!, 0)! : null
  const icoReq: Requisito[] = [
    p.menores > 0
      ? { texto: 'Familia con menores a cargo: sin límite de edad', ok: true }
      : { texto: `${ts.length > 1 ? 'Ningún comprador ha' : 'No has'} cumplido ${AVAL_ICO.edadMax + 1} años al firmar`, ok: edadMax(AVAL_ICO.edadMax) },
    ...comun,
    { texto: 'Resides legalmente en España desde hace 2 años o más', ok: p.residencia },
    { texto: `Ingresos brutos de ${limiteBruto.toLocaleString('es-ES')} € al año o menos${ts.length > 1 ? ' entre todos' : ''}`, ok: sumaBruto == null ? null : sumaBruto <= limiteBruto },
    { texto: `Patrimonio neto de ${AVAL_ICO.patrimonioMax.toLocaleString('es-ES')} € o menos por comprador`, ok: todos(ts.map(t => (t.patrimonio == null ? null : t.patrimonio <= AVAL_ICO.patrimonioMax))) },
    ...(ts.length > AVAL_ICO.compradoresMax ? [{ texto: `Como mucho ${AVAL_ICO.compradoresMax} compradores`, ok: false }] : []),
    { texto: 'Hipoteca firmada hasta el 31/12/2027', ok: mesDe(fecha) <= AVAL_ICO.hasta }
  ]
  return {
    junta: { cumple: todos(juntaReq.map(r => r.ok)), requisitos: juntaReq, precioMax: AVAL_JUNTA.precioMax },
    ico: { cumple: todos(icoReq.map(r => r.ok)), requisitos: icoReq, precioMax: AVAL_ICO.precioMax }
  }
}

/** Avales públicos que cumples en esa fecha (y para ese precio, si se da), del más holgado al menos. */
export function viasPublicas(d: DatosFinanzas, fecha: Date, precio?: number): ViaAval[] {
  const ap = avalesPublicos(d, fecha)
  return (['junta', 'ico'] as const).filter(v => ap[v].cumple === true && (precio == null || precio <= ap[v].precioMax))
}

/**
 * La mejor cifra con aval: cada camino que tengas (avales públicos que cumplas y tu familia, si te avala) y se queda la
 * más alta. El familiar que no pasaría el examen del banco (rojo) solo se enseña si no hay otro camino.
 */
function mejorAval(d: DatosFinanzas, m: Mensual, fecha: Date, a: Ajuste = {}) {
  const caminos: { via: ViaAval, cifra: Cifra, semaforo: Semaforo | null }[] = []
  const ap = avalesPublicos(d, fecha)
  for (const via of viasPublicas(d, fecha)) caminos.push({ via, cifra: cifraPara('aval', d, m, { ...a, precioMax: ap[via as 'junta' | 'ico'].precioMax }), semaforo: null })
  let familiar: typeof caminos[number] | null = null
  if (d.aval.activo) {
    const c = cifraPara('aval', d, m, a)
    familiar = { via: 'familiar', cifra: c, semaforo: examinaAval(d.aval.avalistas, c, m.anos) }
    if (familiar.semaforo!.color !== 'rojo') caminos.push(familiar)
  }
  // Empate: público antes que familiar (no compromete a tu familia); la Junta antes que el ICO (sin fecha de cierre)
  const mejor = caminos.reduce<typeof caminos[number] | null>((b, c) => (!b || Math.floor(c.cifra.coste / 1000) > Math.floor(b.cifra.coste / 1000) ? c : b), null) ?? familiar
  if (!mejor) return null
  // Con tu familia también avalando, enseña su examen aunque gane un aval público
  return { ...mejor, semaforo: familiar?.semaforo ?? null }
}

// --- Una vivienda concreta: ¿te la financian? ---

/** Lo que importa de una vivienda para financiarla. */
export interface CompraVivienda {
  precio: number // el del anuncio
  obraNueva: boolean
  masIva: boolean | null // obra nueva: el precio va sin IVA (null = no se sabe: se da por sin IVA, lo prudente)
  garaje: number // cochera que se paga aparte (0 = incluida)
  reforma: number // la de esta vivienda (análisis o estimada)
}

export interface Encaje {
  nivel: Nivel
  precioBanco: number // sobre lo que presta el banco: precio sin impuestos (más la cochera)
  compra: number // precio + impuestos + gastos
  prestamo: number
  cuota: number
  ingresos: number
  esfuerzo: number | null
  entrada: number // lo que pones del precio (y de la cochera)
  impuestosYGastos: number
  reforma: number // de tus ahorros
  imprevistos: number
  colchon: number
  necesario: number // ahorro que necesitas
  falta: number // > 0: lo que te falta hoy
  quedaAlMes: number
  limita: 'cuota' | 'ahorro' // el préstamo lo corta tu cuota (35 %…) o el % del precio
  tasacion: number // ahorro de más si la tasación sale un 10 % por debajo del precio
}

// Si la tasación sale por debajo del precio, el banco presta sobre la tasación [F] brain/wiki/finanzas/01
export const TASACION_BAJA = 0.1

function encaje(nivel: Nivel, d: DatosFinanzas, m: Mensual, v: CompraVivienda, ahorroExtra = 0, sube = 1): Encaje {
  const n = NIVELES_FINANZAS[nivel]
  const ingresos = n.variable ? m.ingresosBanco : m.ingresosFijos
  const tope = prestamoPorCuota(n.esfuerzo * ingresos - m.deudas, m.tin, m.anos)
  const precio = v.precio * sube
  const garaje = v.garaje * sube
  const c = costeCompra(precio + garaje, v.obraNueva, v.masIva, m.joven)
  const base = v.obraNueva && v.masIva === false ? precio / 1.1 : precio
  const precioBanco = base + garaje
  const prestamoCon = (valor: number) => Math.min(n.financiacion * valor, Math.max(0, tope))
  const prestamo = prestamoCon(precioBanco)
  const cuota = cuotaHipoteca(prestamo, m.tin, m.anos)
  const casa = gastosCasa(d, precio)
  const colchon = n.colchon * (m.gastos + casa + m.deudas + cuota)
  const imprevistos = v.reforma * n.imprevistos
  const reforma = d.reforma.prestamo ? 0 : v.reforma
  const necesario = c.compra - prestamo + reforma + imprevistos + colchon
  return {
    nivel, precioBanco, compra: c.compra, prestamo, cuota, ingresos,
    esfuerzo: ingresos > 0 ? (cuota + m.deudas) / ingresos : null,
    entrada: precioBanco - prestamo,
    impuestosYGastos: c.compra - precioBanco,
    reforma, imprevistos, colchon, necesario,
    falta: Math.max(0, necesario - m.ahorros - ahorroExtra),
    quedaAlMes: m.ingresosHabituales - m.gastos - casa - m.deudas - cuota,
    limita: tope < n.financiacion * precioBanco ? 'cuota' : 'ahorro',
    tasacion: prestamo - prestamoCon(precioBanco * (1 - TASACION_BAJA))
  }
}

export interface Financiacion {
  encajes: Partial<Record<Nivel, Encaje>> // aval solo si tienes avalistas o un aval público que te sirva para esta vivienda
  mejor: Nivel | null // el nivel más holgado en que ya cabe hoy (null = hoy no)
  cuando: Partial<Record<Nivel, string | null>> // si hoy no cabe: mes (AAAA-MM) en que cabría una como esta; null = no en 3 años
  via: ViaAval | null // con qué aval (el público que cumplas y valga para este precio, o tu familia)
  aval: Semaforo | null // examen de tu avalista familiar, si lo tienes
}

const ORDEN_NIVELES: Nivel[] = ['ideal', 'objetivo', 'maximo', 'aval']

/**
 * ¿Te financian esta vivienda? Con las reglas de cada nivel: hoy, y si no, cuándo cabría una como esta (mismo precio de
 * hoy subiendo SUBIDA_PRECIOS al año, con lo que ahorras mientras esperas, como en proyecta).
 */
export function financiaVivienda(d: DatosFinanzas, v: CompraVivienda, hoy = new Date(), meses = MESES_PROYECCION): Financiacion {
  const precioRef = (v.obraNueva && v.masIva === false ? v.precio / 1.1 : v.precio) + v.garaje
  const viaEn = (fecha: Date, sube = 1): ViaAval | null => viasPublicas(d, fecha, precioRef * sube)[0] ?? (d.aval.activo ? 'familiar' : null)
  const via = viaEn(hoy)
  const niveles = ORDEN_NIVELES.filter(n => n !== 'aval' || via)
  const m = mensualDe(d, v.reforma, hoy)
  const encajes = Object.fromEntries(niveles.map(n => [n, encaje(n, d, m, v)])) as Partial<Record<Nivel, Encaje>>
  const mejor = niveles.find(n => !encajes[n]!.falta) ?? null
  const cuando: Partial<Record<Nivel, string | null>> = {}
  const pendientes = niveles.filter(n => encajes[n]!.falta > 0)
  if (pendientes.length) {
    let ahorrado = ahorroDelMes(d, m.mes)
    for (let k = 1; k <= meses && pendientes.some(n => cuando[n] === undefined); k++) {
      const mk = mensualDe(d, v.reforma, new Date(hoy.getFullYear(), hoy.getMonth() + k, 15))
      const sube = (1 + SUBIDA_PRECIOS) ** (k / 12)
      const fecha = new Date(hoy.getFullYear(), hoy.getMonth() + k, 15)
      for (const n of pendientes) {
        if (n === 'aval' && !viaEn(fecha, sube)) continue // p. ej. el aval ICO ya no se firma
        if (cuando[n] === undefined && !encaje(n, d, mk, v, ahorrado, sube).falta) cuando[n] = mk.mes
      }
      ahorrado += ahorroDelMes(d, mk.mes)
    }
    for (const n of pendientes) cuando[n] ??= null
  }
  const ea = encajes.aval
  return { encajes, mejor, cuando, via, aval: ea && d.aval.activo ? examinaAval(d.aval.avalistas, { cuota: ea.cuota, prestamo: ea.prestamo, precio: ea.precioBanco }, m.anos) : null }
}

// --- En el tiempo ---

/** Mes AAAA-MM a k meses de hoy. */
export function mesMas(hoy: Date, k: number) {
  return mesDe(new Date(hoy.getFullYear(), hoy.getMonth() + k, 1))
}

/**
 * Lo que ahorras en el mes m MIENTRAS ESPERAS: sigues como hoy (sin los gastos nuevos de independizarte, sin la casa
 * ni el préstamo de la reforma). Ingresos habituales y lo puntual de ese mes, menos tus gastos y tus deudas. [E]
 */
export function ahorroDelMes(d: DatosFinanzas, m: string) {
  const puntual = (ps: Partida[]) => ps.filter(p => p.periodo === 'puntual' && p.desde === m).reduce((s, p) => s + p.importe, 0)
  const ingresos = d.titulares.flatMap(t => t.ingresos)
  const gastos = d.titulares.flatMap(t => t.gastos)
  const deudas = d.titulares.flatMap(t => t.prestamos).filter(p => activa(p, m)).reduce((s, p) => s + p.cuota, 0)
    + (d.familia.activo && activa(d.familia, m) ? d.familia.cuota : 0)
  return ingresos.reduce((s, p) => s + alMes(p, m), 0) + puntual(ingresos)
    - gastos.reduce((s, p) => s + alMes(p, m), 0) - puntual(gastos) - deudas
}

export interface PuntoProyeccion {
  k: number // meses desde hoy
  mes: string // AAAA-MM
  ahorros: number // los que tendrás ese mes
  // Coste con todo que te podrás permitir ese mes, EN PRECIOS DE HOY: el de una vivienda que hoy cuesta eso con todo
  // (los precios suben SUBIDA_PRECIOS al año). Se compara con el coste de las viviendas de tu lista. 0 = aún no llegas.
  ideal: number
  objetivo: number
  maximo: number
  aval: number | null // null = ese mes no tienes ningún aval (ni familiar ni público que cumplas)
  viaAval: ViaAval | null
}

/**
 * Las cuatro cifras de hoy a dentro de MESES_PROYECCION meses. Ingresos y gastos como hoy salvo lo que tenga fechas;
 * tu edad avanza (plazo de la hipoteca y tipo reducido); el precio de la vivienda sube SUBIDA_PRECIOS al año.
 */
export function proyecta(d: DatosFinanzas, reforma: number, hoy = new Date(), meses = MESES_PROYECCION): PuntoProyeccion[] {
  const joven = esJoven(d.titulares[0]?.nacimiento, hoy) // el de hoy: el mismo con el que se calcula el coste de tu lista
  const puntos: PuntoProyeccion[] = []
  let ahorrado = 0
  for (let k = 0; k <= meses; k++) {
    const fecha = k ? new Date(hoy.getFullYear(), hoy.getMonth() + k, 15) : hoy
    const m = mensualDe(d, reforma, fecha)
    const sube = (1 + SUBIDA_PRECIOS) ** (k / 12)
    // Coste en precios de hoy: el precio que cabe ese mes, descontada la subida, con los impuestos y la reforma de hoy
    const enHoy = (c: Cifra) => (c.precio ? costeCompra(c.precio / sube, false, null, joven).compra + reforma : 0)
    const cifra = (n: Nivel) => enHoy(cifraPara(n, d, m, { ahorro: ahorrado }))
    const av = mejorAval(d, m, fecha, { ahorro: ahorrado })
    puntos.push({
      k, mes: m.mes, ahorros: m.ahorros + ahorrado,
      ideal: cifra('ideal'), objetivo: cifra('objetivo'), maximo: cifra('maximo'),
      aval: av ? enHoy(av.cifra) : null, viaAval: av?.via ?? null
    })
    ahorrado += ahorroDelMes(d, m.mes)
  }
  return puntos
}

/** Primer punto de la proyección en que ese nivel llega a algo (null = no llega en el plazo). */
export const primeroQueLlega = (ps: PuntoProyeccion[], n: Nivel) => ps.find(p => (p[n] ?? 0) > 0) ?? null

export const nombreMes = (m: string) => {
  const [a, mm] = m.split('-').map(Number) as [number, number]
  return new Date(a, mm - 1, 1).toLocaleDateString('es-ES', { month: 'long', year: 'numeric' })
}

function avisosDe(d: DatosFinanzas, m: Mensual, maximo: Cifra): Aviso[] {
  const xs: Aviso[] = []
  const varios = d.titulares.length > 1
  for (const t of d.titulares) {
    const quien = varios ? `${t.nombre}: ` : ''
    if (t.contrato === 'temporal') xs.push({ tipo: 'aviso', texto: `${quien}con contrato temporal, muchos bancos rechazan la hipoteca o la dan en peores condiciones.` })
    if ((t.contrato === 'indefinido' || t.contrato === 'funcionario') && t.antiguedad != null && t.antiguedad < 12) xs.push({ tipo: 'aviso', texto: `${quien}con menos de un año en el empleo, algunos bancos piden entre 1 y 2 años de antigüedad.` })
    if (t.contrato === 'autonomo' && (t.antiguedad == null || t.antiguedad < 24)) xs.push({ tipo: 'aviso', texto: `${quien}como autónomo, los bancos suelen pedir dos declaraciones de la renta (2 años de actividad).` })
    for (const p of t.ingresos) {
      if (p.hasta && p.hasta >= m.mes && alMes(p, m.mes) > 0) xs.push({ tipo: 'aviso', texto: `${quien}«${p.nombre || 'Ingreso'}» termina en ${nombreMes(p.hasta)}: el banco lo verá como un ingreso temporal.` })
    }
  }
  if (m.plazoRecortado) xs.push({ tipo: 'info', texto: `Con ${m.edadMayor} años, el plazo baja a ${m.anos} para acabar de pagar antes de los ${HIPOTECA.edadFin}.` })
  if (d.familia.activo && d.familia.importe > 0) {
    xs.push({ tipo: 'aviso', texto: 'Préstamo de la familia: déjalo por escrito ANTES de recibir el dinero (contrato firmado, transferencia y nunca efectivo, modelo 600 en Hacienda, que sale exento) y devuélvelo de verdad. Si no, Hacienda puede tratarlo como una donación. El banco te preguntará de dónde sale el dinero.' })
  }
  if (maximo.precio > 0 && maximo.quedaAlMes < 0) xs.push({ tipo: 'aviso', texto: 'Con el máximo gastarías cada mes más de lo que ingresas: el banco no mira tus gastos, pero tú sí los pagas.' })
  if (m.reforma > 0 && !d.reforma.prestamo) xs.push({ tipo: 'info', texto: 'La reforma sale de tus ahorros: los bancos casi nunca la meten en la hipoteca.' })
  return xs.map(x => ({ ...x, texto: x.texto.charAt(0).toUpperCase() + x.texto.slice(1) })) // con un solo titular empiezan sin nombre
}
