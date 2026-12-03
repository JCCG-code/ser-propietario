<script setup lang="ts">
const props = defineProps<{ v: ViviendaValorada, seleccionada?: boolean }>()
const emit = defineEmits<{ marcar: [marca: Marca | null], selecciona: [si: boolean] }>()

const p = computed(() => props.v.principal)
const enlace = computed(() => `/viviendas/${props.v.id}`)
const lugar = computed(() => p.value.barrio ?? p.value.zona_portal ?? 'Zona sin identificar')
const extras = computed(() => p.value.marcas.filter(m => MARCA[m]).slice(0, 4))
const colorCoste = computed(() => ({ ok: 'success', justo: 'warning', fuera: 'error' } as const)[p.value.nivel ?? 'fuera'])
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
      </div>
    </NuxtLink>

    <div class="p-3 flex-1 flex flex-col gap-2">
      <div class="flex items-baseline justify-between gap-2">
        <span class="text-lg font-semibold">{{ p.precio ? euros(p.precio) : 'Sin precio' }}</span>
        <div class="flex flex-wrap justify-end gap-1">
          <UBadge
            v-for="a in v.anuncios"
            :key="a.clave"
            :color="a.estado_anuncio === 'retirado' ? 'neutral' : 'primary'"
            variant="subtle"
            size="sm"
            :class="{ 'line-through': a.estado_anuncio === 'retirado' }"
          >
            {{ NOMBRE_WEB[a.fuente] ?? a.fuente }}{{ v.anuncios.length > 1 && a.precio ? ` ${num(a.precio / 1000)}k` : '' }}
          </UBadge>
        </div>
      </div>
      <NuxtLink
        :to="enlace"
        class="text-sm text-toned line-clamp-1 hover:underline"
      >
        {{ lugar }}<span
          v-if="p.calle"
          class="text-muted"
        > · {{ p.calle }}</span>
      </NuxtLink>
      <p
        v-if="p.promocion"
        class="text-xs text-muted line-clamp-1"
      >
        <UIcon
          name="i-lucide-building-2"
          class="align-middle"
        /> {{ p.promocion }}<span v-if="p.unidad"> · {{ p.unidad }}</span>
      </p>
      <div class="text-sm text-muted flex flex-wrap gap-x-3">
        <span v-if="p.m2">{{ num(p.m2) }} m²</span>
        <span v-if="p.hab">{{ p.hab }} dorm.</span>
        <span>{{ p.categoria === 'casa' ? 'Casa' : p.obra_nueva ? 'Obra nueva' : 'Piso' }}</span>
        <span v-if="!p.obra_nueva">{{ ESTADO[p.estado] }}</span>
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
      </div>

      <UAlert
        v-if="v.duplicados.length"
        color="warning"
        variant="subtle"
        icon="i-lucide-copy"
        :title="v.duplicados.length > 1 ? `${v.duplicados.length} posibles duplicados` : 'Posible misma casa en otro anuncio'"
        :ui="{ root: 'p-2', title: 'text-xs' }"
        :actions="[{ label: 'Decidir', to: enlace, size: 'xs', color: 'warning', variant: 'soft' }]"
      />

      <div class="mt-auto pt-1 grid grid-cols-3 gap-1 text-center text-xs">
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
            Con todo
          </div>
          <div
            :class="TEXTO_COLOR[colorCoste]"
            class="font-semibold"
          >
            {{ p.coste.total ? `${num(p.coste.total / 1000)}k` : '?' }}
          </div>
        </div>
        <div class="rounded bg-elevated p-1">
          <div class="text-muted">
            Calidad
          </div>
          <div
            :class="v.analisis ? TEXTO_COLOR[COLOR_VEREDICTO[v.analisis.veredicto]] : 'text-dimmed'"
            class="font-semibold"
          >
            {{ v.analisis ? TEXTO_VEREDICTO[v.analisis.veredicto] : 'Sin analizar' }}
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
            :variant="v.marca === 'favorita' ? 'soft' : 'ghost'"
            aria-label="Me interesa"
            @click="alterna('favorita')"
          />
        </UTooltip>
        <UTooltip text="Visitada">
          <UButton
            icon="i-lucide-footprints"
            size="sm"
            :color="v.marca === 'visitada' ? 'primary' : 'neutral'"
            :variant="v.marca === 'visitada' ? 'soft' : 'ghost'"
            aria-label="Visitada"
            @click="alterna('visitada')"
          />
        </UTooltip>
        <UTooltip text="Descartar">
          <UButton
            icon="i-lucide-thumbs-down"
            size="sm"
            :color="v.marca === 'descartada' ? 'warning' : 'neutral'"
            :variant="v.marca === 'descartada' ? 'soft' : 'ghost'"
            aria-label="Descartar"
            @click="alterna('descartada')"
          />
        </UTooltip>
        <div class="ml-auto flex items-center">
          <TelefonoAnunciante
            :a="p"
            compacto
          />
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
        </div>
      </div>
    </template>
  </UCard>
</template>
