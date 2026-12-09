import { readFile } from 'node:fs/promises'

// Plano guardado en modelos/<slug>/plano.<ext> (ver planosLocales en server/utils/modelos.ts).
export default defineEventHandler(async (event) => {
  const f = ficheroPlano(getRouterParam(event, 'slug') ?? '')
  const datos = f && await readFile(f.ruta).catch(() => null)
  if (!f || !datos) throw createError({ statusCode: 404, statusMessage: 'Este modelo no tiene plano guardado' })
  setResponseHeader(event, 'content-type', f.tipo)
  setResponseHeader(event, 'content-disposition', 'inline')
  return datos
})
