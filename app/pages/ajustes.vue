<script setup lang="ts">
useSeoMeta({ title: 'Ajustes' })
const { yo, guarda } = useYo()
const { version, detecta } = useExtension()
const { sacarDeNegra } = useViviendas()
interface Negra { clave: string, fuente: string, titulo: string | null, url: string | null, img: string | null, precio: number | null, m2: number | null, hab: number | null, fecha: string }
const { data: negra } = await useFetch<Negra[]>('/api/lista-negra', { key: 'lista-negra', default: () => [] })
const toast = useToast()

// Copia editable de los ajustes
const f = reactive({
  nombre: '',
  presupuesto: { ideal: 0, objetivo: 0, maximo: 0 },
  reforma_tope_m2: 0,
  webs: [] as string[],
  filtros: {} as FiltrosEscaneo,
  diario: false,
  hora: '09:00',
  correo: ''
})
watch(yo, (y) => {
  if (!y) return
  Object.assign(f, { nombre: y.nombre, presupuesto: { ...y.presupuesto }, reforma_tope_m2: y.reforma_tope_m2, webs: [...y.webs], filtros: { ...y.filtros }, diario: !!y.escaneo_diario, hora: y.escaneo_diario ?? '09:00', correo: y.correo ?? '' })
}, { immediate: true })
const diario = () => ({ escaneo_diario: f.diario ? f.hora : null, correo: f.correo.trim() || null })

const cambiado = computed(() => !!yo.value && JSON.stringify({ nombre: f.nombre, presupuesto: f.presupuesto, reforma_tope_m2: f.reforma_tope_m2, webs: f.webs, filtros: f.filtros, ...diario() })
  !== JSON.stringify({ nombre: yo.value.nombre, presupuesto: yo.value.presupuesto, reforma_tope_m2: yo.value.reforma_tope_m2, webs: yo.value.webs, filtros: yo.value.filtros, escaneo_diario: yo.value.escaneo_diario, correo: yo.value.correo }))
const guardando = ref(false)
async function guardar() {
  guardando.value = true
  try {
    await guarda({ nombre: f.nombre, presupuesto: f.presupuesto, reforma_tope_m2: f.reforma_tope_m2, webs: f.webs, filtros: f.filtros, ...diario() })
    await refreshNuxtData('viviendas')
    toast.add({ title: 'Ajustes guardados', icon: 'i-lucide-check' })
  } catch (e) {
    const m = e as { data?: { statusMessage?: string }, message?: string }
    toast.add({ title: 'No se pudo guardar', description: m.data?.statusMessage ?? m.message, color: 'error', icon: 'i-lucide-circle-x' })
  } finally {
    guardando.value = false
  }
}

function alternaWeb(id: string, si: boolean | 'indeterminate') {
  f.webs = si === true ? [...new Set([...f.webs, id])] : f.webs.filter(x => x !== id)
}
const probando = ref(false)
async function pruebaCorreo() {
  probando.value = true
  try {
    await $fetch('/api/escaneo-diario/prueba', { method: 'POST' })
    toast.add({ title: 'Correo de prueba enviado', description: `Mira la bandeja de ${yo.value?.correo}`, icon: 'i-lucide-mail-check' })
  } catch (e) {
    const m = e as { data?: { statusMessage?: string }, message?: string }
    toast.add({ title: 'No se pudo enviar', description: m.data?.statusMessage ?? m.message, color: 'error', icon: 'i-lucide-circle-x' })
  } finally {
    probando.value = false
  }
}
const euro = { style: 'currency', currency: 'EUR', maximumFractionDigits: 0 } as const
onMounted(() => setTimeout(detecta, 400))
</script>

<template>
  <UContainer class="py-8 max-w-3xl">
    <UPageHeader title="Ajustes">
      <template #links>
        <UButton
          label="Guardar"
          icon="i-lucide-save"
          :disabled="!cambiado"
          :loading="guardando"
          @click="guardar"
        />
      </template>
    </UPageHeader>

    <div
      v-if="yo"
      class="mt-6 flex flex-col gap-6"
    >
      <UCard>
        <template #header>
          <h2 class="font-semibold">
            Presupuesto
          </h2>
          <p class="text-sm text-muted">
            Coste total: compra, impuestos, gastos y reforma. Por encima del máximo, la vivienda se descarta.
          </p>
        </template>
        <div class="grid gap-4 sm:grid-cols-3">
          <UFormField label="Ideal">
            <UInputNumber
              v-model="f.presupuesto.ideal"
              :step="5000"
              :min="10000"
              locale="es-ES"
              :format-options="euro"
              class="w-full"
            />
          </UFormField>
          <UFormField label="Objetivo">
            <UInputNumber
              v-model="f.presupuesto.objetivo"
              :step="5000"
              :min="10000"
              locale="es-ES"
              :format-options="euro"
              class="w-full"
            />
          </UFormField>
          <UFormField label="Máximo">
            <UInputNumber
              v-model="f.presupuesto.maximo"
              :step="5000"
              :min="10000"
              locale="es-ES"
              :format-options="euro"
              class="w-full"
            />
          </UFormField>
        </div>
        <UFormField
          class="mt-4"
          label="Tope de reforma (€/m²)"
          help="Por encima de esta cifra, una reforma no compensa."
        >
          <UInputNumber
            v-model="f.reforma_tope_m2"
            :step="50"
            :min="100"
            locale="es-ES"
            class="w-48"
          />
        </UFormField>
      </UCard>

      <UCard>
        <template #header>
          <h2 class="font-semibold">
            Webs que escanea tu extensión
          </h2>
        </template>
        <div class="flex flex-col gap-2">
          <UCheckbox
            v-for="w in WEBS"
            :key="w.id"
            :model-value="f.webs.includes(w.id)"
            :label="w.nombre"
            :description="w.url"
            @update:model-value="v => alternaWeb(w.id, v)"
          />
        </div>
      </UCard>

      <UCard id="escaneo-diario">
        <template #header>
          <h2 class="font-semibold">
            Escaneo diario
          </h2>
        </template>
        <div class="space-y-4">
          <USwitch
            v-model="f.diario"
            label="Escanear solo cada día"
            description="La extensión lo lanza a esa hora, en segundo plano (ventana minimizada, sin avisos). Si el PC estaba apagado, lo hace al encenderlo. Necesita Chrome abierto y la app arrancada."
          />
          <div
            v-if="f.diario"
            class="grid gap-4 sm:grid-cols-[8rem_1fr]"
          >
            <UFormField label="Hora">
              <UInput
                v-model="f.hora"
                type="time"
                class="w-full"
              />
            </UFormField>
            <UFormField
              label="Correo"
              help="Solo llega si hay algo: nuevas, bajadas de precio, retiradas que te interesaban o un problema (p. ej. captcha)."
            >
              <div class="flex gap-2">
                <UInput
                  v-model="f.correo"
                  type="email"
                  placeholder="tu@correo.com"
                  class="flex-1"
                />
                <UButton
                  label="Probar"
                  icon="i-lucide-send"
                  color="neutral"
                  variant="outline"
                  :loading="probando"
                  :disabled="!yo?.correo || cambiado"
                  @click="pruebaCorreo"
                />
              </div>
            </UFormField>
          </div>
        </div>
      </UCard>

      <UCard>
        <template #header>
          <h2 class="font-semibold">
            Filtros de búsqueda
          </h2>
          <p class="text-sm text-muted">
            Filtros de búsqueda: deciden qué viviendas se guardan al escanear (precio, superficie, dormitorios y baños van en la búsqueda de cada web; el resto lo aplica la app). Las guardadas que dejen de cumplirlos pasan a «Descartadas». Para filtrar lo que ves, usa los filtros de la lista.
            Si un anuncio no trae el dato (p. ej. baños en idealista), no se descarta por él.
          </p>
        </template>
        <div class="flex flex-col gap-4">
          <div class="grid gap-4 sm:grid-cols-2">
            <UFormField
              label="Precio máximo del anuncio"
              help="Algo por encima de tu presupuesto: con impuestos sube."
            >
              <UInputNumber
                v-model="f.filtros.precio_max_portal"
                :min="30000"
                :step="5000"
                locale="es-ES"
                :format-options="euro"
                class="w-full"
              />
            </UFormField>
            <UFormField
              label="Dormitorios (como mínimo)"
              help="También trae los que tienen más."
            >
              <USelect
                v-model="f.filtros.hab_min"
                :items="[1, 2, 3, 4]"
                class="w-full"
              />
            </UFormField>
          </div>
          <UTabs
            v-model="f.filtros.tipo"
            :items="[{ label: 'Pisos y casas', value: 'ambos' }, { label: 'Solo pisos', value: 'piso' }, { label: 'Solo casas', value: 'casa' }]"
            :content="false"
            size="sm"
          />
          <div class="grid gap-4 sm:grid-cols-2">
            <UFormField
              label="Superficie mínima (m²)"
              help="0 = sin mínimo"
            >
              <UInputNumber
                v-model="f.filtros.m2_min"
                :min="0"
                :step="5"
                class="w-full"
              />
            </UFormField>
            <UFormField label="Baños mínimos">
              <USelect
                v-model="f.filtros.banos_min"
                :items="[1, 2, 3]"
                class="w-full"
              />
            </UFormField>
          </div>
          <div class="grid gap-x-4 gap-y-3 sm:grid-cols-2">
            <USwitch
              v-model="f.filtros.exterior"
              label="Con exterior"
              description="Terraza, balcón, patio o jardín"
            />
            <USwitch
              v-model="f.filtros.garaje"
              label="Con cochera"
            />
            <USwitch
              v-model="f.filtros.ascensor_o_bajo"
              label="Ascensor o bajo"
              description="Sin subir escaleras"
            />
            <USwitch
              v-model="f.filtros.excluir_reformar"
              label="Sin «para reformar»"
            />
          </div>
        </div>
      </UCard>

      <UCard id="lista-negra">
        <template #header>
          <h2 class="font-semibold">
            Lista negra
          </h2>
          <p class="text-sm text-muted">
            Anuncios que has eliminado: no los ves, no se revisan ni se sugieren. Al sacarlos vuelven a su vivienda.
          </p>
        </template>
        <p
          v-if="!negra.length"
          class="text-sm text-muted"
        >
          Vacía.
        </p>
        <ul
          v-else
          class="divide-y divide-default"
        >
          <li
            v-for="x in negra"
            :key="x.clave"
            class="flex items-center gap-3 py-2"
          >
            <img
              v-if="x.img"
              :src="x.img"
              alt=""
              referrerpolicy="no-referrer"
              class="size-12 rounded object-cover"
            >
            <div class="flex-1 min-w-0 text-sm">
              <p class="truncate">
                {{ x.titulo }}
              </p>
              <p class="text-xs text-muted">
                {{ NOMBRE_WEB[x.fuente] ?? x.fuente }} · {{ x.precio ? euros(x.precio) : '—' }}<template v-if="x.m2">
                  · {{ num(x.m2) }} m²
                </template><template v-if="x.hab">
                  · {{ x.hab }} dorm.
                </template>
              </p>
            </div>
            <UButton
              v-if="x.url"
              :to="x.url"
              target="_blank"
              icon="i-lucide-external-link"
              size="sm"
              color="neutral"
              variant="ghost"
              aria-label="Ver anuncio"
            />
            <UButton
              label="Sacar"
              icon="i-lucide-undo-2"
              size="sm"
              color="neutral"
              variant="outline"
              @click="sacarDeNegra([x.clave])"
            />
          </li>
        </ul>
      </UCard>

      <UCard id="extension">
        <template #header>
          <div class="flex items-center gap-2">
            <h2 class="font-semibold">
              Extensión de Chrome
            </h2>
            <UBadge
              :color="version ? 'success' : 'error'"
              variant="subtle"
            >
              {{ version ? `Conectada (v${version})` : 'No detectada' }}
            </UBadge>
          </div>
        </template>
        <div class="text-sm space-y-2">
          <p>
            La extensión lee las webs desde tu propio Chrome, como si las abrieras tú, a ritmo humano y sin gastar nada.
            Solo actúa cuando pulsas «Escanear».
          </p>
          <p class="font-medium">
            Cómo instalarla (una vez):
          </p>
          <ol class="list-decimal pl-5 space-y-1 text-muted">
            <li>Abre <code>chrome://extensions</code> en Chrome.</li>
            <li>Activa «Modo de desarrollador» (arriba a la derecha).</li>
            <li>Pulsa «Cargar descomprimida» y elige la carpeta <code>extension</code> de este proyecto.</li>
            <li>Recarga esta página: arriba debe salir «Conectada».</li>
          </ol>
          <p class="text-muted">
            Si actualizas la extensión, pulsa el botón de recargar en su tarjeta de <code>chrome://extensions</code> y recarga la app.
          </p>
        </div>
      </UCard>
    </div>
  </UContainer>
</template>
