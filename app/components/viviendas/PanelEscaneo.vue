<script setup lang="ts">
// Botones «Buscar nuevas», «Revisar» y «Detener», y el progreso del escaneo en curso.
// El trabajo lo hace la extensión de Chrome; aquí solo se le pide y se sigue en la base de datos.
const props = defineProps<{
  seleccionadas: string[] // claves de anuncios de las viviendas marcadas
  visibles: string[] // claves de las que se ven con los filtros (sin retiradas)
  todas: string[] // todas las guardadas (incluidas retiradas)
}>()
const emit = defineEmits<{ terminado: [] }>()

interface Tanda {
  tanda: string
  tipo: 'nuevas' | 'revision'
  enCurso: boolean
  inicio: string
  escaneos: { id: number, fuente: string, estado: string, progreso: { hecho: number, total?: number | null, nota?: string } | null, resumen: Record<string, number> | null, errores: string[], totalPortal: number | null, leidos: number | null }[]
}

const toast = useToast()
const { yo } = useYo()
const { version, comprobada, detecta, envia } = useExtension()
const { data: tanda, refresh } = await useFetch<Tanda | null>('/api/escaneos/actual', { key: 'tanda', server: false })
const enCurso = computed(() => !!tanda.value?.enCurso)
const webs = computed(() => yo.value?.webs ?? [])
const lanzando = ref(false)

async function lanza(tipo: 'buscar' | 'revisar', claves?: string[]) {
  detecta()
  if (!version.value) {
    toast.add({ title: 'Falta la extensión', description: 'Instálala una vez: mira «Cómo instalar la extensión» en Ajustes.', color: 'warning', icon: 'i-lucide-puzzle' })
    return
  }
  if (!webs.value.length) {
    toast.add({ title: 'No hay webs elegidas', description: 'Elige en Ajustes qué webs quieres escanear.', color: 'warning', icon: 'i-lucide-globe' })
    return
  }
  if (tipo === 'revisar' && !claves?.length) return
  lanzando.value = true
  try {
    const r = await envia(tipo, { tanda: crypto.randomUUID(), webs: webs.value, claves })
    if (!r.ok) throw new Error(r.motivo)
    toast.add({ title: tipo === 'buscar' ? 'Buscando viviendas nuevas…' : `Revisando ${claves!.length} anuncios…`, description: 'La extensión trabaja en una pestaña en segundo plano: no la cierres.', icon: 'i-lucide-radar' })
    setTimeout(sondea, 1500)
  } catch (e) {
    toast.add({ title: 'No se pudo empezar', description: (e as Error).message, color: 'error', icon: 'i-lucide-circle-x' })
  } finally {
    lanzando.value = false
  }
}

const deteniendo = ref(false)
async function detener() {
  if (!tanda.value) return
  deteniendo.value = true
  try {
    await $fetch(`/api/tandas/${tanda.value.tanda}/detener`, { method: 'POST' })
    await envia('detener').catch(() => {}) // si la extensión no responde, verá la parada en su siguiente latido
    await refresh()
    toast.add({ title: 'Escaneo detenido', icon: 'i-lucide-circle-stop' })
  } finally {
    deteniendo.value = false
  }
}

const revisar = computed(() => [[
  { label: `Las marcadas (${props.seleccionadas.length})`, icon: 'i-lucide-square-check', disabled: !props.seleccionadas.length, onSelect: () => lanza('revisar', props.seleccionadas) },
  { label: `Las que se ven (${props.visibles.length})`, icon: 'i-lucide-filter', disabled: !props.visibles.length, onSelect: () => lanza('revisar', props.visibles) },
  { label: `Todas las guardadas (${props.todas.length})`, icon: 'i-lucide-list', disabled: !props.todas.length, onSelect: () => lanza('revisar', props.todas) }
]])

// Resumen de una tanda en una línea
const NOMBRES: Record<string, string> = { nuevas: 'nuevas', bajadas: 'bajadas', subidas: 'subidas', retiradas: 'retiradas', reaparecidas: 'reaparecidas', revisadas: 'revisadas', juntadas_por_fotos: 'juntadas por fotos iguales', no_se_sabe: 'sin respuesta clara' }
const resumen = computed(() => {
  const r: Record<string, number> = {}
  for (const e of tanda.value?.escaneos ?? []) for (const [k, v] of Object.entries(e.resumen ?? {})) r[k] = (r[k] ?? 0) + v
  return Object.entries(NOMBRES).filter(([k]) => r[k]).map(([k, n]) => `${r[k]} ${n}`).join(' · ') || 'sin cambios'
})
const colorEstado = (e: string) => TEXTO_COLOR[ESTADOS[e]?.color ?? 'neutral']
const ESTADOS: Record<string, { texto: string, color: 'success' | 'error' | 'warning' | 'neutral' | 'info' }> = {
  en_curso: { texto: 'leyendo…', color: 'info' },
  ok: { texto: 'hecho', color: 'success' },
  error: { texto: 'error', color: 'error' },
  captcha: { texto: 'captcha: resuélvelo en su pestaña', color: 'warning' },
  detenido: { texto: 'detenido', color: 'neutral' },
  interrumpido: { texto: 'interrumpido', color: 'warning' }
}

// Sondeo: cada 2 s con un escaneo en marcha, cada 30 s si no
let timer: ReturnType<typeof setTimeout> | undefined
let habia = false
let ultimaFirma = ''
async function sondea() {
  clearTimeout(timer)
  await refresh()
  if (habia && !enCurso.value) {
    emit('terminado')
    const t = tanda.value
    const mal = t?.escaneos.filter(e => e.estado !== 'ok') ?? []
    toast.add({
      title: t?.tipo === 'revision' ? 'Revisión terminada' : 'Búsqueda terminada',
      description: resumen.value + (mal.length ? ` · ${mal.map(e => `${NOMBRE_WEB[e.fuente]}: ${ESTADOS[e.estado]?.texto ?? e.estado}`).join(', ')}` : ''),
      color: mal.length ? 'warning' : 'success',
      icon: 'i-lucide-house-plus'
    })
  }
  // Mientras escanea, refresca la lista solo cuando cambia el resumen (nuevas guardadas, bajadas…)
  const firma = JSON.stringify(tanda.value?.escaneos.map(e => [e.id, e.resumen]) ?? [])
  if (enCurso.value && firma !== ultimaFirma) emit('terminado')
  ultimaFirma = firma
  habia = enCurso.value
  timer = setTimeout(sondea, enCurso.value ? 2000 : 30000)
}
onMounted(sondea)
onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
  <div class="flex flex-col items-end gap-2">
    <div class="flex flex-wrap justify-end gap-2">
      <template v-if="enCurso">
        <UButton
          label="Detener"
          icon="i-lucide-circle-stop"
          color="error"
          variant="subtle"
          :loading="deteniendo"
          @click="detener"
        />
      </template>
      <template v-else>
        <UDropdownMenu :items="revisar">
          <UButton
            label="Revisar"
            icon="i-lucide-refresh-cw"
            color="neutral"
            variant="subtle"
            trailing-icon="i-lucide-chevron-down"
            :disabled="lanzando"
          />
        </UDropdownMenu>
        <UButton
          label="Buscar nuevas"
          icon="i-lucide-radar"
          :loading="lanzando"
          @click="lanza('buscar')"
        />
      </template>
      <UTooltip :text="version ? `Extensión conectada (v${version})` : 'Extensión no detectada'">
        <UButton
          to="/ajustes#extension"
          icon="i-lucide-puzzle"
          color="neutral"
          variant="ghost"
          :aria-label="version ? 'Extensión conectada' : 'Extensión no detectada'"
        >
          <template #trailing>
            <span
              class="size-2 rounded-full"
              :class="version ? 'bg-success' : comprobada ? 'bg-error' : 'bg-muted'"
            />
          </template>
        </UButton>
      </UTooltip>
    </div>

    <div
      v-if="tanda && enCurso"
      class="w-72 space-y-2"
    >
      <div
        v-for="e in tanda.escaneos"
        :key="e.id"
      >
        <div class="flex justify-between text-xs">
          <span>{{ NOMBRE_WEB[e.fuente] ?? e.fuente }}</span>
          <span :class="colorEstado(e.estado)">{{ e.estado === 'en_curso' ? e.progreso?.nota ?? 'empezando…' : ESTADOS[e.estado]?.texto ?? e.estado }}</span>
        </div>
        <UProgress
          v-if="e.estado === 'en_curso'"
          :model-value="e.progreso?.total ? (100 * e.progreso.hecho) / e.progreso.total : null"
          size="sm"
        />
      </div>
    </div>
    <p
      v-else-if="tanda"
      class="text-xs text-muted text-right"
    >
      Último {{ tanda.tipo === 'revision' ? 'repaso' : 'escaneo' }}: {{ fechaHora(tanda.inicio) }} · {{ resumen }}
      <template
        v-for="e in tanda.escaneos.filter(x => x.estado !== 'ok')"
        :key="e.id"
      >
        · <span :class="colorEstado(e.estado)">{{ NOMBRE_WEB[e.fuente] }}: {{ ESTADOS[e.estado]?.texto ?? e.estado }}</span>
      </template>
    </p>
  </div>
</template>
