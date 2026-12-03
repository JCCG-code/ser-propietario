// Deshacer (Ctrl+Z) de juntar, separar o confirmar una sugerencia: devuelve esas viviendas al estado anterior.
export default defineEventHandler(async (event) => {
  const { viviendas } = await readBody<{ viviendas: EstadoVivienda[] }>(event)
  if (!Array.isArray(viviendas) || !viviendas.every(v => Number.isInteger(v?.id) && Array.isArray(v.claves))) {
    throw createError({ statusCode: 400, statusMessage: 'Estado no válido' })
  }
  const u = await usuarioActual()
  await restauraViviendas(u.id, viviendas)
  return { ok: true }
})
