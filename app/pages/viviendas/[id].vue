<script setup lang="ts">
const route = useRoute()
const { viviendas, porClave, status, marcar, decideDuplicado, juntar, separar, eliminar, elegirPrincipal } = useViviendas()
const { yo } = useYo()
const v = computed(() => viviendas.value.find(x => x.id === Number(route.params.id)))
// Si esta vivienda se junta con otra (confirmar, rehacer, juntar desde la lista…), seguir sus anuncios allí
let ultimas: string[] = []
watch(v, (x) => {
  if (x) ultimas = x.anuncios.map(a => a.clave)
  else if (ultimas.length) {
    const destino = ultimas.map(c => porClave.value.get(c)?.id).find(Boolean)
    if (destino) void navigateTo(`/viviendas/${destino}`, { replace: true })
  }
}, { immediate: true })
const p = computed(() => v.value?.principal)
// Plano del piso (obra nueva: lo da obranuevaencordoba), sea cual sea el anuncio que lo trae
const plano = computed(() => v.value?.anuncios.find(a => a.plano)?.plano ?? null)
// Terraza/azotea/patio/jardín: lo que diga el anuncio o lo que marque el usuario mirando las fotos
const itemsExterior = computed(() => {
  const segun = v.value && v.value.anuncios.some(a => exteriorDe(a) === 'si') ? 'Sí (lo dice el anuncio)' : v.value?.principal.categoria === 'casa' ? 'Por revisar' : 'No (el anuncio no lo dice)'
  return [
    { label: segun, value: 'auto' },
    { label: 'Sí, lo he visto', value: 'si' },
    { label: 'No tiene', value: 'no' }
  ]
})
// Cochera: la que diga el anuncio o la que marque el usuario (p. ej. la opcional que piensa comprar, o una que no se menciona)
const itemsGaraje = computed(() => {
  const g = p.value?.garaje
  return [
    { label: g && GARAJE_ANUNCIO[g] ? `${GARAJE_ANUNCIO[g]} (según el anuncio)` : 'No (el anuncio no lo dice)', value: 'auto' },
    { label: 'Sí tiene', value: 'si' },
    { label: 'No tiene', value: 'no' }
  ]
})
const extras = computed(() => (p.value && v.value ? extrasDe(p.value, v.value) : []))
// Precio de la cochera que se paga aparte: se suma al coste con sus impuestos. Vacío = incluida en el precio del anuncio.
const EURO = { style: 'currency', currency: 'EUR', maximumFractionDigits: 0 } as const
function ponPrecioCochera(x: number | null | undefined) {
  const n = x != null && Number.isFinite(x) && x > 0 ? Math.round(x) : null
  if (v.value && n !== v.value.garajePrecio) void marcar(v.value.id, { garajePrecio: n })
}
// Con muchos anuncios (la misma casa en 17 agencias), se ven los primeros y el resto con «Ver los n»
const MAX_ANUNCIOS = 4
const todosAnuncios = ref(false)
const anunciosVisibles = computed(() => {
  // El principal, siempre el primero
  const xs = [...(v.value?.anuncios ?? [])].sort((x, y) => Number(y.clave === p.value?.clave) - Number(x.clave === p.value?.clave))
  return todosAnuncios.value ? xs : xs.slice(0, MAX_ANUNCIOS)
})
// Anuncios que se juntaron solos por fotos iguales → cuántas fotos (para el icono de cada anuncio)
const porFotos = computed(() => {
  const m = new Map<string, string>()
  for (const d of v.value?.porFotos ?? []) {
    const n = d.motivo.match(/^\d+ fotos? iguale?s?/)?.[0] ?? 'fotos iguales'
    m.set(d.a, n)
    m.set(d.b, n)
  }
  return m
})
useSeoMeta({ title: () => p.value?.titulo ?? 'Vivienda' })

const nota = ref('')
watch(() => v.value?.nota, n => (nota.value = n ?? ''), { immediate: true })

const slugBarrio = computed(() => (p.value?.barrio ? slugify(p.value.barrio) : null))
const colorCoste = computed(() => COLOR_NIVEL[p.value?.nivel ?? 'fuera'])
const fallo = ref(false)
const etiquetas = computed(() => (v.value?.cambios ?? []).map(etiquetaCambio).filter((e): e is Etiqueta => !!e))

// Sugerencias de «misma casa»: el otro anuncio de cada pareja
const conOtra = (d: Duplicado) => {
  const propia = new Set(v.value!.anuncios.map(a => a.clave))
  const otra = propia.has(d.a) ? d.b : d.a
  const ov = porClave.value.get(otra)
  return { ...d, otra: ov?.anuncios.find(a => a.clave === otra), otraVivienda: ov }
}
// Una pregunta por cada anuncio de enfrente (mismo enlace = mismo anuncio), aunque encaje con varios de esta vivienda
const dudas = computed(() => {
  const grupos = new Map<string, ReturnType<typeof conOtra>[]>()
  for (const d of (v.value?.duplicados ?? []).map(conOtra)) {
    const k = d.otra?.url ?? d.otra?.clave ?? String(d.id)
    grupos.set(k, [...(grupos.get(k) ?? []), d])
  }
  return [...grupos.values()].map(g => ({ ...g[0]!, grupo: g }))
})
const preguntaDe = (d: ReturnType<typeof conOtra>) => {
  const web = NOMBRE_WEB[d.otra?.fuente ?? ''] ?? 'otra web'
  return d.otra?.unidad ? `¿Es este piso de la promoción (${d.otra.unidad}, en ${web})?` : `¿Es la misma casa que este anuncio de ${web}?`
}

// Editar a mano (todo se deshace con Ctrl+Z o con el botón del aviso)
async function quitaVivienda() {
  await eliminar(v.value!.anuncios.map(a => a.clave))
  await navigateTo('/')
}
const accionesDe = (a: AnuncioApp) => [[
  ...(v.value!.anuncios.length > 1 && p.value?.clave !== a.clave ? [{ label: 'Usar este como principal', icon: 'i-lucide-star', onSelect: () => elegirPrincipal(v.value!.id, a.clave) }] : []),
  ...(v.value!.principalElegido && p.value?.clave === a.clave ? [{ label: 'Principal: el más barato', icon: 'i-lucide-star-off', onSelect: () => elegirPrincipal(v.value!.id, null) }] : []),
  ...(v.value!.anuncios.length > 1 ? [{ label: 'Separar en su propia tarjeta', icon: 'i-lucide-split', onSelect: () => separar(a.clave) }] : [])
], [
  { label: 'Eliminar este anuncio', icon: 'i-lucide-trash-2', color: 'error' as const, onSelect: () => (v.value!.anuncios.length > 1 ? eliminar([a.clave]) : quitaVivienda()) }
]]

// «Juntar con otra…»: buscador de las demás viviendas
const buscando = ref(false)
const q = ref('')
const normal = (s: string) => s.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()
const otras = computed(() => {
  const t = normal(q.value.trim())
  return viviendas.value.filter(x => x.id !== v.value?.id)
    .filter(x => !t || normal([x.principal.titulo, x.principal.barrio, x.principal.calle, x.principal.precio, x.principal.m2].filter(Boolean).join(' ')).includes(t))
    .sort((a, b) => Math.abs((a.principal.precio ?? 0) - (p.value?.precio ?? 0)) - Math.abs((b.principal.precio ?? 0) - (p.value?.precio ?? 0)))
    .slice(0, 30)
})
async function juntaCon(otra: number) {
  buscando.value = false
  await juntar([v.value!.id, otra])
}

// Obra nueva: los demás pisos de la misma promoción
const hermanos = computed(() => {
  const pr = p.value?.promocion
  if (!pr || !p.value?.unidad) return []
  return viviendas.value.filter(x => x.id !== v.value?.id && x.anuncios.some(a => a.promocion === pr && a.unidad))
    .map(x => ({ v: x, a: x.anuncios.find(a => a.promocion === pr && a.unidad)! }))
    .sort((a, b) => (a.a.precio ?? 0) - (b.a.precio ?? 0))
})
</script>

<template>
  <UContainer class="py-8">
    <UBreadcrumb
      :items="[{ label: 'Viviendas', to: '/', icon: 'i-lucide-house' }, { label: p?.titulo ?? 'Vivienda' }]"
      class="mb-2"
    />

    <UEmpty
      v-if="!v && status !== 'pending'"
      icon="i-lucide-search-x"
      title="Esta vivienda no existe"
      description="Puede que se haya juntado con otra al confirmar un duplicado."
    />

    <template v-else-if="v && p">
      <UPageHeader :title="p.titulo">
        <template #links>
          <UFieldGroup>
            <UButton
              v-for="e in (['favorita', 'visitada', 'descartada'] as const)"
              :key="e"
              :icon="{ favorita: 'i-lucide-heart', visitada: 'i-lucide-footprints', descartada: 'i-lucide-thumbs-down' }[e]"
              :label="{ favorita: 'Me interesa', visitada: 'Visitada', descartada: 'Descartar' }[e]"
              :color="v.marca === e ? ({ favorita: 'error', visitada: 'primary', descartada: 'warning' } as const)[e] : 'neutral'"
              :variant="v.marca === e ? 'solid' : 'outline'"
              @click="marcar(v.id, { marca: v.marca === e ? null : e })"
            />
          </UFieldGroup>
          <UButton
            label="Juntar con otra…"
            icon="i-lucide-merge"
            color="neutral"
            variant="outline"
            @click="buscando = true"
          />
          <UButton
            label="Eliminar"
            icon="i-lucide-trash-2"
            color="error"
            variant="soft"
            title="A tu lista negra (se puede deshacer con Ctrl+Z o sacarla en Ajustes)"
            @click="quitaVivienda"
          />
        </template>
        <template #description>
          {{ p.barrio ?? p.zona_portal ?? 'Zona sin identificar' }}<span v-if="p.calle"> · {{ p.calle }}</span>
          · vista desde {{ fecha(v.anuncios.map(a => a.primera_vez).sort()[0]) }}
          <UBadge
            v-for="e in etiquetas"
            :key="e.texto"
            :color="e.color"
            :icon="e.icon"
            class="ml-2"
          >
            {{ e.texto }}
          </UBadge>
        </template>
      </UPageHeader>

      <div
        v-if="dudas.length"
        class="mt-6 space-y-3"
      >
        <UAlert
          v-for="d in dudas"
          :key="d.id"
          color="warning"
          variant="subtle"
          icon="i-lucide-copy"
          :title="preguntaDe(d)"
          :actions="[
            { label: 'Sí, es la misma', color: 'warning', icon: 'i-lucide-merge', onClick: () => decideDuplicado(d.grupo, 'confirmar') },
            { label: 'No, son distintas', color: 'neutral', variant: 'outline', onClick: () => decideDuplicado(d.grupo, 'rechazar') }
          ]"
        >
          <template #description>
            <p>{{ d.motivo }}</p>
            <p
              v-if="d.otra"
              class="mt-1"
            >
              <ULink :to="`/viviendas/${d.otraVivienda?.id}`">
                {{ d.otra.titulo }} · {{ d.otra.precio ? euros(d.otra.precio) : '' }}
              </ULink>
              · {{ d.otra.anunciante ?? 'particular o sin agencia' }} (nº {{ d.otra.id }})
              ·
              <ULink
                v-if="d.otra.url"
                :to="d.otra.url"
                target="_blank"
              >
                ver anuncio
              </ULink>
            </p>
          </template>
        </UAlert>
      </div>

      <UAlert
        v-if="v.exteriorEstado === 'revisar'"
        class="mt-6"
        color="info"
        variant="subtle"
        icon="i-lucide-cat"
        title="¿Tiene patio, terraza o azotea?"
        description="El anuncio no lo dice. Mira las fotos en la web y márcalo: si no tiene, pasará a Descartadas."
        :actions="[
          { label: 'Sí tiene', icon: 'i-lucide-check', color: 'info', variant: 'soft', onClick: () => marcar(v!.id, { exterior: true }) },
          { label: 'No tiene', icon: 'i-lucide-x', color: 'neutral', variant: 'soft', onClick: () => marcar(v!.id, { exterior: false }) }
        ]"
      />

      <div class="mt-6 grid gap-6 lg:grid-cols-[2fr_3fr]">
        <div class="flex flex-col gap-4">
          <div class="aspect-[16/10] rounded-lg overflow-hidden bg-muted">
            <img
              v-if="p.img && !fallo"
              :src="p.img"
              :alt="p.titulo"
              referrerpolicy="no-referrer"
              class="size-full object-cover"
              @error="fallo = true"
            >
          </div>
          <UButton
            v-if="plano"
            :to="plano"
            target="_blank"
            icon="i-lucide-scan-line"
            label="Ver plano"
            color="neutral"
            variant="outline"
            class="self-start"
          />

          <UCard>
            <template #header>
              <h3 class="font-semibold">
                {{ v.anuncios.length === 1 ? 'Anuncio' : `Anunciada en ${v.anuncios.length} sitios` }}
              </h3>
            </template>
            <ul class="space-y-3 text-sm">
              <li
                v-for="a in anunciosVisibles"
                :key="a.clave"
              >
                <div class="flex items-center gap-2">
                  <span class="font-medium">{{ NOMBRE_WEB[a.fuente] ?? a.fuente }}</span>
                  <UBadge
                    v-if="v.anuncios.length > 1 && p.clave === a.clave"
                    color="primary"
                    variant="subtle"
                    size="sm"
                    icon="i-lucide-star"
                  >
                    Principal
                  </UBadge>
                  <UTooltip
                    v-if="porFotos.has(a.clave)"
                    :text="`Juntado solo: tiene las mismas fotos que otro anuncio de esta lista (${porFotos.get(a.clave)}). Si no es esta casa, sepáralo con ⋯`"
                  >
                    <UIcon
                      name="i-lucide-images"
                      class="size-4 text-muted"
                      aria-label="Juntado por fotos iguales"
                    />
                  </UTooltip>
                  <UBadge
                    v-if="a.estado_anuncio === 'retirado'"
                    color="neutral"
                    size="sm"
                  >
                    Retirado desde {{ fecha(a.retirado_desde) }}
                  </UBadge>
                  <span class="ml-auto font-semibold">{{ a.precio ? euros(a.precio) : '—' }}</span>
                  <UButton
                    v-if="a.url"
                    :to="a.url"
                    target="_blank"
                    icon="i-lucide-external-link"
                    size="xs"
                    color="neutral"
                    variant="ghost"
                    aria-label="Ver anuncio"
                  />
                  <UDropdownMenu :items="accionesDe(a)">
                    <UButton
                      icon="i-lucide-ellipsis"
                      size="xs"
                      color="neutral"
                      variant="ghost"
                      aria-label="Más acciones"
                    />
                  </UDropdownMenu>
                </div>
                <p
                  v-if="a.unidad || a.anunciante"
                  class="text-xs text-muted"
                >
                  <template v-if="a.unidad">
                    {{ a.promocion }} · {{ a.unidad }}
                  </template>
                  <template v-else>
                    {{ a.anunciante }}
                  </template>
                </p>
                <div class="mt-1 flex flex-wrap gap-2">
                  <TelefonoAnunciante :a="a" />
                  <UButton
                    v-if="a.plano"
                    :to="a.plano"
                    target="_blank"
                    icon="i-lucide-scan-line"
                    label="Ver plano"
                    size="sm"
                    color="neutral"
                    variant="outline"
                  />
                </div>
                <p class="text-xs text-muted">
                  Visto por última vez {{ fecha(a.ultima_vez) }}<template v-if="a.ultima_revision">
                    · revisado {{ fecha(a.ultima_revision) }}
                  </template>
                </p>
                <p
                  v-if="a.dudas >= 3"
                  class="text-xs text-warning"
                >
                  <UIcon
                    name="i-lucide-triangle-alert"
                    class="align-middle"
                  /> Las últimas {{ a.dudas }} revisiones no han podido saber si sigue publicado: ábrelo tú.
                </p>
                <ul
                  v-if="a.historial_precio.length > 1"
                  class="mt-1 text-xs text-muted"
                >
                  <li
                    v-for="h in a.historial_precio"
                    :key="h.fecha"
                  >
                    {{ fecha(h.fecha) }} · {{ euros(h.precio) }}
                  </li>
                </ul>
              </li>
            </ul>
            <UButton
              v-if="v.anuncios.length > MAX_ANUNCIOS"
              class="mt-3"
              :label="todosAnuncios ? 'Ver menos' : `Ver los ${v.anuncios.length} anuncios`"
              :icon="todosAnuncios ? 'i-lucide-chevron-up' : 'i-lucide-chevron-down'"
              size="sm"
              color="neutral"
              variant="link"
              @click="todosAnuncios = !todosAnuncios"
            />
          </UCard>

          <UCard>
            <dl class="grid grid-cols-2 gap-y-2 text-sm">
              <dt class="text-muted">
                Superficie
              </dt><dd>{{ p.m2 ? `${num(p.m2)} m²` : '—' }}</dd>
              <dt class="text-muted">
                Dormitorios
              </dt><dd>
                {{ p.hab ?? '—' }}<span
                  v-if="p.hab_opciones?.length"
                  class="text-muted"
                > (hay de {{ p.hab_opciones.join(', ') }})</span>
              </dd>
              <dt class="text-muted">
                Baños
              </dt><dd>{{ p.banos ?? '—' }}</dd>
              <dt class="text-muted">
                Tipo
              </dt><dd>{{ p.categoria === 'casa' ? 'Casa' : 'Piso' }}{{ p.obra_nueva ? ' · obra nueva' : '' }}{{ p.regimen ? ` · ${p.regimen}` : '' }}</dd>
              <dt class="text-muted">
                Estado
              </dt><dd>{{ ESTADO[p.estado] }}</dd>
              <dt class="text-muted">
                Planta
              </dt><dd>{{ p.planta ?? '—' }}{{ p.ascensor === 1 ? ' · ascensor' : p.ascensor === 0 ? ' · sin ascensor' : '' }}</dd>
              <dt class="text-muted">
                Cochera
              </dt><dd>
                <USelect
                  :model-value="v.garaje == null ? 'auto' : v.garaje ? 'si' : 'no'"
                  :items="itemsGaraje"
                  size="xs"
                  class="w-44"
                  aria-label="Cochera"
                  @update:model-value="x => marcar(v!.id, { garaje: x === 'auto' ? null : x === 'si' })"
                />
              </dd>
              <dt class="text-muted">
                Precio de la cochera
              </dt><dd>
                <UInputNumber
                  :step-snapping="false"
                  :model-value="v.garajePrecio ?? undefined"
                  :min="0"
                  :step="500"
                  :increment="false"
                  :decrement="false"
                  locale="es-ES"
                  :format-options="EURO"
                  placeholder="Incluida en el precio"
                  size="xs"
                  class="w-44"
                  aria-label="Precio de la cochera si se paga aparte"
                  @update:model-value="ponPrecioCochera"
                />
              </dd>
              <dt class="text-muted">
                Terraza o patio
              </dt><dd>
                <USelect
                  :model-value="v.exterior == null ? 'auto' : v.exterior ? 'si' : 'no'"
                  :items="itemsExterior"
                  size="xs"
                  class="w-44"
                  aria-label="Terraza, azotea o patio"
                  @update:model-value="x => marcar(v!.id, { exterior: x === 'auto' ? null : x === 'si' })"
                />
              </dd>
            </dl>
            <div
              v-if="extras.length"
              class="mt-3 flex flex-wrap gap-1"
            >
              <UBadge
                v-for="m in extras"
                :key="m"
                :icon="MARCA[m]!.icon"
                :label="MARCA[m]!.label"
                color="neutral"
                variant="subtle"
              />
            </div>
          </UCard>

          <UCard>
            <template #header>
              <h3 class="font-semibold">
                Mis notas
              </h3>
            </template>
            <UTextarea
              v-model="nota"
              placeholder="Lo que quieras recordar de esta vivienda…"
              autoresize
              class="w-full"
              @blur="nota !== (v.nota ?? '') && marcar(v.id, { nota: nota || null })"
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
                :class="TEXTO_COLOR[colorNota(p.nota)]"
              >
                {{ num(p.nota) }}
              </p>
              <p class="text-xs text-muted">
                zona {{ p.notaZonaRel == null ? '?' : num(p.notaZonaRel) }}/100 · dinero {{ num(p.notaDinero) }} · extras {{ num(p.notaExtras) }}
              </p>
            </UCard>
            <UCard>
              <p class="text-sm text-muted">
                Zona (motor)
              </p>
              <p
                class="text-3xl font-bold"
                :class="p.notaZona == null ? 'text-dimmed' : TEXTO_COLOR[colorNota(p.notaZona)]"
              >
                {{ p.notaZona == null ? '?' : num(p.notaZona) }}
              </p>
              <ULink
                v-if="slugBarrio"
                :to="`/motor/${slugBarrio}`"
                class="text-xs"
              >
                Ficha de {{ p.barrio }}
              </ULink>
              <p
                v-else
                class="text-xs text-muted"
              >
                {{ p.barrios_posibles.length ? `Media de ${p.barrios_posibles.join(', ')}` : 'Barrio sin identificar' }}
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
                {{ p.coste.total ? euros(p.coste.total) : '?' }}
              </p>
              <p
                v-if="yo"
                class="text-xs text-muted"
              >
                tu objetivo {{ euros(yo.presupuesto.objetivo) }} · máx. {{ euros(yo.presupuesto.maximo) }}<template v-if="yo.presupuesto.conAval">
                  · con aval {{ euros(yo.presupuesto.conAval) }}
                </template>
              </p>
              <p
                v-if="p.nivel === 'aval'"
                class="mt-1 text-xs"
              >
                Pasa de tu máximo: solo con el aval.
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
              <dt>Compra + {{ p.coste.impuestos }} + gastos (≈2.000 €)</dt><dd class="text-right">
                {{ p.coste.compra ? euros(p.coste.compra) : '—' }}
              </dd>
              <template v-if="p.coste.cochera">
                <dt>Cochera aparte ({{ euros(v.garajePrecio ?? 0) }}) + {{ p.coste.impuestos }}</dt><dd class="text-right">
                  {{ euros(p.coste.cochera) }}
                </dd>
              </template>
              <dt>Reforma estimada ({{ ESTADO[p.estado].toLowerCase() }}) <span class="text-muted">[estimación]</span></dt><dd class="text-right">
                {{ p.coste.reforma_estimada != null ? euros(p.coste.reforma_estimada) : '—' }}
              </dd>
              <dt class="font-semibold border-t border-default pt-1">
                Total
              </dt><dd class="text-right font-semibold border-t border-default pt-1">
                {{ p.coste.total ? euros(p.coste.total) : '—' }}
              </dd>
            </dl>
            <p class="mt-2 text-xs text-muted">
              La reforma es una cifra orientativa según el estado que declara el anuncio; el análisis a fondo la sustituye por partidas reales.
            </p>
          </UCard>

          <ViviendasFinanciacion :v="v" />

          <UAlert
            v-if="p.motivos.length"
            color="error"
            variant="subtle"
            icon="i-lucide-circle-x"
            :title="p.deshabilitada ? 'Deshabilitada: se sale de tu presupuesto' : 'Descartada automáticamente'"
            :description="p.motivos.join(' · ')"
          />
          <UAlert
            v-if="p.marcas.includes('vpo')"
            color="info"
            variant="subtle"
            icon="i-lucide-landmark"
            title="Vivienda protegida"
            description="Tiene requisitos de acceso (ingresos, no tener otra vivienda…) y precio de reventa limitado. Comprobar antes de seguir."
          />
          <UAlert
            v-if="p.marcas.includes('cooperativa')"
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
          >
            <template #description>
              <p class="mb-2">
                Para revisar materiales y reforma con la guía de calidad, copia esto y pégalo en Claude Code:
              </p>
              <ComandoClaude :comando="`/vivienda analiza ${p.clave}`" />
            </template>
          </UAlert>

          <ViviendasModelo3D
            :vivienda-id="v.id"
            :anuncios="v.anuncios"
            :principal="p.clave"
          />

          <UCard v-if="hermanos.length">
            <template #header>
              <h3 class="font-semibold">
                Otros pisos de {{ p.promocion }}
              </h3>
            </template>
            <table class="w-full text-sm">
              <thead class="text-left text-muted">
                <tr>
                  <th class="font-normal">
                    Piso
                  </th>
                  <th class="font-normal">
                    Dorm.
                  </th>
                  <th class="font-normal">
                    m²
                  </th>
                  <th class="font-normal text-right">
                    Precio
                  </th>
                  <th class="font-normal text-right">
                    Nota
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr
                  v-for="h in hermanos"
                  :key="h.v.id"
                  class="border-t border-default"
                >
                  <td class="py-1">
                    <ULink :to="`/viviendas/${h.v.id}`">
                      {{ h.a.unidad }}
                    </ULink>
                  </td>
                  <td>{{ h.a.hab ?? '—' }}</td>
                  <td>{{ h.a.m2 ? num(h.a.m2) : '—' }}</td>
                  <td class="text-right">
                    {{ h.a.precio ? euros(h.a.precio) : '—' }}
                  </td>
                  <td class="text-right font-semibold">
                    {{ num(h.v.principal.nota) }}
                  </td>
                </tr>
              </tbody>
            </table>
          </UCard>
        </div>
      </div>

      <UModal
        v-model:open="buscando"
        title="Juntar con otra vivienda"
        description="Elige la tarjeta que es la misma casa: sus anuncios pasan a esta."
      >
        <template #body>
          <UInput
            v-model="q"
            icon="i-lucide-search"
            placeholder="Barrio, calle, precio…"
            autofocus
            class="w-full"
          />
          <ul class="mt-3 max-h-96 overflow-y-auto divide-y divide-default">
            <li
              v-for="x in otras"
              :key="x.id"
            >
              <button
                type="button"
                class="w-full flex items-center gap-3 py-2 text-left hover:bg-elevated rounded"
                @click="juntaCon(x.id)"
              >
                <img
                  v-if="x.principal.img"
                  :src="x.principal.img"
                  alt=""
                  referrerpolicy="no-referrer"
                  class="size-12 rounded object-cover"
                >
                <span class="flex-1 min-w-0">
                  <span class="block truncate text-sm">{{ x.principal.titulo }}</span>
                  <span class="block text-xs text-muted">
                    {{ x.principal.precio ? euros(x.principal.precio) : '—' }} · {{ x.principal.m2 ? `${num(x.principal.m2)} m²` : '' }} · {{ x.principal.hab ?? '?' }} dorm. · {{ x.anuncios.map(a => NOMBRE_WEB[a.fuente]).join(', ') }}
                  </span>
                </span>
              </button>
            </li>
          </ul>
        </template>
      </UModal>
    </template>
  </UContainer>
</template>
