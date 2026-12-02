<script setup lang="ts">
const props = defineProps<{ v: Valorada, mia?: MiMarca }>()
const emit = defineEmits<{ marcar: [cambio: Partial<MiMarca>] }>()

const enlace = computed(() => `/viviendas/${props.v.fuente}/${encodeURIComponent(props.v.id)}`)
const lugar = computed(() => props.v.barrio ?? (props.v.barrios_posibles.length ? props.v.zona_portal : null) ?? props.v.zona_portal ?? 'Zona sin identificar')
const extras = computed(() => props.v.marcas.filter(m => MARCA[m]).slice(0, 4))
const colorCoste = computed(() => ({ ok: 'success', justo: 'warning', fuera: 'error' } as const)[props.v.coste.nivel ?? 'fuera'])
const bajada = computed(() => {
  const h = props.v.historial_precio
  return h.length > 1 ? h[0]!.precio - h[h.length - 1]!.precio : 0
})
const fallo = ref(false)

function alterna(estado: NonNullable<MiMarca['estado']>) {
  emit('marcar', { estado: props.mia?.estado === estado ? undefined : estado })
}
</script>

<template>
  <UCard
    :ui="{ root: 'overflow-hidden flex flex-col', body: 'p-0 sm:p-0 flex-1 flex flex-col', footer: 'p-2 sm:px-3' }"
    :class="{ 'opacity-60': v.triaje === 'descartada' || v.estado_anuncio === 'retirado' || mia?.estado === 'descartada' }"
  >
    <NuxtLink
      :to="enlace"
      class="relative block aspect-[16/10] bg-muted"
    >
      <img
        v-if="v.img && !fallo"
        :src="v.img"
        :alt="v.titulo"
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
        :color="colorNota(v.nota)"
        variant="solid"
        size="lg"
        class="absolute top-2 left-2 font-bold"
      >
        {{ num(v.nota) }}
      </UBadge>
      <div class="absolute top-2 right-2 flex gap-1">
        <UBadge
          v-if="v.estado_anuncio === 'retirado'"
          color="neutral"
          variant="solid"
        >
          Retirado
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
          v-if="bajada > 0"
          color="success"
          variant="solid"
          icon="i-lucide-trending-down"
        >
          −{{ euros(bajada) }}
        </UBadge>
      </div>
    </NuxtLink>

    <div class="p-3 flex-1 flex flex-col gap-2">
      <div class="flex items-baseline justify-between gap-2">
        <span class="text-lg font-semibold">{{ v.precio ? euros(v.precio) : 'Sin precio' }}</span>
        <span class="text-xs text-muted">{{ FUENTES[v.fuente] ?? v.fuente }}</span>
      </div>
      <NuxtLink
        :to="enlace"
        class="text-sm text-toned line-clamp-1 hover:underline"
      >
        {{ lugar }}<span
          v-if="v.calle"
          class="text-muted"
        > · {{ v.calle }}</span>
      </NuxtLink>
      <div class="text-sm text-muted flex flex-wrap gap-x-3">
        <span v-if="v.m2">{{ num(v.m2) }} m²</span>
        <span v-if="v.hab">{{ v.hab }} dorm.</span>
        <span>{{ v.categoria === 'casa' ? 'Casa' : v.obra_nueva ? 'Obra nueva' : 'Piso' }}</span>
        <span v-if="!v.obra_nueva">{{ ESTADO[v.estado] }}</span>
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

      <div class="mt-auto pt-1 grid grid-cols-3 gap-1 text-center text-xs">
        <div class="rounded bg-elevated p-1">
          <div class="text-muted">
            Zona
          </div>
          <div
            :class="v.notaZona == null ? 'text-dimmed' : TEXTO_COLOR[colorNota(v.notaZona)]"
            class="font-semibold"
          >
            {{ v.notaZona == null ? '?' : num(v.notaZona) }}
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
            {{ v.coste.total ? `${num(v.coste.total / 1000)}k` : '?' }}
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
        v-if="v.motivos.length"
        class="text-xs text-error line-clamp-2"
      >
        <UIcon
          name="i-lucide-circle-x"
          class="align-middle"
        /> {{ v.motivos.join(' · ') }}
      </p>
    </div>

    <template #footer>
      <div class="flex items-center gap-1">
        <UTooltip text="Me interesa">
          <UButton
            icon="i-lucide-heart"
            size="sm"
            :color="mia?.estado === 'favorita' ? 'error' : 'neutral'"
            :variant="mia?.estado === 'favorita' ? 'soft' : 'ghost'"
            aria-label="Me interesa"
            @click="alterna('favorita')"
          />
        </UTooltip>
        <UTooltip text="Visitada">
          <UButton
            icon="i-lucide-footprints"
            size="sm"
            :color="mia?.estado === 'visitada' ? 'primary' : 'neutral'"
            :variant="mia?.estado === 'visitada' ? 'soft' : 'ghost'"
            aria-label="Visitada"
            @click="alterna('visitada')"
          />
        </UTooltip>
        <UTooltip text="Descartar">
          <UButton
            icon="i-lucide-thumbs-down"
            size="sm"
            :color="mia?.estado === 'descartada' ? 'warning' : 'neutral'"
            :variant="mia?.estado === 'descartada' ? 'soft' : 'ghost'"
            aria-label="Descartar"
            @click="alterna('descartada')"
          />
        </UTooltip>
        <UButton
          :to="v.url"
          target="_blank"
          icon="i-lucide-external-link"
          size="sm"
          color="neutral"
          variant="ghost"
          class="ml-auto"
          label="Anuncio"
        />
      </div>
    </template>
  </UCard>
</template>
