// Utilidades comunes de los lectores. Se cargan en la pestaña de la web (junto al lector), en el service worker
// (solo para los metadatos de cada lector) y en los tests (vitest + jsdom). No tocar el DOM al cargar.
globalThis.__lectores ??= {}

// Restos del sistema anterior (memoria «ya enviadas» en el localStorage de cada portal): se borran.
// Ahora la única memoria es la base de datos de la app.
try {
  for (const k of Object.keys(globalThis.localStorage ?? {})) if (k.startsWith('ser-propietario:')) globalThis.localStorage.removeItem(k)
} catch { /* sin localStorage (service worker, tests) */ }

globalThis.__comun = {
  // Alarmas que se detectan en el texto del anuncio (descartan la vivienda; ver shared/utils/valora.ts → DESCARTA)
  ALARMAS: {
    no_hipotecable: /no\s+(es\s+)?hipotecable|no\s+susceptible\s+de\s+financiaci|sin\s+posibilidad\s+de\s+hipoteca|(solo|s[óo]lo|únicamente)\s+(al\s+)?contado|fondos\s+propios/i,
    rustica: /r[úu]stic|proindivis|parcelaci[óo]n|no\s+urbanizable|pendiente\s+de\s+inscripci/i,
    nuda_propiedad: /nuda\s+propiedad|usufructo/i,
    ocupada: /okupa|ocupad[oa]\s+(ilegal|sin\s+t[íi]tulo)|sin\s+posesi[óo]n|vivienda\s+ocupada/i,
    subasta: /subasta|cesi[óo]n\s+de\s+remate|\bNPL\b|venta\s+de\s+cr[ée]dito/i,
    alquilada: /alquilad[oa]\s+(actualmente|con)|con\s+inquilino|inquilinos?\s+(actual|dentro)/i,
    derecho_superficie: /derecho\s+de\s+superficie/i,
    vpo: /\bVPO\b|protecci[óo]n\s+oficial|precio\s+tasado/i,
    cooperativa: /cooperativa/i
  },
  // Pistas (marcas con «+»)
  PISTAS: {
    reformar: /para\s+reformar|a\s+reformar|necesita\s+reforma|para\s+actualizar|a\s+actualizar/i,
    reformado: /reformad[oa]|reforma\s+integral\s+(reciente|realizada)|a\s+estrenar/i,
    patio: /\bpatio\b/i,
    terraza: /terraza/i,
    azotea: /azotea(?![^.]{0,30}comunitari)/i, // la comunitaria no es espacio propio
    balcon: /balc[óo]n/i,
    garaje: /cochera|garaje|plaza\s+de\s+aparcamiento|parking/i,
    jardin: /jard[íi]n\s+privad|parcela\s+de\s+\d/i,
    piscina: /piscina/i,
    trastero: /trastero/i
  },
  marcas(texto, sin = []) {
    const out = []
    for (const [k, r] of Object.entries(this.ALARMAS)) if (!sin.includes(k) && r.test(texto)) out.push(k)
    for (const [k, r] of Object.entries(this.PISTAS)) if (!sin.includes('+' + k) && r.test(texto)) out.push('+' + k)
    return out
  },
  num(s) {
    const n = String(s ?? '').replace(/[^\d,]/g, '').replace(',', '.')
    return n ? Number(n) : null
  },
  texto(el) {
    return (el?.textContent ?? '').replace(/\s+/g, ' ').trim()
  },
  html(s) {
    return new DOMParser().parseFromString(s, 'text/html')
  },
  // Páginas de bloqueo antibots: la extensión para y avisa; nunca intenta saltarlas.
  esCaptcha(html) {
    return /captcha-delivery|geo\.captcha|datadome|perimeterx|px-captcha|Pardon Our Interruption|cf-challenge|are you a robot|no eres un robot/i.test(html.slice(0, 20000))
  },
  // Descarga una página de la misma web (desde su pestaña: mismas cookies que si la abrieras tú).
  async descarga(url) {
    const r = await fetch(url, { credentials: 'include', redirect: 'follow' })
    const html = await r.text()
    return { status: r.status, urlFinal: r.url, html, captcha: this.esCaptcha(html) }
  }
}
