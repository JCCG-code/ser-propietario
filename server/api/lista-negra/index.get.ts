import { desc, eq } from 'drizzle-orm'

// Lista negra del usuario (Ajustes): anuncios eliminados, con lo justo para reconocerlos.
export default defineEventHandler(async () => {
  const u = await usuarioActual()
  const db = useDb()
  return db.select({
    clave: tablas.anuncio.clave, fuente: tablas.anuncio.fuente, titulo: tablas.anuncio.titulo, url: tablas.anuncio.url,
    img: tablas.anuncio.img, precio: tablas.anuncio.precio, m2: tablas.anuncio.m2, hab: tablas.anuncio.hab, fecha: tablas.listaNegra.fecha
  }).from(tablas.listaNegra).innerJoin(tablas.anuncio, eq(tablas.anuncio.clave, tablas.listaNegra.anuncioClave))
    .where(eq(tablas.listaNegra.usuarioId, u.id)).orderBy(desc(tablas.listaNegra.fecha))
})
