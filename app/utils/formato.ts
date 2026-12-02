export const euros = (n: number) => new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR', maximumFractionDigits: 0 }).format(n)
export const num = (n: number, d = 0) => new Intl.NumberFormat('es-ES', { maximumFractionDigits: d, minimumFractionDigits: d }).format(n)

export function colorNota(v: number): 'success' | 'warning' | 'error' {
  return v >= 70 ? 'success' : v >= 40 ? 'warning' : 'error'
}
