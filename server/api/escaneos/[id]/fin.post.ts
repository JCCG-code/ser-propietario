// Cierre de un escaneo por la extensión: ok, error, captcha o detenido.
export default defineEventHandler(async (event) => {
  const e = await escaneoPorId(Number(getRouterParam(event, 'id')))
  const b = await readBody<{ estado: string, errores?: string[] }>(event)
  const estado = ['ok', 'error', 'captcha', 'detenido'].includes(b.estado) ? b.estado : 'error'
  await cierraEscaneo(e, estado, (b.errores ?? []).map(String).slice(0, 20))
  return { ok: true }
})
