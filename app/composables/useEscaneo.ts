// Estado del escaneo, compartido por toda la app (barra fija bajo la cabecera y botón «Escanear»).
// El escaneo lo hace la extensión de Chrome y su estado vive en la base de datos: recargar la app no lo para.
// Un solo sondeo para toda la app: lo arranca BarraEscaneo (montada en app.vue).

export interface EscaneoWeb {
  id: number
  fuente: string
  estado: string
  progreso: { hecho: number, total?: number | null, nota?: string } | null
  resumen: Record<string, number> | null
  errores: string[]
}
export interface Tanda {
  tanda: string
  enCurso: boolean
  inicio: string
  escaneos: EscaneoWeb[]
}

export const ESTADOS_ESCANEO: Record<string, { texto: string, color: 'success' | 'error' | 'warning' | 'neutral' | 'info' }> = {
  en_curso: { texto: 'leyendo…', color: 'info' },
  ok: { texto: 'hecho', color: 'success' },
  error: { texto: 'error', color: 'error' },
  captcha: { texto: 'captcha: resuélvelo en su pestaña', color: 'warning' },
  detenido: { texto: 'detenido', color: 'neutral' },
  interrumpido: { texto: 'interrumpido', color: 'warning' }
}

const NOMBRES: Record<string, string> = {
  nuevas: 'nuevas', bajadas: 'bajadas', subidas: 'subidas', retiradas: 'retiradas', reaparecidas: 'reaparecidas',
  juntadas_por_fotos: 'juntadas por fotos', fichas_completadas: 'fichas completadas', no_se_sabe: 'sin respuesta clara'
}

let timer: ReturnType<typeof setTimeout> | undefined
let habia = false
let ultimaFirma = ''

export function useEscaneo() {
  const tanda = useState<Tanda | null>('escaneo-tanda', () => null)
  const recienAcabado = useState('escaneo-recien', () => false)
  const lanzando = useState('escaneo-lanzando', () => false)
  const deteniendo = useState('escaneo-deteniendo', () => false)
  const toast = useToast()
  const { yo } = useYo()
  const { version, detecta, envia } = useExtension()

  const enCurso = computed(() => !!tanda.value?.enCurso)
  const webs = computed(() => yo.value?.webs ?? [])

  const resumen = computed(() => {
    const r: Record<string, number> = {}
    for (const e of tanda.value?.escaneos ?? []) for (const [k, v] of Object.entries(e.resumen ?? {})) r[k] = (r[k] ?? 0) + v
    return Object.entries(NOMBRES).filter(([k]) => r[k]).map(([k, n]) => `${r[k]} ${n}`).join(' · ') || 'sin cambios'
  })

  // Web en curso, su paso y el avance global (cada web pesa lo mismo)
  const actual = computed(() => tanda.value?.escaneos.find(e => e.estado === 'en_curso') ?? null)
  const totalWebs = computed(() => Math.max(webs.value.length, tanda.value?.escaneos.length ?? 0))
  const porcentaje = computed(() => {
    const t = tanda.value
    if (!t || !totalWebs.value) return null
    const hechas = t.escaneos.filter(e => e.estado !== 'en_curso').length
    const p = actual.value?.progreso
    const parcial = p?.total ? Math.min(1, p.hecho / p.total) : 0
    return Math.round(100 * (hechas + parcial) / totalWebs.value)
  })

  async function refresca() {
    try {
      tanda.value = await $fetch<Tanda | null>('/api/escaneos/actual')
    } catch { /* servidor reiniciándose: se reintenta en el siguiente sondeo */ }
  }

  async function sondea() {
    clearTimeout(timer)
    await refresca()
    if (habia && !enCurso.value) {
      const mal = tanda.value?.escaneos.filter(e => e.estado !== 'ok') ?? []
      toast.add({
        title: 'Escaneo terminado',
        description: resumen.value + (mal.length ? ` · ${mal.map(e => `${NOMBRE_WEB[e.fuente]}: ${ESTADOS_ESCANEO[e.estado]?.texto ?? e.estado}`).join(', ')}` : ''),
        color: mal.length ? 'warning' : 'success',
        icon: 'i-lucide-house-plus'
      })
      recienAcabado.value = true
      setTimeout(() => (recienAcabado.value = false), 6000)
      await refreshNuxtData('viviendas')
    }
    // Mientras escanea, refresca la lista solo cuando cambia el resumen (nuevas guardadas, bajadas…)
    const firma = JSON.stringify(tanda.value?.escaneos.map(e => [e.id, e.resumen]) ?? [])
    if (enCurso.value && firma !== ultimaFirma) await refreshNuxtData('viviendas')
    ultimaFirma = firma
    habia = enCurso.value
    timer = setTimeout(sondea, enCurso.value ? 2000 : 30000)
  }

  function arranca() {
    if (import.meta.client && !timer) void sondea()
  }
  function para() {
    clearTimeout(timer)
    timer = undefined
  }

  async function lanza() {
    detecta()
    if (!version.value) {
      toast.add({ title: 'Falta la extensión', description: 'Instálala una vez: mira «Extensión» en Ajustes.', color: 'warning', icon: 'i-lucide-puzzle' })
      return
    }
    if (!webs.value.length) {
      toast.add({ title: 'No hay webs elegidas', description: 'Elige en Ajustes qué webs escanear.', color: 'warning', icon: 'i-lucide-globe' })
      return
    }
    lanzando.value = true
    try {
      const r = await envia('escanear', { tanda: crypto.randomUUID(), webs: webs.value })
      if (!r.ok) throw new Error(r.motivo)
      setTimeout(sondea, 1500)
    } catch (e) {
      toast.add({ title: 'No se pudo empezar', description: (e as Error).message, color: 'error', icon: 'i-lucide-circle-x' })
    } finally {
      lanzando.value = false
    }
  }

  async function detener() {
    if (!tanda.value) return
    deteniendo.value = true
    try {
      await $fetch(`/api/tandas/${tanda.value.tanda}/detener`, { method: 'POST' })
      await envia('detener').catch(() => {}) // si la extensión no responde, verá la parada en su siguiente latido
      await sondea()
    } finally {
      deteniendo.value = false
    }
  }

  return { tanda, enCurso, recienAcabado, lanzando, deteniendo, resumen, actual, totalWebs, porcentaje, lanza, detener, arranca, para }
}
