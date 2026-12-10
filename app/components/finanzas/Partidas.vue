<script setup lang="ts">
// Lista editable de ingresos o gastos (Finanzas): importe neto, cada cuánto y, si hace falta, sus fechas.
const props = defineProps<{
  tipo: 'ingreso' | 'gasto'
  anadir: string // texto del botón de añadir
  sugerencias?: string[] // conceptos frecuentes, para añadirlos de un clic
  guias?: Record<string, string> // por id: orientación (valores por defecto con fuente)
}>()
const partidas = defineModel<Partida[]>({ required: true })

// Las fechas se enseñan solo si la partida las tiene o se piden
const conFechas = ref(new Set(partidas.value.filter(p => p.desde || p.hasta).map(p => p.id)))
function alternaFechas(p: Partida) {
  const s = new Set(conFechas.value)
  if (s.has(p.id)) {
    s.delete(p.id)
    p.desde = null
    p.hasta = null
  } else {
    s.add(p.id)
  }
  conFechas.value = s
}

const anade = (nombre = '') => (partidas.value = [...partidas.value, partidaNueva(nombre)])
const quita = (id: string) => (partidas.value = partidas.value.filter(p => p.id !== id))
const EURO = { style: 'currency', currency: 'EUR', maximumFractionDigits: 0 } as const
const libres = computed(() => (props.sugerencias ?? []).filter(s => !partidas.value.some(p => p.nombre === s)))
</script>

<template>
  <div class="space-y-3">
    <div
      v-for="p in partidas"
      :key="p.id"
      class="rounded-md border border-default p-3 space-y-2"
    >
      <div class="flex flex-wrap items-end gap-2">
        <UFormField
          label="Concepto"
          class="flex-1 min-w-40"
        >
          <UInput
            v-model="p.nombre"
            :placeholder="tipo === 'ingreso' ? 'Nómina, paga extra…' : 'Coche, ocio…'"
            class="w-full"
          />
        </UFormField>
        <UFormField :label="p.variable ? 'Lo habitual (neto)' : 'Importe neto'">
          <UInputNumber
            :step-snapping="false"
            :model-value="p.importe"
            :min="0"
            :step="50"
            :increment="false"
            :decrement="false"
            locale="es-ES"
            :format-options="EURO"
            class="w-32"
            @update:model-value="x => (p.importe = x ?? 0)"
          />
        </UFormField>
        <UFormField label="Cada cuánto">
          <USelect
            v-model="p.periodo"
            :items="PERIODOS"
            class="w-36"
          />
        </UFormField>
        <UButton
          icon="i-lucide-trash-2"
          color="neutral"
          variant="ghost"
          :aria-label="`Quitar ${p.nombre || 'partida'}`"
          @click="quita(p.id)"
        />
      </div>
      <p
        v-if="guias?.[p.id]"
        class="text-xs text-muted"
      >
        Estimación: {{ guias[p.id] }}
      </p>
      <div class="flex flex-wrap items-end gap-x-4 gap-y-2">
        <USwitch
          v-if="tipo === 'ingreso'"
          v-model="p.variable"
          label="Varía de un mes a otro"
          size="sm"
        />
        <UFormField
          v-if="tipo === 'ingreso' && p.variable"
          label="Lo que cobras seguro"
          help="El banco solo cuenta esto"
        >
          <UInputNumber
            :step-snapping="false"
            :model-value="p.minimo ?? 0"
            :min="0"
            :step="50"
            :increment="false"
            :decrement="false"
            locale="es-ES"
            :format-options="EURO"
            class="w-32"
            @update:model-value="x => (p.minimo = x ?? 0)"
          />
        </UFormField>
        <USwitch
          :model-value="conFechas.has(p.id)"
          :label="p.periodo === 'puntual' ? 'Fecha' : 'Tiene fechas (empieza o termina)'"
          size="sm"
          @update:model-value="alternaFechas(p)"
        />
        <template v-if="conFechas.has(p.id)">
          <UFormField :label="p.periodo === 'puntual' ? 'Cuándo' : 'Desde'">
            <UInput
              :model-value="p.desde ?? ''"
              type="month"
              class="w-40"
              @update:model-value="x => (p.desde = String(x) || null)"
            />
          </UFormField>
          <UFormField
            v-if="p.periodo !== 'puntual'"
            label="Hasta"
          >
            <UInput
              :model-value="p.hasta ?? ''"
              type="month"
              class="w-40"
              @update:model-value="x => (p.hasta = String(x) || null)"
            />
          </UFormField>
        </template>
      </div>
    </div>
    <div class="flex flex-wrap items-center gap-2">
      <UButton
        :label="anadir"
        icon="i-lucide-plus"
        color="neutral"
        variant="outline"
        size="sm"
        @click="anade()"
      />
      <UButton
        v-for="s in libres"
        :key="s"
        :label="s"
        icon="i-lucide-plus"
        color="neutral"
        variant="ghost"
        size="xs"
        @click="anade(s)"
      />
    </div>
  </div>
</template>
