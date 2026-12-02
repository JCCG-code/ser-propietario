// Utilidades comunes de los extractores (se inyectan en la pestaña del portal antes del extractor).
window.__scan = window.__scan || { items: [], errores: [], paginas: 0, total: null }

// Alarmas que se detectan en el texto del anuncio. Clave corta → regex.
window.__ALARMAS = {
  no_hipotecable: /no\s+(es\s+)?hipotecable|no\s+susceptible\s+de\s+financiaci|sin\s+posibilidad\s+de\s+hipoteca|(solo|s[óo]lo|únicamente)\s+(al\s+)?contado|fondos\s+propios/i,
  rustica: /r[úu]stic|proindivis|parcelaci[óo]n|no\s+urbanizable|pendiente\s+de\s+inscripci/i,
  nuda_propiedad: /nuda\s+propiedad|usufructo/i,
  ocupada: /okupa|ocupad[oa]\s+(ilegal|sin\s+t[íi]tulo)|sin\s+posesi[óo]n|vivienda\s+ocupada/i,
  subasta: /subasta|cesi[óo]n\s+de\s+remate|\bNPL\b|venta\s+de\s+cr[ée]dito/i,
  alquilada: /alquilad[oa]\s+(actualmente|con)|con\s+inquilino|inquilinos?\s+(actual|dentro)/i,
  derecho_superficie: /derecho\s+de\s+superficie/i,
  vpo: /\bVPO\b|protecci[óo]n\s+oficial|precio\s+tasado/i
}
window.__PISTAS = {
  reformar: /para\s+reformar|a\s+reformar|necesita\s+reforma|para\s+actualizar|a\s+actualizar/i,
  reformado: /reformad[oa]|reforma\s+integral\s+(reciente|realizada)|a\s+estrenar/i,
  patio: /\bpatio\b/i,
  terraza: /terraza|azotea\s+privad/i,
  balcon: /balc[óo]n/i,
  garaje: /cochera|garaje|plaza\s+de\s+aparcamiento|parking/i,
  jardin: /jard[íi]n\s+privad|parcela\s+de\s+\d/i
}
window.__marcas = (texto) => {
  const out = []
  for (const [k, r] of Object.entries(window.__ALARMAS)) if (r.test(texto)) out.push(k)
  for (const [k, r] of Object.entries(window.__PISTAS)) if (r.test(texto)) out.push('+' + k)
  return out
}
window.__espera = ms => new Promise(r => setTimeout(r, ms))
window.__num = (s) => { const n = String(s ?? '').replace(/[^\d,]/g, '').replace(',', '.'); return n ? Number(n) : null }

// Devuelve un trozo de los resultados como texto JSON (para leerlo desde fuera por partes).
// Sin campos vacíos, para que ocupe lo mínimo.
window.__trozo = (i, n) => JSON.stringify(window.__scan.items.slice(i, i + n).map(x => Object.fromEntries(Object.entries(x).filter(([, v]) => v !== null && v !== '' && !(Array.isArray(v) && !v.length)))))
window.__estado = () => ({ fuente: window.__scan.fuente, paginas: window.__scan.paginas, items: window.__scan.items.length, total: window.__scan.total, errores: window.__scan.errores })

// Descarga todos los resultados como fichero JSON (requiere permiso del usuario para descargas).
window.__descarga = (nombre) => {
  const blob = new Blob([JSON.stringify({ fuente: window.__scan.fuente, fecha: new Date().toISOString(), total_portal: window.__scan.total, paginas: window.__scan.paginas, errores: window.__scan.errores, items: window.__scan.items })], { type: 'application/json' })
  const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = nombre; a.click()
  return nombre
}
