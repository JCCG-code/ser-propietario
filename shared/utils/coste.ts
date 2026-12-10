// --- Reglas de la app para Córdoba capital (Andalucía), no son ajustes del usuario ---
// Fuente: Ley 5/2021 de Tributos Cedidos de Andalucía (arts. 41, 43, 49 y 50) — brain/wiki/finanzas/02-impuestos-compra.md.
// Las usan el servidor (coste general de cada anuncio al escanear) y la app (coste para cada usuario, con su edad y la
// cochera que se paga aparte).
export const GASTOS = 2000 // notaría, registro, gestoría, tasación [E]
export const LIMITE_REDUCIDO = 150000 // valor máximo de la vivienda habitual para los tipos reducidos
export const EDAD_JOVEN = 35 // el comprador menor de 35 años tiene el tipo reducido de jóvenes

const pct = (x: number) => `${(x * 100).toFixed(1).replace('.', ',')} %`

// Compra + impuestos + gastos de una vivienda habitual.
// Segunda mano: ITP 7 %; hasta 150.000 €, 6 % (3,5 % si el comprador es menor de 35).
// Obra nueva: IVA 10 % + AJD 1,2 %; hasta 150.000 €, AJD 1 % (0,3 % si el comprador es menor de 35).
export function costeCompra(precio: number, obraNueva: boolean, masIva: boolean | null | undefined, joven = false) {
  if (obraNueva) {
    const base = masIva || masIva == null ? precio : precio / 1.10
    const ajd = base * 1.10 <= LIMITE_REDUCIDO ? (joven ? 0.003 : 0.01) : 0.012
    return { compra: Math.round(base * 1.10 + base * ajd + GASTOS), impuestos: `IVA 10 % + AJD ${pct(ajd)}` }
  }
  const itp = precio <= LIMITE_REDUCIDO ? (joven ? 0.035 : 0.06) : 0.07
  return { compra: Math.round(precio * (1 + itp) + GASTOS), impuestos: `ITP ${pct(itp)}` }
}

/** Años cumplidos en una fecha (nacimiento en AAAA-MM-DD). */
export function edad(nacimiento: string, en: Date = new Date()) {
  const [a, m, d] = nacimiento.split('-').map(Number) as [number, number, number]
  const cumplidos = en.getFullYear() - a
  return en.getMonth() + 1 > m || (en.getMonth() + 1 === m && en.getDate() >= d) ? cumplidos : cumplidos - 1
}

/** El comprador tiene el tipo reducido de jóvenes (menor de 35 en esa fecha). Sin fecha de nacimiento, no. */
export const esJoven = (nacimiento: string | null | undefined, en: Date = new Date()) =>
  !!nacimiento && edad(nacimiento, en) < EDAD_JOVEN
