import { and, desc, eq } from 'drizzle-orm'

// Para la extensión (alarma de Chrome): si hay escaneo diario, a qué hora, qué webs y cuándo fue el último automático.
// La extensión decide: si ya es la hora y hoy aún no se ha hecho, lo lanza (también al encender el PC más tarde).
export default defineEventHandler(async () => {
  const u = await usuarioActual()
  const [ultimo] = await useDb().select({ inicio: tablas.escaneo.inicio }).from(tablas.escaneo)
    .where(and(eq(tablas.escaneo.usuarioId, u.id), eq(tablas.escaneo.auto, true))).orderBy(desc(tablas.escaneo.inicio)).limit(1)
  return { hora: u.escaneoDiario, webs: u.webs, ultimo: ultimo?.inicio ? new Date(ultimo.inicio).toISOString() : null }
})
