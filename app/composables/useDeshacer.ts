// Deshacer / rehacer (Ctrl+Z, Ctrl+Y o Ctrl+Mayús+Z; ⌘ en Mac) de las acciones del usuario sobre sus viviendas:
// juntar, separar, eliminar o sacar de la lista negra, marcas, anuncio principal y decisiones de sugerencias.
// Solo en esta pestaña y mientras está abierta (las 20 últimas).
export interface Accion {
  texto: string // «Juntadas 2 viviendas»
  deshacer: () => Promise<unknown>
  rehacer: () => Promise<unknown>
}

const MAX = 20
const atras = shallowRef<Accion[]>([])
const adelante = shallowRef<Accion[]>([])
let ocupado = false

export function useDeshacer() {
  const toast = useToast()

  // Registra una acción ya hecha y la anuncia con un botón «Deshacer»
  function hecho(a: Accion) {
    atras.value = [...atras.value, a].slice(-MAX)
    adelante.value = []
    toast.add({ title: a.texto, icon: 'i-lucide-check', actions: [{ label: 'Deshacer', icon: 'i-lucide-undo-2', color: 'neutral', variant: 'outline', onClick: () => void deshaz() }] })
  }

  async function mueve(de: typeof atras, a: typeof atras, que: 'deshacer' | 'rehacer') {
    const x = de.value.at(-1)
    if (!x || ocupado) {
      if (!x) toast.add({ title: que === 'deshacer' ? 'Nada que deshacer' : 'Nada que rehacer', icon: 'i-lucide-info', color: 'neutral' })
      return
    }
    ocupado = true
    try {
      await x[que]()
      de.value = de.value.slice(0, -1)
      a.value = [...a.value, x].slice(-MAX)
      await refreshNuxtData('viviendas')
      toast.add({ title: `${que === 'deshacer' ? 'Deshecho' : 'Rehecho'}: ${x.texto}`, icon: que === 'deshacer' ? 'i-lucide-undo-2' : 'i-lucide-redo-2', color: 'neutral' })
    } catch (e) {
      toast.add({ title: `No se pudo ${que}`, description: (e as Error).message, color: 'error', icon: 'i-lucide-circle-x' })
    } finally {
      ocupado = false
    }
  }
  const deshaz = () => mueve(atras, adelante, 'deshacer')
  const rehaz = () => mueve(adelante, atras, 'rehacer')

  return { hecho, deshaz, rehaz, atras, adelante }
}
