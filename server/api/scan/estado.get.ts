import { resolve } from 'node:path'

// Estado del puente: ¿hay una sesión de Claude Code escuchando? ¿hay un escaneo pedido o en curso?
export default defineEventHandler(async () => {
  const escucha = await leeJson<{ latido: string }>(resolve(RUTAS.puente, 'escucha.json'))
  const peticion = await leeJson<{ estado: string, pedido: string }>(resolve(RUTAS.puente, 'peticion.json'))
  const resultado = await leeJson<Record<string, unknown>>(resolve(RUTAS.puente, 'resultado.json'))
  const conectado = !!escucha && Date.now() - new Date(escucha.latido).getTime() < 20_000
  return { conectado, peticion, resultado, progreso: await progresos() }
})
