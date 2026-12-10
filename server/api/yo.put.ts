// Guarda los ajustes del usuario actual. Solo cambia lo que llega.
interface Cuerpo {
  nombre?: string
  presupuesto?: { ideal: number, objetivo: number, maximo: number, conAval?: number | null }
  reforma_tope_m2?: number
  webs?: string[]
  filtros?: Record<string, unknown>
  pesos?: Pesos | null
  nacimiento?: string | null // perfil privado (AAAA-MM-DD)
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
    // Máximo con aval: opcional; si llega, por encima del máximo (vacío = sin aval)
    if (b.presupuesto.conAval !== undefined) {
      const conAval = b.presupuesto.conAval == null ? null : entero(b.presupuesto.conAval, 'Máximo con aval', 10000, 5000000)
      if (conAval != null && conAval <= maximo) throw createError({ statusCode: 400, statusMessage: 'El máximo con aval debe ser mayor que el máximo' })
      cambios.presupuestoConAval = conAval
    }
  }
  if (b.reforma_tope_m2 != null) cambios.reformaTopeM2 = entero(b.reforma_tope_m2, 'Tope de reforma', 100, 5000)
  if (Array.isArray(b.webs)) {
    const validas = new Set<string>(WEBS.map(w => w.id))
    cambios.webs = b.webs.filter(w => validas.has(w))
  }
  if (b.filtros) cambios.filtros = validaFiltros({ ...u.filtros, ...b.filtros })
  if (b.pesos !== undefined) cambios.pesos = b.pesos as Record<string, unknown> | null
  if (b.nacimiento !== undefined) {
    const n = b.nacimiento
    const valida = n === null || (typeof n === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(n) && !Number.isNaN(Date.parse(n)) && edad(n) >= 18 && edad(n) <= 100)
    if (!valida) throw createError({ statusCode: 400, statusMessage: 'Fecha de nacimiento no válida (entre 18 y 100 años)' })
    await guardaPerfil(u.id, { nacimiento: n })
  }
  if (Object.keys(cambios).length) await actualizaUsuario(u.id, cambios)
  return { ok: true }
})
