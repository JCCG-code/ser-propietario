// Guarda los filtros y las fuentes activas en data/viviendas/fuentes.json (lo leen los agentes de /scan-living).
export default defineEventHandler(async (event) => {
  const body = await readBody<{ filtros?: Record<string, unknown>, activas?: string[] }>(event)
  const f = await leeJson<{ filtros: Record<string, unknown>, fuentes: { id: string, activa: boolean }[] }>(RUTAS.fuentes)
  if (!f) throw createError({ statusCode: 500, statusMessage: 'No se puede leer fuentes.json' })
  const entero = (v: unknown, min: number, max: number) => {
    const n = Math.round(Number(v))
    if (!Number.isFinite(n) || n < min || n > max) throw createError({ statusCode: 400, statusMessage: `Valor fuera de rango (${min}–${max})` })
    return n
  }
  if (body.filtros) {
    f.filtros.precio_max_portal = entero(body.filtros.precio_max_portal, 50000, 400000)
    f.filtros.hab_min = entero(body.filtros.hab_min, 1, 4)
    f.filtros.max_por_escaneo = entero(body.filtros.max_por_escaneo, 1, 100)
  }
  if (Array.isArray(body.activas)) {
    for (const s of f.fuentes) s.activa = body.activas.includes(s.id)
  }
  await escribeJson(RUTAS.fuentes, f)
  return { ok: true }
})
