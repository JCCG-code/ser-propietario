<script setup lang="ts">
// «¿Te la financian?» en la ficha: esta vivienda con tus números de Finanzas, en cada nivel (ideal, objetivo, máximo
// y con aval), hoy o en qué mes. Cuentas en shared/utils/finanzas.ts (financiaVivienda).
const props = defineProps<{ v: ViviendaValorada }>()
const { datos, empezado, compraDe } = useFinanzas()

const compra = computed(() => compraDe(props.v))
const f = computed(() => (compra.value && datos.value && empezado.value ? financiaVivienda(datos.value, compra.value) : null))
const ahorros = computed(() => (datos.value ? mensualDe(datos.value, 0).ahorros : 0))

const NIVELES = [
  { key: 'ideal', label: 'Ideal' },
  { key: 'objetivo', label: 'Objetivo' },
  { key: 'maximo', label: 'Máximo' },
  { key: 'aval', label: 'Con aval' }
] as const
const columnas = computed(() => NIVELES.filter(n => f.value?.encajes[n.key]))

// Resumen en una línea
const veredicto = computed(() => {
  const x = f.value
  if (!x) return null
  const cuandoTxt = (n: Nivel) => {
    const c = x.cuando[n]
    return c ? nombreMes(c) : null
  }
  switch (x.mejor) {
    case 'ideal':
    case 'objetivo':
      return { color: 'success', titulo: 'Sí, con holgura', texto: 'Cabe en tus cifras cómodas: cuota baja y 6 meses de colchón.' } as const
    case 'maximo':
      return { color: 'warning', titulo: 'Sí, pero justa', texto: `Te la daría un banco, pero vas al límite.${cuandoTxt('objetivo') ? ` Cómoda (objetivo) en ${cuandoTxt('objetivo')}.` : ''}` } as const
    case 'aval':
      return { color: 'info', titulo: 'Solo con aval', texto: `Sin aval te faltan ${euros(x.encajes.maximo!.falta)}.${cuandoTxt('maximo') ? ` Sin aval podrías en ${cuandoTxt('maximo')}.` : ' Sin aval, no en los próximos 3 años.'}` } as const
    default: {
      const primero = (['aval', 'maximo', 'objetivo'] as Nivel[]).map(n => ({ n, c: x.cuando[n] })).filter(y => y.c).sort((a, b) => a.c!.localeCompare(b.c!))[0]
      return { color: 'error', titulo: 'Hoy no', texto: primero ? `Llegarías a una como esta en ${nombreMes(primero.c!)}${primero.n === 'aval' ? ' (con aval)' : ''}.` : 'Tampoco en los próximos 3 años con lo que ahorras.' } as const
    }
  }
})

// Avisos: tasación baja e impuesto por encima de 150.000 €
const avisos = computed(() => {
  const x = f.value
  const c = compra.value
  if (!x || !c) return []
  const xs: string[] = []
  const e = x.encajes[x.mejor ?? 'maximo']
  if (e && e.tasacion > 0) xs.push(`Si la tasación sale un ${TASACION_BAJA * 100} % por debajo del precio, el banco presta menos: necesitarías ${euros(e.tasacion)} más de ahorro.`)
  const joven = mensualDe(datos.value!, 0).joven
  const total = c.precio + c.garaje
  if (!c.obraNueva && total > LIMITE_REDUCIDO && total <= LIMITE_REDUCIDO * 1.1) {
    const ahorro = (costeCompra(total, false, null, joven).compra - total) - (costeCompra(LIMITE_REDUCIDO, false, null, joven).compra - LIMITE_REDUCIDO)
    xs.push(`Pasa de ${euros(LIMITE_REDUCIDO)}: el impuesto sube al 7 %. Si la negocias a ${euros(LIMITE_REDUCIDO)}, pagarías ${euros(ahorro)} menos de impuesto (además de la rebaja).`)
  }
  return xs
})

const pct = (x: number | null) => (x == null ? '—' : `${Math.round(x * 100)} %`)
const COLOR_SEMAFORO = { verde: 'success', ambar: 'warning', rojo: 'error' } as const
const TEXTO_SEMAFORO = { verde: 'El aval lo aprobaría', ambar: 'El aval depende del banco', rojo: 'El aval no se aprobaría' }
</script>

<template>
  <UCard>
    <template #header>
      <div class="flex flex-wrap items-center justify-between gap-2">
        <h3 class="font-semibold">
          ¿Te la financian?
        </h3>
        <UButton
          to="/finanzas"
          label="Tus números"
          icon="i-lucide-wallet"
          color="neutral"
          variant="ghost"
          size="xs"
        />
      </div>
    </template>

    <p
      v-if="!empezado"
      class="text-sm text-muted"
    >
      Pon tus ingresos y ahorros en Finanzas para saber si te la financian y con qué cuota.
    </p>
    <p
      v-else-if="!f"
      class="text-sm text-muted"
    >
      Sin precio no se puede calcular.
    </p>
    <div
      v-else
      class="space-y-4"
    >
      <UAlert
        v-if="veredicto"
        :color="veredicto.color"
        variant="subtle"
        :title="veredicto.titulo"
        :description="veredicto.texto"
      />

      <div class="overflow-x-auto">
        <table class="w-full text-sm tabular-nums">
          <thead>
            <tr class="text-xs text-muted">
              <th />
              <th
                v-for="n in columnas"
                :key="n.key"
                class="px-2 text-right font-medium"
                :class="f.mejor === n.key ? 'text-default' : ''"
              >
                {{ n.label }}
                <span
                  v-if="n.key === 'aval' && f.via"
                  class="block font-normal"
                >{{ { junta: 'de la Junta', ico: 'ICO', familiar: 'de tu familia' }[f.via] }}</span>
              </th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td class="text-muted">
                Hipoteca
              </td>
              <td
                v-for="n in columnas"
                :key="n.key"
                class="px-2 text-right"
              >
                {{ euros(f.encajes[n.key]!.prestamo) }}
                <span class="block text-xs text-muted">{{ pct(f.encajes[n.key]!.prestamo / f.encajes[n.key]!.precioBanco) }} del precio</span>
              </td>
            </tr>
            <tr>
              <td class="text-muted">
                Cuota
              </td>
              <td
                v-for="n in columnas"
                :key="n.key"
                class="px-2 text-right"
              >
                {{ euros(f.encajes[n.key]!.cuota) }}/mes
                <span class="block text-xs text-muted">{{ pct(f.encajes[n.key]!.esfuerzo) }} de tus ingresos (tope {{ NIVELES_FINANZAS[n.key].esfuerzo * 100 }} %)</span>
              </td>
            </tr>
            <tr>
              <td class="text-muted">
                Ahorro que necesitas
              </td>
              <td
                v-for="n in columnas"
                :key="n.key"
                class="px-2 text-right"
              >
                {{ euros(f.encajes[n.key]!.necesario) }}
                <span class="block text-xs text-muted">con {{ NIVELES_FINANZAS[n.key].colchon }} meses de colchón</span>
              </td>
            </tr>
            <tr>
              <td class="text-muted">
                Tienes {{ euros(ahorros) }}
              </td>
              <td
                v-for="n in columnas"
                :key="n.key"
                class="px-2 text-right"
              >
                <span
                  v-if="!f.encajes[n.key]!.falta"
                  class="text-success"
                >Te llega</span>
                <template v-else>
                  <span class="text-error">Faltan {{ euros(f.encajes[n.key]!.falta) }}</span>
                  <span class="block text-xs text-muted">{{ f.cuando[n.key] ? `en ${nombreMes(f.cuando[n.key]!)}` : 'no en 3 años' }}</span>
                </template>
              </td>
            </tr>
            <tr>
              <td class="text-muted">
                Te queda al mes
              </td>
              <td
                v-for="n in columnas"
                :key="n.key"
                class="px-2 text-right"
                :class="f.encajes[n.key]!.quedaAlMes < 0 ? 'text-error' : ''"
              >
                {{ euros(f.encajes[n.key]!.quedaAlMes) }}
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <p
        v-if="f.via === 'junta' || f.via === 'ico'"
        class="text-xs text-muted"
      >
        Con aval: cumples el {{ NOMBRE_AVAL[f.via] }}{{ f.via === 'ico' ? ', solo para hipotecas firmadas hasta el 31/12/2027' : '' }}.
        <template v-if="f.aval">
          Tu familia también te avala:
        </template>
      </p>
      <div
        v-if="f.aval"
        class="text-xs"
      >
        <UBadge
          :color="COLOR_SEMAFORO[f.aval.color]"
          variant="subtle"
          :label="TEXTO_SEMAFORO[f.aval.color]"
        />
        <ul class="mt-1 space-y-0.5 text-muted">
          <li
            v-for="x in f.aval.motivos"
            :key="x"
          >
            {{ x }}
          </li>
        </ul>
      </div>

      <ul
        v-if="avisos.length"
        class="space-y-1 text-xs"
      >
        <li
          v-for="a in avisos"
          :key="a"
          class="flex gap-1.5"
        >
          <UIcon
            name="i-lucide-triangle-alert"
            class="mt-0.5 shrink-0 text-warning"
          />{{ a }}
        </li>
      </ul>

      <p class="text-xs text-muted">
        Reforma {{ euros(compra!.reforma) }}{{ v.analisis?.reforma ? ' (del análisis)' : ' (estimada)' }}{{ datos?.reforma.prestamo ? ', con préstamo' : ', de tus ahorros' }}.
        «En …»: cuándo llegarías a una como esta con lo que ahorras, si los precios siguen subiendo un {{ SUBIDA_PRECIOS * 100 }} % al año.
      </p>
    </div>
  </UCard>
</template>
