import { desc, eq, sql } from 'drizzle-orm'

// Última tanda de escaneos (para la barra de progreso y el resumen en la app).
export default defineEventHandler(async () => {
  await marcaInterrumpidos()
  const db = useDb()
  const [ultima] = await db.select({ tanda: tablas.escaneo.tanda }).from(tablas.escaneo)
    .groupBy(tablas.escaneo.tanda).orderBy(desc(sql`min(${tablas.escaneo.inicio})`)).limit(1)
  if (!ultima) return null
  const filas = await db.select().from(tablas.escaneo).where(eq(tablas.escaneo.tanda, ultima.tanda)).orderBy(tablas.escaneo.id)
  return {
    tanda: ultima.tanda,
    tipo: filas[0]!.tipo,
    enCurso: filas.some(f => f.estado === 'en_curso'),
    inicio: filas[0]!.inicio,
    escaneos: filas.map(f => ({ id: f.id, fuente: f.fuente, estado: f.estado, progreso: f.progreso, resumen: f.resumen, errores: f.errores, totalPortal: f.totalPortal, leidos: f.leidos, fin: f.fin }))
  }
})
