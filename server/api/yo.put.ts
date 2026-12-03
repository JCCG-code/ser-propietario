// Guarda los ajustes del usuario actual. Solo cambia lo que llega.
interface Cuerpo {
  nombre?: string
  presupuesto?: { ideal: number, objetivo: number, maximo: number }
  reforma_tope_m2?: number
  webs?: string[]
  filtros?: Record<string, unknown>
  pesos?: Pesos | null
  escaneo_diario?: string | null
  correo?: string | null
}

function entero(v: unknown, nombre: string, min: number, max: number) {
  const n = Math.round(Number(v))
  if (!Number.isFinite(n) || n < min || n > max) throw createError({ statusCode: 400, statusMessage: `${nombre} fuera de rango (${min}–${max})` })
  return n
}

function validaFiltros(v: Record<string, unknown>): FiltrosEscaneo {
  return {
    precio_max_portal: entero(v.precio_max_portal, 'Precio máximo en el portal', 30000, 2000000),
    hab_min: entero(v.hab_min, 'Dormitorios mínimos', 1, 6),
    tipo: v.tipo === 'piso' || v.tipo === 'casa' ? v.tipo : 'ambos',
    m2_min: entero(v.m2_min, 'Superficie mínima', 0, 1000),
    banos_min: entero(v.banos_min, 'Baños mínimos', 1, 6),
    exterior: v.exterior === true,
    ascensor_o_bajo: v.ascensor_o_bajo === true,
    garaje: v.garaje === true,
    excluir_reformar: v.excluir_reformar === true
  }
}

export default defineEventHandler(async (event) => {
  const b = await readBody<Cuerpo>(event)
  const u = await usuarioActual()
  const cambios: Parameters<typeof actualizaUsuario>[1] = {}
  if (typeof b.nombre === 'string' && b.nombre.trim()) cambios.nombre = b.nombre.trim().slice(0, 80)
  if (b.presupuesto) {
    const ideal = entero(b.presupuesto.ideal, 'Presupuesto ideal', 10000, 5000000)
    const objetivo = entero(b.presupuesto.objetivo, 'Presupuesto objetivo', 10000, 5000000)
    const maximo = entero(b.presupuesto.maximo, 'Presupuesto máximo', 10000, 5000000)
    if (!(ideal <= objetivo && objetivo <= maximo)) throw createError({ statusCode: 400, statusMessage: 'Debe cumplirse ideal ≤ objetivo ≤ máximo' })
    Object.assign(cambios, { presupuestoIdeal: ideal, presupuestoObjetivo: objetivo, presupuestoMaximo: maximo })
  }
  if (b.reforma_tope_m2 != null) cambios.reformaTopeM2 = entero(b.reforma_tope_m2, 'Tope de reforma', 100, 5000)
  if (Array.isArray(b.webs)) {
    const validas = new Set<string>(WEBS.map(w => w.id))
    cambios.webs = b.webs.filter(w => validas.has(w))
  }
  if (b.filtros) cambios.filtros = validaFiltros({ ...u.filtros, ...b.filtros })
  if (b.pesos !== undefined) cambios.pesos = b.pesos as Record<string, unknown> | null
  if (b.escaneo_diario !== undefined) {
    if (b.escaneo_diario !== null && !/^([01]\d|2[0-3]):[0-5]\d$/.test(b.escaneo_diario)) throw createError({ statusCode: 400, statusMessage: 'Hora no válida (HH:MM)' })
    cambios.escaneoDiario = b.escaneo_diario
  }
  if (b.correo !== undefined) {
    const c = b.correo?.trim() || null
    if (c && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(c)) throw createError({ statusCode: 400, statusMessage: 'Correo no válido' })
    cambios.correo = c
  }
  await actualizaUsuario(u.id, cambios)
  return { ok: true }
})
