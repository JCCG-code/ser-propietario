// Saca un anuncio de su vivienda a una tarjeta propia (y no se vuelve a sugerir juntarlos).
export default defineEventHandler(async (event) => {
  const { clave } = await readBody<{ clave: string }>(event)
  if (typeof clave !== 'string') throw createError({ statusCode: 400, statusMessage: 'Falta el anuncio' })
  const u = await usuarioActual()
  return { ok: true, id: await separaAnuncio(u.id, clave) }
})
