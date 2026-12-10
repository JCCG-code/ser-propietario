<script setup lang="ts">
// Finanzas: cuánto te puedes permitir, con tus números. Asistente por pasos; las cuentas en shared/utils/finanzas.ts y las
// reglas en brain/wiki/finanzas/. Los datos son privados (tabla perfil, fuera de Git) y se guardan solos al cambiarlos.
useSeoMeta({ title: 'Finanzas' })
const toast = useToast()
const { yo, guarda: guardaAjustes } = useYo()
const { viviendas } = useViviendas()
const { data: guardados } = await useFetch<DatosFinanzas>('/api/finanzas', { key: 'finanzas' })

const d = ref<DatosFinanzas>(limpiaFinanzas(guardados.value))

// --- Guardado automático ---
const estado = ref<'guardado' | 'guardando' | 'error'>('guardado')
let nacimientoGuardado = d.value.titulares[0]?.nacimiento ?? null
let espera: ReturnType<typeof setTimeout> | undefined
async function guarda() {
  espera = undefined
  try {
    await $fetch('/api/finanzas', { method: 'PUT', body: d.value })
    estado.value = 'guardado'
    void refreshNuxtData('finanzas') // las fichas y tarjetas de las viviendas usan estos datos (d no se toca)
    // La edad del primer titular cambia el impuesto de cada vivienda (y es la de Ajustes → Sobre ti)
    const nacimiento = limpiaFinanzas(d.value).titulares[0]?.nacimiento ?? null
    if (nacimiento !== nacimientoGuardado) {
      nacimientoGuardado = nacimiento
      await Promise.all([refreshNuxtData('yo'), refreshNuxtData('viviendas')])
    }
  } catch (e) {
    estado.value = 'error'
    const m = e as { data?: { statusMessage?: string }, message?: string }
    toast.add({ title: 'No se pudieron guardar tus datos', description: m.data?.statusMessage ?? m.message, color: 'error', icon: 'i-lucide-circle-x' })
  }
}
watch(d, () => {
  estado.value = 'guardando'
  clearTimeout(espera)
  espera = setTimeout(guarda, 700)
}, { deep: true })
onBeforeUnmount(() => {
  if (espera) {
    clearTimeout(espera)
    void guarda()
  }
})

// --- Cálculo ---
// Reforma que prevés: la tuya o, si no la has puesto, la mediana de las viviendas de tu lista (no descartadas ni retiradas)
const reformasLista = computed(() => viviendas.value
  .filter(v => v.marca !== 'descartada' && !v.retirada)
  .map(v => v.principal.coste.reforma_estimada)
  .filter((x): x is number => x != null))
const reformaMediana = computed(() => Math.round(mediana(reformasLista.value) / 1000) * 1000)
const reforma = computed(() => d.value.reforma.prevista ?? reformaMediana.value)
const r = computed(() => calculaFinanzas(limpiaFinanzas(d.value), reforma.value))
const m = computed(() => r.value.mensual)
// Aún sin ingresos ni ahorros: no hay nada que calcular
const vacio = computed(() => !m.value.ingresosHabituales && !m.value.ahorros)

// --- Pasos ---
const pasos = [
  { title: 'Compradores', icon: 'i-lucide-users' },
  { title: 'Ingresos y gastos', icon: 'i-lucide-arrow-left-right' },
  { title: 'Ahorros', icon: 'i-lucide-piggy-bank' },
  { title: 'Ayudas', icon: 'i-lucide-hand-heart' },
  { title: 'Hipoteca', icon: 'i-lucide-landmark' },
  { title: 'Resultado', icon: 'i-lucide-calculator' }
]
const paso = useState('finanzas-paso', () => 0)
const ULTIMO = pasos.length - 1
function ve(n: number) {
  paso.value = n
  if (import.meta.client) window.scrollTo({ top: 0, behavior: 'smooth' })
}

// --- Formularios ---
const EURO = { style: 'currency', currency: 'EUR', maximumFractionDigits: 0 } as const
const varios = computed(() => d.value.titulares.length > 1)
const de = (t: Titular) => (varios.value ? ` de ${t.nombre || 'este titular'}` : '')
const anadeTitular = () => d.value.titulares.push(titularNuevo(`Titular ${d.value.titulares.length + 1}`))
const quitaTitular = (id: string) => (d.value.titulares = d.value.titulares.filter(t => t.id !== id))
const anadePrestamo = (t: Titular) => t.prestamos.push({ id: nuevoId(), nombre: '', cuota: 0, hasta: null })
const quitaPrestamo = (t: Titular, id: string) => (t.prestamos = t.prestamos.filter(p => p.id !== id))
const anadeAvalista = () => d.value.aval.avalistas.push(avalistaNuevo())
const quitaAvalista = (id: string) => (d.value.aval.avalistas = d.value.aval.avalistas.filter(a => a.id !== id))
const guiasNuevos = Object.fromEntries(NUEVOS_POR_DEFECTO.map(n => [n.id, n.guia]))
const sinEmpleo = (t: Titular) => t.contrato === 'pensionista' || t.contrato === 'sin_ingresos'
const cuotaReforma = computed(() => cuotaHipoteca(reforma.value, d.value.reforma.tin, d.value.reforma.anos))
const ahorros = computed(() => d.value.titulares.reduce((s, t) => s + (t.ahorros || 0), 0))
const pct = (x: number) => `${String(x).replace('.', ',')} %`

// --- En el tiempo ---
const proyeccion = computed(() => proyecta(limpiaFinanzas(d.value), reforma.value))
const ahorroAlMes = computed(() => ahorroDelMes(limpiaFinanzas(d.value), m.value.mes))
// Mes en que cada nivel llega por primera vez (para las tarjetas que hoy no llegan)
const llegaEn = (n: Nivel) => {
  const p = primeroQueLlega(proyeccion.value, n)
  return p ? nombreMes(p.mes) : null
}
const meses = computed(() => proyeccion.value.map(p => p.mes))
// Fecha de compra: solo dentro de la gráfica (pasada o más allá de 36 meses, no cuenta)
const compra = computed(() => (d.value.fechaCompra && meses.value.slice(1).includes(d.value.fechaCompra) ? d.value.fechaCompra : null))
const puntoCompra = computed(() => proyeccion.value.find(p => p.mes === compra.value) ?? null)

// --- Avales públicos ---
const PREGUNTAS_PUBLICOS = [
  { key: 'primeraVivienda', label: 'Será tu primera vivienda: no tienes otra en propiedad' },
  { key: 'andalucia', label: 'Estás empadronado en Andalucía' },
  { key: 'residencia', label: 'Vives legalmente en España desde hace 2 años o más' }
] as const
const AVALES = [
  { via: 'junta', titulo: 'Aval de la Junta (Garantía Vivienda Andalucía)', nota: 'Sin fecha de cierre publicada. Lo tramitan CaixaBank, Unicaja, Cajasur, Ibercaja, Cajamar, Caja Rural del Sur y Caja Rural de Granada.' },
  { via: 'ico', titulo: 'Aval ICO para jóvenes', nota: 'Cubre los primeros 10 años del préstamo. Solo para hipotecas firmadas hasta el 31 de diciembre de 2027.' }
] as const
// Se comprueban para la fecha de compra (la edad y el plazo del ICO cuentan al firmar) o para hoy
const fechaAval = computed(() => {
  if (!compra.value) return new Date()
  const [a, mm] = compra.value.split('-').map(Number) as [number, number]
  return new Date(a, mm - 1, 15)
})
const publicos = computed(() => avalesPublicos(limpiaFinanzas(d.value), fechaAval.value))

// --- Resultado ---
const mil = (x: number) => Math.floor(x / 1000) * 1000
// Lo que pasa a Ajustes: las cifras de hoy o, con fecha de compra, las de ese mes (en precios de hoy, como tu lista)
const cuando = computed(() => (puntoCompra.value ? `en ${nombreMes(puntoCompra.value.mes)}` : 'hoy'))
const propuestas = computed(() => {
  const p = puntoCompra.value
  const base = p ? { ideal: p.ideal, objetivo: p.objetivo, maximo: p.maximo, aval: p.aval } : { ideal: r.value.cifras.ideal.coste, objetivo: r.value.cifras.objetivo.coste, maximo: r.value.cifras.maximo.coste, aval: r.value.aval?.cifra.coste ?? null }
  // El aval solo cuenta si sube el máximo y el avalista no suspende el examen
  const rojo = r.value.aval?.via === 'familiar' && r.value.aval.semaforo?.color === 'rojo'
  const conAval = base.aval && !rojo && mil(base.aval) > mil(base.maximo) ? mil(base.aval) : null
  return { ideal: mil(base.ideal), objetivo: mil(base.objetivo), maximo: mil(base.maximo), conAval }
})
const sePuedeUsar = computed(() => propuestas.value.ideal >= 10000
  && propuestas.value.ideal <= propuestas.value.objetivo && propuestas.value.objetivo <= propuestas.value.maximo)
const yaIguales = computed(() => !!yo.value && JSON.stringify({ ...yo.value.presupuesto, conAval: yo.value.presupuesto.conAval ?? null }) === JSON.stringify(propuestas.value))
// Por qué no se puede pulsar «Usar estas cifras»
const motivoNoUsar = computed(() => {
  if (yaIguales.value) return 'Ya son las que tienes en Ajustes.'
  if (sePuedeUsar.value) return null
  const algo = propuestas.value.maximo >= 10000
  const texto = algo
    ? `El ideal no llega ${cuando.value} y Ajustes necesita las tres cifras.`
    : `${cuando.value === 'hoy' ? 'Hoy' : cuando.value.charAt(0).toUpperCase() + cuando.value.slice(1)} no llega ningún nivel: no hay cifras que pasar.`
  const llega = primeroQueLlega(proyeccion.value, 'ideal')
  return llega && llega.k > 0 && !puntoCompra.value
    ? `${texto} Elige en la gráfica cuándo quieres comprar (el ideal llega en ${nombreMes(llega.mes)}) y pasarás las cifras de ese mes.`
    : texto
})
const usando = ref(false)
async function usaCifras() {
  usando.value = true
  try {
    await guardaAjustes({ presupuesto: propuestas.value })
    await refreshNuxtData('viviendas')
    const p = propuestas.value
    toast.add({ title: 'Presupuesto actualizado en Ajustes', description: `Ideal ${euros(p.ideal)} · objetivo ${euros(p.objetivo)} · máximo ${euros(p.maximo)}${p.conAval ? ` · con aval ${euros(p.conAval)}` : ''}`, icon: 'i-lucide-check' })
  } catch (e) {
    const m = e as { data?: { statusMessage?: string }, message?: string }
    toast.add({ title: 'No se pudo guardar', description: m.data?.statusMessage ?? m.message, color: 'error', icon: 'i-lucide-circle-x' })
  } finally {
    usando.value = false
  }
}
const COLOR_SEMAFORO = { verde: 'success', ambar: 'warning', rojo: 'error' } as const
const TEXTO_SEMAFORO = { verde: 'Lo aprobaría', ambar: 'Depende del banco', rojo: 'No se aprobaría' }
</script>

<template>
  <UContainer class="py-8 max-w-5xl">
    <UPageHeader
      title="Finanzas"
      description="Cuánto te puedes permitir con tus números: cuatro cifras de coste con todo (compra, impuestos, gastos y reforma). Tus datos son privados: se quedan en este ordenador y no van a Git."
    >
      <template #links>
        <UBadge
          :color="estado === 'error' ? 'error' : 'neutral'"
          variant="subtle"
          :icon="estado === 'guardando' ? 'i-lucide-loader-circle' : estado === 'error' ? 'i-lucide-circle-x' : 'i-lucide-check'"
          :label="estado === 'guardando' ? 'Guardando…' : estado === 'error' ? 'Sin guardar' : 'Guardado'"
        />
      </template>
    </UPageHeader>

    <UStepper
      v-model="paso"
      :items="pasos"
      :linear="false"
      size="sm"
      class="mt-6"
    />

    <!-- Lo que sale con lo que llevas, mientras rellenas -->
    <div
      v-if="paso < ULTIMO"
      class="mt-6 flex flex-wrap items-center gap-x-4 gap-y-1 rounded-md bg-elevated/50 px-4 py-2 text-sm"
    >
      <span class="text-muted">Con lo que llevas:</span>
      <span>Ideal <strong class="tabular-nums">{{ euros(mil(r.cifras.ideal.coste)) }}</strong></span>
      <span>Objetivo <strong class="tabular-nums">{{ euros(mil(r.cifras.objetivo.coste)) }}</strong></span>
      <span>Máximo <strong class="tabular-nums">{{ euros(mil(r.cifras.maximo.coste)) }}</strong></span>
      <span v-if="r.aval">Con aval <strong class="tabular-nums">{{ euros(mil(r.aval.cifra.coste)) }}</strong></span>
    </div>

    <div class="mt-6 flex flex-col gap-6">
      <!-- 1. Compradores -->
      <template v-if="paso === 0">
        <p class="text-sm text-muted">
          Solo quien compra y firma la hipoteca. Quien te avala o te presta dinero va en «Ayudas».
        </p>
        <UCard
          v-for="(t, i) in d.titulares"
          :key="t.id"
        >
          <template #header>
            <div class="flex items-center justify-between gap-2">
              <h2 class="font-semibold">
                {{ t.nombre || `Titular ${i + 1}` }}
              </h2>
              <UButton
                v-if="i > 0"
                label="Quitar"
                icon="i-lucide-trash-2"
                color="neutral"
                variant="ghost"
                size="sm"
                @click="quitaTitular(t.id)"
              />
            </div>
          </template>
          <div class="grid gap-4 sm:grid-cols-2">
            <UFormField label="Nombre">
              <UInput
                v-model="t.nombre"
                class="w-full"
              />
            </UFormField>
            <UFormField
              label="Fecha de nacimiento"
              :help="i === 0 ? 'La misma que en Ajustes → Sobre ti: decide el impuesto (menores de 35) y el plazo de la hipoteca.' : 'Decide el plazo: hay que acabar de pagar antes de los 75.'"
            >
              <UInput
                :model-value="t.nacimiento ?? ''"
                type="date"
                class="w-48"
                @update:model-value="x => (t.nacimiento = String(x) || null)"
              />
            </UFormField>
            <UFormField label="Situación laboral">
              <USelect
                v-model="t.contrato"
                :items="CONTRATOS"
                class="w-48"
              />
            </UFormField>
            <UFormField
              v-if="!sinEmpleo(t)"
              :label="t.contrato === 'autonomo' ? 'Meses dado de alta' : 'Meses en el empleo actual'"
              help="Los bancos prefieren 1–2 años (autónomos: 2 declaraciones de la renta)."
            >
              <UInputNumber
                :step-snapping="false"
                :model-value="t.antiguedad ?? undefined"
                :min="0"
                :max="720"
                :increment="false"
                :decrement="false"
                placeholder="Meses"
                class="w-32"
                @update:model-value="x => (t.antiguedad = x ?? null)"
              />
            </UFormField>
          </div>
        </UCard>
        <div>
          <UButton
            label="Añadir otro comprador"
            icon="i-lucide-user-plus"
            color="neutral"
            variant="outline"
            :disabled="d.titulares.length >= 4"
            @click="anadeTitular"
          />
        </div>
      </template>

      <!-- 2. Ingresos y gastos -->
      <template v-else-if="paso === 1">
        <p class="text-sm text-muted">
          Todo en neto: lo que te llega o te sale de la cuenta. Las pagas extra, aparte (cada 6 meses o al año). Lo que
          empieza o termina (un contrato, un préstamo), con sus fechas.
        </p>
        <template
          v-for="t in d.titulares"
          :key="t.id"
        >
          <UCard>
            <template #header>
              <h2 class="font-semibold">
                Ingresos{{ de(t) }}
              </h2>
            </template>
            <FinanzasPartidas
              v-model="t.ingresos"
              tipo="ingreso"
              anadir="Añadir ingreso"
              :sugerencias="['Nómina', 'Paga extra', 'Comisiones', 'Pensión']"
            />
          </UCard>
          <UCard>
            <template #header>
              <h2 class="font-semibold">
                Gastos que ya tienes y seguirás teniendo{{ de(t) }}
              </h2>
              <p class="text-sm text-muted">
                Coche, ocio, suscripciones, gimnasio… Sin los préstamos (van abajo) ni los gastos de la casa nueva.
              </p>
            </template>
            <FinanzasPartidas
              v-model="t.gastos"
              tipo="gasto"
              anadir="Añadir gasto"
              :sugerencias="['Coche', 'Gasolina', 'Ocio', 'Suscripciones', 'Gimnasio', 'Ropa']"
            />
          </UCard>
          <UCard>
            <template #header>
              <h2 class="font-semibold">
                Préstamos que pagas{{ de(t) }}
              </h2>
              <p class="text-sm text-muted">
                El banco suma su cuota a la de la hipoteca. Tarjetas aplazadas también.
              </p>
            </template>
            <div class="space-y-2">
              <div
                v-for="p in t.prestamos"
                :key="p.id"
                class="flex flex-wrap items-end gap-2"
              >
                <UFormField
                  label="Préstamo"
                  class="flex-1 min-w-40"
                >
                  <UInput
                    v-model="p.nombre"
                    placeholder="Coche, estudios…"
                    class="w-full"
                  />
                </UFormField>
                <UFormField label="Cuota al mes">
                  <UInputNumber
                    :step-snapping="false"
                    :model-value="p.cuota"
                    :min="0"
                    :increment="false"
                    :decrement="false"
                    locale="es-ES"
                    :format-options="EURO"
                    class="w-32"
                    @update:model-value="x => (p.cuota = x ?? 0)"
                  />
                </UFormField>
                <UFormField label="Último mes">
                  <UInput
                    :model-value="p.hasta ?? ''"
                    type="month"
                    class="w-40"
                    @update:model-value="x => (p.hasta = String(x) || null)"
                  />
                </UFormField>
                <UButton
                  icon="i-lucide-trash-2"
                  color="neutral"
                  variant="ghost"
                  aria-label="Quitar préstamo"
                  @click="quitaPrestamo(t, p.id)"
                />
              </div>
              <UButton
                label="Añadir préstamo"
                icon="i-lucide-plus"
                color="neutral"
                variant="outline"
                size="sm"
                @click="anadePrestamo(t)"
              />
            </div>
          </UCard>
        </template>

        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Gastos nuevos al independizarte
            </h2>
            <p class="text-sm text-muted">
              Lo que hoy no pagas y pagarás en tu casa. Vienen con estimaciones para una persona (brain/wiki/finanzas):
              cámbialas por las tuyas.
            </p>
          </template>
          <FinanzasPartidas
            v-model="d.nuevos"
            tipo="gasto"
            anadir="Añadir gasto"
            :guias="guiasNuevos"
            :sugerencias="['Gas', 'Transporte']"
          />
        </UCard>

        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Gastos de tener la casa
            </h2>
            <p class="text-sm text-muted">
              El banco no los cuenta, pero tú los pagas: entran en «te queda al mes» y en el colchón.
            </p>
          </template>
          <div class="grid gap-4 sm:grid-cols-3">
            <UFormField
              label="Comunidad (al mes)"
              help="En cada vivienda, la del anuncio. Casa sin comunidad: 0."
            >
              <UInputNumber
                :step-snapping="false"
                :model-value="d.casa.comunidad"
                :min="0"
                :step="10"
                :increment="false"
                :decrement="false"
                locale="es-ES"
                :format-options="EURO"
                class="w-full"
                @update:model-value="x => (d.casa.comunidad = x ?? 0)"
              />
            </UFormField>
            <UFormField
              label="Seguro de hogar (al año)"
              help="Media: ≈ 265 €/año."
            >
              <UInputNumber
                :step-snapping="false"
                :model-value="d.casa.seguroHogar"
                :min="0"
                :step="10"
                :increment="false"
                :decrement="false"
                locale="es-ES"
                :format-options="EURO"
                class="w-full"
                @update:model-value="x => (d.casa.seguroHogar = x ?? 0)"
              />
            </UFormField>
            <UFormField
              label="Seguro de vida (al año)"
              help="Lo suele pedir el banco. Estimación sin fuente: ≈ 200 €/año."
            >
              <UInputNumber
                :step-snapping="false"
                :model-value="d.casa.seguroVida"
                :min="0"
                :step="10"
                :increment="false"
                :decrement="false"
                locale="es-ES"
                :format-options="EURO"
                class="w-full"
                @update:model-value="x => (d.casa.seguroVida = x ?? 0)"
              />
            </UFormField>
          </div>
          <p class="mt-3 text-xs text-muted">
            IBI: se calcula solo con el precio de cada cifra (Córdoba: 0,5081 % del valor catastral, que suele ser la
            mitad del precio o menos).
          </p>
        </UCard>
      </template>

      <!-- 3. Ahorros -->
      <template v-else-if="paso === 2">
        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Ahorros
            </h2>
            <p class="text-sm text-muted">
              Lo que puedes dedicar a la compra hoy. No restes tú el colchón: las cifras ya dejan de 3 a 6 meses de
              gastos sin tocar.
            </p>
          </template>
          <div class="grid gap-4 sm:grid-cols-2">
            <UFormField
              v-for="t in d.titulares"
              :key="t.id"
              :label="varios ? `Ahorros de ${t.nombre}` : 'Tus ahorros'"
            >
              <UInputNumber
                :step-snapping="false"
                :model-value="t.ahorros"
                :min="0"
                :step="1000"
                :increment="false"
                :decrement="false"
                locale="es-ES"
                :format-options="EURO"
                class="w-48"
                @update:model-value="x => (t.ahorros = x ?? 0)"
              />
            </UFormField>
          </div>
          <p
            v-if="varios"
            class="mt-3 text-sm"
          >
            En total: <strong>{{ euros(ahorros) }}</strong>
          </p>
        </UCard>
      </template>

      <!-- 4. Ayudas -->
      <template v-else-if="paso === 3">
        <UCard>
          <template #header>
            <USwitch
              v-model="d.familia.activo"
              label="Tu familia te va a prestar dinero"
              description="Suma a tus ahorros, pero su devolución cuenta como deuda (para el banco y para lo que te queda)."
            />
          </template>
          <div
            v-if="d.familia.activo"
            class="space-y-4"
          >
            <div class="grid gap-4 sm:grid-cols-3">
              <UFormField label="Cuánto te prestan">
                <UInputNumber
                  :step-snapping="false"
                  :model-value="d.familia.importe"
                  :min="0"
                  :step="1000"
                  :increment="false"
                  :decrement="false"
                  locale="es-ES"
                  :format-options="EURO"
                  class="w-full"
                  @update:model-value="x => (d.familia.importe = x ?? 0)"
                />
              </UFormField>
              <UFormField
                label="Lo que les devuelves al mes"
                help="Si es «cuando puedas», pon una cuota pequeña."
              >
                <UInputNumber
                  :step-snapping="false"
                  :model-value="d.familia.cuota"
                  :min="0"
                  :step="50"
                  :increment="false"
                  :decrement="false"
                  locale="es-ES"
                  :format-options="EURO"
                  class="w-full"
                  @update:model-value="x => (d.familia.cuota = x ?? 0)"
                />
              </UFormField>
              <UFormField label="Último mes de devolución">
                <UInput
                  :model-value="d.familia.hasta ?? ''"
                  type="month"
                  class="w-full"
                  @update:model-value="x => (d.familia.hasta = String(x) || null)"
                />
              </UFormField>
            </div>
            <UAlert
              color="warning"
              variant="subtle"
              icon="i-lucide-file-signature"
              title="Déjalo por escrito antes de recibir el dinero"
              description="Contrato firmado, transferencia (nunca efectivo), modelo 600 en Hacienda (sale exento) y devolverlo de verdad. Si no, Hacienda puede tratarlo como una donación. El banco te preguntará de dónde sale el dinero."
            />
          </div>
        </UCard>

        <UCard>
          <template #header>
            <USwitch
              v-model="d.aval.activo"
              label="Alguien te avalará la hipoteca"
              description="Por ejemplo, tus padres. El banco presta hasta el 100 % del precio, pero tu cuota tiene que seguir cabiendo en el 35 % de tus ingresos."
            />
          </template>
          <div
            v-if="d.aval.activo"
            class="space-y-4"
          >
            <UAlert
              color="neutral"
              variant="subtle"
              icon="i-lucide-shield-alert"
              description="Quien avala responde con todo su patrimonio si no pagas (aval solidario): el banco puede reclamarle a él directamente. Si avalan dos personas, añade las dos: el banco las estudia juntas. Si la casa es de los dos, pon su valor una sola vez."
            />
            <div
              v-for="a in d.aval.avalistas"
              :key="a.id"
              class="rounded-md border border-default p-3"
            >
              <div class="grid gap-3 sm:grid-cols-3">
                <UFormField label="Nombre">
                  <UInput
                    v-model="a.nombre"
                    placeholder="Madre, padre…"
                    class="w-full"
                  />
                </UFormField>
                <UFormField
                  label="Edad"
                  help="El aval dura toda la hipoteca."
                >
                  <UInputNumber
                    :step-snapping="false"
                    :model-value="a.edad ?? undefined"
                    :min="18"
                    :max="100"
                    :increment="false"
                    :decrement="false"
                    class="w-full"
                    @update:model-value="x => (a.edad = x ?? null)"
                  />
                </UFormField>
                <UFormField
                  label="Ingresos estables al mes"
                  help="Nómina o pensión, en neto."
                >
                  <UInputNumber
                    :step-snapping="false"
                    :model-value="a.ingresos"
                    :min="0"
                    :step="100"
                    :increment="false"
                    :decrement="false"
                    locale="es-ES"
                    :format-options="EURO"
                    class="w-full"
                    @update:model-value="x => (a.ingresos = x ?? 0)"
                  />
                </UFormField>
                <UFormField label="Cuotas de deudas que paga al mes">
                  <UInputNumber
                    :step-snapping="false"
                    :model-value="a.deudas"
                    :min="0"
                    :step="50"
                    :increment="false"
                    :decrement="false"
                    locale="es-ES"
                    :format-options="EURO"
                    class="w-full"
                    @update:model-value="x => (a.deudas = x ?? 0)"
                  />
                </UFormField>
                <UFormField
                  label="Patrimonio libre de cargas"
                  help="Lo que tiene pagado: su casa, por ejemplo."
                >
                  <UInputNumber
                    :step-snapping="false"
                    :model-value="a.patrimonio"
                    :min="0"
                    :step="5000"
                    :increment="false"
                    :decrement="false"
                    locale="es-ES"
                    :format-options="EURO"
                    class="w-full"
                    @update:model-value="x => (a.patrimonio = x ?? 0)"
                  />
                </UFormField>
                <div class="flex items-end justify-between gap-2">
                  <USwitch
                    v-model="a.morosidad"
                    label="Tiene impagos o está en ficheros de morosos"
                    size="sm"
                  />
                  <UButton
                    icon="i-lucide-trash-2"
                    color="neutral"
                    variant="ghost"
                    aria-label="Quitar avalista"
                    @click="quitaAvalista(a.id)"
                  />
                </div>
              </div>
            </div>
            <UButton
              label="Añadir avalista"
              icon="i-lucide-user-plus"
              color="neutral"
              variant="outline"
              size="sm"
              :disabled="d.aval.avalistas.length >= 4"
              @click="anadeAvalista"
            />
          </div>
        </UCard>

        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Avales públicos (Junta de Andalucía e ICO)
            </h2>
            <p class="text-sm text-muted">
              Para quien compra su primera vivienda: el banco financia hasta el 100 % del precio sin que nadie de tu
              familia responda con su patrimonio. Tu cuota tiene que seguir cabiendo en el 35 % de tus ingresos, y los
              impuestos, gastos y reforma siguen saliendo de tus ahorros. Se piden en el banco. No se pueden juntar: la
              app usa el mejor que cumplas.
            </p>
          </template>
          <div class="space-y-5">
            <div class="space-y-3">
              <div
                v-for="(q, i) in PREGUNTAS_PUBLICOS"
                :key="q.key"
                class="flex flex-wrap items-center justify-between gap-2"
              >
                <span class="text-sm">{{ q.label }}</span>
                <UFieldGroup size="sm">
                  <UButton
                    label="Sí"
                    :color="d.publicos[q.key] === true ? 'primary' : 'neutral'"
                    :variant="d.publicos[q.key] === true ? 'solid' : 'outline'"
                    @click="d.publicos[q.key] = true"
                  />
                  <UButton
                    label="No"
                    :color="d.publicos[q.key] === false ? 'primary' : 'neutral'"
                    :variant="d.publicos[q.key] === false ? 'solid' : 'outline'"
                    @click="d.publicos[q.key] = false"
                  />
                </UFieldGroup>
                <USeparator
                  v-if="i < PREGUNTAS_PUBLICOS.length - 1"
                  class="basis-full"
                />
              </div>
              <UFormField
                label="Hijos menores a tu cargo"
                help="Con menores, el aval ICO no tiene límite de edad y su límite de ingresos sube."
              >
                <UInputNumber
                  v-model="d.publicos.menores"
                  :min="0"
                  :max="10"
                  class="w-28"
                />
              </UFormField>
            </div>

            <div
              v-for="t in d.titulares"
              :key="t.id"
              class="grid gap-3 sm:grid-cols-2"
            >
              <UFormField
                :label="`Ingresos brutos al año${de(t)}`"
                help="Antes de impuestos y Seguridad Social: en tu certificado de retenciones o en la renta. El ICO mira el bruto."
              >
                <UInputNumber
                  :step-snapping="false"
                  :model-value="t.bruto ?? undefined"
                  :min="0"
                  :step="1000"
                  :increment="false"
                  :decrement="false"
                  locale="es-ES"
                  :format-options="EURO"
                  placeholder="Sin indicar"
                  class="w-full"
                  @update:model-value="x => (t.bruto = x ?? null)"
                />
              </UFormField>
              <UFormField
                :label="`Patrimonio neto${de(t)}`"
                help="Lo que tienes (ahorros, coche, otros bienes) menos lo que debes."
              >
                <UInputNumber
                  :step-snapping="false"
                  :model-value="t.patrimonio ?? undefined"
                  :step="1000"
                  :increment="false"
                  :decrement="false"
                  locale="es-ES"
                  :format-options="EURO"
                  placeholder="Sin indicar"
                  class="w-full"
                  @update:model-value="x => (t.patrimonio = x ?? null)"
                />
              </UFormField>
            </div>

            <div class="grid gap-4 md:grid-cols-2">
              <div
                v-for="a in AVALES"
                :key="a.via"
                class="rounded-md border border-default p-3 space-y-2"
              >
                <div class="flex flex-wrap items-center justify-between gap-2">
                  <p class="text-sm font-medium">
                    {{ a.titulo }}
                  </p>
                  <UBadge
                    :color="publicos[a.via].cumple === true ? 'success' : publicos[a.via].cumple === false ? 'error' : 'neutral'"
                    variant="subtle"
                    :label="publicos[a.via].cumple === true ? 'Lo cumples' : publicos[a.via].cumple === false ? 'No lo cumples' : 'Faltan datos'"
                  />
                </div>
                <ul class="space-y-1 text-xs">
                  <li
                    v-for="req in publicos[a.via].requisitos"
                    :key="req.texto"
                    class="flex gap-1.5"
                  >
                    <UIcon
                      :name="req.ok === true ? 'i-lucide-check' : req.ok === false ? 'i-lucide-x' : 'i-lucide-circle-help'"
                      class="mt-0.5 shrink-0"
                      :class="req.ok === true ? 'text-success' : req.ok === false ? 'text-error' : 'text-muted'"
                    />
                    <span :class="req.ok == null ? 'text-muted' : ''">{{ req.texto }}</span>
                  </li>
                  <li class="flex gap-1.5 text-muted">
                    <UIcon
                      name="i-lucide-house"
                      class="mt-0.5 shrink-0"
                    />Vivienda de hasta {{ euros(publicos[a.via].precioMax) }}
                  </li>
                </ul>
                <p class="text-xs text-muted">
                  {{ a.nota }}
                </p>
              </div>
            </div>
            <p class="text-xs text-muted">
              Comprobado {{ compra ? `para ${nombreMes(compra)}, tu fecha de compra` : 'para hoy' }}. Requisitos leídos en
              las páginas oficiales el 9 de diciembre de 2026: el banco los confirma al pedirlo.
            </p>
          </div>
        </UCard>
      </template>

      <!-- 5. Hipoteca -->
      <template v-else-if="paso === 4">
        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Hipoteca a tipo fijo
            </h2>
          </template>
          <div class="grid gap-4 sm:grid-cols-2">
            <UFormField
              label="Interés (TIN)"
              :help="`Por defecto ${pct(HIPOTECA.tin)}: fijo con las vinculaciones habituales (nómina, seguros), diciembre de 2026. Pon el de tu oferta si la tienes.`"
            >
              <div class="flex items-center gap-2">
                <UInputNumber
                  :step-snapping="false"
                  :model-value="d.hipoteca.tin ?? HIPOTECA.tin"
                  :min="0"
                  :max="15"
                  :step="0.05"
                  :increment="false"
                  :decrement="false"
                  locale="es-ES"
                  :format-options="{ minimumFractionDigits: 2, maximumFractionDigits: 2 }"
                  class="w-28"
                  @update:model-value="x => (d.hipoteca.tin = x ?? null)"
                />
                <span class="text-sm">%</span>
                <UButton
                  v-if="d.hipoteca.tin != null"
                  label="El de la app"
                  color="neutral"
                  variant="ghost"
                  size="xs"
                  @click="d.hipoteca.tin = null"
                />
              </div>
            </UFormField>
            <UFormField
              label="Años"
              :help="m.plazoRecortado ? `Con ${m.edadMayor} años, el plazo baja a ${m.anos} para acabar antes de los ${HIPOTECA.edadFin}.` : `Lo habitual: ${HIPOTECA.anos}. Hay que acabar de pagar antes de los ${HIPOTECA.edadFin}.`"
            >
              <UInputNumber
                :step-snapping="false"
                :model-value="d.hipoteca.anos ?? HIPOTECA.anos"
                :min="5"
                :max="40"
                :increment="false"
                :decrement="false"
                class="w-28"
                @update:model-value="x => (d.hipoteca.anos = x ?? null)"
              />
            </UFormField>
          </div>
        </UCard>

        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Reforma
            </h2>
            <p class="text-sm text-muted">
              El banco no la financia: sale de tus ahorros, salvo que pidas un préstamo aparte. En cada vivienda se usará
              su reforma; aquí, la que prevés para las cifras generales.
            </p>
          </template>
          <div class="space-y-4">
            <UFormField
              label="Reforma que prevés"
              :help="`La mediana de tu lista es ${euros(reformaMediana)} (${reformasLista.length} viviendas no descartadas).`"
            >
              <div class="flex items-center gap-2">
                <UInputNumber
                  :step-snapping="false"
                  :model-value="reforma"
                  :min="0"
                  :step="1000"
                  :increment="false"
                  :decrement="false"
                  locale="es-ES"
                  :format-options="EURO"
                  class="w-40"
                  @update:model-value="x => (d.reforma.prevista = x ?? null)"
                />
                <UButton
                  v-if="d.reforma.prevista != null"
                  label="Usar la mediana"
                  color="neutral"
                  variant="ghost"
                  size="xs"
                  @click="d.reforma.prevista = null"
                />
              </div>
            </UFormField>
            <USwitch
              v-model="d.reforma.prestamo"
              label="Pedir un préstamo para la reforma"
              description="No sale de tus ahorros, pero su cuota cuenta como deuda."
            />
            <div
              v-if="d.reforma.prestamo"
              class="flex flex-wrap items-end gap-4"
            >
              <UFormField
                label="Interés (TIN)"
                help="Estimación sin fuente: pon el de tu oferta."
              >
                <div class="flex items-center gap-2">
                  <UInputNumber
                    :step-snapping="false"
                    :model-value="d.reforma.tin"
                    :min="0"
                    :max="25"
                    :step="0.1"
                    :increment="false"
                    :decrement="false"
                    locale="es-ES"
                    :format-options="{ maximumFractionDigits: 2 }"
                    class="w-24"
                    @update:model-value="x => (d.reforma.tin = x ?? REFORMA_PRESTAMO.tin)"
                  />
                  <span class="text-sm">%</span>
                </div>
              </UFormField>
              <UFormField label="Años">
                <UInputNumber
                  :step-snapping="false"
                  :model-value="d.reforma.anos"
                  :min="1"
                  :max="15"
                  :increment="false"
                  :decrement="false"
                  class="w-24"
                  @update:model-value="x => (d.reforma.anos = x ?? REFORMA_PRESTAMO.anos)"
                />
              </UFormField>
              <p class="text-sm pb-1.5">
                Cuota: <strong>{{ euros(cuotaReforma) }}/mes</strong>
              </p>
            </div>
          </div>
        </UCard>
      </template>

      <!-- 6. Resultado -->
      <template v-else>
        <UAlert
          v-if="vacio"
          color="neutral"
          variant="subtle"
          icon="i-lucide-info"
          title="Aún faltan tus números"
          description="Pon al menos tus ingresos (paso 2) y tus ahorros (paso 3) para ver cuánto te puedes permitir."
        />
        <div
          v-else
          class="grid gap-4 md:grid-cols-2"
        >
          <FinanzasCifra
            :cifra="r.cifras.ideal"
            :llegas="llegaEn('ideal')"
            titulo="Ideal"
            color="success"
            descripcion="Cuota y deudas hasta el 25 % de tus ingresos fijos, 6 meses de colchón y margen para imprevistos de la reforma."
            :ahorros="m.ahorros"
          />
          <FinanzasCifra
            :cifra="r.cifras.objetivo"
            :llegas="llegaEn('objetivo')"
            titulo="Objetivo"
            color="primary"
            descripcion="Hasta el 30 % de tus ingresos fijos y 6 meses de colchón. Aguanta aunque dejes de cobrar lo variable."
            :ahorros="m.ahorros"
          />
          <FinanzasCifra
            :cifra="r.cifras.maximo"
            :llegas="llegaEn('maximo')"
            titulo="Máximo"
            color="warning"
            descripcion="Lo que te aprobaría un banco: hasta el 35 % de tus ingresos (lo variable, por su mínimo), entrada del 20 % y 3 meses de colchón."
            :ahorros="m.ahorros"
          />
          <FinanzasCifra
            v-if="r.aval"
            :cifra="r.aval.cifra"
            :llegas="llegaEn('aval')"
            titulo="Máximo con aval"
            color="info"
            :descripcion="`Con el ${NOMBRE_AVAL[r.aval.via]}, el banco financia hasta el 100 % del precio${r.aval.via === 'familiar' ? '' : ` (vivienda de hasta ${euros(r.aval.publicos[r.aval.via].precioMax)})`}; tu cuota sigue en el 35 % de tus ingresos. Impuestos, gastos y reforma, con tus ahorros.`"
            :ahorros="m.ahorros"
          >
            <div class="border-t border-default pt-2 space-y-2">
              <div
                v-if="r.aval.via !== 'familiar'"
                class="space-y-1"
              >
                <UBadge
                  color="success"
                  variant="subtle"
                  icon="i-lucide-landmark"
                  :label="`Cumples el ${NOMBRE_AVAL[r.aval.via]}`"
                />
                <p
                  v-if="r.aval.via === 'ico'"
                  class="text-xs text-muted"
                >
                  Solo para hipotecas firmadas hasta el 31 de diciembre de 2027.
                </p>
              </div>
              <div
                v-if="r.aval.semaforo"
                class="space-y-1"
              >
                <UBadge
                  :color="COLOR_SEMAFORO[r.aval.semaforo.color]"
                  variant="subtle"
                  :label="r.aval.via === 'familiar' ? TEXTO_SEMAFORO[r.aval.semaforo.color] : `Con tu familia: ${TEXTO_SEMAFORO[r.aval.semaforo.color].toLowerCase()}`"
                />
                <ul class="text-xs text-muted space-y-0.5">
                  <li
                    v-for="x in r.aval.semaforo.motivos"
                    :key="x"
                  >
                    {{ x }}
                  </li>
                </ul>
              </div>
              <p
                v-if="mil(r.aval.cifra.coste) <= mil(r.cifras.maximo.coste)"
                class="text-xs text-muted"
              >
                El aval no te sube el máximo: lo que te frena es la cuota, no la entrada.
              </p>
            </div>
          </FinanzasCifra>
          <UCard
            v-else
            class="bg-elevated/30"
          >
            <UBadge
              color="neutral"
              variant="subtle"
              label="Máximo con aval"
            />
            <p class="mt-3 text-sm text-muted">
              Con un aval (de tu familia o uno público que cumplas) aquí saldría la cuarta cifra: el banco te financiaría
              hasta el 100 % del precio.
            </p>
            <UButton
              label="Ir a Ayudas"
              color="neutral"
              variant="outline"
              size="sm"
              class="mt-3"
              @click="ve(3)"
            />
          </UCard>
        </div>

        <div
          v-if="r.avisos.length"
          class="space-y-2"
        >
          <UAlert
            v-for="a in r.avisos"
            :key="a.texto"
            :color="a.tipo === 'aviso' ? 'warning' : 'neutral'"
            variant="subtle"
            :icon="a.tipo === 'aviso' ? 'i-lucide-triangle-alert' : 'i-lucide-info'"
            :description="a.texto"
          />
        </div>

        <UCard v-if="!vacio">
          <template #header>
            <div class="flex flex-wrap items-start justify-between gap-3">
              <div>
                <h2 class="font-semibold">
                  En los próximos 3 años
                </h2>
                <p class="text-sm text-muted">
                  Lo que te podrás permitir cada mes, con todo y en precios de hoy: lo que hoy cuesta una vivienda de tu
                  lista. Ahorras unos <strong class="text-default">{{ euros(ahorroAlMes) }}/mes</strong> mientras esperas.
                </p>
              </div>
              <div class="flex items-end gap-2">
                <UFormField
                  label="Quieres comprar en"
                  size="sm"
                >
                  <UInput
                    :model-value="d.fechaCompra ?? ''"
                    type="month"
                    :min="meses[1]"
                    :max="meses[meses.length - 1]"
                    size="sm"
                    class="w-40"
                    @update:model-value="x => (d.fechaCompra = String(x) || null)"
                  />
                </UFormField>
                <UButton
                  v-if="d.fechaCompra"
                  icon="i-lucide-x"
                  color="neutral"
                  variant="ghost"
                  size="sm"
                  aria-label="Quitar la fecha de compra"
                  @click="d.fechaCompra = null"
                />
              </div>
            </div>
          </template>
          <FinanzasGrafica
            :puntos="proyeccion"
            :compra="compra"
            @elige="x => (d.fechaCompra = x === meses[0] ? null : x)"
          />
          <p class="mt-3 text-xs text-muted">
            Ingresos y gastos como hoy, salvo los que tengan fechas; sin los gastos nuevos de independizarte hasta que
            compres. Los precios suben un {{ SUBIDA_PRECIOS * 100 }} % al año (tasación de Tinsa en Córdoba capital, 2.º
            trimestre de 2026): que haya subido así este año no garantiza que siga, es la mejor referencia que hay.
          </p>
          <p
            v-if="d.fechaCompra && !compra"
            class="mt-2 text-xs text-warning"
          >
            Tu fecha de compra está fuera de los próximos 3 años: no se tiene en cuenta.
          </p>
        </UCard>

        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Tus números
            </h2>
          </template>
          <dl class="grid gap-x-6 gap-y-1 text-sm sm:grid-cols-[1fr_auto_1fr_auto] tabular-nums">
            <dt class="text-muted">
              Ingresos que cuenta el banco
            </dt><dd class="text-right">
              {{ euros(m.ingresosBanco) }}/mes
            </dd>
            <dt class="text-muted">
              Ingresos fijos (sin lo variable)
            </dt><dd class="text-right">
              {{ euros(m.ingresosFijos) }}/mes
            </dd>
            <dt class="text-muted">
              Ingresos habituales
            </dt><dd class="text-right">
              {{ euros(m.ingresosHabituales) }}/mes
            </dd>
            <dt class="text-muted">
              Gastos (sin la casa)
            </dt><dd class="text-right">
              {{ euros(m.gastos) }}/mes
            </dd>
            <dt class="text-muted">
              Deudas
            </dt><dd class="text-right">
              {{ euros(m.deudas) }}/mes
            </dd>
            <dt class="text-muted">
              Ahorros{{ d.familia.activo ? ' (con el préstamo de la familia)' : '' }}
            </dt><dd class="text-right">
              {{ euros(m.ahorros) }}
            </dd>
            <dt class="text-muted">
              Hipoteca
            </dt><dd class="text-right">
              {{ pct(m.tin) }} fijo, {{ m.anos }} años
            </dd>
            <dt class="text-muted">
              Reforma prevista
            </dt><dd class="text-right">
              {{ euros(m.reforma) }}{{ d.reforma.prestamo ? ' (con préstamo)' : '' }}
            </dd>
            <dt class="text-muted">
              Impuesto hasta 150.000 €
            </dt><dd class="text-right">
              ITP {{ m.joven ? '3,5 % (menor de 35)' : '6 %' }}
            </dd>
          </dl>
          <p class="mt-3 text-xs text-muted">
            Cifras para segunda mano. En obra nueva el impuesto es mayor (IVA 10 % + AJD), así que el precio que te
            cabe es algo menor.
          </p>
        </UCard>

        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Pasarlas a Ajustes
            </h2>
            <p class="text-sm text-muted">
              Ajustes usa estas cifras para dar el veredicto a cada vivienda. Pasan las de
              <strong class="text-default">{{ cuando }}</strong>{{ puntoCompra ? ', tu fecha de compra (en precios de hoy)' : '' }}.
            </p>
          </template>
          <div class="space-y-3 text-sm">
            <dl class="grid grid-cols-[auto_1fr_1fr] gap-x-6 gap-y-0.5 tabular-nums max-w-lg">
              <dt />
              <dd class="text-right text-muted">
                Ahora en Ajustes
              </dd>
              <dd class="text-right text-muted">
                {{ cuando.charAt(0).toUpperCase() + cuando.slice(1) }}
              </dd>
              <template
                v-for="x in ([['ideal', 'Ideal'], ['objetivo', 'Objetivo'], ['maximo', 'Máximo'], ['conAval', 'Con aval']] as const)"
                :key="x[0]"
              >
                <dt class="text-muted">
                  {{ x[1] }}
                </dt>
                <dd class="text-right">
                  {{ yo?.presupuesto[x[0]] ? euros(yo.presupuesto[x[0]]!) : '—' }}
                </dd>
                <dd class="text-right font-medium">
                  {{ propuestas[x[0]] && propuestas[x[0]]! >= 10000 ? euros(propuestas[x[0]]!) : x[0] === 'conAval' ? '—' : 'no llegas' }}
                </dd>
              </template>
            </dl>
            <div class="flex flex-wrap items-center justify-between gap-3">
              <p
                class="text-muted"
                :class="motivoNoUsar ? '' : 'invisible'"
              >
                {{ motivoNoUsar ?? '—' }}
              </p>
              <UButton
                label="Usar estas cifras"
                icon="i-lucide-check"
                :loading="usando"
                :disabled="!sePuedeUsar || yaIguales"
                @click="usaCifras"
              />
            </div>
          </div>
        </UCard>
      </template>

      <div class="flex justify-between">
        <UButton
          v-if="paso > 0"
          label="Anterior"
          icon="i-lucide-arrow-left"
          color="neutral"
          variant="outline"
          @click="ve(paso - 1)"
        />
        <span v-else />
        <UButton
          v-if="paso < ULTIMO"
          :label="paso === ULTIMO - 1 ? 'Ver el resultado' : 'Siguiente'"
          trailing-icon="i-lucide-arrow-right"
          @click="ve(paso + 1)"
        />
      </div>
    </div>
  </UContainer>
</template>
