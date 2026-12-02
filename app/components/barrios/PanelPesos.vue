<script setup lang="ts">
const { pesos, modo, personalizado, restablecer } = useBarrios()

const total = computed(() => Object.values(pesos.value.principal).reduce((a, b) => a + b, 0) || 1)
const pct = (k: Criterio) => Math.round(100 * pesos.value.principal[k] / total.value)

function setPrincipal(k: Criterio, v: number | number[] | undefined) {
  pesos.value.principal[k] = (Array.isArray(v) ? v[0]! : v ?? 0) / 100
}
function setVida(k: SubVida, v: number | number[] | undefined) {
  pesos.value.vida_resto[k] = (Array.isArray(v) ? v[0]! : v ?? 0) / 100
}
const unico = (v: number | number[] | undefined) => (Array.isArray(v) ? v[0]! : v ?? 0)

const modos = [
  { label: 'Pisos', value: 'piso', icon: 'i-lucide-building-2' },
  { label: 'Casas', value: 'casa', icon: 'i-lucide-house' }
]
</script>

<template>
  <div class="space-y-6">
    <UTabs
      v-model="modo"
      :items="modos"
      :content="false"
      class="w-full"
    />
    <p
      v-if="modo === 'casa'"
      class="text-sm text-muted"
    >
      Solo zonas con al menos un 10 % de casas. Las que tienen más casas reciben un extra.
    </p>

    <div class="space-y-1">
      <div class="flex items-center justify-between">
        <h2 class="font-semibold text-highlighted">
          ¿Qué te importa más?
        </h2>
        <UButton
          v-if="personalizado"
          label="Restablecer"
          icon="i-lucide-rotate-ccw"
          size="xs"
          color="neutral"
          variant="ghost"
          @click="restablecer"
        />
      </div>
      <p class="text-sm text-muted">
        Mueve las barras. El ranking se recalcula al momento y se guarda en este navegador.
      </p>
    </div>

    <div
      v-for="c in CRITERIOS"
      :key="c.key"
      class="space-y-2"
    >
      <div class="flex items-center justify-between gap-2 text-sm">
        <span class="flex items-center gap-1.5 font-medium text-default">
          <UIcon
            :name="c.icon"
            class="size-4 text-muted"
          />
          {{ c.label }}
          <UTooltip :text="c.ayuda">
            <UIcon
              name="i-lucide-circle-help"
              class="size-3.5 text-dimmed"
            />
          </UTooltip>
        </span>
        <span class="tabular-nums text-muted">{{ pct(c.key) }} %</span>
      </div>
      <USlider
        :model-value="Math.round(pesos.principal[c.key] * 100)"
        :min="0"
        :max="50"
        :step="1"
        size="sm"
        @update:model-value="v => setPrincipal(c.key, v)"
      />
    </div>

    <UCollapsible class="space-y-3">
      <UButton
        label="Detalle de «resto de vida»"
        color="neutral"
        variant="link"
        trailing-icon="i-lucide-chevron-down"
        class="px-0"
      />
      <template #content>
        <div class="space-y-4 pt-2">
          <div
            v-for="s in SUBVIDA"
            :key="s.key"
            class="space-y-2"
          >
            <div class="flex justify-between text-sm">
              <span>{{ s.label }}</span>
              <span class="tabular-nums text-muted">{{ Math.round(pesos.vida_resto[s.key] * 100) }}</span>
            </div>
            <USlider
              :model-value="Math.round(pesos.vida_resto[s.key] * 100)"
              :min="0"
              :max="100"
              size="sm"
              @update:model-value="v => setVida(s.key, v)"
            />
          </div>
        </div>
      </template>
    </UCollapsible>

    <USeparator />

    <div class="space-y-4">
      <div>
        <h2 class="font-semibold text-highlighted">
          Riesgos que restan puntos
        </h2>
        <p class="text-sm text-muted">
          Cuántos puntos como máximo se quitan a una zona con todo el riesgo.
        </p>
      </div>
      <div class="space-y-2">
        <div class="flex justify-between text-sm">
          <span class="flex items-center gap-1.5">
            <UIcon
              name="i-lucide-waves"
              class="size-4 text-muted"
            />
            Zona inundable
          </span>
          <span class="tabular-nums text-muted">hasta −{{ pesos.penalizaciones.inundable_max }}</span>
        </div>
        <USlider
          :model-value="pesos.penalizaciones.inundable_max"
          :min="0"
          :max="40"
          size="sm"
          @update:model-value="v => pesos.penalizaciones.inundable_max = unico(v)"
        />
      </div>
      <div class="space-y-2">
        <div class="flex justify-between text-sm">
          <span class="flex items-center gap-1.5">
            <UIcon
              name="i-lucide-landmark"
              class="size-4 text-muted"
            />
            Parcelas en suelo rústico (difícil hipoteca)
          </span>
          <span class="tabular-nums text-muted">hasta −{{ pesos.penalizaciones.suelo_rustico_max }}</span>
        </div>
        <USlider
          :model-value="pesos.penalizaciones.suelo_rustico_max"
          :min="0"
          :max="40"
          size="sm"
          @update:model-value="v => pesos.penalizaciones.suelo_rustico_max = unico(v)"
        />
      </div>
      <div
        v-if="modo === 'casa'"
        class="space-y-2"
      >
        <div class="flex justify-between text-sm">
          <span class="flex items-center gap-1.5">
            <UIcon
              name="i-lucide-cat"
              class="size-4 text-muted"
            />
            Extra por zona de casas
          </span>
          <span class="tabular-nums text-muted">hasta +{{ pesos.bonus_casa_max }}</span>
        </div>
        <USlider
          :model-value="pesos.bonus_casa_max"
          :min="0"
          :max="30"
          size="sm"
          @update:model-value="v => pesos.bonus_casa_max = unico(v)"
        />
      </div>
    </div>
  </div>
</template>
