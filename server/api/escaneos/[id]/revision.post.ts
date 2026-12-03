// Resultado de abrir anuncios guardados uno a uno: vivo (con precio), retirado o «no se sabe».
export default defineEventHandler(async (event) => {
  const e = await escaneoPorId(Number(getRouterParam(event, 'id')))
  if (e.estado !== 'en_curso') return { estado: e.estado }
  const b = await readBody<{ resultados: ResultadoRevision[] }>(event)
  if (!Array.isArray(b.resultados)) throw createError({ statusCode: 400, statusMessage: 'Faltan resultados' })
  const validos = b.resultados.filter(x => typeof x?.clave === 'string' && ['vivo', 'retirado', 'desconocido'].includes(x.estado))
  return { estado: 'en_curso', ...(await procesaRevision(e, validos)) }
})
