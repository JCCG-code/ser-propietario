import { and, eq } from 'drizzle-orm'

// Marca (me interesa / visitada / descartada), nota, anuncio principal y exterior (mirado a mano) de una vivienda del usuario actual.
export default defineEventHandler(async (event) => {
  const id = Number(getRouterParam(event, 'id'))
  const b = await readBody<{ marca?: string | null, nota?: string | null, principal?: string | null, exterior?: boolean | null }>(event)
  const u = await usuarioActual()
  const cambios: { marca?: string | null, nota?: string | null, principal?: string | null, exterior?: boolean | null } = {}
  if (b.marca !== undefined) {
    if (b.marca !== null && !['favorita', 'visitada', 'descartada'].includes(b.marca)) throw createError({ statusCode: 400, statusMessage: 'Marca no válida' })
    cambios.marca = b.marca
  }
  if (b.principal !== undefined) {
    if (b.principal !== null && typeof b.principal !== 'string') throw createError({ statusCode: 400, statusMessage: 'Anuncio no válido' })
    cambios.principal = b.principal
  }
  if (b.exterior !== undefined) {
    if (b.exterior !== null && typeof b.exterior !== 'boolean') throw createError({ statusCode: 400, statusMessage: 'Exterior no válido' })
    cambios.exterior = b.exterior
  }
  if (b.nota !== undefined) cambios.nota = b.nota?.trim() ? b.nota.slice(0, 5000) : null
  const r = await useDb().update(tablas.vivienda).set(cambios)
    .where(and(eq(tablas.vivienda.id, id), eq(tablas.vivienda.usuarioId, u.id))).returning({ id: tablas.vivienda.id })
  if (!r.length) throw createError({ statusCode: 404, statusMessage: 'Vivienda no encontrada' })
  return { ok: true }
})
