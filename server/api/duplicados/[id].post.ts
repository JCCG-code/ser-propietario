import { and, eq, inArray, ne, or } from 'drizzle-orm'

// Decide una sugerencia de «misma casa»: «confirmar» junta los dos anuncios en una vivienda; «rechazar» no vuelve
// a sugerirlo; «pendiente» la deja otra vez por decidir (Deshacer).
// Si se confirma un piso de obra nueva con una fila de su promoción, las demás filas sugeridas para ese mismo piso
// (empates) se rechazan solas; se devuelven sus ids para poder deshacerlo todo.
export default defineEventHandler(async (event) => {
  const id = Number(getRouterParam(event, 'id'))
  const { accion } = await readBody<{ accion: 'confirmar' | 'rechazar' | 'pendiente' }>(event)
  if (!['confirmar', 'rechazar', 'pendiente'].includes(accion)) throw createError({ statusCode: 400, statusMessage: 'Acción no válida' })
  const u = await usuarioActual()
  const db = useDb()
  const [d] = await db.select().from(tablas.duplicado).where(and(eq(tablas.duplicado.id, id), eq(tablas.duplicado.usuarioId, u.id)))
  if (!d) throw createError({ statusCode: 404, statusMessage: 'Sugerencia no encontrada' })
  const estado = { confirmar: 'confirmado', rechazar: 'rechazado', pendiente: 'pendiente' }[accion]
  await db.update(tablas.duplicado).set({ estado }).where(eq(tablas.duplicado.id, id))
  const rechazadas: number[] = []
  if (accion === 'confirmar') {
    await juntaViviendas(u.id, d.a, d.b)
    const anuncios = await db.select({ clave: tablas.anuncio.clave, unidad: tablas.anuncio.unidad }).from(tablas.anuncio).where(inArray(tablas.anuncio.clave, [d.a, d.b]))
    const piso = anuncios.find(a => !a.unidad)?.clave
    if (piso && anuncios.some(a => a.unidad)) {
      const otras = await db.select().from(tablas.duplicado).where(and(eq(tablas.duplicado.usuarioId, u.id), eq(tablas.duplicado.estado, 'pendiente'),
        ne(tablas.duplicado.id, id), or(eq(tablas.duplicado.a, piso), eq(tablas.duplicado.b, piso))))
      for (const o of otras) {
        const [fila] = await db.select({ unidad: tablas.anuncio.unidad }).from(tablas.anuncio).where(eq(tablas.anuncio.clave, o.a === piso ? o.b : o.a))
        if (fila?.unidad) rechazadas.push(o.id)
      }
      if (rechazadas.length) await db.update(tablas.duplicado).set({ estado: 'rechazado' }).where(inArray(tablas.duplicado.id, rechazadas))
    }
  }
  return { ok: true, rechazadas }
})
