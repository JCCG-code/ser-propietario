<script setup lang="ts">
const route = useRoute()
const { filas, pesos, modo } = useBarrios()
const { yo } = useYo()
const objetivo = computed(() => yo.value?.presupuesto.objetivo ?? 0)

const b = computed(() => filas.value.find(f => f.slug === route.params.slug))
if (!b.value && !(modo.value === 'casa')) {
  throw createError({ statusCode: 404, statusMessage: 'Zona no encontrada', fatal: true })
}
useSeoMeta({ title: () => b.value?.nombre ?? 'Zona' })

const total = computed(() => Object.values(pesos.value.principal).reduce((a, c) => a + c, 0) || 1)

const queQuedaParaReforma = computed(() => b.value ? objetivo.value - b.value.coste_75m2 : 0)

const epocas = computed(() => b.value
  ? [
      { label: 'Antes de 1940', v: b.value.pre1940 },
      { label: '1940–1959', v: b.value.p1940_59 },
      { label: '1960–1979', v: b.value.p1960_79 },
      { label: '1980–2005', v: b.value.p1980_2005 },
      { label: 'Desde 2006', v: b.value.post2006 }
    ]
  : [])

const explica: Record<Criterio, (f: Fila) => string> = {
  construccion: f => `La mitad de las viviendas son de ${f.anio_mediano} o anteriores. ${f.unifamiliar} % son casas.`,
  precio: f => `${num(f.eur_m2)} €/m² de media en la zona de idealista «${f.zona_idealista}».`,
  seguridad: f => f.seguridad < 100 ? 'Está en el mapa oficial de zonas desfavorecidas de la Junta de Andalucía.' : 'No está en el mapa oficial de zonas desfavorecidas.',
  aparcamiento: f => f.aparcamiento >= 70 ? 'Muchos edificios modernos y casas: es fácil encontrar cochera.' : f.aparcamiento >= 40 ? 'Cochera posible, pero no en todas las viviendas.' : 'Zona antigua o del centro: la cochera es rara y cara.',
  acceso: f => `${f.andar_min} min andando a las Tendillas y ${num(f.ronda_min, 1)} min en coche hasta la Ronda Oeste.`,
  vida: f => `Tranquilidad ${Math.round(f.ruido)}/100 · servicios cerca ${Math.round(f.servicios)}/100 · árboles y parques ${Math.round(f.verde)}/100.`
}
</script>

<template>
  <UContainer
    v-if="b"
    class="py-8"
  >
    <UPageHeader
      :title="b.nombre"
      :description="b.tipo === 'barrio' ? `Distrito ${b.distrito}` : 'Pedanía de Córdoba'"
    >
      <template #headline>
        <UButton
          to="/motor"
          label="Motor: todas las zonas"
          icon="i-lucide-arrow-left"
          variant="link"
          color="neutral"
          class="px-0"
        />
      </template>
    </UPageHeader>

    <div class="grid gap-6 py-8 md:grid-cols-3">
      <UCard>
        <p class="text-sm text-muted">
          Nota ({{ modo === 'piso' ? 'pisos' : 'casas' }})
        </p>
        <p class="text-4xl font-bold text-highlighted tabular-nums">
          {{ num(b.nota, 1) }}
        </p>
        <p class="text-sm text-muted">
          Puesto {{ b.puesto }} de {{ filas.length }}
        </p>
      </UCard>
      <UCard>
        <p class="text-sm text-muted">
          Piso tipo de 75 m² con impuestos y gastos
        </p>
        <p class="text-4xl font-bold text-highlighted tabular-nums">
          {{ euros(b.coste_75m2) }}
        </p>
        <p
          class="text-sm"
          :class="queQuedaParaReforma > 0 ? 'text-muted' : 'text-error'"
        >
          {{ queQuedaParaReforma > 0 ? `Quedan ${euros(queQuedaParaReforma)} para reformar hasta tu objetivo (${euros(objetivo)})` : `Se pasa de tu objetivo (${euros(objetivo)}) sin reformar` }}
        </p>
      </UCard>
      <UCard>
        <p class="text-sm text-muted">
          Riesgos
        </p>
        <p
          class="text-4xl font-bold tabular-nums"
          :class="b.resta >= 5 ? 'text-error' : b.resta >= 0.5 ? 'text-warning' : 'text-success'"
        >
          {{ b.resta >= 0.5 ? `−${num(b.resta, 1)}` : 'Ninguno' }}
        </p>
        <p class="text-sm text-muted">
          Puntos restados por inundación o parcelas rústicas
        </p>
      </UCard>
    </div>

    <UPageCard
      title="Por qué tiene esta nota"
      variant="outline"
    >
      <ul class="divide-y divide-default">
        <li
          v-for="c in CRITERIOS"
          :key="c.key"
          class="flex items-start gap-4 py-3"
        >
          <UIcon
            :name="c.icon"
            class="mt-0.5 size-5 shrink-0 text-muted"
          />
          <div class="min-w-0 flex-1">
            <p class="font-medium text-highlighted">
              {{ c.label }}
              <span class="text-sm font-normal text-muted">· cuenta un {{ Math.round(100 * pesos.principal[c.key] / total) }} %</span>
            </p>
            <p class="text-sm text-muted">
              {{ explica[c.key](b) }}
            </p>
          </div>
          <UBadge
            :label="String(c.key === 'vida' ? b.vidaRecalc : Math.round(b[c.key]))"
            :color="colorNota(c.key === 'vida' ? b.vidaRecalc : b[c.key])"
            variant="subtle"
            size="lg"
            class="tabular-nums"
          />
        </li>
      </ul>
    </UPageCard>

    <div class="grid gap-6 py-6 md:grid-cols-2">
      <UPageCard
        title="Cuándo se construyó"
        description="Porcentaje de viviendas por época (Catastro). La época no lo decide todo, pero indica qué revisar."
        variant="outline"
      >
        <div class="space-y-3">
          <div
            v-for="e in epocas"
            :key="e.label"
            class="space-y-1"
          >
            <div class="flex justify-between text-sm">
              <span>{{ e.label }}</span>
              <span class="tabular-nums text-muted">{{ e.v }} %</span>
            </div>
            <UProgress
              :model-value="e.v"
              size="sm"
            />
          </div>
          <p class="text-xs text-dimmed">
            Muestra: {{ num(b.viviendas) }} viviendas.
          </p>
        </div>
      </UPageCard>

      <UPageCard
        title="Inundaciones y suelo"
        description="Mapa oficial de zonas inundables (SNCZI) y viviendas en suelo rústico (Catastro)."
        variant="outline"
      >
        <ul class="space-y-3 text-sm">
          <li class="flex justify-between gap-4">
            <span>Viviendas en zona inundable por una crecida fuerte (cada ~100 años)</span>
            <span class="font-medium tabular-nums">{{ num(b.inund_t100, 1) }} %</span>
          </li>
          <li class="flex justify-between gap-4">
            <span>… por una crecida extrema (cada ~500 años)</span>
            <span class="font-medium tabular-nums">{{ num(b.inund_t500, 1) }} %</span>
          </li>
          <li class="flex justify-between gap-4">
            <span>Viviendas en suelo rústico (parcelas: difícil hipoteca)</span>
            <span class="font-medium tabular-nums">{{ num(b.suelo_rustico ?? 0, 1) }} %</span>
          </li>
        </ul>
        <UAlert
          v-if="b.resta >= 0.5"
          class="mt-4"
          color="warning"
          variant="subtle"
          icon="i-lucide-triangle-alert"
          title="Comprueba cada vivienda"
          description="Pide la nota simple y pregunta al banco si la financia. El mapa oficial no recoge los encharcamientos por lluvia."
        />
      </UPageCard>
    </div>
  </UContainer>
  <UContainer
    v-else
    class="py-16"
  >
    <UEmpty
      icon="i-lucide-house"
      title="Esta zona no aparece en el ranking de casas"
      description="Tiene menos de un 10 % de casas. Cambia a «Pisos» para verla."
      :actions="[{ label: 'Ver como piso', icon: 'i-lucide-building-2', onClick: () => { modo = 'piso' } }]"
    />
  </UContainer>
</template>
