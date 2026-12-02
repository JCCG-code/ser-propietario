import { execFile } from 'node:child_process'
import { promisify } from 'node:util'

// Guarda los filtros y las fuentes activas en data/viviendas/fuentes.json (lo leen los agentes de /scan-living)
// y vuelve a pasar normaliza.py para aplicarlos a las viviendas ya guardadas.
export default defineEventHandler(async (event) => {
  const body = await readBody<{ filtros?: Record<string, unknown>, activas?: string[] }>(event)
  const f = await leeJson<{ filtros: Record<string, unknown>, fuentes: { id: string, activa: boolean }[] }>(RUTAS.fuentes)
  if (!f) throw createError({ statusCode: 500, statusMessage: 'No se puede leer fuentes.json' })
  if (body.filtros) f.filtros = { ...f.filtros, ...validaFiltros(body.filtros) }
  if (Array.isArray(body.activas)) {
    for (const s of f.fuentes) s.activa = body.activas.includes(s.id)
  }
  await escribeJson(RUTAS.fuentes, f)
  try {
    await promisify(execFile)('python', ['tools/viviendas/normaliza.py', 'data'], { cwd: process.cwd(), env: { ...process.env, PYTHONIOENCODING: 'utf-8' }, timeout: 60_000 })
  } catch (e) {
    return { ok: true, aviso: `Filtros guardados, pero no se pudieron aplicar a las viviendas: ${String(e).slice(0, 200)}` }
  }
  return { ok: true }
})
