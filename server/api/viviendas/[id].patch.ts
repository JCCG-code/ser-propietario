import { and, eq } from 'drizzle-orm'

// Marca (me interesa / visitada / descartada), nota, anuncio principal, exterior y cochera (marcados a mano) y precio de la
// cochera si se paga aparte, de una vivienda del usuario actual.
type Cambios = { marca?: string | null, nota?: string | null, principal?: string | null, exterior?: boolean | null, garaje?: boolean | null, garajePrecio?: number | null }

export default defineEventHandler(async (event) => {
  const id = Number(getRouterParam(event, 'id'))
  const b = await readBody<Cambios>(event)
  const u = await usuarioActual()
  const cambios: Cambios = {}
  if (b.marca !== undefined) {
    if (b.marca !== null && !['favorita', 'visitada', 'descartada'].includes(b.marca)) throw createError({ statusCode: 400, statusMessage: 'Marca no válida' })
    cambios.marca = b.marca
  }
  if (b.principal !== undefined) {
    if (b.principal !== null && typeof b.principal !== 'string') throw createError({ statusCode: 400, statusMessage: 'Anuncio no válido' })
    cambios.principal = b.principal
  }
  for (const k of ['exterior', 'garaje'] as const) {
    if (b[k] === undefined) continue
    if (b[k] !== null && typeof b[k] !== 'boolean') throw createError({ statusCode: 400, statusMessage: k === 'garaje' ? 'Cochera no válida' : 'Exterior no válido' })
    cambios[k] = b[k]
  }
  if (b.garajePrecio !== undefined) {
    const n = b.garajePrecio
    if (n !== null && (typeof n !== 'number' || !Number.isFinite(n) || n < 0 || n > 500000)) throw createError({ statusCode: 400, statusMessage: 'Precio de la cochera no válido' })
    cambios.garajePrecio = n ? Math.round(n) : null // 0 o vacío = incluida en el precio
  }
  if (b.nota !== undefined) cambios.nota = b.nota?.trim() ? b.nota.slice(0, 5000) : null
  const r = await useDb().update(tablas.vivienda).set(cambios)
    .where(and(eq(tablas.vivienda.id, id), eq(tablas.vivienda.usuarioId, u.id))).returning({ id: tablas.vivienda.id })
  if (!r.length) throw createError({ statusCode: 404, statusMessage: 'Vivienda no encontrada' })
  return { ok: true }
})
