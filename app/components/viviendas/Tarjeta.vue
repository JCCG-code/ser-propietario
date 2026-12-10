<script setup lang="ts">
const props = defineProps<{ v: ViviendaValorada, seleccionada?: boolean }>()
const emit = defineEmits<{ marcar: [marca: Marca | null], selecciona: [si: boolean], exterior: [si: boolean] }>()

const p = computed(() => props.v.principal)
const enlace = computed(() => `/viviendas/${props.v.id}`)
const lugar = computed(() => p.value.barrio ?? p.value.zona_portal ?? 'Zona sin identificar')
// Enlace a Google Maps con el nombre del barrio (o la zona del portal si no hay barrio)
const zonaMaps = computed(() => p.value.barrio ?? p.value.zona_portal)
const todosExtras = computed(() => extrasDe(p.value, props.v))
const extras = computed(() => todosExtras.value.slice(0, 4))
const tipo = computed(() => p.value.obra_nueva ? 'Obra nueva' : p.value.tipo ?? (p.value.categoria === 'casa' ? 'Casa' : 'Piso'))
const planta = computed(() => {
  const x = p.value.planta
  if (!x || p.value.categoria === 'casa') return null
  return /^\d+$/.test(x) ? `${x}ª planta` : x
})
const colorCoste = computed(() => COLOR_NIVEL[p.value.nivel ?? 'fuera'])
// Cuota de la hipoteca con el nivel en que ya cabe (o, si hoy no, con el más alto que tengas)
const { hoy } = useFinanzas()
const cuota = computed(() => {
  const f = hoy(props.v)
  if (!f) return null
  const e = f.encajes[f.mejor ?? (f.encajes.aval ? 'aval' : 'maximo')]
  return e?.cuota ? Math.round(e.cuota) : null
})
// Anuncios distintos que podrían ser esta misma casa (una sugerencia por cada pareja: se cuentan los de enfrente)
const repetidas = computed(() => {
  const propia = new Set(props.v.anuncios.map(a => a.clave))
  return new Set(props.v.duplicados.map(d => (propia.has(d.a) ? d.b : d.a))).size
})
const etiquetas = computed(() => props.v.cambios.map(etiquetaCambio).filter((e): e is Etiqueta => !!e))
// Sin cambios en el último escaneo: diferencia total desde que se vio por primera vez
const desdeInicio = computed(() => {
  const h = p.value.historial_precio
  return h.length > 1 ? h[h.length - 1]!.precio - h[0]!.precio : 0
})
const apagada = computed(() => props.v.retirada || props.v.marca === 'descartada' || p.value.triaje === 'descartada')
const fallo = ref(false)

function alterna(m: Marca) {
  emit('marcar', props.v.marca === m ? null : m)
}
</script>

<template>
  <UCard
    :ui="{ root: 'overflow-hidden flex flex-col', body: 'p-0 sm:p-0 flex-1 flex flex-col', footer: 'p-2 sm:px-3' }"
    :class="[{ 'opacity-60 grayscale-[.6]': apagada }, seleccionada ? 'ring-2 ring-primary' : '']"
  >
    <NuxtLink
      :to="enlace"
      class="relative block aspect-[16/10] bg-muted"
    >
      <img
        v-if="p.img && !fallo"
        :src="p.img"
        :alt="p.titulo"
        loading="lazy"
        referrerpolicy="no-referrer"
        class="size-full object-cover"
        @error="fallo = true"
      >
      <div
        v-else
        class="size-full flex items-center justify-center text-dimmed"
      >
        <UIcon
          name="i-lucide-image-off"
          class="size-8"
        />
      </div>
      <UBadge
        :color="colorNota(p.nota)"
        variant="solid"
        size="lg"
        class="absolute top-2 left-2 font-bold"
      >
        {{ num(p.nota) }}
      </UBadge>
      <div class="absolute top-2 right-2 flex flex-wrap justify-end gap-1 max-w-[75%]">
        <UBadge
          v-if="v.retirada && !etiquetas.some(e => e.texto === 'Retirada')"
          color="neutral"
          variant="solid"
        >
          Retirada
        </UBadge>
        <UBadge
          v-if="p.deshabilitada"
          color="neutral"
          variant="solid"
          icon="i-lucide-ban"
        >
          Fuera de presupuesto
        </UBadge>
        <UBadge
          v-if="p.nivel === 'aval'"
          color="info"
          variant="solid"
          icon="i-lucide-handshake"
        >
          Con aval
        </UBadge>
        <UBadge
          v-for="e in etiquetas"
          :key="e.texto"
          :color="e.color"
          variant="solid"
          :icon="e.icon"
        >
          {{ e.texto }}
        </UBadge>
        <UBadge
          v-if="!etiquetas.length && desdeInicio"
          :color="desdeInicio < 0 ? 'success' : 'error'"
          variant="solid"
          :icon="desdeInicio < 0 ? 'i-lucide-trending-down' : 'i-lucide-trending-up'"
        >
          {{ desdeInicio < 0 ? '−' : '+' }}{{ euros(Math.abs(desdeInicio)) }}
        </UBadge>
        <UBadge
          v-if="v.analisis"
          :color="COLOR_VEREDICTO[v.analisis.veredicto]"
          variant="solid"
          icon="i-lucide-clipboard-check"
        >
          Analizada
        </UBadge>
        <UBadge
          v-if="v.anuncios.some(tieneModelo)"
          color="neutral"
          variant="solid"
          icon="i-lucide-box"
        >
          3D
        </UBadge>
      </div>
    </NuxtLink>

    <div class="p-3 flex-1 flex flex-col gap-2">
      <div class="flex items-baseline justify-between gap-2">
        <span class="text-xl font-semibold tabular-nums">{{ p.precio ? euros(p.precio) : 'Sin precio' }}</span>
        <span class="truncate text-xs text-muted">
          <template
            v-for="(a, i) in v.anuncios"
            :key="a.clave"
          ><span v-if="i"> · </span><span :class="{ 'line-through': a.estado_anuncio === 'retirado' }">{{ NOMBRE_WEB[a.fuente] ?? a.fuente }}</span></template>
        </span>
      </div>
      <NuxtLink
        :to="enlace"
        class="line-clamp-1 font-medium hover:underline"
      >
        {{ tipo }}<span
          v-if="p.calle"
          class="font-normal text-muted"
        > · {{ p.calle }}</span>
      </NuxtLink>
      <component
        :is="zonaMaps ? 'a' : 'p'"
        :href="zonaMaps ? enlaceMaps(zonaMaps) : undefined"
        :target="zonaMaps ? '_blank' : undefined"
        rel="noopener"
        :title="zonaMaps ? `Ver ${zonaMaps} en Google Maps` : undefined"
        class="-mt-1 flex w-fit max-w-full items-center gap-1 text-sm"
        :class="[p.barrio ? 'text-toned' : 'text-muted', zonaMaps ? 'hover:text-primary hover:underline' : '']"
      >
        <UIcon
          name="i-lucide-map-pin"
          class="size-3.5 shrink-0"
        />
        <span class="truncate">{{ lugar }}</span>
        <UIcon
          v-if="zonaMaps"
          name="i-lucide-external-link"
          class="size-3 shrink-0 opacity-60"
        />
      </component>
      <p
        v-if="p.promocion"
        class="text-xs text-muted line-clamp-1"
      >
        <UIcon
          name="i-lucide-building-2"
          class="align-middle"
        /> {{ p.promocion }}<span v-if="p.unidad"> · {{ p.unidad }}</span>
      </p>
      <div class="flex flex-wrap gap-x-3 text-sm text-muted">
        <span v-if="p.m2">{{ num(p.m2) }} m²</span>
        <span v-if="p.hab">{{ p.hab }} dorm.</span>
        <span v-if="p.banos">{{ p.banos }} {{ p.banos === 1 ? 'baño' : 'baños' }}</span>
        <span v-if="planta">{{ planta }}</span>
        <span v-if="!p.obra_nueva && p.estado !== 'desconocido'">{{ ESTADO[p.estado] }}</span>
      </div>

      <div
        v-if="extras.length"
        class="flex flex-wrap gap-1"
      >
        <UBadge
          v-for="m in extras"
          :key="m"
          :icon="MARCA[m]!.icon"
          :label="MARCA[m]!.label"
          color="neutral"
          variant="subtle"
          size="sm"
        />
        <UBadge
          v-if="todosExtras.length > extras.length"
          :label="`+${todosExtras.length - extras.length}`"
          color="neutral"
          variant="subtle"
          size="sm"
        />
      </div>

      <UAlert
        v-if="v.exteriorEstado === 'revisar'"
        color="info"
        variant="subtle"
        icon="i-lucide-cat"
        title="¿Tiene patio, terraza o azotea?"
        description="El anuncio no lo dice: mira las fotos."
        :ui="{ root: 'p-2', title: 'text-xs', description: 'text-xs' }"
        :actions="[
          { label: 'Sí', icon: 'i-lucide-check', size: 'xs', color: 'info', variant: 'soft', onClick: () => emit('exterior', true) },
          { label: 'No', icon: 'i-lucide-x', size: 'xs', color: 'neutral', variant: 'soft', onClick: () => emit('exterior', false) }
        ]"
      />

      <UAlert
        v-if="v.duplicados.length"
        color="warning"
        variant="subtle"
        icon="i-lucide-copy"
        :title="repetidas > 1 ? `${repetidas} posibles repetidas` : 'Posible repetida'"
        :ui="{ root: 'p-2', title: 'text-xs' }"
        :actions="[{ label: 'Decidir', to: enlace, size: 'xs', color: 'warning', variant: 'soft' }]"
      />

      <div
        class="mt-auto grid gap-1 pt-1 text-center text-xs"
        :class="v.analisis ? 'grid-cols-3' : 'grid-cols-2'"
      >
        <div class="rounded bg-elevated p-1">
          <div class="text-muted">
            Zona
          </div>
          <div
            :class="p.notaZona == null ? 'text-dimmed' : TEXTO_COLOR[colorNota(p.notaZona)]"
            class="font-semibold"
          >
            {{ p.notaZona == null ? '?' : num(p.notaZona) }}
          </div>
        </div>
        <div class="rounded bg-elevated p-1">
          <div class="text-muted">
            Coste total
          </div>
          <div
            :class="TEXTO_COLOR[colorCoste]"
            class="font-semibold"
          >
            {{ p.coste.total ? `${num(p.coste.total / 1000)}k` : '?' }}
          </div>
          <div
            v-if="cuota"
            class="text-[10px] text-muted"
            title="Cuota de la hipoteca, según tus números de Finanzas"
          >
            ≈ {{ num(cuota) }} €/mes
          </div>
        </div>
        <div
          v-if="v.analisis"
          class="rounded bg-elevated p-1"
        >
          <div class="text-muted">
            Calidad
          </div>
          <div
            :class="TEXTO_COLOR[COLOR_VEREDICTO[v.analisis.veredicto]]"
            class="font-semibold"
          >
            {{ TEXTO_VEREDICTO[v.analisis.veredicto] }}
          </div>
        </div>
      </div>

      <p
        v-if="p.motivos.length"
        class="text-xs text-error line-clamp-2"
      >
        <UIcon
          name="i-lucide-circle-x"
          class="align-middle"
        /> {{ p.motivos.join(' · ') }}
      </p>
    </div>

    <template #footer>
      <div class="flex items-center gap-1">
        <UCheckbox
          :model-value="seleccionada"
          aria-label="Seleccionar"
          class="mr-1"
          @update:model-value="x => emit('selecciona', x === true)"
        />
        <UTooltip text="Me interesa">
          <UButton
            icon="i-lucide-heart"
            size="sm"
            :color="v.marca === 'favorita' ? 'error' : 'neutral'"
            :variant="v.marca === 'favorita' ? 'solid' : 'ghost'"
            aria-label="Me interesa"
            @click="alterna('favorita')"
          />
        </UTooltip>
        <UTooltip text="Visitada">
          <UButton
            icon="i-lucide-footprints"
            size="sm"
            :color="v.marca === 'visitada' ? 'primary' : 'neutral'"
            :variant="v.marca === 'visitada' ? 'solid' : 'ghost'"
            aria-label="Visitada"
            @click="alterna('visitada')"
          />
        </UTooltip>
        <UTooltip text="Descartar">
          <UButton
            icon="i-lucide-thumbs-down"
            size="sm"
            :color="v.marca === 'descartada' ? 'warning' : 'neutral'"
            :variant="v.marca === 'descartada' ? 'solid' : 'ghost'"
            aria-label="Descartar"
            @click="alterna('descartada')"
          />
        </UTooltip>
        <div class="ml-auto flex items-center">
          <TelefonoAnunciante
            :a="p"
            compacto
          />
          <UTooltip :text="`Abrir el anuncio en ${NOMBRE_WEB[p.fuente] ?? p.fuente}`">
            <UButton
              v-if="p.url"
              :to="p.url"
              target="_blank"
              icon="i-lucide-external-link"
              size="sm"
              color="neutral"
              variant="ghost"
              label="Anuncio"
            />
          </UTooltip>
        </div>
      </div>
    </template>
  </UCard>
</template>
