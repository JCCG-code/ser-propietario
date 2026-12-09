// Textos e iconos de las viviendas en la app. La valoración está en shared/utils/valora.ts.

export const ESTADO: Record<Conservacion, string> = {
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

// Extras del anuncio que se enseñan (con icono), con la cochera que haya marcado el usuario a mano si la marcó
// (con precio aparte, la tiene)
export function extrasDe(p: Pick<AnuncioApp, 'marcas'>, m: Manual) {
  const garaje = m.garajePrecio ? true : m.garaje ?? null
  const xs = p.marcas.filter(x => MARCA[x] && (garaje == null || x !== '+garaje'))
  return garaje ? ['+garaje', ...xs] : xs
}

// Cochera según el anuncio (lo que la ficha enseña cuando el usuario no la ha marcado)
export const GARAJE_ANUNCIO: Record<string, string> = { incluido: 'Incluida', mencionado: 'Se menciona', opcional: 'Opcional, aparte' }

export const COLOR_VEREDICTO = { verde: 'success', amarillo: 'warning', rojo: 'error', condicionado: 'info' } as const
export const TEXTO_VEREDICTO = { verde: 'Bien construida', amarillo: 'Reformable', rojo: 'A evitar', condicionado: 'Depende de una inspección' } as const

export const fecha = (iso: string | null | undefined) => (iso ? new Date(iso).toLocaleDateString('es-ES', { day: 'numeric', month: 'short', year: 'numeric' }) : '—')
export const fechaHora = (iso: string | null | undefined) => (iso ? new Date(iso).toLocaleString('es-ES', { dateStyle: 'medium', timeStyle: 'short' }) : '—')

// Etiqueta de un cambio reciente (último escaneo) para la tarjeta y el detalle.
export interface Etiqueta { texto: string, color: 'success' | 'error' | 'neutral' | 'info' | 'warning', icon: string }
export function etiquetaCambio(c: CambioApp): Etiqueta | null {
  const antes = (c.antes as { precio?: number } | null)?.precio
  const despues = (c.despues as { precio?: number } | null)?.precio
  if (c.tipo === 'nuevo') return { texto: 'Nueva', color: 'info', icon: 'i-lucide-sparkles' }
  if (c.tipo === 'retirado') return { texto: 'Retirada', color: 'neutral', icon: 'i-lucide-archive' }
  if (c.tipo === 'reaparecido') return { texto: 'Reaparecida', color: 'warning', icon: 'i-lucide-rotate-ccw' }
  if (c.tipo === 'precio' && antes && despues) {
    const d = despues - antes
    const pct = Math.round((100 * d) / antes)
    return {
      texto: `${d < 0 ? '−' : '+'}${euros(Math.abs(d))} (${d < 0 ? '−' : '+'}${Math.abs(pct)} %)`,
      color: d < 0 ? 'success' : 'error',
      icon: d < 0 ? 'i-lucide-trending-down' : 'i-lucide-trending-up'
    }
  }
  return null
}
