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

// Descarga todos los resultados como fichero JSON (requiere permiso del usuario para descargas).
window.__descarga = (nombre) => {
  const blob = new Blob([JSON.stringify({ fuente: window.__scan.fuente, fecha: new Date().toISOString(), total_portal: window.__scan.total, paginas: window.__scan.paginas, errores: window.__scan.errores, items: window.__scan.items })], { type: 'application/json' })
  const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = nombre; a.click()
  return nombre
}

// Lanza un extractor sin esperar (las llamadas largas cortan por tiempo). Consultar luego con __estado().
window.__lanza = (promesa) => {
  window.__scan.fin = false
  promesa.then(() => { window.__scan.fin = true }).catch((e) => { window.__scan.errores.push(String(e)); window.__scan.fin = true })
  return 'lanzado'
}
window.__estado = () => ({ fin: !!window.__scan.fin, paginas: window.__scan.paginas, items: window.__scan.items.length, total: window.__scan.total, errores: window.__scan.errores })

// PRESELECCIÓN EN EL NAVEGADOR (ahorra tokens). Requiere motor.js.
// Descarta (alarmas, <2 dorm., no vivienda, compra > máximo), puntúa con una versión aproximada del motor
// (misma fórmula que app/utils/viviendas.ts, con los pesos de serie) y deja en __scan.items solo:
//   - las `max` mejores que aún no se hayan enviado nunca, y
//   - las ya enviadas que han BAJADO de precio (aparte, no cuentan en `max`).
// Lo enviado se recuerda en el localStorage del portal (id → precio) al llamar a __confirma().
window.__selecciona = (fuente, max = 10, F = {}) => {
  const M = window.__MOTOR
  const P = M.pesos
  const T = P.dinero_tramos
  const D = P.extras_detalle
  const norm = s => (s || '').normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().trim()
  const vistos = JSON.parse(localStorage.getItem('ser-propietario:vistos:' + fuente) || '{}')
  const DESCARTA = ['no_hipotecable', 'rustica', 'nuda_propiedad', 'ocupada', 'subasta', 'alquilada', 'derecho_superficie']
  const REFORMA = { reformar: 650, actualizar: 250, buena: 80, reformado: 0, nueva: 0, desconocido: 150 }
  const lin = (v, a, va, b, vb) => va + (vb - va) * Math.min(1, Math.max(0, (v - a) / (b - a)))
  const todos = window.__scan.todos || window.__scan.items
  window.__scan.todos = todos
  const cuenta = { leidos: todos.length, descartadas: 0, fuera_de_filtros: 0, ya_enviadas: 0, nuevas_validas: 0, bajadas: 0 }
  const nuevas = []
  const bajadas = []
  for (const x of todos) {
    const m = x.marcas || []
    const tipo = x.tipo || ''
    const casa = /casa|chalet|house|adosad|pareado/i.test(tipo)
    const obra = !!x.obra_nueva
    const compra = !x.precio ? Infinity : obra ? x.precio * 1.112 + 2000 : x.precio * (x.precio <= 150000 ? 1.035 : 1.07) + 2000
    if (/garaje|parking|local|oficina|trastero|terreno|solar|nave/i.test(tipo) || (x.hab != null && x.hab < 2) || m.some(k => DESCARTA.includes(k)) || compra > T.maximo) {
      cuenta.descartadas++
      continue
    }
    const c = x.conservacion_cod
    const estado = obra ? 'nueva' : (c === 4 || m.includes('+reformar')) ? 'reformar' : (c === 8 || m.includes('+reformado')) ? 'reformado' : [1, 2, 3].includes(c) ? ((x.antiguedad_cod || 0) >= 7 ? 'actualizar' : 'buena') : 'desconocido'
    const total = compra + REFORMA[estado] * (x.m2 || 0)
    // Filtros del usuario (modal «Escanear»). Dato ausente = no descarta.
    const exterior = x.exterior === 1 || m.some(k => ['+terraza', '+patio', '+balcon', '+jardin'].includes(k)) || casa
    const accesible = x.ascensor === 1 || /bajo/i.test(x.planta || '') || casa
    if ((F.tipo === 'piso' && casa) || (F.tipo === 'casa' && !casa)
      || (F.m2_min && x.m2 != null && x.m2 < F.m2_min) || (F.banos_min > 1 && x.banos != null && x.banos < F.banos_min)
      || (F.coste_max_total && total > F.coste_max_total) || (F.exterior && !exterior) || (F.ascensor_o_bajo && !accesible)
      || (F.garaje && !(x.garaje || m.includes('+garaje'))) || (F.excluir_reformar && estado === 'reformar')) {
      cuenta.fuera_de_filtros++
      continue
    }
    // Zona: barrio más cercano si hay coordenadas (≤1,5 km); si no, por el nombre de zona del portal
    let z = null
    if (x.lat != null && x.lon != null) {
      let mejor = 2.25
      for (const b of M.barrios) {
        const d2 = ((b[1] - x.lat) * 111) ** 2 + ((b[2] - x.lon) * 88) ** 2
        if (d2 < mejor) { mejor = d2; z = [b[3], b[4]] }
      }
    }
    if (!z) {
      const zn = norm(x.zona)
      z = M.zonas[zn] || Object.entries(M.zonas).find(([k]) => k.length > 5 && zn.includes(k))?.[1] || null
    }
    const notaZona = z ? z[casa ? 1 : 0] : 50
    const notaDinero = total <= T.ideal ? 100 : total <= T.objetivo ? lin(total, T.ideal, 100, T.objetivo, 60) : lin(total, T.objetivo, 60, T.maximo, 0)
    const ext = exterior
    const gar = !!x.garaje || m.includes('+garaje')
    const acc = accesible
    const notaExtras = 100 * ((gar ? D.garaje : 0) + (ext ? D.exterior : 0) + (casa ? D.casa : 0) + (acc ? D.accesible : 0)) / (D.garaje + D.exterior + D.casa + D.accesible)
    const nota = Math.round((P.zona * notaZona + P.dinero * notaDinero + P.extras * notaExtras) / (P.zona + P.dinero + P.extras))
    const antes = vistos[x.id]
    if (antes == null) {
      cuenta.nuevas_validas++
      nuevas.push({ ...x, prenota: nota })
    } else if (x.precio < antes) {
      cuenta.bajadas++
      bajadas.push({ ...x, prenota: nota, precio_antes: antes })
    } else {
      cuenta.ya_enviadas++
    }
  }
  nuevas.sort((a, b) => b.prenota - a.prenota)
  window.__scan.items = [...nuevas.slice(0, max), ...bajadas]
  window.__scan.fuenteVistos = fuente
  return { ...cuenta, seleccionadas: window.__scan.items.length, quedan_sin_enviar: Math.max(0, nuevas.length - max) }
}
// Tras guardar el lote: recordar lo enviado para no repetirlo en el próximo escaneo.
window.__confirma = () => {
  const k = 'ser-propietario:vistos:' + window.__scan.fuenteVistos
  const v = JSON.parse(localStorage.getItem(k) || '{}')
  for (const x of window.__scan.items) v[x.id] = x.precio
  localStorage.setItem(k, JSON.stringify(v))
  return Object.keys(v).length + ' anuncios recordados'
}
