// Motor común de la extensión: abre la web en una pestaña en segundo plano, ejecuta su lector página a página
// a ritmo humano (3–5 s entre páginas, una web detrás de otra) y envía lo leído a la API de la app.
// Un solo tipo de trabajo, «Escanear»: busca nuevas y comprueba las guardadas a la vez.
// Igual para todas las webs: lo propio de cada una está en lectores/<id>.js.
importScripts('lectores/comun.js', 'lectores/idealista.js', 'lectores/fotocasa.js', 'lectores/obranuevaencordoba.js')

const L = globalThis.__lectores
const PAUSA = () => 3000 + Math.random() * 2000
const espera = ms => new Promise(r => setTimeout(r, ms))

class Parar extends Error {
  constructor(estado, motivo) {
    super(motivo ?? estado)
    this.estado = estado
  }
}

// --- Estado (en storage.session: el service worker puede reiniciarse) ---
const estado = async () => (await chrome.storage.session.get({ trabajo: null, detener: false }))
const guarda = cambios => chrome.storage.session.set(cambios)

// Si el service worker se reinició a mitad de un escaneo, ese trabajo se perdió: limpiar (la app lo verá «interrumpido»).
chrome.runtime.onStartup.addListener(() => guarda({ trabajo: null, detener: false }))

// --- API de la app ---
async function api(base, metodo, ruta, cuerpo) {
  const r = await fetch(base + ruta, { method: metodo, headers: { 'content-type': 'application/json' }, body: cuerpo ? JSON.stringify(cuerpo) : undefined })
  if (!r.ok) throw new Error(`La app respondió ${r.status} a ${metodo} ${ruta}: ${(await r.text()).slice(0, 200)}`)
  return r.json()
}

// --- Huella de una foto (dHash de 64 bits en hexadecimal) ---
// Se reduce la foto a 9×8 en grises y cada bit dice si un píxel es más claro que su vecino de la derecha.
// La misma foto con otro tamaño o compresión da (casi) la misma huella. No se guarda la foto, solo esto.
async function huella(url) {
  const r = await fetch(url)
  if (!r.ok) throw new Error(`HTTP ${r.status}`)
  const bmp = await createImageBitmap(await r.blob())
  const lienzo = new OffscreenCanvas(9, 8)
  const ctx = lienzo.getContext('2d', { willReadFrequently: true })
  ctx.imageSmoothingQuality = 'high'
  ctx.drawImage(bmp, 0, 0, 9, 8)
  bmp.close()
  const p = ctx.getImageData(0, 0, 9, 8).data
  const gris = (x, y) => {
    const i = (y * 9 + x) * 4
    return p[i] * 0.299 + p[i + 1] * 0.587 + p[i + 2] * 0.114
  }
  let bits = 0n
  for (let y = 0; y < 8; y++) for (let x = 0; x < 8; x++) bits = (bits << 1n) | (gris(x, y) > gris(x + 1, y) ? 1n : 0n)
  return bits.toString(16).padStart(16, '0')
}

// Huellas de las fotos de varios anuncios, de 4 en 4 a la vez (las fotos vienen de los servidores de imágenes de la web)
async function huellas(pendientes, alAvanzar) {
  const out = []
  let i = 0
  const trabajador = async () => {
    while (i < pendientes.length) {
      const a = pendientes[i++]
      const hs = []
      for (const u of a.imgs) {
        try {
          hs.push(await huella(u))
        } catch { /* foto caída: se ignora */ }
      }
      out.push({ clave: a.clave, huellas: hs })
      await alAvanzar(out)
    }
  }
  await Promise.all([trabajador(), trabajador(), trabajador(), trabajador()])
  return out
}

// --- Pestañas ---
async function abrePestana(url, windowId) {
  const tab = await chrome.tabs.create({ url, active: false, ...(windowId ? { windowId } : {}) })
  await new Promise((ok, mal) => {
    const fin = setTimeout(() => {
      chrome.tabs.onUpdated.removeListener(oye)
      mal(new Error('La web no terminó de cargar en 60 s'))
    }, 60000)
    function oye(id, info) {
      if (id === tab.id && info.status === 'complete') {
        clearTimeout(fin)
        chrome.tabs.onUpdated.removeListener(oye)
        ok()
      }
    }
    chrome.tabs.onUpdated.addListener(oye)
  })
  return tab
}

async function enPestana(tabId, web, accion, args) {
  // El lector se carga en cada llamada: si la página se recargó (p. ej. tras un captcha), sigue funcionando.
  await chrome.scripting.executeScript({ target: { tabId }, files: ['lectores/comun.js', `lectores/${web}.js`] })
  const [r] = await chrome.scripting.executeScript({
    target: { tabId },
    func: async (w, a, x) => {
      try {
        return { ok: await globalThis.__lectores[w][a](...x) }
      } catch (e) {
        return { error: String(e?.message ?? e) }
      }
    },
    args: [web, accion, args]
  })
  if (r?.result?.error) throw new Error(r.result.error)
  return r?.result?.ok
}

async function muestraPestana(tabId) {
  const tab = await chrome.tabs.update(tabId, { active: true })
  await chrome.windows.update(tab.windowId, { focused: true })
}

async function cierraPestana(tabId) {
  try {
    await chrome.tabs.remove(tabId)
  } catch { /* ya estaba cerrada */ }
}

// --- Un escaneo («Escanear»), web a web ---
// 1. Lee el listado entero (con los filtros del usuario en la URL) y lo manda: el servidor guarda las nuevas que
//    pasan sus filtros y actualiza las guardadas que salen en él.
// 2. Calcula la huella de las fotos que aún no la tienen (fotos iguales = mismo piso).
// 3. Abre uno a uno los anuncios guardados que no han salido en el listado (solo si se leyó entero):
//    vivo (con su precio), retirado o «no se sabe».
async function corre(t) {
  const resumen = []
  for (const web of t.webs) {
    const lector = L[web]
    if (!lector) {
      resumen.push({ web, estado: 'error', motivo: 'Esta versión de la extensión no sabe leer esa web' })
      continue
    }
    if ((await estado()).detener) break
    const esc = await api(t.api, 'POST', '/api/escaneos', { fuente: web, tanda: t.tanda, auto: !!t.auto })
    await guarda({ trabajo: { ...t, web, escaneoId: esc.id } })
    let tabId
    const latido = async (hecho, total, nota) => {
      const r = await api(t.api, 'PATCH', `/api/escaneos/${esc.id}`, { progreso: { hecho, total, nota } })
      if (r.estado !== 'en_curso' || (await estado()).detener) throw new Parar('detenido', 'Detenido desde la app')
    }
    const captcha = () => new Parar('captcha', `Captcha en ${lector.nombre}: resuélvelo en la pestaña y vuelve a lanzar`)
    try {
      const tab = await abrePestana(lector.inicio(esc.filtros), t.ventana)
      tabId = tab.id
      await guarda({ trabajo: { ...t, web, escaneoId: esc.id, tabId } })

      // 1. Listado entero
      const items = []
      let memo = null
      let total = null
      let paginas = 0
      let completo = false
      const errores = []
      for (let n = 1; n <= 1000; n++) {
        const r = await enPestana(tabId, web, 'pagina', [n, esc.filtros, memo])
        if (r.captcha) throw captcha()
        if (r.error) {
          errores.push(r.error)
          break
        }
        if (r.aviso) errores.push(r.aviso)
        items.push(...r.items)
        memo = r.memo
        total = r.total ?? total
        paginas = n
        await latido(n, r.totalPaginas ?? null, `${items.length} anuncios leídos`)
        if (r.fin) {
          completo = true
          break
        }
        await espera(PAUSA())
      }
      const res = await api(t.api, 'POST', `/api/escaneos/${esc.id}/listado`, { items, total_portal: total, paginas, completo, errores })

      // 2. Fotos: huella de las de los anuncios guardados que aún no la tienen
      if (res.huellas?.length) {
        let enviadas = 0
        const lista = await huellas(res.huellas, async (hechas) => {
          if (hechas.length - enviadas >= 25) {
            const lote = hechas.slice(enviadas, enviadas + 25)
            enviadas += lote.length
            await api(t.api, 'POST', `/api/escaneos/${esc.id}/huellas`, { huellas: lote })
          }
          if (hechas.length % 10 === 0) await latido(hechas.length, res.huellas.length, `Comparando fotos: ${hechas.length} de ${res.huellas.length} anuncios`)
        })
        if (lista.length > enviadas) await api(t.api, 'POST', `/api/escaneos/${esc.id}/huellas`, { huellas: lista.slice(enviadas) })
      }

      // 3. Guardados que no han salido en el listado: abrirlos uno a uno
      const pendientes = res.objetivos ?? []
      let lote = []
      const envia = async () => {
        if (lote.length) await api(t.api, 'POST', `/api/escaneos/${esc.id}/revision`, { resultados: lote })
        lote = []
      }
      for (const [i, o] of pendientes.entries()) {
        await espera(PAUSA())
        const r = await enPestana(tabId, web, 'anuncio', [o])
        if (r.captcha) {
          await envia()
          throw captcha()
        }
        lote.push({ clave: o.clave, estado: r.estado, precio: r.precio ?? null, motivo: r.motivo, banos: r.banos, garaje: r.garaje, marcas: r.marcas, lat: r.lat, lon: r.lon })
        if (lote.length >= 10) await envia()
        await latido(i + 1, pendientes.length, `Abriendo fichas (siguen publicadas, baños, ubicación…): ${i + 1} de ${pendientes.length}`)
      }
      await envia()

      await api(t.api, 'POST', `/api/escaneos/${esc.id}/fin`, { estado: 'ok' })
      resumen.push({ web, estado: 'ok' })
      await cierraPestana(tabId)
    } catch (e) {
      const est = e instanceof Parar ? e.estado : 'error'
      await api(t.api, 'POST', `/api/escaneos/${esc.id}/fin`, { estado: est, errores: [e.message] }).catch(() => {})
      resumen.push({ web, estado: est, motivo: e.message })
      // Escaneo diario (sin nadie delante): sin enseñar nada; el captcha sale en el correo y se sigue con la siguiente web
      if (est === 'captcha' && tabId && !t.auto) await muestraPestana(tabId)
      else if (tabId) await cierraPestana(tabId)
      if (est === 'detenido' || (est === 'captcha' && !t.auto)) break // no seguir con las demás webs
    }
  }
  return resumen
}

// --- Escaneo diario automático ---
// Cada 15 min (y al arrancar Chrome) pregunta a la app si toca: hay hora puesta en Ajustes, ya ha pasado la hora de hoy
// y hoy no se ha hecho. Así, si el PC estaba apagado a esa hora, escanea al encenderlo. Sin notificaciones: las pestañas
// se abren en una ventana minimizada que se cierra al acabar; el resultado llega por correo (si hay algo).
const APP_POR_DEFECTO = 'http://localhost:3001'
const appBase = async () => (await chrome.storage.local.get({ app: APP_POR_DEFECTO })).app

chrome.alarms.create('escaneo-diario', { periodInMinutes: 15, delayInMinutes: 1 })
chrome.alarms.onAlarm.addListener((a) => {
  if (a.name === 'escaneo-diario') compruebaDiario().catch(e => console.warn('[escaneo diario]', e.message))
})

async function compruebaDiario() {
  if ((await estado()).trabajo) return // ya hay uno en marcha
  const base = await appBase()
  let d
  try {
    d = await api(base, 'GET', '/api/escaneo-diario')
  } catch {
    return // la app no está arrancada: se vuelve a mirar en 15 min
  }
  if (!d.hora || !d.webs?.length) return
  const ahora = new Date()
  const [h, m] = d.hora.split(':').map(Number)
  const hoyHora = new Date(ahora.getFullYear(), ahora.getMonth(), ahora.getDate(), h, m)
  if (ahora < hoyHora) return
  const hoy0 = new Date(ahora.getFullYear(), ahora.getMonth(), ahora.getDate())
  if (d.ultimo && new Date(d.ultimo) >= hoy0) return // hoy ya se hizo
  const ventana = await chrome.windows.create({ state: 'minimized', focused: false, url: 'about:blank' })
  const t = { tanda: crypto.randomUUID(), webs: d.webs, api: base, auto: true, ventana: ventana.id }
  await guarda({ trabajo: t, detener: false })
  // Sin la app abierta nadie mantiene vivo el service worker: una llamada a la API cada 20 s lo mantiene
  const vivo = setInterval(() => chrome.runtime.getPlatformInfo(), 20000)
  try {
    await corre(t)
  } finally {
    clearInterval(vivo)
    await guarda({ trabajo: null, detener: false })
    try {
      await chrome.windows.remove(ventana.id)
    } catch { /* ya cerrada */ }
  }
}

// --- Guardar una página real como prueba de un lector (solo desarrollo; ver README) ---
async function fixture({ api: base, web, nombre, url }) {
  const lector = L[web]
  if (!lector) throw new Error(`Web desconocida: ${web}`)
  const tab = await abrePestana(lector.origen + '/')
  try {
    const [r] = await chrome.scripting.executeScript({
      target: { tabId: tab.id },
      func: async (u) => {
        const x = await fetch(u, { credentials: 'include' })
        return { status: x.status, urlFinal: x.url, html: await x.text() }
      },
      args: [url]
    })
    await api(base, 'POST', '/api/dev/fixture', { web, nombre, html: r.result.html, meta: { url, status: r.result.status, urlFinal: r.result.urlFinal, fecha: new Date().toISOString() } })
    return { ok: true, status: r.result.status, bytes: r.result.html.length }
  } finally {
    await cierraPestana(tab.id)
  }
}

// --- Mensajes de la app (vía puente.js) ---
chrome.runtime.onConnect.addListener((puerto) => {
  puerto.onMessage.addListener(() => {}) // latido: mantiene vivo el service worker
})

chrome.runtime.onMessage.addListener((msg, _sender, responder) => {
  (async () => {
    const { accion, datos = {} } = msg ?? {}
    const st = await estado()
    if (accion === 'hola') {
      if (datos.api) await chrome.storage.local.set({ app: datos.api }) // dónde está la app (para el escaneo diario)
      return { version: chrome.runtime.getManifest().version, webs: Object.keys(L), ocupado: !!st.trabajo }
    }
    if (accion === 'detener') {
      await guarda({ detener: true })
      if (st.trabajo?.tabId) await cierraPestana(st.trabajo.tabId)
      return { ok: true }
    }
    if (accion === 'escanear') {
      if (st.trabajo) return { ok: false, motivo: 'Ya hay un escaneo en marcha' }
      const t = { tanda: datos.tanda, webs: datos.webs ?? [], api: datos.api }
      await guarda({ trabajo: t, detener: false })
      // Sin await: la app sigue el progreso en la base de datos
      corre(t).catch(e => console.error('[escáner]', e)).finally(() => guarda({ trabajo: null, detener: false }))
      return { ok: true }
    }
    if (accion === 'fixture') return fixture(datos)
    return { ok: false, motivo: `Acción desconocida: ${accion}` }
  })().then(responder, e => responder({ ok: false, motivo: String(e?.message ?? e) }))
  return true
})
