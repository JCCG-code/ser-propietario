import { readFile, writeFile, readdir, rename } from 'node:fs/promises'
import { resolve } from 'node:path'

// Puente web ↔ Claude Code por ficheros (ver tools/viviendas/escucha.sh y la skill /scan-living).
export const RUTAS = {
  fuentes: resolve(process.cwd(), 'data/viviendas/fuentes.json'),
  puente: resolve(process.cwd(), '.claude/puente'),
  progreso: resolve(process.cwd(), '.claude/progreso')
}

export async function leeJson<T>(ruta: string): Promise<T | null> {
  try {
    return JSON.parse(await readFile(ruta, 'utf-8')) as T
  } catch {
    return null
  }
}

// Escritura atómica: los agentes nunca leen un fichero a medias.
export async function escribeJson(ruta: string, dato: unknown) {
  await writeFile(`${ruta}.tmp`, JSON.stringify(dato, null, 2), 'utf-8')
  await rename(`${ruta}.tmp`, ruta)
}

export async function progresos() {
  try {
    const fs = (await readdir(RUTAS.progreso)).filter(f => f.startsWith('scan-') && f.endsWith('.json'))
    const out = await Promise.all(fs.map(f => leeJson<{ label: string, done: number, total?: number, note?: string }>(resolve(RUTAS.progreso, f))))
    return out.filter(x => !!x)
  } catch {
    return []
  }
}
