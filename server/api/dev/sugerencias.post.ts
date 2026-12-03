import { eq } from 'drizzle-orm'

// Solo desarrollo: vuelve a buscar sugerencias (misma casa / piso de una promoción) entre todos los anuncios guardados,
// p. ej. tras cambiar la regla de buscaDuplicados. Las ya decididas no se repiten (único por usuario + pareja).
export default defineEventHandler(async () => {
  if (!import.meta.dev) throw createError({ statusCode: 404 })
  const claves = (await useDb().select({ clave: tablas.anuncio.clave }).from(tablas.anuncio)).map(x => x.clave)
  for (const u of await usuarios()) await buscaDuplicados(u.id, claves)
  const pendientes = await useDb().select().from(tablas.duplicado).where(eq(tablas.duplicado.estado, 'pendiente'))
  return pendientes.map(d => ({ tipo: d.tipo, a: d.a, b: d.b, motivo: d.motivo }))
})
