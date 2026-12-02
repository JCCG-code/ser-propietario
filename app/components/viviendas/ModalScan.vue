<script setup lang="ts">
// Filtros de /scan-living (se guardan en data/viviendas/fuentes.json) y botón para pedir un escaneo
// a la sesión de Claude Code que esté escuchando (/scan-living escucha).
interface Estado {
  conectado: boolean
  peticion: { estado: string, pedido: string } | null
  resultado: { fecha?: string, resumen?: string } | null
  progreso: { label: string, done: number, total?: number, note?: string }[]
}
const emit = defineEmits<{ terminado: [] }>()
const toast = useToast()
const abierto = ref(false)

const { data: conf, refresh: recargaConf } = await useFetch('/api/scan/filtros', { key: 'scan-filtros' })
const { data: estado, refresh: recargaEstado } = await useFetch<Estado>('/api/scan/estado', { key: 'scan-estado', server: false })

const filtros = reactive({
  precio_max_portal: 225000, hab_min: 2, max_por_escaneo: 10, tipo: 'ambos' as 'ambos' | 'piso' | 'casa', m2_min: 0, banos_min: 1,
  coste_max_total: 240000, exterior: false, ascensor_o_bajo: false, garaje: false, excluir_reformar: false
})
function quitaFiltros() {
  if (conf.value) Object.assign(filtros, { ...conf.value.defecto, precio_max_portal: filtros.precio_max_portal, hab_min: filtros.hab_min, max_por_escaneo: filtros.max_por_escaneo })
}
const activos = computed(() => [
  filtros.tipo !== 'ambos', filtros.m2_min > 0, filtros.banos_min > 1, filtros.coste_max_total < 240000,
  filtros.exterior, filtros.ascensor_o_bajo, filtros.garaje, filtros.excluir_reformar
].filter(Boolean).length)
const activas = ref<string[]>([])
watch(conf, (c) => {
  if (!c) return
  Object.assign(filtros, c.filtros)
  activas.value = c.fuentes.filter(f => f.activa).map(f => f.id)
}, { immediate: true })

const ocupado = computed(() => !!estado.value?.peticion)
const guardando = ref(false)

async function guarda(escanear: boolean) {
  guardando.value = true
  try {
    await $fetch('/api/scan/filtros', { method: 'PUT', body: { filtros, activas: activas.value } })
    await recargaConf()
    emit('terminado')
    if (escanear) {
      await $fetch('/api/scan', { method: 'POST', body: {} })
      toast.add({ title: 'Escaneo pedido', description: 'Claude Code lo recogerá en unos segundos.', icon: 'i-lucide-radar' })
    } else {
      toast.add({ title: 'Filtros guardados', description: 'Aplicados también a las viviendas ya guardadas.', icon: 'i-lucide-check' })
    }
    await recargaEstado()
  } catch (e: unknown) {
    const msg = e as { statusMessage?: string, data?: { statusMessage?: string } }
    toast.add({ title: 'No se pudo', description: msg.data?.statusMessage ?? msg.statusMessage ?? String(e), color: 'error', icon: 'i-lucide-circle-x' })
  } finally {
    guardando.value = false
  }
}

// Sondeo: cada 3 s con el modal abierto o un escaneo en marcha; cada 15 s si no.
let timer: ReturnType<typeof setTimeout> | undefined
let habiaPeticion = false
async function sondea() {
  await recargaEstado()
  const hay = !!estado.value?.peticion
  if (habiaPeticion && !hay) {
    emit('terminado')
    toast.add({ title: 'Escaneo terminado', description: estado.value?.resultado?.resumen, icon: 'i-lucide-house-plus', color: 'success' })
  }
  habiaPeticion = hay
  timer = setTimeout(sondea, abierto.value || hay ? 3000 : 15000)
}
onMounted(sondea)
onBeforeUnmount(() => clearTimeout(timer))
watch(abierto, (v) => {
  if (v) {
    clearTimeout(timer)
    sondea()
  }
})
</script>

<template>
  <UModal
    v-model:open="abierto"
    title="Escanear portales"
    description="Lo que se busca en cada web. Se aplica al escanear y a las viviendas ya guardadas."
    :ui="{ content: 'sm:max-w-2xl' }"
  >
    <UButton
      :icon="ocupado ? 'i-lucide-loader-circle' : 'i-lucide-radar'"
      :label="ocupado ? 'Escaneando…' : 'Escanear'"
      :ui="{ leadingIcon: ocupado ? 'animate-spin' : '' }"
    >
      <template #trailing>
        <span
          class="size-2 rounded-full"
          :class="estado?.conectado || ocupado ? 'bg-success' : 'bg-error'"
        />
      </template>
    </UButton>

    <template #body>
      <div class="flex flex-col gap-4">
        <UAlert
          v-if="ocupado"
          color="info"
          variant="subtle"
          icon="i-lucide-loader-circle"
          :ui="{ icon: 'animate-spin' }"
          :title="estado?.peticion?.estado === 'pendiente' ? 'Esperando a que Claude Code recoja la petición…' : 'Claude Code está escaneando'"
        >
          <template #description>
            <div
              v-for="p in estado?.progreso"
              :key="p.label"
              class="mt-2"
            >
              <div class="flex justify-between text-xs">
                <span>{{ p.label }}</span><span>{{ p.done }}{{ p.total ? ` / ${p.total}` : '' }} {{ p.note }}</span>
              </div>
              <UProgress
                :model-value="p.total ? (100 * p.done) / p.total : null"
                size="sm"
              />
            </div>
          </template>
        </UAlert>
        <UAlert
          v-else-if="estado && !estado.conectado"
          color="warning"
          variant="subtle"
          icon="i-lucide-unplug"
          title="Claude Code no está escuchando"
          description="Abre Claude Code en este proyecto (con Chrome conectado) y ejecuta /scan-living escucha. Los filtros se pueden guardar igualmente."
        />
        <UAlert
          v-else-if="estado"
          color="success"
          variant="subtle"
          icon="i-lucide-plug-zap"
          title="Claude Code conectado"
        />

        <p class="text-sm font-medium -mb-2">
          Búsqueda en el portal
        </p>
        <div class="grid grid-cols-2 gap-4">
          <UFormField
            label="Precio máximo"
            help="Algo más de 220.000 €: con impuestos sube."
          >
            <UInputNumber
              v-model="filtros.precio_max_portal"
              :min="50000"
              :max="400000"
              :step="5000"
              locale="es-ES"
              :format-options="{ style: 'currency', currency: 'EUR', maximumFractionDigits: 0 }"
              class="w-full"
            />
          </UFormField>
          <UFormField label="Dormitorios mínimos">
            <USelect
              v-model="filtros.hab_min"
              :items="[1, 2, 3, 4]"
              class="w-full"
            />
          </UFormField>
        </div>

        <USeparator />
        <div class="flex items-center justify-between -mb-2">
          <p class="text-sm font-medium">
            Qué tiene que tener
            <span
              v-if="activos"
              class="text-muted font-normal"
            >({{ activos }} {{ activos === 1 ? 'filtro' : 'filtros' }})</span>
          </p>
          <UButton
            v-if="activos"
            label="Quitar filtros"
            size="xs"
            color="neutral"
            variant="link"
            @click="quitaFiltros"
          />
        </div>
        <UTabs
          v-model="filtros.tipo"
          :items="[{ label: 'Pisos y casas', value: 'ambos' }, { label: 'Solo pisos', value: 'piso' }, { label: 'Solo casas', value: 'casa' }]"
          :content="false"
          size="sm"
        />
        <div class="grid grid-cols-2 gap-4">
          <UFormField
            label="Superficie mínima (m²)"
            help="0 = sin mínimo"
          >
            <UInputNumber
              v-model="filtros.m2_min"
              :min="0"
              :max="400"
              :step="5"
              class="w-full"
            />
          </UFormField>
          <UFormField
            label="Baños mínimos"
            help="idealista no da los baños en el listado: allí no filtra."
          >
            <USelect
              v-model="filtros.banos_min"
              :items="[1, 2, 3]"
              class="w-full"
            />
          </UFormField>
        </div>
        <UFormField
          label="Coste máximo con todo"
          :help="`${euros(filtros.coste_max_total)}: compra + impuestos + gastos + reforma estimada.`"
        >
          <USlider
            v-model="filtros.coste_max_total"
            :min="150000"
            :max="240000"
            :step="5000"
          />
        </UFormField>
        <div class="grid grid-cols-2 gap-x-4 gap-y-3">
          <USwitch
            v-model="filtros.exterior"
            label="Con exterior"
            description="Terraza, balcón, patio o jardín"
          />
          <USwitch
            v-model="filtros.garaje"
            label="Con cochera"
          />
          <USwitch
            v-model="filtros.ascensor_o_bajo"
            label="Ascensor o bajo"
            description="Sin subir escaleras"
          />
          <USwitch
            v-model="filtros.excluir_reformar"
            label="Sin «para reformar»"
          />
        </div>

        <USeparator />
        <div class="grid grid-cols-2 gap-4">
          <UFormField
            label="Nuevas por web"
            help="Las mejores según el motor."
          >
            <UInputNumber
              v-model="filtros.max_por_escaneo"
              :min="1"
              :max="100"
              class="w-full"
            />
          </UFormField>
          <UFormField label="Webs">
            <div class="flex flex-col gap-1.5">
              <UCheckbox
                v-for="f in conf?.fuentes"
                :key="f.id"
                :model-value="activas.includes(f.id)"
                :label="f.nombre"
                @update:model-value="v => activas = v ? [...activas, f.id] : activas.filter(x => x !== f.id)"
              />
            </div>
          </UFormField>
        </div>
        <p
          v-if="estado?.resultado?.resumen"
          class="text-xs text-muted"
        >
          Último escaneo ({{ estado.resultado.fecha }}): {{ estado.resultado.resumen }}
        </p>
      </div>
    </template>

    <template #footer>
      <div class="flex w-full justify-end gap-2">
        <UButton
          label="Guardar filtros"
          color="neutral"
          variant="subtle"
          :loading="guardando"
          @click="guarda(false)"
        />
        <UButton
          label="Guardar y escanear"
          icon="i-lucide-radar"
          :loading="guardando"
          :disabled="!estado?.conectado || ocupado || !activas.length"
          @click="guarda(true)"
        />
      </div>
    </template>
  </UModal>
</template>
