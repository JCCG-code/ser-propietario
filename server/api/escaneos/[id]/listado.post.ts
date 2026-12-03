// Todo lo leído en el listado de la web (la extensión no filtra: decide el servidor con los ajustes del usuario).
export default defineEventHandler(async (event) => {
  const e = await escaneoPorId(Number(getRouterParam(event, 'id')))
  if (e.estado !== 'en_curso') return { estado: e.estado }
  const b = await readBody<{ items: ItemLeido[], total_portal?: number | null, paginas?: number | null, completo?: boolean, errores?: string[] }>(event)
  if (!Array.isArray(b.items)) throw createError({ statusCode: 400, statusMessage: 'Faltan items' })
  const r = await procesaListado(e, b.items, b)
  return { estado: 'en_curso', ...r }
})
