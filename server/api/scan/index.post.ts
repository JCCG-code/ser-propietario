import { resolve } from 'node:path'

// Pide un escaneo: deja .claude/puente/peticion.json; tools/viviendas/escucha.sh lo detecta y despierta a Claude Code.
export default defineEventHandler(async (event) => {
  const ruta = resolve(RUTAS.puente, 'peticion.json')
  if (await leeJson(ruta)) throw createError({ statusCode: 409, statusMessage: 'Ya hay un escaneo pedido o en curso' })
  const escucha = await leeJson<{ latido: string }>(resolve(RUTAS.puente, 'escucha.json'))
  if (!escucha || Date.now() - new Date(escucha.latido).getTime() > 20_000) {
    throw createError({ statusCode: 503, statusMessage: 'No hay ninguna sesión de Claude Code escuchando' })
  }
  const body = await readBody<{ fuentes?: string[] }>(event).catch(() => ({ fuentes: undefined }))
  await escribeJson(ruta, { estado: 'pendiente', pedido: new Date().toISOString(), fuentes: body?.fuentes ?? null })
  return { ok: true }
})
