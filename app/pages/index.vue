<script setup lang="ts">
import type { OrdenLista } from '~/composables/useFiltrosLista'

useSeoMeta({ title: 'Viviendas' })

const { viviendas, status, marcar, juntar, eliminar } = useViviendas()
// Ya se cargó la lista al menos una vez: las recargas en segundo plano (durante un escaneo) no cambian lo que se ve
const cargada = ref(false)
watch(status, (s) => {
  if (s === 'success' || s === 'error') cargada.value = true
}, { immediate: true })
const { yo } = useYo()

// Filtros de la lista en la URL (useFiltrosLista): sobreviven a recargas y funcionan con atrás/adelante
const { vista, tipo, coste: presupuesto, exterior: soloExterior, cochera: soloGaraje, cambios: conCambios, duplicados: soloDuplicados, busca, nota: notaRango, notaFiltrada, orden, sentido, ordena, activos, limpia } = useFiltrosLista()
// Criterios de orden: valor de cada vivienda y sentido por defecto. Sin dato → siempre al final.
const ORDENES: Record<OrdenLista, { label: string, icon: string, valor: (v: Valorada) => number | null }> = {
  nota: { label: 'Puntuación', icon: 'i-lucide-star', valor: v => v.nota },
  zona: { label: 'Nota de la zona', icon: 'i-lucide-map-pin', valor: v => v.notaZona },
  precio: { label: 'Precio del anuncio', icon: 'i-lucide-tag', valor: v => v.precio },
  coste: { label: 'Coste con todo', icon: 'i-lucide-wallet', valor: v => v.coste.total },
  eurm2: { label: 'Precio por m²', icon: 'i-lucide-ruler', valor: v => (v.precio && v.m2 ? v.precio / v.m2 : null) },
  m2: { label: 'Superficie', icon: 'i-lucide-maximize', valor: v => v.m2 },
  hab: { label: 'Dormitorios', icon: 'i-lucide-bed-double', valor: v => v.hab },
  nuevas: { label: 'Más recientes', icon: 'i-lucide-calendar', valor: v => new Date(v.primera_vez).getTime() }
}
const itemsOrden = Object.entries(ORDENES).map(([value, o]) => ({ value, label: o.label, icon: o.icon }))
const seleccion = ref(new Set<number>())
const { tanda } = useEscaneo()

// Una vivienda está «fuera» si la descartas tú, la han retirado o ya no cumple tus filtros de búsqueda
const fuera = (v: ViviendaValorada) => v.principal.triaje === 'descartada' || v.retirada || v.marca === 'descartada'
const meInteresa = (v: ViviendaValorada) => v.marca === 'favorita' || v.marca === 'visitada'
const vistas = computed(() => [
  { label: 'Todas', value: 'todas', icon: 'i-lucide-list', badge: { label: num(viviendas.value.filter(v => !fuera(v)).length), color: 'neutral' as const, variant: 'subtle' as const } },
  { label: 'Me interesan', value: 'me-interesan', icon: 'i-lucide-heart', badge: { label: num(viviendas.value.filter(meInteresa).length), color: 'neutral' as const, variant: 'subtle' as const } },
  { label: 'Descartadas', value: 'descartadas', icon: 'i-lucide-circle-x', badge: { label: num(viviendas.value.filter(fuera).length), color: 'neutral' as const, variant: 'subtle' as const } }
])

const normal = (s: string) => s.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()

const filtradas = computed(() => {
  const q = normal(busca.value.trim())
  const lista = viviendas.value.filter((v) => {
    if (soloDuplicados.value) return v.duplicados.length > 0
    const p = v.principal
    if (vista.value === 'todas' && fuera(v)) return false
    if (vista.value === 'me-interesan' && !meInteresa(v)) return false
    if (vista.value === 'descartadas' && !fuera(v)) return false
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
  await eliminar(viviendas.value.filter(v => seleccion.value.has(v.id)).flatMap(v => v.anuncios.map(a => a.clave)))
  seleccion.value = new Set()
}
const vacio = computed(() => {
  if (busca.value || activos.value || tipo.value !== 'todas' || presupuesto.value !== 'todo') return { icon: 'i-lucide-filter-x', title: 'Nada con estos filtros', description: 'Prueba a quitar alguno.' }
  if (vista.value === 'me-interesan') return { icon: 'i-lucide-heart', title: 'Aún no te interesa ninguna', description: 'Pulsa el corazón de una tarjeta para tenerla aquí.' }
  if (vista.value === 'descartadas') return { icon: 'i-lucide-circle-x', title: 'Ninguna descartada' }
  return { icon: 'i-lucide-house', title: 'No hay viviendas' }
})
// Chips de los filtros activos que no están a la vista (los del botón «Filtros»)
const chips = computed(() => [
  soloExterior.value && { label: 'Con exterior', quita: () => (soloExterior.value = false) },
  soloGaraje.value && { label: 'Con cochera', quita: () => (soloGaraje.value = false) },
  conCambios.value && { label: 'Con cambios o avisos', quita: () => (conCambios.value = false) },
  notaFiltrada.value && { label: `Puntuación ${notaRango.value[0]}–${notaRango.value[1]}`, quita: () => (notaRango.value = [0, 100]) }
].filter(Boolean) as { label: string, quita: () => void }[])
const hayFiltros = computed(() => chips.value.length > 0 || !!busca.value || tipo.value !== 'todas' || presupuesto.value !== 'todo')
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
    <UPageHeader title="Viviendas">
      <template #description>
        <span class="inline-flex flex-wrap items-center gap-x-2">
          <span>{{ num(viviendas.filter(v => !fuera(v)).length) }} viviendas</span>
          <template v-if="tanda">
            <span aria-hidden="true">·</span>
            <span>último escaneo {{ cuando(tanda.inicio) }}</span>
          </template>
          <UPopover mode="hover">
            <UButton
              icon="i-lucide-info"
              size="xs"
              color="neutral"
              variant="link"
              aria-label="Cómo se calcula la puntuación"
            />
            <template #content>
              <div class="max-w-xs space-y-1 p-3 text-sm">
                <p class="font-medium">
                  Cómo se calcula la puntuación
                </p>
                <p class="text-muted">
                  Zona (motor de barrios), dinero (coste con impuestos y reforma frente a tu presupuesto de {{ euros(yo?.presupuesto.objetivo ?? 0) }}) y extras (cochera, exterior). Los pesos se ajustan en Motor.
                </p>
              </div>
            </template>
          </UPopover>
        </span>
      </template>
      <template #links>
        <ViviendasPanelEscaneo />
      </template>
    </UPageHeader>

    <UEmpty
      v-if="cargada && !viviendas.length"
      class="py-16"
      icon="i-lucide-house-plus"
      title="Aún no hay viviendas"
      description="Pulsa «Escanear» para traer las que cumplen tus filtros de búsqueda."
      :actions="[{ label: 'Filtros de búsqueda', to: '/ajustes', icon: 'i-lucide-sliders-horizontal', color: 'neutral', variant: 'subtle' }]"
    />

    <div
      v-else-if="!cargada"
      class="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4"
      aria-busy="true"
    >
      <div
        v-for="n in 8"
        :key="n"
        class="space-y-3 rounded-lg border border-default p-3"
      >
        <USkeleton class="aspect-[4/3] w-full" />
        <USkeleton class="h-5 w-1/2" />
        <USkeleton class="h-4 w-3/4" />
        <USkeleton class="h-10 w-full" />
      </div>
    </div>

    <template v-else>
      <UAlert
        v-if="soloDuplicados"
        class="mt-4"
        color="warning"
        variant="subtle"
        icon="i-lucide-copy"
        :title="pendientes ? `${pendientes} ${pendientes === 1 ? 'posible repetida' : 'posibles repetidas'}: ábrelas y decide` : 'No queda ninguna por revisar'"
        :actions="[{ label: 'Volver a la lista', color: 'warning', variant: 'soft', icon: 'i-lucide-arrow-left', onClick: () => { soloDuplicados = false } }]"
      />
      <UAlert
        v-else-if="pendientes"
        class="mt-4"
        color="warning"
        variant="subtle"
        icon="i-lucide-copy"
        :title="`${pendientes} ${pendientes === 1 ? 'posible repetida' : 'posibles repetidas'}`"
        :actions="[{ label: 'Revisar', color: 'warning', variant: 'soft', onClick: () => { soloDuplicados = true } }]"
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
            aria-label="Buscar por barrio o calle"
            class="w-full sm:w-52"
          />
          <USelect
            v-model="tipo"
            :items="[{ label: 'Pisos y casas', value: 'todas' }, { label: 'Solo pisos', value: 'piso' }, { label: 'Solo casas', value: 'casa' }]"
            aria-label="Tipo de vivienda"
            class="w-36"
          />
          <USelect
            v-model="presupuesto"
            :items="presupuestoItems"
            aria-label="Coste con todo"
            class="w-40"
          />
          <UFieldGroup>
            <USelect
              :model-value="orden"
              :items="itemsOrden"
              :icon="ORDENES[orden].icon"
              class="w-48"
              aria-label="Ordenar por"
              @update:model-value="v => ordena(v as OrdenLista)"
            />
            <UTooltip :text="sentido === 'asc' ? 'De menor a mayor' : 'De mayor a menor'">
              <UButton
                :icon="sentido === 'asc' ? 'i-lucide-arrow-up-narrow-wide' : 'i-lucide-arrow-down-wide-narrow'"
                color="neutral"
                variant="outline"
                :aria-label="sentido === 'asc' ? 'Orden ascendente' : 'Orden descendente'"
                @click="ordena(orden, sentido === 'asc' ? 'desc' : 'asc')"
              />
            </UTooltip>
          </UFieldGroup>
          <UPopover :content="{ align: 'start' }">
            <UButton
              :label="activos ? `Filtros (${activos})` : 'Filtros'"
              icon="i-lucide-sliders-horizontal"
              :color="activos ? 'primary' : 'neutral'"
              :variant="activos ? 'soft' : 'outline'"
            />
            <template #content>
              <div class="w-72 space-y-4 p-4">
                <USwitch
                  v-model="soloExterior"
                  label="Con exterior"
                  description="Terraza, balcón, patio o casa"
                />
                <USwitch
                  v-model="soloGaraje"
                  label="Con cochera"
                />
                <USwitch
                  v-model="conCambios"
                  label="Con cambios o avisos"
                  :description="conCambiosN ? `${conCambiosN} con bajadas, subidas o retiradas` : undefined"
                />
                <div class="space-y-2">
                  <div class="flex items-center justify-between text-sm">
                    <span class="font-medium">Puntuación</span>
                    <span class="tabular-nums text-muted">{{ notaRango[0] }}–{{ notaRango[1] }}</span>
                  </div>
                  <USlider
                    v-model="notaRango"
                    :min="0"
                    :max="100"
                    :step="5"
                    :min-steps-between-thumbs="1"
                    size="sm"
                    aria-label="Rango de puntuación"
                  />
                </div>
              </div>
            </template>
          </UPopover>
          <span class="ml-auto text-sm text-muted tabular-nums">{{ num(filtradas.length) }} {{ filtradas.length === 1 ? 'vivienda' : 'viviendas' }}</span>
        </div>

        <div
          v-if="hayFiltros"
          class="flex flex-wrap items-center gap-2"
        >
          <UBadge
            v-for="c in chips"
            :key="c.label"
            color="primary"
            variant="subtle"
            class="gap-1 pr-1"
          >
            {{ c.label }}
            <UButton
              icon="i-lucide-x"
              size="xs"
              color="primary"
              variant="link"
              class="p-0"
              :aria-label="`Quitar ${c.label}`"
              @click="c.quita()"
            />
          </UBadge>
          <UButton
            label="Limpiar filtros"
            size="xs"
            color="neutral"
            variant="link"
            @click="limpia()"
          />
        </div>

        <div
          v-if="seleccion.size"
          class="flex flex-wrap items-center gap-2 rounded-md bg-elevated px-3 py-2 text-sm"
        >
          <span class="font-medium">{{ seleccion.size }} {{ seleccion.size === 1 ? 'seleccionada' : 'seleccionadas' }}</span>
          <UTooltip text="Son la misma casa: juntar sus anuncios en una sola tarjeta">
            <UButton
              label="Juntar"
              icon="i-lucide-merge"
              size="xs"
              color="neutral"
              variant="outline"
              :disabled="seleccion.size < 2"
              @click="juntaSeleccion"
            />
          </UTooltip>
          <UTooltip text="A tu lista negra: no las verás más (se pueden sacar en Ajustes)">
            <UButton
              label="Eliminar"
              icon="i-lucide-trash-2"
              size="xs"
              color="error"
              variant="outline"
              @click="eliminaSeleccion"
            />
          </UTooltip>
          <UButton
            label="Cancelar"
            size="xs"
            color="neutral"
            variant="link"
            class="ml-auto"
            @click="seleccion = new Set()"
          />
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
        v-bind="vacio"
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
