import { desc, sql } from 'drizzle-orm'

// Solo desarrollo: vista previa (HTML) del correo de una tanda, sin enviarlo. ?tanda=<uuid>; sin él, la última.
export default defineEventHandler(async (event) => {
  if (!import.meta.dev) throw createError({ statusCode: 404 })
  let tanda = getQuery(event).tanda as string | undefined
  if (!tanda) {
    const [t] = await useDb().select({ tanda: tablas.escaneo.tanda }).from(tablas.escaneo)
      .groupBy(tablas.escaneo.tanda).orderBy(desc(sql`min(${tablas.escaneo.inicio})`)).limit(1)
    tanda = t?.tanda
  }
  const r = tanda ? await resumenTanda(tanda) : null
  if (!r) throw createError({ statusCode: 404, statusMessage: 'No hay tanda' })
  setHeader(event, 'content-type', 'text/html; charset=utf-8')
  return `<!-- ${r.asunto} · hayAlgo=${r.hayAlgo} -->\n<h3>${r.asunto}</h3>${r.html}`
})
