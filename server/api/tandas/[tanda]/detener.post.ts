import { and, eq } from 'drizzle-orm'

// «Detener» desde la app: marca como detenidos los escaneos en curso de la tanda.
// La extensión lo ve en su siguiente latido y para (además, la app le avisa directamente).
export default defineEventHandler(async (event) => {
  const tanda = getRouterParam(event, 'tanda')!
  const db = useDb()
  const abiertos = await db.select().from(tablas.escaneo).where(and(eq(tablas.escaneo.tanda, tanda), eq(tablas.escaneo.estado, 'en_curso')))
  for (const e of abiertos) await cierraEscaneo(e, 'detenido')
  return { detenidos: abiertos.length }
})
