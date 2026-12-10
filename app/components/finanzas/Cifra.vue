<script setup lang="ts">
// Una de las cuatro cifras de Finanzas (coste con todo que te puedes permitir) con su desglose y qué la mejoraría.
const props = defineProps<{
  cifra: Cifra
  titulo: string
  color: 'success' | 'primary' | 'warning' | 'info'
  descripcion: string
  ahorros: number // los que tienes (para decir cuánto falta si no llegas)
  llegas?: string | null // si hoy no llega: el mes en que llegaría con lo que ahorras (proyección), o null si no en 3 años
}>()
const c = computed(() => props.cifra)
const n = computed(() => NIVELES_FINANZAS[c.value.nivel])
const mil = (x: number) => euros(Math.floor(x / 1000) * 1000)
const pct = (x: number | null) => (x == null ? '—' : `${Math.round(x * 100)} %`)
</script>

<template>
  <UCard :ui="{ body: 'space-y-3' }">
    <div class="flex flex-wrap items-center justify-between gap-2">
      <UBadge
        :color="color"
        variant="subtle"
        :label="titulo"
      />
      <UBadge
        v-if="c.precio"
        color="neutral"
        variant="outline"
        size="sm"
        :label="c.limita === 'ahorro' ? 'Lo frena el ahorro' : 'Lo frena la cuota'"
      />
    </div>

    <template v-if="c.precio">
      <div>
        <p class="text-3xl font-semibold tabular-nums">
          {{ mil(c.coste) }}
        </p>
        <p class="text-xs text-muted">
          {{ descripcion }}
        </p>
      </div>

      <dl class="grid grid-cols-[1fr_auto] gap-x-3 gap-y-1 text-sm tabular-nums">
        <dt class="text-muted">
          Precio de compra
        </dt><dd class="text-right">
          {{ mil(c.precio) }}
        </dd>
        <dt class="text-muted">
          Hipoteca ({{ pct(c.prestamo / c.precio) }} del precio)
        </dt><dd class="text-right">
          {{ euros(c.prestamo) }}
        </dd>
        <dt class="text-muted">
          Cuota
        </dt><dd class="text-right">
          {{ euros(c.cuota) }}/mes
        </dd>
        <dt class="text-muted">
          Cuota y deudas sobre {{ euros(c.ingresos) }}/mes
        </dt><dd class="text-right">
          {{ pct(c.esfuerzo) }} (tope {{ n.esfuerzo * 100 }} %)
        </dd>
        <dt class="text-muted">
          Te queda al mes
        </dt><dd
          class="text-right"
          :class="c.quedaAlMes < 0 ? 'text-error' : ''"
        >
          {{ euros(c.quedaAlMes) }}
        </dd>
      </dl>

      <div>
        <p class="text-sm font-medium">
          Ahorro que necesitas: {{ euros(c.ahorroNecesario) }}
        </p>
        <dl class="mt-1 grid grid-cols-[1fr_auto] gap-x-3 gap-y-0.5 text-xs text-muted tabular-nums">
          <dt>Entrada</dt><dd class="text-right">
            {{ euros(c.entrada) }}
          </dd>
          <dt>{{ c.impuestos }} + gastos</dt><dd class="text-right">
            {{ euros(c.impuestosYGastos) }}
          </dd>
          <template v-if="c.reforma">
            <dt>Reforma</dt><dd class="text-right">
              {{ euros(c.reforma) }}
            </dd>
          </template>
          <template v-if="c.imprevistos">
            <dt>Imprevistos de la reforma ({{ n.imprevistos * 100 }} %)</dt><dd class="text-right">
              {{ euros(c.imprevistos) }}
            </dd>
          </template>
          <dt>Colchón sin tocar ({{ n.colchon }} meses de gastos)</dt><dd class="text-right">
            {{ euros(c.colchon) }}
          </dd>
        </dl>
      </div>

      <div
        v-if="c.mejoras.length"
        class="border-t border-default pt-2"
      >
        <p class="text-xs font-medium">
          Qué lo subiría
        </p>
        <ul class="mt-1 space-y-0.5 text-xs text-muted">
          <li
            v-for="m in c.mejoras"
            :key="m.texto"
          >
            {{ m.texto }}: <span class="font-medium text-default">{{ mil(m.coste) }}</span>
          </li>
        </ul>
      </div>
    </template>

    <div
      v-else
      class="space-y-2 text-sm"
    >
      <p>
        <strong>Hoy no llegas.</strong> Antes de pagar nada del precio ya necesitas {{ euros(c.ahorroNecesario) }} y
        tienes {{ euros(ahorros) }}: faltan {{ euros(c.falta) }}.
      </p>
      <dl class="grid grid-cols-[1fr_auto] gap-x-3 gap-y-0.5 text-xs text-muted tabular-nums">
        <template v-if="c.reforma">
          <dt>Reforma</dt><dd class="text-right">
            {{ euros(c.reforma) }}
          </dd>
        </template>
        <template v-if="c.imprevistos">
          <dt>Imprevistos de la reforma ({{ n.imprevistos * 100 }} %)</dt><dd class="text-right">
            {{ euros(c.imprevistos) }}
          </dd>
        </template>
        <dt>Notaría, registro, gestoría y tasación</dt><dd class="text-right">
          {{ euros(c.impuestosYGastos) }}
        </dd>
        <dt>Colchón sin tocar ({{ n.colchon }} meses de gastos)</dt><dd class="text-right">
          {{ euros(c.colchon) }}
        </dd>
      </dl>
      <p class="text-xs text-muted">
        {{ n.financiacion < 1 ? `Y después, la entrada (${Math.round((1 - n.financiacion) * 100)} % del precio) y el impuesto.` : 'Y después, el impuesto de la compra.' }}
        <template v-if="llegas !== undefined">
          {{ llegas ? `Con lo que ahorras, llegas en ${llegas}.` : 'Con lo que ahorras, no llegas en los próximos 3 años.' }}
        </template>
      </p>
    </div>
    <slot />
  </UCard>
</template>
