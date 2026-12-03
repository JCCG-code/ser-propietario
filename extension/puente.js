// Puente entre la app (página de localhost) y el service worker de la extensión.
// La app envía window.postMessage({ destino: 'ser-ext', id, accion, datos }) y recibe
// window.postMessage({ origen: 'ser-ext', id, respuesta | error }). Solo acepta mensajes de la propia página.
(() => {
  const VERSION = chrome.runtime.getManifest().version
  document.documentElement.dataset.serExt = VERSION

  // Mientras la app está abierta, un puerto con latido mantiene vivo el service worker durante los escaneos.
  let puerto
  const conecta = () => {
    try {
      puerto = chrome.runtime.connect({ name: 'app' })
      puerto.onDisconnect.addListener(() => setTimeout(conecta, 1000))
    } catch {
      // La extensión se ha recargado: esta página ya no puede hablar con ella hasta recargarla.
    }
  }
  conecta()
  setInterval(() => {
    try {
      puerto?.postMessage({ latido: Date.now() })
    } catch { /* puerto cerrado: se reconecta solo */ }
  }, 20000)

  window.addEventListener('message', async (ev) => {
    if (ev.source !== window || ev.origin !== location.origin) return
    const m = ev.data
    if (!m || m.destino !== 'ser-ext' || typeof m.id !== 'string') return
    try {
      const respuesta = await chrome.runtime.sendMessage({ accion: m.accion, datos: { ...m.datos, api: location.origin } })
      window.postMessage({ origen: 'ser-ext', id: m.id, respuesta }, location.origin)
    } catch (e) {
      window.postMessage({ origen: 'ser-ext', id: m.id, error: String(e?.message ?? e) }, location.origin)
    }
  })
})()
