import { asc, inArray } from 'drizzle-orm'

// Cola de modelos 3D (en_cola/generando, ver scripts/modelo.mjs): la ficha la consulta cada pocos segundos
// para enseñar en qué va. Ligera a propósito: no relee las viviendas.
export default defineEventHandler(async () => {
  const a = tablas.anuncio
  const filas = await useDb().select({ clave: a.clave, estado: a.modeloEstado, motivo: a.modeloMotivo, paso: a.modeloPaso, fecha: a.modeloFecha, latido: a.modeloLatido })
    .from(a).where(inArray(a.modeloEstado, ['en_cola', 'generando'])).orderBy(asc(a.modeloFecha))
  const vivas = filas.map(f => ({ ...f, parado: modeloParado(f.estado, f.latido) }))
  const generando = vivas.find(f => f.estado === 'generando' && !f.parado)
  let delante = generando ? 1 : 0
  return vivas.map(f => ({
    clave: f.clave,
    estado: f.estado as 'en_cola' | 'generando',
    motivo: f.motivo,
    paso: f.paso,
    parado: f.parado,
    // en_cola: cuántos van antes (el que genera + los que esperan desde antes)
    delante: f.estado === 'en_cola' && !f.parado ? delante++ : 0
  }))
})
