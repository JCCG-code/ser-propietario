// Habla con la extensión «Ser propietario — escáner» a través de su puente (extension/puente.js).
export function useExtension() {
  const version = useState<string | null>('ext-version', () => null)
  const comprobada = useState('ext-comprobada', () => false)

  function detecta() {
    version.value = document.documentElement.dataset.serExt ?? null
    comprobada.value = true
  }
  if (import.meta.client) onMounted(() => setTimeout(detecta, 300))

  function envia<T = { ok: boolean, motivo?: string }>(accion: string, datos: Record<string, unknown> = {}, ms = 15000): Promise<T> {
    return new Promise((ok, mal) => {
      const id = crypto.randomUUID()
      const fin = setTimeout(() => {
        window.removeEventListener('message', oye)
        mal(new Error('La extensión no responde. Recarga la página; si sigue igual, recarga la extensión en chrome://extensions.'))
      }, ms)
      function oye(ev: MessageEvent) {
        if (ev.source !== window || ev.data?.origen !== 'ser-ext' || ev.data.id !== id) return
        clearTimeout(fin)
        window.removeEventListener('message', oye)
        // «Extension context invalidated»: la extensión se recargó/actualizó y esta pestaña tiene el puente viejo
        if (ev.data.error) mal(new Error(/context invalidated/i.test(ev.data.error) ? 'La extensión se ha actualizado: recarga esta página (F5) y vuelve a intentarlo.' : ev.data.error))
        else ok(ev.data.respuesta as T)
      }
      window.addEventListener('message', oye)
      window.postMessage({ destino: 'ser-ext', id, accion, datos }, location.origin)
    })
  }

  return { version, comprobada, detecta, envia }
}
