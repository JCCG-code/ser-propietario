<script setup lang="ts">
useSeoMeta({ title: 'Viviendas' })

const { viviendas, status, refresh, marcar, juntar, eliminar } = useViviendas()
// Ya se cargó la lista al menos una vez: las recargas en segundo plano (durante un escaneo) no cambian lo que se ve
const cargada = ref(false)
watch(status, (s) => {
  if (s === 'success' || s === 'error') cargada.value = true
}, { immediate: true })
const { yo } = useYo()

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
// Rango de puntuación (como el de precios de una tienda): p. ej. solo de 80 a 100
const notaRango = useState<number[]>('viv-nota', () => [0, 100])
const notaFiltrada = computed(() => notaRango.value[0]! > 0 || notaRango.value[1]! < 100)
const busca = useState('viv-busca', () => '')
const conCambios = useState('viv-cambios', () => false)
// «Ver» del aviso de duplicados: la lista muestra solo las viviendas con algo por confirmar
const soloDuplicados = useState('viv-duplicados', () => false)
const seleccion = ref(new Set<number>())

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
    if (soloDuplicados.value) return v.duplicados.length > 0
    const p = v.principal
    const fuera = p.triaje === 'descartada' || v.retirada || v.marca === 'descartada'
    if (vista.value === 'candidatas' && fuera) return false
    if (vista.value === 'favoritas' && v.marca !== 'favorita' && v.marca !== 'visitada') return false
    if (vista.value === 'descartadas' && !fuera) return false
    if (tipo.value !== 'todas' && p.categoria !== tipo.value) return false
    if (presupuesto.value === 'ok' && p.nivel !== 'ok') return false
    if (presupuesto.value === 'justo' && p.nivel === 'fuera') return false
    if (soloExterior.value && !tieneExterior(p)) return false
    if (soloGaraje.value && !tieneGaraje(p)) return false
    if (p.nota < notaRango.value[0]! || p.nota > notaRango.value[1]!) return false
    if (conCambios.value && !v.cambios.length && !v.duplicados.length) return false
    if (q && !normal(v.anuncios.flatMap(a => [a.titulo, a.barrio, a.zona_portal, a.calle, ...a.barrios_posibles]).filter(Boolean).join(' ')).includes(q)) return false
    return true
  })
  const valor = ORDENES[orden.value].valor
  const signo = sentido.value === 'asc' ? 1 : -1
  return lista.sort((va, vb) => {
    const a = va.principal
    const b = vb.principal
    const x = valor(a)
    const y = valor(b)
    if (x == null || y == null) return x == null ? (y == null ? b.nota - a.nota : 1) : -1
    return signo * (x - y) || b.nota - a.nota
  })
})

watch([vista, tipo, presupuesto, orden, sentido, soloExterior, soloGaraje, conCambios, busca, soloDuplicados, notaRango], () => {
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

// Claves de anuncios para «Revisar»: las retiradas solo entran si se marcan o se elige «todas»
const claves = (vs: ViviendaValorada[], conRetiradas: boolean) => vs.flatMap(v => v.anuncios.filter(a => conRetiradas || a.estado_anuncio === 'activo').map(a => a.clave))
const clavesSeleccion = computed(() => claves(viviendas.value.filter(v => seleccion.value.has(v.id)), true))
const clavesVisibles = computed(() => claves(filtradas.value, false))
const clavesTodas = computed(() => claves(viviendas.value, true))
function selecciona(id: number, si: boolean) {
  const s = new Set(seleccion.value)
  if (si) s.add(id)
  else s.delete(id)
  seleccion.value = s
}
async function juntaSeleccion() {
  // La que se queda es la de mejor nota entre las elegidas
  const ids = viviendas.value.filter(v => seleccion.value.has(v.id)).sort((a, b) => b.principal.nota - a.principal.nota).map(v => v.id)
  await juntar(ids)
  seleccion.value = new Set()
}
async function eliminaSeleccion() {
  await eliminar(claves(viviendas.value.filter(v => seleccion.value.has(v.id)), true))
  seleccion.value = new Set()
}
const pendientes = computed(() => viviendas.value.filter(v => v.duplicados.length).length)
const conCambiosN = computed(() => viviendas.value.filter(v => v.cambios.length).length)
const presupuestoItems = computed(() => [
  { label: 'Cualquier coste', value: 'todo' },
  { label: `Hasta ${euros(yo.value?.presupuesto.objetivo ?? 0)}`, value: 'ok' },
  { label: `Hasta ${euros(yo.value?.presupuesto.maximo ?? 0)}`, value: 'justo' }
])
</script>

<template>
  <UContainer class="py-8">
    <UPageHeader
      title="Viviendas"
      :description="`Cada opción con su nota: zona (motor de barrios), dinero (coste con impuestos y reforma frente a tu presupuesto de ${euros(yo?.presupuesto.objetivo ?? 0)}) y extras (cochera, exterior). Las mejores se analizan a fondo con la guía de calidad.`"
    >
      <template #links>
        <ViviendasPanelEscaneo
          :seleccionadas="clavesSeleccion"
          :visibles="clavesVisibles"
          :todas="clavesTodas"
          @terminado="refresh()"
        />
      </template>
    </UPageHeader>

    <UEmpty
      v-if="cargada && !viviendas.length"
      class="py-16"
      icon="i-lucide-house-plus"
      title="Aún no hay viviendas"
      description="Pulsa «Buscar nuevas»: la extensión de Chrome lee las webs que tengas elegidas en Ajustes y guarda todas las que pasan tus filtros."
      :actions="[{ label: 'Ajustes', to: '/ajustes', icon: 'i-lucide-sliders-horizontal', color: 'neutral', variant: 'subtle' }]"
    />

    <template v-else-if="viviendas.length">
      <UAlert
        v-if="soloDuplicados"
        class="mt-4"
        color="warning"
        variant="subtle"
        icon="i-lucide-copy"
        :title="pendientes ? `Solo las ${pendientes} viviendas con algo por confirmar` : 'Ya no queda nada por confirmar'"
        description="Abre cada una y di si es la misma casa que el otro anuncio (se juntan en una tarjeta) o no (no se vuelve a preguntar). Para juntar varias a la vez, márcalas y pulsa «Juntar»."
        :actions="[{ label: 'Ver todas', color: 'warning', variant: 'soft', icon: 'i-lucide-list', onClick: () => { soloDuplicados = false } }]"
      />
      <UAlert
        v-else-if="pendientes"
        class="mt-4"
        color="warning"
        variant="subtle"
        icon="i-lucide-copy"
        :title="`${pendientes} ${pendientes === 1 ? 'vivienda puede estar repetida' : 'viviendas pueden estar repetidas'}`"
        description="Puede ser la misma casa anunciada dos veces (en dos webs o en la misma)."
        :actions="[{ label: 'Ver solo esas', color: 'warning', variant: 'soft', onClick: () => { soloDuplicados = true } }]"
      />

      <div
        v-if="!soloDuplicados"
        class="mt-4 flex flex-col gap-3"
      >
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
            :items="presupuestoItems"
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
          <USwitch
            v-model="conCambios"
            :label="`Con cambios o avisos${conCambiosN ? ` (${conCambiosN})` : ''}`"
          />
          <div class="flex items-center gap-2">
            <span
              class="text-sm whitespace-nowrap"
              :class="notaFiltrada ? 'text-primary font-medium' : 'text-muted'"
            >Puntuación {{ notaRango[0] }}–{{ notaRango[1] }}</span>
            <USlider
              v-model="notaRango"
              :min="0"
              :max="100"
              :step="5"
              :min-steps-between-thumbs="1"
              size="sm"
              class="w-36"
            />
            <UButton
              v-if="notaFiltrada"
              icon="i-lucide-x"
              size="xs"
              color="neutral"
              variant="ghost"
              aria-label="Quitar el rango de puntuación"
              @click="notaRango = [0, 100]"
            />
          </div>
          <template v-if="seleccion.size">
            <UButton
              :label="`Juntar (${seleccion.size})`"
              icon="i-lucide-merge"
              size="xs"
              color="warning"
              variant="soft"
              :disabled="seleccion.size < 2"
              title="Son la misma casa: juntar sus anuncios en una sola tarjeta"
              @click="juntaSeleccion"
            />
            <UButton
              :label="`Eliminar (${seleccion.size})`"
              icon="i-lucide-trash-2"
              size="xs"
              color="error"
              variant="soft"
              title="A tu lista negra: no las verás más (se pueden sacar en Ajustes)"
              @click="eliminaSeleccion"
            />
            <UButton
              :label="`Quitar selección (${seleccion.size})`"
              size="xs"
              color="neutral"
              variant="link"
              @click="seleccion = new Set()"
            />
          </template>
          <span class="ml-auto text-sm text-muted">{{ num(filtradas.length) }} viviendas</span>
        </div>
      </div>

      <div
        v-if="visibles.length"
        class="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4"
      >
        <ViviendasTarjeta
          v-for="v in visibles"
          :key="v.id"
          :v="v"
          :seleccionada="seleccion.has(v.id)"
          @marcar="m => marcar(v.id, { marca: m })"
          @selecciona="si => selecciona(v.id, si)"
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
