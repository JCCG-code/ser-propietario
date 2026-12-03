import { eq } from 'drizzle-orm'

// Progreso y latido de un escaneo. Responde con su estado: si ya no está «en_curso» (lo detuvo la app), la extensión para.
export default defineEventHandler(async (event) => {
  const e = await escaneoPorId(Number(getRouterParam(event, 'id')))
  const b = await readBody<{ progreso?: { hecho: number, total?: number | null, nota?: string } }>(event)
  if (e.estado === 'en_curso') {
    await useDb().update(tablas.escaneo).set({ latido: new Date(), ...(b.progreso ? { progreso: b.progreso } : {}) }).where(eq(tablas.escaneo.id, e.id))
  }
  return { estado: e.estado }
})
