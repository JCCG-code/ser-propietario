interface Fuentes {
  filtros: { precio_max_portal: number, hab_min: number, max_por_escaneo: number }
  fuentes: { id: string, nombre: string, activa: boolean, modo: string }[]
}

export default defineEventHandler(async () => {
  const f = await leeJson<Fuentes>(RUTAS.fuentes)
  if (!f) throw createError({ statusCode: 500, statusMessage: 'No se puede leer fuentes.json' })
  return {
    filtros: { precio_max_portal: f.filtros.precio_max_portal, hab_min: f.filtros.hab_min, max_por_escaneo: f.filtros.max_por_escaneo },
    fuentes: f.fuentes.map(s => ({ id: s.id, nombre: s.nombre, activa: s.activa, modo: s.modo }))
  }
})
