<script setup lang="ts">
const route = useRoute()
const { viviendas, status, mias, marcar } = useViviendas()
const clave = computed(() => `${route.params.fuente}:${route.params.id}`)
const v = computed(() => viviendas.value.find(x => x.clave === clave.value))
useSeoMeta({ title: () => v.value?.titulo ?? 'Vivienda' })

const nota = ref('')
watch(() => mias.value[clave.value]?.nota, n => (nota.value = n ?? ''), { immediate: true })

const slugBarrio = computed(() => (v.value?.barrio ? slugify(v.value.barrio) : null))
const colorCoste = computed(() => ({ ok: 'success', justo: 'warning', fuera: 'error' } as const)[v.value?.coste.nivel ?? 'fuera'])
const fallo = ref(false)
const duplicados = computed(() => (v.value?.duplicados ?? []).map(c => viviendas.value.find(x => x.clave === c)).filter(x => !!x))
</script>

<template>
  <UContainer class="py-8">
    <UButton
      to="/"
      icon="i-lucide-arrow-left"
      label="Viviendas"
      color="neutral"
      variant="link"
      class="-ml-2.5 mb-2"
    />

    <UEmpty
      v-if="!v && status !== 'pending'"
      icon="i-lucide-search-x"
      title="Esta vivienda ya no está en el último rastreo"
    />

    <template v-else-if="v">
      <UPageHeader :title="v.titulo">
        <template #description>
          {{ v.barrio ?? v.zona_portal ?? 'Zona sin identificar' }}<span v-if="v.calle"> · {{ v.calle }}</span>
          · {{ FUENTES[v.fuente] ?? v.fuente }} · vista desde {{ v.primera_vez }}
          <UBadge
            v-if="v.estado_anuncio === 'retirado'"
            color="neutral"
            class="ml-2"
          >
            Retirado desde {{ v.retirado_desde }}
          </UBadge>
        </template>
        <template #links>
          <UButton
            :to="v.url"
            target="_blank"
            icon="i-lucide-external-link"
            label="Ver anuncio"
          />
        </template>
      </UPageHeader>

      <div class="mt-6 grid gap-6 lg:grid-cols-[2fr_3fr]">
        <div class="flex flex-col gap-4">
          <div class="aspect-[16/10] rounded-lg overflow-hidden bg-muted">
            <img
              v-if="v.img && !fallo"
              :src="v.img"
              :alt="v.titulo"
              referrerpolicy="no-referrer"
              class="size-full object-cover"
              @error="fallo = true"
            >
          </div>
          <UCard>
            <dl class="grid grid-cols-2 gap-y-2 text-sm">
              <dt class="text-muted">
                Precio
              </dt><dd class="font-semibold">
                {{ v.precio ? euros(v.precio) : '—' }}
              </dd>
              <dt class="text-muted">
                Superficie
              </dt><dd>{{ v.m2 ? `${num(v.m2)} m²` : '—' }}</dd>
              <dt class="text-muted">
                Dormitorios
              </dt><dd>
                {{ v.hab ?? '—' }}<span
                  v-if="v.hab_opciones?.length"
                  class="text-muted"
                > (hay de {{ v.hab_opciones.join(', ') }})</span>
              </dd>
              <dt class="text-muted">
                Baños
              </dt><dd>{{ v.banos ?? '—' }}</dd>
              <dt class="text-muted">
                Tipo
              </dt><dd>{{ v.categoria === 'casa' ? 'Casa' : 'Piso' }}{{ v.obra_nueva ? ' · obra nueva' : '' }}{{ v.regimen ? ` · ${v.regimen}` : '' }}</dd>
              <dt class="text-muted">
                Estado
              </dt><dd>{{ ESTADO[v.estado] }}</dd>
              <dt class="text-muted">
                Planta
              </dt><dd>{{ v.planta ?? '—' }}{{ v.ascensor === 1 ? ' · ascensor' : v.ascensor === 0 ? ' · sin ascensor' : '' }}</dd>
              <dt class="text-muted">
                Cochera
              </dt><dd>{{ v.garaje === 'incluido' ? 'Incluida' : v.garaje === 'mencionado' ? 'Se menciona' : 'No' }}</dd>
            </dl>
            <div
              v-if="v.marcas.some(m => MARCA[m])"
              class="mt-3 flex flex-wrap gap-1"
            >
              <UBadge
                v-for="m in v.marcas.filter(x => MARCA[x])"
                :key="m"
                :icon="MARCA[m]!.icon"
                :label="MARCA[m]!.label"
                color="neutral"
                variant="subtle"
              />
            </div>
          </UCard>

          <UCard>
            <div class="flex gap-1 mb-2">
              <UButton
                v-for="e in (['favorita', 'visitada', 'descartada'] as const)"
                :key="e"
                size="sm"
                :label="{ favorita: 'Me interesa', visitada: 'Visitada', descartada: 'Descartada' }[e]"
                :variant="mias[v.clave]?.estado === e ? 'solid' : 'outline'"
                color="neutral"
                @click="marcar(v.clave, { estado: mias[v.clave]?.estado === e ? undefined : e })"
              />
            </div>
            <UTextarea
              v-model="nota"
              placeholder="Mis notas (se guardan en este navegador)"
              autoresize
              class="w-full"
              @blur="marcar(v.clave, { nota: nota || undefined })"
            />
          </UCard>
        </div>

        <div class="flex flex-col gap-4">
          <div class="grid gap-3 sm:grid-cols-3">
            <UCard>
              <p class="text-sm text-muted">
                Nota total
              </p>
              <p
                class="text-3xl font-bold"
                :class="TEXTO_COLOR[colorNota(v.nota)]"
              >
                {{ num(v.nota) }}
              </p>
              <p class="text-xs text-muted">
                zona {{ v.notaZonaRel == null ? '?' : num(v.notaZonaRel) }}/100 · dinero {{ num(v.notaDinero) }} · extras {{ num(v.notaExtras) }}
              </p>
            </UCard>
            <UCard>
              <p class="text-sm text-muted">
                Zona (motor)
              </p>
              <p
                class="text-3xl font-bold"
                :class="v.notaZona == null ? 'text-dimmed' : TEXTO_COLOR[colorNota(v.notaZona)]"
              >
                {{ v.notaZona == null ? '?' : num(v.notaZona) }}
              </p>
              <ULink
                v-if="slugBarrio"
                :to="`/motor/${slugBarrio}`"
                class="text-xs"
              >
                Ficha de {{ v.barrio }}
              </ULink>
              <p
                v-else
                class="text-xs text-muted"
              >
                {{ v.barrios_posibles.length ? `Media de ${v.barrios_posibles.join(', ')}` : 'Barrio sin identificar' }}
              </p>
            </UCard>
            <UCard>
              <p class="text-sm text-muted">
                Coste con todo
              </p>
              <p
                class="text-3xl font-bold"
                :class="TEXTO_COLOR[colorCoste]"
              >
                {{ v.coste.total ? euros(v.coste.total) : '?' }}
              </p>
              <p class="text-xs text-muted">
                objetivo 220.000 € · máx. 240.000 €
              </p>
            </UCard>
          </div>

          <UCard>
            <template #header>
              <h3 class="font-semibold">
                De dónde sale el coste
              </h3>
            </template>
            <dl class="grid grid-cols-[1fr_auto] gap-y-1 text-sm">
              <dt>Compra + {{ v.coste.impuestos }} + gastos (≈2.000 €)</dt><dd class="text-right">
                {{ v.coste.compra ? euros(v.coste.compra) : '—' }}
              </dd>
              <dt>Reforma estimada ({{ ESTADO[v.estado].toLowerCase() }}) <span class="text-muted">[estimación]</span></dt><dd class="text-right">
                {{ v.coste.reforma_estimada != null ? euros(v.coste.reforma_estimada) : '—' }}
              </dd>
              <dt class="font-semibold border-t border-default pt-1">
                Total
              </dt><dd class="text-right font-semibold border-t border-default pt-1">
                {{ v.coste.total ? euros(v.coste.total) : '—' }}
              </dd>
            </dl>
            <p class="mt-2 text-xs text-muted">
              La reforma es una cifra orientativa según el estado que declara el anuncio; el análisis a fondo la sustituye por partidas reales.
            </p>
          </UCard>

          <UAlert
            v-if="v.motivos.length"
            color="error"
            variant="subtle"
            icon="i-lucide-circle-x"
            title="Descartada automáticamente"
            :description="v.motivos.join(' · ')"
          />
          <UAlert
            v-if="v.marcas.includes('vpo')"
            color="info"
            variant="subtle"
            icon="i-lucide-landmark"
            title="Vivienda protegida"
            description="Tiene requisitos de acceso (ingresos, no tener otra vivienda…) y precio de reventa limitado. Comprobar antes de seguir."
          />
          <UAlert
            v-if="v.marcas.includes('cooperativa')"
            color="warning"
            variant="subtle"
            icon="i-lucide-users"
            title="Cooperativa"
            description="Exigir licencia de obras, aval individual de las cantidades entregadas y precio máximo por contrato. Sin aval, descartar."
          />

          <UCard v-if="v.analisis">
            <template #header>
              <div class="flex items-center gap-2">
                <UBadge
                  :color="COLOR_VEREDICTO[v.analisis.veredicto]"
                  size="lg"
                >
                  {{ TEXTO_VEREDICTO[v.analisis.veredicto] }}
                </UBadge>
                <h3 class="font-semibold">
                  {{ v.analisis.titular }}
                </h3>
                <span class="ml-auto text-xs text-muted">{{ v.analisis.fecha }}</span>
              </div>
            </template>
            <p class="text-sm">
              {{ v.analisis.resumen }}
            </p>
            <div
              v-if="v.analisis.a_favor?.length || v.analisis.en_contra?.length"
              class="mt-4 grid gap-4 sm:grid-cols-2 text-sm"
            >
              <div>
                <p class="font-medium text-success mb-1">
                  A favor
                </p>
                <ul class="list-disc pl-5 space-y-0.5">
                  <li
                    v-for="x in v.analisis.a_favor"
                    :key="x"
                  >
                    {{ x }}
                  </li>
                </ul>
              </div>
              <div>
                <p class="font-medium text-error mb-1">
                  En contra
                </p>
                <ul class="list-disc pl-5 space-y-0.5">
                  <li
                    v-for="x in v.analisis.en_contra"
                    :key="x"
                  >
                    {{ x }}
                  </li>
                </ul>
              </div>
            </div>
            <table
              v-if="v.analisis.elementos?.length"
              class="mt-4 w-full text-sm"
            >
              <tbody>
                <tr
                  v-for="e in v.analisis.elementos"
                  :key="e.elemento"
                  class="border-t border-default"
                >
                  <td class="py-1 pr-2 w-8">
                    {{ e.nota }}
                  </td>
                  <td class="py-1 pr-2 font-medium whitespace-nowrap">
                    {{ e.elemento }}
                  </td>
                  <td class="py-1 text-muted">
                    {{ e.porque }}
                  </td>
                </tr>
              </tbody>
            </table>
            <div
              v-if="v.analisis.preguntas?.length"
              class="mt-4 text-sm"
            >
              <p class="font-medium mb-1">
                Preguntar o pedir
              </p>
              <ul class="list-disc pl-5 space-y-0.5">
                <li
                  v-for="x in v.analisis.preguntas"
                  :key="x"
                >
                  {{ x }}
                </li>
              </ul>
            </div>
          </UCard>
          <UAlert
            v-else
            color="neutral"
            variant="subtle"
            icon="i-lucide-clipboard-list"
            title="Sin análisis a fondo"
            :description="`Para revisar materiales y reforma con la guía de calidad: /scan-living analiza ${v.clave}`"
          />

          <UCard v-if="v.historial_precio.length > 1">
            <template #header>
              <h3 class="font-semibold">
                Historial de precio
              </h3>
            </template>
            <ul class="text-sm space-y-0.5">
              <li
                v-for="h in v.historial_precio"
                :key="h.fecha"
              >
                {{ h.fecha }} · {{ euros(h.precio) }}
              </li>
            </ul>
          </UCard>

          <UCard v-if="duplicados.length">
            <template #header>
              <h3 class="font-semibold">
                Parece el mismo anuncio en
              </h3>
            </template>
            <ul class="text-sm space-y-1">
              <li
                v-for="d in duplicados"
                :key="d.clave"
              >
                <ULink :to="`/viviendas/${d.fuente}/${encodeURIComponent(d.id)}`">
                  {{ FUENTES[d.fuente] ?? d.fuente }} · {{ d.precio ? euros(d.precio) : '' }}
                </ULink>
              </li>
            </ul>
          </UCard>

          <UCard v-if="v.resumen">
            <template #header>
              <h3 class="font-semibold">
                Texto del anuncio
              </h3>
            </template>
            <p class="text-sm text-muted whitespace-pre-line">
              {{ v.resumen }}
            </p>
          </UCard>
        </div>
      </div>
    </template>
  </UContainer>
</template>
