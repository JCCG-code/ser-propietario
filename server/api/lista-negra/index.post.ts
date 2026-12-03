import { and, eq, inArray } from 'drizzle-orm'

// Eliminar (meter en la lista negra) o sacar anuncios. Al sacarlos vuelven a la vivienda en la que estaban.
export default defineEventHandler(async (event) => {
  const { claves, accion } = await readBody<{ claves: string[], accion: 'meter' | 'sacar' }>(event)
  if (!Array.isArray(claves) || !claves.length || !['meter', 'sacar'].includes(accion)) throw createError({ statusCode: 400, statusMessage: 'Petición no válida' })
  const u = await usuarioActual()
  const db = useDb()
  if (accion === 'meter') await db.insert(tablas.listaNegra).values(claves.map(anuncioClave => ({ usuarioId: u.id, anuncioClave }))).onConflictDoNothing()
  else await db.delete(tablas.listaNegra).where(and(eq(tablas.listaNegra.usuarioId, u.id), inArray(tablas.listaNegra.anuncioClave, claves)))
  return { ok: true }
})
