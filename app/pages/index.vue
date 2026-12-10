<script setup lang="ts">
import type { EstadoLista, OrdenBarrios, OrdenLista } from '~/composables/useFiltrosLista'

useSeoMeta({ title: 'Viviendas' })

const { viviendas, status, marcar, juntar, eliminar } = useViviendas()
// Ya se cargó la lista al menos una vez: las recargas en segundo plano (durante un escaneo) no cambian lo que se ve
const cargada = ref(false)
watch(status, (s) => {
  if (s === 'success' || s === 'error') cargada.value = true
}, { immediate: true })
const { yo } = useYo()

// Filtros de la lista en la URL (useFiltrosLista): sobreviven a recargas y funcionan con atrás/adelante
const { vista, tipo, coste: presupuesto, exterior: soloExterior, cochera: soloGaraje, cambios: conCambios, duplicados: soloDuplicados, revisarExterior, hab: habMin, m2: m2Min, estado: estadoLista, busca, nota: notaRango, notaFiltrada, orden, sentido, ordena, ordenBarrios, sentidoBarrios, ordenaBarrios, activos, limpia } = useFiltrosLista()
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
  { label: 'Por barrios', value: 'barrios', icon: 'i-lucide-map-pin', badge: { label: num(new Set(viviendas.value.filter(v => !fuera(v)).map(v => barrioDe(v) ?? '')).size), color: 'neutral' as const, variant: 'subtle' as const } },
  { label: 'Me interesan', value: 'me-interesan', icon: 'i-lucide-heart', badge: { label: num(viviendas.value.filter(meInteresa).length), color: 'neutral' as const, variant: 'subtle' as const } },
  { label: 'Analizadas', value: 'analizadas', icon: 'i-lucide-clipboard-check', badge: { label: num(viviendas.value.filter(v => v.analisis).length), color: 'neutral' as const, variant: 'subtle' as const } },
  { label: 'Descartadas', value: 'descartadas', icon: 'i-lucide-circle-x', badge: { label: num(viviendas.value.filter(fuera).length), color: 'neutral' as const, variant: 'subtle' as const } }
])

// Filtros de la vivienda (lista): dormitorios, superficie, estado de conservación y análisis a fondo
const ESTADO_LISTA: Record<Exclude<EstadoLista, 'todos'>, { label: string, es: (p: Valorada) => boolean }> = {
  nueva: { label: 'Obra nueva', es: p => p.obra_nueva || p.estado === 'nueva' },
  reformado: { label: 'A estrenar o reformado', es: p => !p.obra_nueva && p.estado === 'reformado' },
  buena: { label: 'Buen estado', es: p => !p.obra_nueva && p.estado === 'buena' },
  reformar: { label: 'Para reformar o actualizar', es: p => !p.obra_nueva && (p.estado === 'reformar' || p.estado === 'actualizar') }
}
const presupuestoItems = computed(() => [
  { label: 'Cualquier coste', value: 'todo' },
  { label: `Hasta ${euros(yo.value?.presupuesto.objetivo ?? 0)} (tu objetivo)`, value: 'ok' },
  { label: `Hasta ${euros(yo.value?.presupuesto.maximo ?? 0)} (tu máximo)`, value: 'justo' },
  ...(yo.value?.presupuesto.conAval ? [{ label: `Hasta ${euros(yo.value.presupuesto.conAval)} (máximo con aval)`, value: 'aval' }] : [])
])
const itemsHab = [{ label: 'Cualquiera', value: 'todas' }, { label: '3 o más', value: '3' }, { label: '4 o más', value: '4' }]
const itemsM2 = [0, 90, 100, 120, 150].map(n => ({ label: n ? `Desde ${n} m²` : 'Cualquiera', value: n }))
const itemsEstado = [{ label: 'Cualquiera', value: 'todos' }, ...Object.entries(ESTADO_LISTA).map(([value, e]) => ({ label: e.label, value }))]

const normal = (s: string) => s.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()

const filtradas = computed(() => {
  const q = normal(busca.value.trim())
  const lista = viviendas.value.filter((v) => {
    if (soloDuplicados.value) return v.duplicados.length > 0
    const p = v.principal
    if ((vista.value === 'todas' || vista.value === 'barrios') && fuera(v)) return false
    if (vista.value === 'me-interesan' && !meInteresa(v)) return false
    if (vista.value === 'analizadas' && !v.analisis) return false // todas las analizadas, también las descartadas
    if (vista.value === 'descartadas' && !fuera(v)) return false
    if (tipo.value !== 'todas' && p.categoria !== tipo.value) return false
    if (soloExterior.value && v.exteriorEstado !== 'si') return false
    if (revisarExterior.value && v.exteriorEstado !== 'revisar') return false
    if (presupuesto.value === 'ok' && p.nivel !== 'ok') return false
    if (presupuesto.value === 'justo' && (p.nivel === 'fuera' || p.nivel === 'aval')) return false
    if (presupuesto.value === 'aval' && p.nivel === 'fuera') return false
    // Dato ausente no descarta (como en los filtros de Ajustes)
    if (habMin.value !== 'todas' && p.hab != null && p.hab < Number(habMin.value)) return false
    if (m2Min.value && p.m2 != null && p.m2 < m2Min.value) return false
    if (estadoLista.value !== 'todos' && !ESTADO_LISTA[estadoLista.value].es(p)) return false
    if (soloGaraje.value && !v.conGaraje) return false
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

watch([vista, tipo, presupuesto, orden, sentido, soloExterior, soloGaraje, conCambios, busca, soloDuplicados, notaRango, revisarExterior, habMin, m2Min, estadoLista], () => {
  cuantas.value = BLOQUE
})
const visibles = computed(() => filtradas.value.slice(0, cuantas.value))

// Vista «Por barrios»: las mismas viviendas (con los mismos filtros y orden), agrupadas por barrio en un acordeón.
// Grupo = el barrio identificado (o el único posible). Si el portal solo da una zona que abarca varios barrios
// (idealista sin coordenadas), el grupo es esa zona, con la media de sus barrios como nota (la misma que da la tarjeta).
// Sin ningún barrio del motor (pedanías y urbanizaciones fuera del ranking: «Zona ?») → «Sin barrio exacto», al final.
const { barrios: barriosMotor, pesos } = useBarrios()
const SIN_BARRIO = '—'
function grupoDe(v: ViviendaValorada): { clave: string, posibles: string[] } {
  const p = v.principal
  const b = p.barrio ?? (p.barrios_posibles.length === 1 ? p.barrios_posibles[0]! : null)
  if (b) return { clave: b, posibles: [b] }
  if (p.barrios_posibles.length) return { clave: p.zona_portal ?? p.barrios_posibles.join(' / '), posibles: p.barrios_posibles }
  return { clave: SIN_BARRIO, posibles: [] }
}
const barrioDe = (v: ViviendaValorada) => grupoDe(v).clave
// Nota del barrio en el motor (tabla de pisos, con tus pesos) y su distrito
const fichaBarrio = computed(() => new Map(calcula(barriosMotor, pesos.value, 'piso').map(f => [f.nombre, f])))
const ORDENES_BARRIOS: Record<OrdenBarrios, { label: string, icon: string }> = {
  zona: { label: 'Barrios: nota del barrio', icon: 'i-lucide-map-pin' },
  mejor: { label: 'Barrios: mejor vivienda', icon: 'i-lucide-star' },
  cuantas: { label: 'Barrios: nº de viviendas', icon: 'i-lucide-house' },
  coste: { label: 'Barrios: coste más bajo', icon: 'i-lucide-wallet' },
  nombre: { label: 'Barrios: nombre', icon: 'i-lucide-arrow-down-a-z' }
}
const itemsOrdenBarrios = Object.entries(ORDENES_BARRIOS).map(([value, o]) => ({ value, label: o.label, icon: o.icon }))
const grupos = computed(() => {
  const m = new Map<string, { posibles: string[], viviendas: ViviendaValorada[] }>()
  for (const v of filtradas.value) {
    const g = grupoDe(v)
    const x = m.get(g.clave) ?? { posibles: g.posibles, viviendas: [] }
    x.viviendas.push(v)
    m.set(g.clave, x)
  }
  const lista = [...m].map(([clave, { posibles, viviendas: vs }]) => {
    const fichas = posibles.map(n => fichaBarrio.value.get(n)).filter(f => !!f)
    const varios = posibles.length > 1
    const costes = vs.map(v => v.principal.coste.total).filter((c): c is number => !!c)
    return {
      value: clave,
      nombre: clave === SIN_BARRIO ? 'Sin barrio exacto' : clave,
      distrito: varios ? `Uno de: ${posibles.join(', ')}` : fichas[0]?.distrito ?? null,
      varios,
      posibles,
      notaBarrio: fichas.length ? Math.round(fichas.reduce((t, f) => t + f.nota, 0) / fichas.length * 10) / 10 : null,
      mejor: Math.max(...vs.map(v => v.principal.nota)),
      coste: costes.length ? Math.min(...costes) : null,
      viviendas: vs
    }
  })
  const valor = (g: typeof lista[number]): number | string | null => ({ zona: g.notaBarrio, mejor: g.mejor, cuantas: g.viviendas.length, coste: g.coste, nombre: g.nombre })[ordenBarrios.value]
  const signo = sentidoBarrios.value === 'asc' ? 1 : -1
  return lista.sort((a, b) => {
    if ((a.value === SIN_BARRIO) !== (b.value === SIN_BARRIO)) return a.value === SIN_BARRIO ? 1 : -1
    const x = valor(a)
    const y = valor(b)
    if (x == null || y == null) return x == null ? (y == null ? b.mejor - a.mejor : 1) : -1
    const d = typeof x === 'string' ? x.localeCompare(y as string, 'es') : x - (y as number)
    return signo * d || b.mejor - a.mejor
  })
})
// Barrios abiertos en el acordeón (al cargar, ninguno: se ve la lista de barrios de un vistazo)
const abiertos = ref<string[]>([])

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
  if (busca.value || activos.value || tipo.value !== 'todas') return { icon: 'i-lucide-filter-x', title: 'Nada con estos filtros', description: 'Prueba a quitar alguno.' }
  if (vista.value === 'me-interesan') return { icon: 'i-lucide-heart', title: 'Aún no te interesa ninguna', description: 'Pulsa el corazón de una tarjeta para tenerla aquí.' }
  if (vista.value === 'analizadas') return { icon: 'i-lucide-clipboard-check', title: 'Aún no hay ninguna analizada', description: 'Pídeme «/vivienda analiza <clave>» para un análisis de calidad a fondo.' }
  if (vista.value === 'descartadas') return { icon: 'i-lucide-circle-x', title: 'Ninguna descartada' }
  return { icon: 'i-lucide-house', title: 'No hay viviendas' }
})
// Chips de los filtros activos que no están a la vista (los del botón «Filtros»)
const chips = computed(() => [
  soloExterior.value && { label: 'Con terraza o patio', quita: () => (soloExterior.value = false) },
  revisarExterior.value && { label: 'Exterior por revisar', quita: () => (revisarExterior.value = false) },
  soloGaraje.value && { label: 'Con cochera', quita: () => (soloGaraje.value = false) },
  conCambios.value && { label: 'Con cambios o avisos', quita: () => (conCambios.value = false) },
  presupuesto.value !== 'todo' && { label: `Coste hasta ${euros(({ ok: yo.value?.presupuesto.objetivo, justo: yo.value?.presupuesto.maximo, aval: yo.value?.presupuesto.conAval })[presupuesto.value] ?? 0)}`, quita: () => (presupuesto.value = 'todo') },
  habMin.value !== 'todas' && { label: `${habMin.value}+ dorm.`, quita: () => (habMin.value = 'todas') },
  m2Min.value > 0 && { label: `≥ ${m2Min.value} m²`, quita: () => (m2Min.value = 0) },
  estadoLista.value !== 'todos' && { label: ESTADO_LISTA[estadoLista.value as Exclude<EstadoLista, 'todos'>].label, quita: () => (estadoLista.value = 'todos') },
  notaFiltrada.value && { label: `Puntuación ${notaRango.value[0]}–${notaRango.value[1]}`, quita: () => (notaRango.value = [0, 100]) }
].filter(Boolean) as { label: string, quita: () => void }[])
const hayFiltros = computed(() => chips.value.length > 0 || !!busca.value || tipo.value !== 'todas')
const pendientes = computed(() => viviendas.value.filter(v => v.duplicados.length).length)
// Casas cuyo anuncio no dice si tienen patio/terraza: las revisa el usuario mirando las fotos
const porRevisarExterior = computed(() => viviendas.value.filter(v => !fuera(v) && v.exteriorEstado === 'revisar').length)
// Si ya exiges exterior o cochera en Ajustes, todas las de la lista lo tienen: el interruptor no serviría de nada
const exigeExterior = computed(() => !!yo.value?.filtros.exterior)
const exigeCochera = computed(() => !!yo.value?.filtros.garaje)
const conCambiosN = computed(() => viviendas.value.filter(v => v.cambios.length).length)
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
        v-if="!soloDuplicados && !revisarExterior && porRevisarExterior"
        class="mt-4"
        color="info"
        variant="subtle"
        icon="i-lucide-cat"
        :title="`${porRevisarExterior} ${porRevisarExterior === 1 ? 'casa no dice' : 'casas no dicen'} si tienen patio, terraza o azotea: mira sus fotos`"
        :actions="[{ label: 'Revisar', color: 'info', variant: 'soft', onClick: () => { revisarExterior = true } }]"
      />
      <UAlert
        v-if="!soloDuplicados && pendientes"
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
          <UFieldGroup v-if="vista === 'barrios'">
            <USelect
              :model-value="ordenBarrios"
              :items="itemsOrdenBarrios"
              :icon="ORDENES_BARRIOS[ordenBarrios].icon"
              class="w-60"
              aria-label="Ordenar barrios por"
              @update:model-value="v => ordenaBarrios(v as OrdenBarrios)"
            />
            <UTooltip :text="sentidoBarrios === 'asc' ? 'Barrios de menor a mayor' : 'Barrios de mayor a menor'">
              <UButton
                :icon="sentidoBarrios === 'asc' ? 'i-lucide-arrow-up-narrow-wide' : 'i-lucide-arrow-down-wide-narrow'"
                color="neutral"
                variant="outline"
                :aria-label="sentidoBarrios === 'asc' ? 'Barrios en orden ascendente' : 'Barrios en orden descendente'"
                @click="ordenaBarrios(ordenBarrios, sentidoBarrios === 'asc' ? 'desc' : 'asc')"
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
                <div class="space-y-3">
                  <p class="text-xs font-medium uppercase text-muted">
                    Vivienda
                  </p>
                  <UFormField label="Coste con todo">
                    <USelect
                      v-model="presupuesto"
                      :items="presupuestoItems"
                      class="w-full"
                    />
                  </UFormField>
                  <UFormField label="Dormitorios">
                    <USelect
                      v-model="habMin"
                      :items="itemsHab"
                      class="w-full"
                    />
                  </UFormField>
                  <UFormField label="Superficie">
                    <USelect
                      v-model="m2Min"
                      :items="itemsM2"
                      class="w-full"
                    />
                  </UFormField>
                  <UFormField label="Estado">
                    <USelect
                      v-model="estadoLista"
                      :items="itemsEstado"
                      class="w-full"
                    />
                  </UFormField>
                </div>
                <USeparator />
                <USwitch
                  v-if="!exigeExterior"
                  v-model="soloExterior"
                  label="Con terraza o patio"
                  description="Terraza, azotea, patio o jardín (el balcón no cuenta)"
                />
                <USwitch
                  v-model="revisarExterior"
                  label="Exterior por revisar"
                  :description="porRevisarExterior ? `${porRevisarExterior} casas cuyo anuncio no dice si tienen patio o terraza` : 'Ninguna pendiente'"
                />
                <USwitch
                  v-if="!exigeCochera"
                  v-model="soloGaraje"
                  label="Con cochera"
                />
                <p
                  v-if="exigeExterior || exigeCochera"
                  class="text-xs text-muted"
                >
                  {{ exigeExterior && exigeCochera ? 'Terraza o patio y cochera' : exigeExterior ? 'Terraza o patio' : 'Cochera' }}: ya lo exiges en tus filtros de búsqueda (Ajustes), así que todas las de la lista lo tienen.
                </p>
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
          <span class="ml-auto text-sm text-muted tabular-nums">{{ num(filtradas.length) }} {{ filtradas.length === 1 ? 'vivienda' : 'viviendas' }}<template v-if="vista === 'barrios'"> en {{ num(grupos.length) }} {{ grupos.length === 1 ? 'barrio' : 'barrios' }}</template></span>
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

      <template v-if="vista === 'barrios' && !soloDuplicados">
        <div
          v-if="grupos.length"
          class="mt-6"
        >
          <div class="mb-2 flex justify-end gap-1">
            <UButton
              label="Abrir todos"
              size="xs"
              color="neutral"
              variant="link"
              @click="abiertos = grupos.map(g => g.value)"
            />
            <UButton
              label="Cerrar todos"
              size="xs"
              color="neutral"
              variant="link"
              @click="abiertos = []"
            />
          </div>
          <UAccordion
            v-model="abiertos"
            type="multiple"
            :items="grupos"
            label-key="nombre"
            :ui="{ root: 'rounded-lg border border-default divide-y divide-default', item: 'border-0', trigger: 'px-4', body: 'px-4 pb-4' }"
          >
            <template #default="{ item }">
              <span class="flex min-w-0 flex-1 flex-wrap items-baseline gap-x-2">
                <span class="font-semibold">{{ item.nombre }}</span>
                <UBadge
                  v-if="item.varios"
                  color="neutral"
                  variant="outline"
                  size="sm"
                >zona del portal</UBadge>
                <span
                  v-if="item.distrito"
                  class="text-xs font-normal text-muted"
                >{{ item.distrito }}</span>
              </span>
            </template>
            <template #trailing="{ item, open }">
              <span class="ml-auto flex shrink-0 items-center gap-2 text-xs font-normal">
                <UTooltip
                  v-if="item.notaBarrio != null"
                  :text="item.varios ? 'Media de sus barrios posibles en el motor' : 'Nota del barrio en el motor'"
                >
                  <UBadge
                    :color="colorNota(item.notaBarrio)"
                    variant="subtle"
                    icon="i-lucide-map-pin"
                  >{{ num(item.notaBarrio) }}</UBadge>
                </UTooltip>
                <span class="hidden text-muted tabular-nums sm:inline">mejor {{ num(item.mejor) }}<template v-if="item.coste"> · desde {{ num(item.coste / 1000) }}k</template></span>
                <UBadge
                  color="neutral"
                  variant="subtle"
                >{{ num(item.viviendas.length) }}</UBadge>
                <UIcon
                  name="i-lucide-chevron-down"
                  class="size-5 text-dimmed transition-transform"
                  :class="{ 'rotate-180': open }"
                />
              </span>
            </template>
            <template #body="{ item }">
              <div
                v-if="item.value !== SIN_BARRIO"
                class="-mt-1 mb-3 flex flex-wrap gap-x-4 gap-y-1"
              >
                <UButton
                  v-for="z in (item.varios ? [item.nombre, ...item.posibles] : [item.nombre])"
                  :key="z"
                  :to="enlaceMaps(z)"
                  target="_blank"
                  :label="item.varios ? z : 'Ver en Google Maps'"
                  icon="i-lucide-map"
                  size="xs"
                  color="neutral"
                  variant="link"
                  class="px-0"
                />
              </div>
              <div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
                <ViviendasTarjeta
                  v-for="v in item.viviendas"
                  :key="v.id"
                  :v="v"
                  :seleccionada="seleccion.has(v.id)"
                  @marcar="m => marcar(v.id, { marca: m })"
                  @exterior="si => marcar(v.id, { exterior: si })"
                  @selecciona="si => selecciona(v.id, si)"
                />
              </div>
            </template>
          </UAccordion>
        </div>
        <UEmpty
          v-else
          class="py-12"
          v-bind="vacio"
        />
      </template>
      <div
        v-else-if="visibles.length"
        class="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4"
      >
        <ViviendasTarjeta
          v-for="v in visibles"
          :key="v.id"
          :v="v"
          :seleccionada="seleccion.has(v.id)"
          @marcar="m => marcar(v.id, { marca: m })"
          @exterior="si => marcar(v.id, { exterior: si })"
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
        v-if="vista !== 'barrios' && filtradas.length > BLOQUE && visibles.length >= filtradas.length"
        class="mt-6 text-center text-sm text-muted"
      >
        Fin de la lista
      </p>
    </template>
  </UContainer>
</template>
