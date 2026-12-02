<script setup lang="ts">
useSeoMeta({ title: 'Viviendas' })

const { viviendas, resumen, status, refresh, mias, marcar } = useViviendas()

type Vista = 'candidatas' | 'favoritas' | 'todas' | 'descartadas'
const vista = useState<Vista>('viv-vista', () => 'candidatas')
const tipo = useState<'todas' | 'piso' | 'casa'>('viv-tipo', () => 'todas')
const presupuesto = useState<'todo' | 'ok' | 'justo'>('viv-presu', () => 'todo')
// Criterios de orden: valor de cada vivienda y sentido por defecto. Sin dato → siempre al final.
const ORDENES = {
  nota: { label: 'Puntuación', icon: 'i-lucide-star', valor: (v: Valorada) => v.nota, dir: 'desc' },
  zona: { label: 'Nota de la zona', icon: 'i-lucide-map-pin', valor: (v: Valorada) => v.notaZona, dir: 'desc' },
  precio: { label: 'Precio del anuncio', icon: 'i-lucide-tag', valor: (v: Valorada) => v.precio, dir: 'asc' },
  coste: { label: 'Coste con todo', icon: 'i-lucide-wallet', valor: (v: Valorada) => v.coste.total, dir: 'asc' },
  eurm2: { label: 'Precio por m²', icon: 'i-lucide-ruler', valor: (v: Valorada) => (v.precio && v.m2 ? v.precio / v.m2 : null), dir: 'asc' },
  m2: { label: 'Superficie', icon: 'i-lucide-maximize', valor: (v: Valorada) => v.m2, dir: 'desc' },
  hab: { label: 'Dormitorios', icon: 'i-lucide-bed-double', valor: (v: Valorada) => v.hab, dir: 'desc' },
  nuevas: { label: 'Fecha (vista por primera vez)', icon: 'i-lucide-calendar', valor: (v: Valorada) => new Date(v.primera_vez).getTime(), dir: 'desc' }
} as const
type Orden = keyof typeof ORDENES
const orden = useState<Orden>('viv-orden', () => 'nota')
const sentido = useState<'asc' | 'desc'>('viv-sentido', () => 'desc')
const itemsOrden = Object.entries(ORDENES).map(([value, o]) => ({ value, label: o.label, icon: o.icon }))
function cambiaOrden(o: Orden) {
  orden.value = o
  sentido.value = ORDENES[o].dir
}
if (import.meta.client) {
  onMounted(() => {
    const g = JSON.parse(localStorage.getItem('ser-propietario:orden') || 'null')
    if (g?.orden in ORDENES) {
      orden.value = g.orden
      sentido.value = g.sentido === 'asc' ? 'asc' : 'desc'
    }
    watch([orden, sentido], () => localStorage.setItem('ser-propietario:orden', JSON.stringify({ orden: orden.value, sentido: sentido.value })))
  })
}
const soloExterior = useState('viv-ext', () => false)
const soloGaraje = useState('viv-gar', () => false)
const busca = useState('viv-busca', () => '')

const vistas = computed(() => [
  { label: 'Candidatas', value: 'candidatas', icon: 'i-lucide-sparkles' },
  { label: 'Me interesan', value: 'favoritas', icon: 'i-lucide-heart' },
  { label: 'Todas', value: 'todas', icon: 'i-lucide-list' },
  { label: 'Descartadas', value: 'descartadas', icon: 'i-lucide-circle-x' }
])

const normal = (s: string) => s.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()

const filtradas = computed(() => {
  const q = normal(busca.value.trim())
  const lista = viviendas.value.filter((v) => {
    const mia = mias.value[v.clave]?.estado
    const fuera = v.triaje === 'descartada' || v.estado_anuncio === 'retirado' || mia === 'descartada'
    if (vista.value === 'candidatas' && fuera) return false
    if (vista.value === 'favoritas' && mia !== 'favorita' && mia !== 'visitada') return false
    if (vista.value === 'descartadas' && !fuera) return false
    if (tipo.value !== 'todas' && v.categoria !== tipo.value) return false
    if (presupuesto.value === 'ok' && v.coste.nivel !== 'ok') return false
    if (presupuesto.value === 'justo' && v.coste.nivel === 'fuera') return false
    if (soloExterior.value && !v.tieneExterior) return false
    if (soloGaraje.value && !v.tieneGaraje) return false
    if (q && !normal([v.titulo, v.barrio, v.zona_portal, v.calle, ...v.barrios_posibles].filter(Boolean).join(' ')).includes(q)) return false
    return true
  })
  const valor = ORDENES[orden.value].valor
  const signo = sentido.value === 'asc' ? 1 : -1
  return lista.sort((a, b) => {
    const x = valor(a)
    const y = valor(b)
    if (x == null || y == null) return x == null ? (y == null ? b.nota - a.nota : 1) : -1
    return signo * (x - y) || b.nota - a.nota
  })
})

watch([vista, tipo, presupuesto, orden, sentido, soloExterior, soloGaraje, busca], () => {
  cuantas.value = BLOQUE
})
const visibles = computed(() => filtradas.value.slice(0, cuantas.value))

// Scroll infinito: se muestran BLOQUE más cada vez que el final de la lista se acerca a la pantalla.
const BLOQUE = 24
const cuantas = ref(BLOQUE)
const fin = useTemplateRef<HTMLElement>('fin')
let observador: IntersectionObserver | undefined
onMounted(() => {
  observador = new IntersectionObserver((e) => {
    if (e[0]?.isIntersecting && cuantas.value < filtradas.value.length) cuantas.value += BLOQUE
  }, { rootMargin: '600px' })
  watch(fin, (el, antes) => {
    if (antes) observador?.unobserve(antes)
    if (el) observador?.observe(el)
  }, { immediate: true })
})
onBeforeUnmount(() => observador?.disconnect())

const fuentesTexto = computed(() => Object.entries(resumen.value?.fuentes ?? {})
  .map(([f, d]) => `${FUENTES[f] ?? f}: ${num(d.leidos)}${d.total_portal ? ` de ${num(d.total_portal)}` : ''}`).join(' · '))
</script>

<template>
  <UContainer class="py-8">
    <UPageHeader
      title="Viviendas"
      description="Cada opción con su nota: zona (motor de barrios), dinero (coste con impuestos y reforma frente a 220.000 €) y extras (cochera, exterior). Las mejores se analizan a fondo con la guía de calidad."
    >
      <template #links>
        <ViviendasModalScan @terminado="refresh()" />
      </template>
    </UPageHeader>

    <UEmpty
      v-if="status !== 'pending' && !viviendas.length"
      class="py-16"
      icon="i-lucide-house-plus"
      title="Aún no hay viviendas"
      description="Pulsa «Escanear» (con /scan-living escucha activo en Claude Code) para rastrear idealista, fotocasa y obra nueva."
      :actions="[{ label: 'Ver el motor', to: '/motor', icon: 'i-lucide-settings-2', color: 'neutral', variant: 'subtle' }]"
    />

    <template v-else>
      <p
        v-if="resumen"
        class="mt-4 text-xs text-muted"
      >
        Último rastreo: {{ new Date(resumen.actualizado).toLocaleString('es-ES', { dateStyle: 'medium', timeStyle: 'short' }) }} · {{ fuentesTexto }}
      </p>

      <div class="mt-4 flex flex-col gap-3">
        <UTabs
          v-model="vista"
          :items="vistas"
          :content="false"
          variant="link"
        />
        <div class="flex flex-wrap items-center gap-2">
          <UInput
            v-model="busca"
            icon="i-lucide-search"
            placeholder="Barrio o calle…"
            class="w-52"
          />
          <USelect
            v-model="tipo"
            :items="[{ label: 'Pisos y casas', value: 'todas' }, { label: 'Solo pisos', value: 'piso' }, { label: 'Solo casas', value: 'casa' }]"
            class="w-36"
          />
          <USelect
            v-model="presupuesto"
            :items="[{ label: 'Cualquier coste', value: 'todo' }, { label: 'Hasta 220.000 €', value: 'ok' }, { label: 'Hasta 240.000 €', value: 'justo' }]"
            class="w-40"
          />
          <UFieldGroup>
            <USelect
              :model-value="orden"
              :items="itemsOrden"
              :icon="ORDENES[orden].icon"
              class="w-56"
              aria-label="Ordenar por"
              @update:model-value="v => cambiaOrden(v as Orden)"
            />
            <UTooltip :text="sentido === 'asc' ? 'De menor a mayor' : 'De mayor a menor'">
              <UButton
                :icon="sentido === 'asc' ? 'i-lucide-arrow-up-narrow-wide' : 'i-lucide-arrow-down-wide-narrow'"
                color="neutral"
                variant="outline"
                :aria-label="sentido === 'asc' ? 'Orden ascendente' : 'Orden descendente'"
                @click="sentido = sentido === 'asc' ? 'desc' : 'asc'"
              />
            </UTooltip>
          </UFieldGroup>
          <USwitch
            v-model="soloExterior"
            label="Con exterior"
          />
          <USwitch
            v-model="soloGaraje"
            label="Con cochera"
          />
          <span class="ml-auto text-sm text-muted">{{ num(filtradas.length) }} viviendas</span>
        </div>
      </div>

      <div
        v-if="visibles.length"
        class="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4"
      >
        <ViviendasTarjeta
          v-for="v in visibles"
          :key="v.clave"
          :v="v"
          :mia="mias[v.clave]"
          @marcar="c => marcar(v.clave, c)"
        />
      </div>
      <UEmpty
        v-else
        class="py-12"
        icon="i-lucide-filter-x"
        title="Nada con estos filtros"
      />

      <div
        ref="fin"
        class="h-px"
      />
      <p
        v-if="filtradas.length > BLOQUE && visibles.length >= filtradas.length"
        class="mt-6 text-center text-sm text-muted"
      >
        Fin de la lista
      </p>
    </template>
  </UContainer>
</template>
