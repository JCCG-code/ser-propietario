// Huellas de las fotos que calcula la extensión tras el listado. Fotos iguales en segunda mano = mismo piso (se juntan solos).
export default defineEventHandler(async (event) => {
  const e = await escaneoPorId(Number(getRouterParam(event, 'id')))
  if (e.estado !== 'en_curso') return { estado: e.estado }
  const b = await readBody<{ huellas: { clave: string, huellas: string[] }[] }>(event)
  if (!Array.isArray(b.huellas)) throw createError({ statusCode: 400, statusMessage: 'Faltan huellas' })
  const validas = b.huellas.filter(h => typeof h?.clave === 'string' && Array.isArray(h.huellas) && h.huellas.every(x => /^[0-9a-f]{16}$/.test(x)))
  return { estado: 'en_curso', ...(await procesaHuellas(e, validas)) }
})
