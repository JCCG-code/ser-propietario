import { readFile } from 'node:fs/promises'
import { join } from 'node:path'

// Lo que exporta Blender para el visor de paseo (modelos/<slug>/web/, ver exporta_web.py).
const TIPOS: Record<string, string> = {
  'vivienda.glb': 'model/gltf-binary',
  'cielo.hdr': 'image/vnd.radiance',
  'visor.json': 'application/json'
}

export default defineEventHandler(async (event) => {
  const slug = getRouterParam(event, 'slug') ?? ''
  const fichero = getRouterParam(event, 'fichero') ?? ''
  const tipo = TIPOS[fichero]
  if (!tipo) throw createError({ statusCode: 404, statusMessage: 'Fichero no válido' })
  const datos = await readFile(join(carpetaModelo(slug), 'web', fichero)).catch(() => null)
  if (!datos) throw createError({ statusCode: 404, statusMessage: 'Este modelo aún no está exportado para la web' })
  setResponseHeader(event, 'content-type', tipo)
  setResponseHeader(event, 'cache-control', 'no-cache')
  return datos
})
