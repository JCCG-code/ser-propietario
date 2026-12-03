import { mkdir, writeFile } from 'node:fs/promises'
import { resolve } from 'node:path'

// Solo en desarrollo: la extensión guarda una página real de una web como prueba de su lector
// (extension/lectores/__fixtures__/<web>-<nombre>.html). Ver extension/README.md.
export default defineEventHandler(async (event) => {
  if (!import.meta.dev) throw createError({ statusCode: 404 })
  const b = await readBody<{ web: string, nombre: string, html: string, meta?: Record<string, unknown> }>(event)
  if (!/^[a-z0-9]+$/.test(b.web ?? '') || !/^[a-z0-9-]+$/.test(b.nombre ?? '')) throw createError({ statusCode: 400, statusMessage: 'Nombre no válido' })
  const dir = resolve(process.cwd(), 'extension/lectores/__fixtures__')
  await mkdir(dir, { recursive: true })
  // Sin datos personales: la página se descargó con la sesión del usuario
  await writeFile(resolve(dir, `${b.web}-${b.nombre}.html`), limpiaPagina(b.html), 'utf-8')
  if (b.meta) await writeFile(resolve(dir, `${b.web}-${b.nombre}.json`), JSON.stringify(b.meta, null, 2), 'utf-8')
  return { ok: true }
})
