import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { join, resolve } from 'node:path'

// Modelos 3D en el repo: modelos/<slug>/ (planta.py, <slug>.blend y web/ con lo que pasea la app).
// Los genera Claude con «/generate-blender-model <clave del anuncio>» y los enlaza con el anuncio
// (columnas anuncio.modelo*). Ver modelos/README.md.
const DIR = resolve(process.cwd(), 'modelos')
const RE_SLUG = /^[a-z0-9]+(?:-[a-z0-9]+)*$/

/** Carpeta de un modelo; rechaza nombres que no sean «minúsculas-con-guiones» (nada de rutas ni carpetas internas). */
export function carpetaModelo(slug: string): string {
  if (!RE_SLUG.test(slug)) throw createError({ statusCode: 400, statusMessage: 'Nombre de modelo no válido' })
  return join(DIR, slug)
}

// Plano guardado a mano en modelos/<slug>/plano.<ext> (p. ej. cuando el enlace de la web está roto).
// Manda sobre el enlace del anuncio, que cada escaneo vuelve a escribir. El anuncio sale de origen.json.
export const TIPOS_PLANO: Record<string, string> = { pdf: 'application/pdf', jpg: 'image/jpeg', jpeg: 'image/jpeg', png: 'image/png', webp: 'image/webp' }

/** Fichero del plano de un modelo (o null si no lo tiene). */
export function ficheroPlano(slug: string): { ruta: string, tipo: string } | null {
  const carpeta = carpetaModelo(slug)
  for (const [ext, tipo] of Object.entries(TIPOS_PLANO)) {
    const ruta = join(carpeta, `plano.${ext}`)
    if (existsSync(ruta)) return { ruta, tipo }
  }
  return null
}

let cache: { hasta: number, mapa: Map<string, string> } | null = null
/** clave del anuncio → enlace de la app a su plano guardado. Se relee cada 10 s. */
export function planosLocales(): Map<string, string> {
  if (cache && cache.hasta > Date.now()) return cache.mapa
  const mapa = new Map<string, string>()
  const slugs = existsSync(DIR) ? readdirSync(DIR, { withFileTypes: true }).filter(d => d.isDirectory() && RE_SLUG.test(d.name)).map(d => d.name) : []
  for (const slug of slugs) {
    try {
      const { anuncio } = JSON.parse(readFileSync(join(DIR, slug, 'origen.json'), 'utf8')) as { anuncio?: string }
      if (anuncio && ficheroPlano(slug)) mapa.set(anuncio, `/api/modelos/${slug}/plano`)
    } catch { /* sin origen.json o ilegible: no hay plano local */ }
  }
  cache = { hasta: Date.now() + 10_000, mapa }
  return mapa
}
