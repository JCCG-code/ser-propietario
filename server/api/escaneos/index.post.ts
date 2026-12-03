import { and, eq, inArray } from 'drizzle-orm'

// La extensión abre un escaneo de una web. Devuelve los filtros del usuario (para la URL del listado)
// y, si es una revisión, los anuncios guardados de esa web que hay que comprobar.
export default defineEventHandler(async (event) => {
  const b = await readBody<{ tipo: 'nuevas' | 'revision', fuente: string, tanda: string, claves?: string[] }>(event)
  if (b.tipo !== 'nuevas' && b.tipo !== 'revision') throw createError({ statusCode: 400, statusMessage: 'Tipo no válido' })
  if (!WEBS.some(w => w.id === b.fuente)) throw createError({ statusCode: 400, statusMessage: `Web desconocida: ${b.fuente}` })
  if (!/^[0-9a-f-]{36}$/i.test(b.tanda ?? '')) throw createError({ statusCode: 400, statusMessage: 'Tanda no válida' })
  await marcaInterrumpidos()
  const u = await usuarioActual()
  const db = useDb()
  let objetivos: { clave: string, id: string, url: string | null, precio: number | null }[] = []
  if (b.tipo === 'revision') {
    const filas = await db.select({ clave: tablas.anuncio.clave, id: tablas.anuncio.idPortal, url: tablas.anuncio.url, precio: tablas.anuncio.precio })
      .from(tablas.anuncio)
      .where(and(eq(tablas.anuncio.fuente, b.fuente), inArray(tablas.anuncio.clave, b.claves?.length ? b.claves : [''])))
    objetivos = filas
  }
  const [e] = await db.insert(tablas.escaneo).values({ tanda: b.tanda, usuarioId: u.id, tipo: b.tipo, fuente: b.fuente, progreso: { hecho: 0 } }).returning({ id: tablas.escaneo.id })
  return { id: e!.id, filtros: u.filtros, objetivos }
})
