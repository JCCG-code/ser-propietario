import { readFile } from 'node:fs/promises'
import { resolve } from 'node:path'

// Lee data/viviendas/anuncios.json en cada petición: tras un /scan-living la app lo ve sin reiniciar.
export default defineEventHandler(async () => {
  try {
    return JSON.parse(await readFile(resolve(process.cwd(), 'data/viviendas/anuncios.json'), 'utf-8'))
  } catch {
    return { resumen: null, anuncios: [] }
  }
})
