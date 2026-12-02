interface Fuentes {
  filtros: Partial<Filtros>
  fuentes: { id: string, nombre: string, activa: boolean, modo: string }[]
}

export default defineEventHandler(async () => {
  const f = await leeJson<Fuentes>(RUTAS.fuentes)
  if (!f) throw createError({ statusCode: 500, statusMessage: 'No se puede leer fuentes.json' })
  const filtros = Object.fromEntries(Object.keys(FILTROS_DEFECTO).map(k => [k, f.filtros[k as keyof Filtros] ?? FILTROS_DEFECTO[k as keyof Filtros]])) as unknown as Filtros
  return { filtros, defecto: FILTROS_DEFECTO, fuentes: f.fuentes.map(s => ({ id: s.id, nombre: s.nombre, activa: s.activa, modo: s.modo })) }
})
