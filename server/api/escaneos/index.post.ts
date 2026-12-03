// La extensión abre el escaneo de una web («Escanear» o el escaneo diario: auto). Devuelve los filtros del usuario (van en la URL del listado).
export default defineEventHandler(async (event) => {
  const b = await readBody<{ fuente: string, tanda: string, auto?: boolean }>(event)
  if (!WEBS.some(w => w.id === b.fuente)) throw createError({ statusCode: 400, statusMessage: `Web desconocida: ${b.fuente}` })
  if (!/^[0-9a-f-]{36}$/i.test(b.tanda ?? '')) throw createError({ statusCode: 400, statusMessage: 'Tanda no válida' })
  await marcaInterrumpidos()
  const u = await usuarioActual()
  const [e] = await useDb().insert(tablas.escaneo).values({ tanda: b.tanda, usuarioId: u.id, tipo: 'escaneo', fuente: b.fuente, auto: b.auto === true, progreso: { hecho: 0 } }).returning({ id: tablas.escaneo.id })
  return { id: e!.id, filtros: u.filtros }
})
