<script setup lang="ts">
// Modelo 3D de una vivienda: si alguno de sus anuncios lo tiene, el paseo (dentro de la ficha y a
// pantalla completa); si no, el comando para que Claude lo genere desde el plano del anuncio.
// Mientras Claude lo genera (uno detrás de otro en el mismo Blender), la cola y el paso en que va.
const props = defineProps<{ viviendaId: number, anuncios: AnuncioApp[], principal: string }>()

const generado = computed(() => props.anuncios.find(tieneModelo))
const slug = computed(() => generado.value?.modelo?.slug ?? null)
// Modelo sacado de un croquis sin medidas (scripts/modelo.mjs generado … --aproximado)
const aproximado = computed(() => {
  const m = generado.value?.modelo
  return m?.estado === 'generado' && m.motivo?.startsWith('Aproximado: ') ? m.motivo.slice(12) : null
})
// Para generarlo: mejor el anuncio que trae plano; si ninguno, el principal (Claude buscará el plano en sus fotos)
const objetivo = computed(() => props.anuncios.find(a => a.plano) ?? props.anuncios.find(a => a.clave === props.principal) ?? props.anuncios[0]!)
const fallido = computed(() => props.anuncios.find(a => a.modelo?.estado === 'no_se_puede'))
const bloqueado = computed(() => props.anuncios.find(a => a.modelo?.estado === 'bloqueado'))
const comando = computed(() => `/generate-blender-model ${objetivo.value.clave}`)

const viendo = ref(false) // el visor pesa unos MB: se carga al pedirlo
const regenerar = ref(false)

// Cola: se consulta cada 4 s con la ficha abierta (el comando lo lanza el usuario en Claude Code, la app no se entera)
interface EnCola { clave: string, estado: 'en_cola' | 'generando', motivo: string | null, paso: number | null, parado: boolean, delante: number }
const { data: cola, refresh: refrescaCola } = useFetch<EnCola[]>('/api/modelos/cola', { key: 'modelos-cola', default: () => [] })
const claves = computed(() => new Set(props.anuncios.map(a => a.clave)))
const mio = computed(() => cola.value.find(c => claves.value.has(c.clave)) ?? null)
const enCurso = computed(() => (mio.value && !mio.value.parado ? mio.value : null))
const parado = computed(() => mio.value?.parado ? mio.value : null)
let reloj: ReturnType<typeof setInterval> | undefined
onMounted(() => (reloj = setInterval(() => void refrescaCola(), 4000)))
onBeforeUnmount(() => clearInterval(reloj))
// Al salir de la cola (generado, no se puede o bloqueado), recargar la vivienda para enseñar el resultado
watch(() => mio.value?.clave, (ahora, antes) => {
  if (antes && !ahora) void refreshNuxtData('viviendas')
})
</script>

<template>
  <UCard>
    <template #header>
      <div class="flex items-center gap-2">
        <UIcon
          name="i-lucide-box"
          class="size-5"
        />
        <h3 class="font-semibold">
          Modelo 3D
        </h3>
        <template v-if="slug">
          <UButton
            :to="`/modelos/${slug}?vivienda=${viviendaId}`"
            icon="i-lucide-maximize"
            label="Pantalla completa"
            color="neutral"
            variant="outline"
            size="sm"
            class="ml-auto"
          />
          <UDropdownMenu :items="[[{ label: 'Volver a generarlo', icon: 'i-lucide-refresh-cw', onSelect: () => (regenerar = !regenerar) }]]">
            <UButton
              icon="i-lucide-ellipsis-vertical"
              color="neutral"
              variant="ghost"
              size="sm"
              aria-label="Más opciones"
            />
          </UDropdownMenu>
        </template>
      </div>
    </template>

    <div
      v-if="enCurso"
      class="mb-3 flex flex-col gap-2 rounded-md bg-elevated p-3 text-sm"
    >
      <div class="flex items-center gap-2">
        <UIcon
          :name="enCurso.estado === 'generando' ? 'i-lucide-loader-circle' : 'i-lucide-hourglass'"
          class="size-4"
          :class="{ 'animate-spin': enCurso.estado === 'generando' }"
        />
        <span
          v-if="enCurso.estado === 'en_cola'"
          class="font-medium"
        >
          En cola: {{ enCurso.delante ? `${enCurso.delante} por delante` : 'empieza enseguida' }}
        </span>
        <span
          v-else
          class="font-medium"
        >
          {{ slug ? 'Regenerando' : 'Generando' }} · paso {{ enCurso.paso || 0 }} de {{ MODELO_PASOS }}
        </span>
        <span
          v-if="enCurso.estado === 'generando' && enCurso.motivo"
          class="text-muted"
        >— {{ enCurso.motivo }}</span>
      </div>
      <UProgress
        v-if="enCurso.estado === 'generando'"
        :model-value="enCurso.paso || 0"
        :max="MODELO_PASOS"
        size="sm"
      />
      <p class="text-xs text-muted">
        Claude lo está haciendo en Blender; los modelos se hacen de uno en uno. Se actualiza solo.
      </p>
    </div>
    <UAlert
      v-else-if="parado || bloqueado"
      class="mb-3"
      color="warning"
      variant="subtle"
      icon="i-lucide-circle-alert"
      :title="parado ? `Se cortó en el paso ${parado.paso || 0} de ${MODELO_PASOS}` : 'No se pudo terminar'"
      :description="(parado ? parado.motivo : bloqueado?.modelo?.motivo) ?? undefined"
    >
      <template #actions>
        <ComandoClaude :comando="comando" />
      </template>
    </UAlert>

    <template v-if="slug">
      <UAlert
        v-if="aproximado"
        class="mb-3"
        color="info"
        variant="subtle"
        icon="i-lucide-ruler"
        title="Medidas aproximadas (±10 %)"
        :description="`Sacadas de un croquis sin cotas: ${aproximado}`"
      />
      <div class="aspect-video overflow-hidden rounded-md">
        <VisorPaseo
          v-if="viendo"
          :slug="slug"
        />
        <button
          v-else
          type="button"
          class="flex size-full cursor-pointer flex-col items-center justify-center gap-2 bg-elevated text-muted hover:text-highlighted"
          @click="viendo = true"
        >
          <UIcon
            name="i-lucide-footprints"
            class="size-8"
          />
          <span class="font-medium">Pasear por la vivienda</span>
          <span class="text-xs">Medidas sacadas del plano; muebles orientativos</span>
        </button>
      </div>
      <div
        v-if="regenerar"
        class="mt-3 flex flex-col gap-1.5 text-sm text-muted"
      >
        <p>Para generarlo de nuevo (p. ej. con otro plano), con Blender abierto, pega esto en Claude Code:</p>
        <ComandoClaude :comando="comando" />
      </div>
    </template>

    <div
      v-else-if="!enCurso && !parado && !bloqueado"
      class="flex flex-col gap-2 text-sm"
    >
      <UAlert
        v-if="fallido"
        color="warning"
        variant="subtle"
        icon="i-lucide-circle-alert"
        title="No se pudo generar"
        :description="fallido.modelo?.motivo ?? undefined"
      />
      <p class="text-muted">
        <template v-if="objetivo.plano">
          Este anuncio trae plano. Con Blender abierto, pega esto en Claude Code
          {{ fallido ? 'para intentarlo de nuevo' : '' }}:
        </template>
        <template v-else>
          Este anuncio no trae plano: Claude buscará uno entre sus fotos y, si no lo hay o no se puede
          medir, te dirá por qué. Con Blender abierto, pega esto en Claude Code:
        </template>
      </p>
      <ComandoClaude :comando="comando" />
    </div>
  </UCard>
</template>
