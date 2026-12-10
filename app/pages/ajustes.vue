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
  presupuesto: { ideal: 0, objetivo: 0, maximo: 0, conAval: null as number | null },
  reforma_tope_m2: 0,
  webs: [] as string[],
  filtros: {} as FiltrosEscaneo,
  nacimiento: '' // AAAA-MM-DD; vacío = sin indicar
})
watch(yo, (y) => {
  if (!y) return
  Object.assign(f, { nombre: y.nombre, presupuesto: { ...y.presupuesto, conAval: y.presupuesto.conAval ?? null }, reforma_tope_m2: y.reforma_tope_m2, webs: [...y.webs], filtros: { ...y.filtros }, nacimiento: y.nacimiento ?? '' })
}, { immediate: true })

const cambiado = computed(() => !!yo.value && JSON.stringify({ nombre: f.nombre, presupuesto: f.presupuesto, reforma_tope_m2: f.reforma_tope_m2, webs: f.webs, filtros: f.filtros, nacimiento: f.nacimiento || null })
  !== JSON.stringify({ nombre: yo.value.nombre, presupuesto: yo.value.presupuesto, reforma_tope_m2: yo.value.reforma_tope_m2, webs: yo.value.webs, filtros: yo.value.filtros, nacimiento: yo.value.nacimiento }))
// Edad con la fecha que hay en el formulario (para explicar qué impuesto le toca)
const anos = computed(() => (/^\d{4}-\d{2}-\d{2}$/.test(f.nacimiento) ? edad(f.nacimiento) : null))
const guardando = ref(false)
async function guardar() {
  guardando.value = true
  try {
    await guarda({ nombre: f.nombre, presupuesto: f.presupuesto, reforma_tope_m2: f.reforma_tope_m2, webs: f.webs, filtros: f.filtros, nacimiento: f.nacimiento || null })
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
            Sobre ti
          </h2>
          <p class="text-sm text-muted">
            Datos personales que cambian las cuentas. Son privados: no van al volcado que se sube a Git.
          </p>
        </template>
        <UFormField
          label="Fecha de nacimiento"
          :description="`Decide el impuesto de compra: con menos de ${EDAD_JOVEN} años, en una vivienda de hasta 150.000 € el ITP baja del 6 % al 3,5 % (y el AJD de obra nueva, del 1 % al 0,3 %). Por encima de 150.000 €, el 7 % es para todos.`"
        >
          <UInput
            v-model="f.nacimiento"
            type="date"
            class="w-48"
          />
        </UFormField>
        <p
          v-if="anos != null"
          class="mt-2 text-sm"
        >
          Tienes {{ anos }} años:
          <span v-if="anos < EDAD_JOVEN">te corresponde el tipo reducido de jóvenes.</span>
          <span v-else>te corresponde el tipo general (6 % hasta 150.000 €).</span>
        </p>
        <p
          v-else
          class="mt-2 text-sm text-muted"
        >
          Sin fecha, se calcula con el tipo general (6 % hasta 150.000 €).
        </p>
      </UCard>

      <UCard>
        <template #header>
          <div class="flex flex-wrap items-center justify-between gap-2">
            <h2 class="font-semibold">
              Presupuesto
            </h2>
            <UButton
              to="/finanzas"
              label="Calcúlalo en Finanzas"
              icon="i-lucide-wallet"
              color="neutral"
              variant="outline"
              size="sm"
            />
          </div>
          <p class="text-sm text-muted">
            Coste total: compra, impuestos, gastos y reforma. Por encima del máximo, la vivienda se descarta; si
            alguien te avala, hasta el máximo con aval se queda como «Con aval».
          </p>
        </template>
        <div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <UFormField label="Ideal">
            <UInputNumber
              :step-snapping="false"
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
              :step-snapping="false"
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
              :step-snapping="false"
              v-model="f.presupuesto.maximo"
              :step="5000"
              :min="10000"
              locale="es-ES"
              :format-options="euro"
              class="w-full"
            />
          </UFormField>
          <UFormField
            label="Máximo con aval"
            help="Vacío si nadie te avala."
          >
            <UInputNumber
              :step-snapping="false"
              :model-value="f.presupuesto.conAval ?? undefined"
              :step="5000"
              :min="10000"
              locale="es-ES"
              :format-options="euro"
              placeholder="Sin aval"
              class="w-full"
              @update:model-value="x => (f.presupuesto.conAval = x ?? null)"
            />
          </UFormField>
        </div>
        <UFormField
          class="mt-4"
          label="Tope de reforma (€/m²)"
          help="Por encima de esta cifra, una reforma no compensa."
        >
          <UInputNumber
            :step-snapping="false"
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
                :step-snapping="false"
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
                :step-snapping="false"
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
