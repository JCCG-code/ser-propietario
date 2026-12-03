<script setup lang="ts">
// Franja fija bajo la cabecera mientras hay un escaneo: se ve en todas las páginas y con scroll.
// Al terminar enseña el resumen unos segundos. Además pone el avance en el título de la pestaña.
const { tanda, enCurso, recienAcabado, deteniendo, resumen, actual, totalWebs, porcentaje, detener, arranca, para } = useEscaneo()
onMounted(arranca)
onBeforeUnmount(para)

const visible = computed(() => enCurso.value || recienAcabado.value)
const numWeb = computed(() => {
  const i = tanda.value?.escaneos.findIndex(e => e.estado === 'en_curso') ?? -1
  return i >= 0 ? i + 1 : tanda.value?.escaneos.length ?? 0
})
const paso = computed(() => {
  const p = actual.value?.progreso
  if (!p) return 'Empezando…'
  return p.nota ?? (p.total ? `${p.hecho} de ${p.total}` : `${p.hecho}`)
})
const parcial = computed(() => {
  const p = actual.value?.progreso
  return p?.total ? Math.round(100 * p.hecho / p.total) : null
})

// Altura de la barra en una variable CSS: los paneles fijos (Motor, ficha) se colocan debajo de ella
const barra = useTemplateRef<HTMLElement>('barra')
let obs: ResizeObserver | undefined
watch(barra, (el) => {
  obs?.disconnect()
  const pon = (h: number) => document.documentElement.style.setProperty('--barra-escaneo', `${h}px`)
  if (!el) return pon(0)
  obs = new ResizeObserver(() => pon(el.offsetHeight))
  obs.observe(el)
})
onBeforeUnmount(() => obs?.disconnect())

useHead({ titleTemplate: t => (enCurso.value && porcentaje.value != null ? `(${porcentaje.value} %) ` : '') + (t ? `${t} · Ser propietario` : 'Ser propietario') })
</script>

<template>
  <Transition
    enter-from-class="-translate-y-full opacity-0"
    leave-to-class="-translate-y-full opacity-0"
    enter-active-class="transition duration-200"
    leave-active-class="transition duration-200"
  >
    <div
      v-if="visible"
      ref="barra"
      class="sticky top-(--ui-header-height) z-40 border-b border-default bg-default/90 backdrop-blur"
      role="status"
      aria-live="polite"
    >
      <UContainer class="flex items-center gap-3 py-2 text-sm">
        <template v-if="enCurso">
          <UIcon
            name="i-lucide-radar"
            class="size-4 shrink-0 animate-pulse text-primary"
          />
          <span class="shrink-0 font-medium">
            Escaneando {{ NOMBRE_WEB[actual?.fuente ?? ''] ?? '' }}
            <span class="hidden text-muted sm:inline">· web {{ numWeb }} de {{ totalWebs }}</span>
          </span>
          <span class="hidden min-w-0 flex-1 truncate text-muted md:inline">{{ paso }}</span>
          <div class="flex min-w-24 flex-1 items-center gap-2 md:max-w-64">
            <UProgress
              :model-value="parcial"
              size="sm"
              class="flex-1"
            />
            <span class="w-10 text-right text-xs tabular-nums text-muted">{{ porcentaje ?? 0 }} %</span>
          </div>
          <UButton
            label="Detener"
            icon="i-lucide-circle-stop"
            color="error"
            variant="ghost"
            size="xs"
            :loading="deteniendo"
            @click="detener"
          />
        </template>
        <template v-else>
          <UIcon
            name="i-lucide-circle-check"
            class="size-4 shrink-0 text-success"
          />
          <span class="font-medium">Escaneo terminado</span>
          <span class="min-w-0 flex-1 truncate text-muted">{{ resumen }}</span>
        </template>
      </UContainer>
    </div>
  </Transition>
</template>
