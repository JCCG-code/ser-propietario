<script setup lang="ts">
// Gráfica de 0 a 36 meses: lo que te podrás permitir cada mes (coste con todo, en precios de hoy) en cada nivel.
// Clic en un mes = fecha de compra. Colores: paleta categórica validada (skill dataviz), uno por nivel.
const props = defineProps<{
  puntos: PuntoProyeccion[]
  compra: string | null // AAAA-MM
}>()
const emit = defineEmits<{ elige: [mes: string] }>()

const SERIES = [
  { key: 'ideal', label: 'Ideal', color: 'var(--serie-1)' },
  { key: 'objetivo', label: 'Objetivo', color: 'var(--serie-2)' },
  { key: 'maximo', label: 'Máximo', color: 'var(--serie-3)' },
  { key: 'aval', label: 'Con aval', color: 'var(--serie-4)' }
] as const
type Clave = typeof SERIES[number]['key']
const series = computed(() => SERIES.filter(s => s.key !== 'aval' || props.puntos.some(p => p.aval != null)))
const valor = (p: PuntoProyeccion, k: Clave) => p[k] ?? 0

// Geometría (viewBox; el SVG se estira al ancho)
const W = 720
const H = 280
const M = { l: 70, r: 78, t: 14, b: 30 }
const ancho = W - M.l - M.r
const alto = H - M.t - M.b
const n = computed(() => Math.max(1, props.puntos.length - 1))
const x = (k: number) => M.l + (k / n.value) * ancho

const PASO = 25000
const techo = computed(() => {
  const max = Math.max(0, ...props.puntos.flatMap(p => series.value.map(s => valor(p, s.key))))
  return Math.max(100000, Math.ceil((max * 1.05) / PASO) * PASO)
})
const y = (v: number) => M.t + alto - (v / techo.value) * alto
const marcasY = computed(() => {
  const paso = techo.value / 4
  return [0, 1, 2, 3, 4].map(i => i * paso)
})
const marcasX = computed(() => props.puntos.filter(p => p.k % 6 === 0))

// Solo se dibuja desde que el nivel llega a algo (0 = aún no llegas)
function camino(k: Clave) {
  let d = ''
  let dentro = false
  for (const p of props.puntos) {
    const v = valor(p, k)
    if (v > 0) {
      d += `${dentro ? 'L' : 'M'}${x(p.k).toFixed(1)},${y(v).toFixed(1)}`
      dentro = true
    } else dentro = false
  }
  return d
}

// Etiquetas al final de cada línea, separadas para que no se pisen
const etiquetas = computed(() => {
  const ultimo = props.puntos[props.puntos.length - 1]
  if (!ultimo) return []
  const xs = series.value.filter(s => valor(ultimo, s.key) > 0).map(s => ({ ...s, y: y(valor(ultimo, s.key)) }))
    .sort((a, b) => a.y - b.y)
  for (let i = 1; i < xs.length; i++) xs[i]!.y = Math.max(xs[i]!.y, xs[i - 1]!.y + 13)
  return xs
})

const corto = (m: string) => {
  const [a, mm] = m.split('-').map(Number) as [number, number]
  return new Date(a, mm - 1, 1).toLocaleDateString('es-ES', { month: 'short', year: '2-digit' }).replace('.', '')
}
const milesK = (v: number) => (v ? `${num(v / 1000)} mil €` : '0 €')
const mil = (v: number) => euros(Math.floor(v / 1000) * 1000)

// Ratón: mes más cercano
const svg = ref<SVGSVGElement>()
const activo = ref<number | null>(null)
function mueve(e: PointerEvent) {
  const r = svg.value?.getBoundingClientRect()
  if (!r) return
  const vx = ((e.clientX - r.left) / r.width) * W
  activo.value = Math.max(0, Math.min(n.value, Math.round(((vx - M.l) / ancho) * n.value)))
}
const punto = computed(() => (activo.value == null ? null : props.puntos[activo.value] ?? null))
// Paleta categórica validada (dataviz), un paso por modo: los colores del tema repiten el verde
const modo = useColorMode()
const paleta = computed(() => {
  const [a, b, c, e] = modo.value === 'dark' ? ['#338ced', '#e76624', '#00a888', '#d28e05'] : ['#257de0', '#f47230', '#00b894', '#f2a600']
  return { '--serie-1': a, '--serie-2': b, '--serie-3': c, '--serie-4': e }
})
const kCompra = computed(() => props.puntos.find(p => p.mes === props.compra)?.k ?? null)
</script>

<template>
  <div
    class="space-y-2"
    :style="paleta"
  >
    <div class="flex flex-wrap gap-x-4 gap-y-1 text-xs text-muted">
      <span
        v-for="s in series"
        :key="s.key"
        class="inline-flex items-center gap-1.5"
      >
        <span
          class="inline-block h-0.5 w-4 rounded"
          :style="{ background: s.color }"
        />{{ s.label }}
      </span>
      <span
        v-if="kCompra != null"
        class="inline-flex items-center gap-1.5"
      >
        <span class="inline-block h-3 border-l-2 border-dashed border-(--ui-text-muted)" />Tu fecha de compra
      </span>
    </div>

    <div class="relative">
      <svg
        ref="svg"
        :viewBox="`0 0 ${W} ${H}`"
        class="w-full h-auto select-none touch-none"
        role="img"
        :aria-label="`Lo que te podrás permitir en los próximos ${n} meses, en precios de hoy`"
        @pointermove="mueve"
        @pointerleave="activo = null"
        @click="punto && emit('elige', punto.mes)"
      >
        <!-- Rejilla y ejes, discretos -->
        <g class="text-[11px]">
          <template
            v-for="v in marcasY"
            :key="v"
          >
            <line
              :x1="M.l"
              :x2="W - M.r"
              :y1="y(v)"
              :y2="y(v)"
              stroke="var(--ui-border)"
              :stroke-dasharray="v ? '2 4' : undefined"
            />
            <text
              :x="M.l - 8"
              :y="y(v) + 4"
              text-anchor="end"
              fill="var(--ui-text-muted)"
            >{{ milesK(v) }}</text>
          </template>
          <text
            v-for="p in marcasX"
            :key="p.k"
            :x="x(p.k)"
            :y="H - 10"
            text-anchor="middle"
            fill="var(--ui-text-muted)"
          >{{ p.k ? corto(p.mes) : 'Hoy' }}</text>
        </g>

        <!-- Fecha de compra -->
        <g v-if="kCompra != null">
          <line
            :x1="x(kCompra)"
            :x2="x(kCompra)"
            :y1="M.t"
            :y2="M.t + alto"
            stroke="var(--ui-text-muted)"
            stroke-width="1.5"
            stroke-dasharray="4 3"
          />
        </g>

        <!-- Líneas -->
        <path
          v-for="s in series"
          :key="s.key"
          :d="camino(s.key)"
          fill="none"
          :stroke="s.color"
          stroke-width="2"
          stroke-linejoin="round"
          stroke-linecap="round"
        />
        <text
          v-for="e in etiquetas"
          :key="e.key"
          :x="W - M.r + 8"
          :y="e.y + 4"
          class="text-[11px]"
          fill="var(--ui-text)"
        >{{ e.label }}</text>

        <!-- Cruz del ratón -->
        <g v-if="punto">
          <line
            :x1="x(punto.k)"
            :x2="x(punto.k)"
            :y1="M.t"
            :y2="M.t + alto"
            stroke="var(--ui-text-muted)"
          />
          <template
            v-for="s in series"
            :key="s.key"
          >
            <circle
              v-if="valor(punto, s.key) > 0"
              :cx="x(punto.k)"
              :cy="y(valor(punto, s.key))"
              r="4.5"
              :fill="s.color"
              stroke="var(--ui-bg)"
              stroke-width="2"
            />
          </template>
        </g>
        <!-- Zona de ratón (más grande que las líneas) -->
        <rect
          :x="M.l - 6"
          :y="M.t"
          :width="ancho + 12"
          :height="alto"
          fill="transparent"
          class="cursor-pointer"
        />
      </svg>

      <div
        v-if="punto"
        class="pointer-events-none absolute top-2 z-10 w-56 rounded-md border border-default bg-default/95 p-2 text-xs shadow-lg"
        :style="x(punto.k) >= M.l + ancho / 2 ? { left: '4.5rem' } : { right: '5.5rem' }"
      >
        <p class="font-medium">
          {{ punto.k ? nombreMes(punto.mes) : 'Hoy' }}
        </p>
        <p class="text-muted">
          Ahorros: {{ euros(punto.ahorros) }}
        </p>
        <dl class="mt-1 grid grid-cols-[auto_1fr_auto] items-center gap-x-1.5 gap-y-0.5 tabular-nums">
          <template
            v-for="s in series"
            :key="s.key"
          >
            <span
              class="inline-block size-2 rounded-full"
              :style="{ background: s.color }"
            />
            <dt>
              {{ s.label }}<span
                v-if="s.key === 'aval' && punto.viaAval"
                class="text-muted"
              > ({{ { junta: 'Junta', ico: 'ICO', familiar: 'familia' }[punto.viaAval] }})</span>
            </dt>
            <dd class="text-right">
              {{ s.key === 'aval' && punto.aval == null ? 'sin aval' : valor(punto, s.key) ? mil(valor(punto, s.key)) : 'no llegas' }}
            </dd>
          </template>
        </dl>
        <p class="mt-1 text-muted">
          Clic: comprar este mes
        </p>
      </div>
    </div>

    <details class="text-xs">
      <summary class="cursor-pointer text-muted">
        Ver en tabla
      </summary>
      <div class="mt-2 max-h-72 overflow-auto">
        <table class="w-full tabular-nums">
          <thead class="text-muted">
            <tr>
              <th class="text-left font-normal">
                Mes
              </th>
              <th class="text-right font-normal">
                Ahorros
              </th>
              <th
                v-for="s in series"
                :key="s.key"
                class="text-right font-normal"
              >
                {{ s.label }}
              </th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="p in puntos"
              :key="p.k"
              :class="p.mes === compra ? 'font-semibold' : ''"
            >
              <td>{{ p.k ? nombreMes(p.mes) : 'Hoy' }}</td>
              <td class="text-right">
                {{ euros(p.ahorros) }}
              </td>
              <td
                v-for="s in series"
                :key="s.key"
                class="text-right"
              >
                {{ valor(p, s.key) ? mil(valor(p, s.key)) : '—' }}
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </details>
  </div>
</template>
