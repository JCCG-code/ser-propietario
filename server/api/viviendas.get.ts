// Viviendas del usuario actual (anuncios agrupados), duplicados pendientes, análisis y cambios del último escaneo.
export default defineEventHandler(async () => listaViviendas((await usuarioActual()).id))
