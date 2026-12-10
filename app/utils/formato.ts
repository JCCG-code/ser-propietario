export const euros = (n: number) => new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR', maximumFractionDigits: 0 }).format(n)
export const num = (n: number, d = 0) => new Intl.NumberFormat('es-ES', { maximumFractionDigits: d, minimumFractionDigits: d }).format(n)

export function colorNota(v: number): 'success' | 'warning' | 'error' {
  return v >= 70 ? 'success' : v >= 40 ? 'warning' : 'error'
}

// Clases literales para que Tailwind las genere (no vale `text-${color}`).
export const TEXTO_COLOR = { success: 'text-success', warning: 'text-warning', error: 'text-error', info: 'text-info', neutral: 'text-muted' } as const
// Color del coste con todo según el nivel de presupuesto (ver NivelCoste en shared/utils/valora.ts)
export const COLOR_NIVEL = { ok: 'success', justo: 'warning', aval: 'info', fuera: 'error' } as const

// «hoy 13:27», «ayer 9:05», «hace 3 días», «12 nov»: fechas cercanas como las diría una persona
export function cuando(iso: string | null | undefined) {
  if (!iso) return ''
  const d = new Date(iso)
  const hora = d.toLocaleTimeString('es-ES', { hour: 'numeric', minute: '2-digit' })
  const dias = Math.round((new Date().setHours(0, 0, 0, 0) - new Date(d).setHours(0, 0, 0, 0)) / 864e5)
  if (dias === 0) return `hoy ${hora}`
  if (dias === 1) return `ayer ${hora}`
  if (dias < 7) return `hace ${dias} días`
  return d.toLocaleDateString('es-ES', { day: 'numeric', month: 'short', year: d.getFullYear() === new Date().getFullYear() ? undefined : 'numeric' })
}

// Enlace a Google Maps buscando la zona por su nombre (siempre en Córdoba capital)
export const enlaceMaps = (zona: string) => `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(`${zona}, Córdoba, España`)}`
