// Junta a mano varias viviendas en una (la primera): para anuncios del mismo piso que la app no supo emparejar.
export default defineEventHandler(async (event) => {
  const { ids } = await readBody<{ ids: number[] }>(event)
  if (!Array.isArray(ids) || ids.length < 2 || !ids.every(Number.isInteger)) throw createError({ statusCode: 400, statusMessage: 'Elige al menos dos viviendas' })
  const u = await usuarioActual()
  await juntaIds(u.id, [...new Set(ids)])
  return { ok: true, id: ids[0] }
})
