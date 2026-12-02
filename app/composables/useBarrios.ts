import ranking from '../../data/processed/barrios/ranking.json'
import pesosJson from '../../data/processed/barrios/pesos.json'

const STORAGE = 'ser-propietario:pesos'

function pesosPorDefecto(): Pesos {
  return {
    principal: { ...pesosJson.principal },
    vida_resto: { ...pesosJson.vida_resto },
    bonus_casa_max: pesosJson.bonus_casa_max,
    penalizaciones: {
      inundable_max: pesosJson.penalizaciones.inundable_max,
      suelo_rustico_max: pesosJson.penalizaciones.suelo_rustico_max
    },
    vivienda: {
      zona: pesosJson.vivienda.zona,
      dinero: pesosJson.vivienda.dinero,
      extras: pesosJson.vivienda.extras,
      extras_detalle: { ...pesosJson.vivienda.extras_detalle },
      dinero_tramos: { ...pesosJson.vivienda.dinero_tramos }
    }
  }
}

export function useBarrios() {
  const barrios = ranking as Barrio[]
  const pesos = useState<Pesos>('pesos', pesosPorDefecto)
  const modo = useState<'piso' | 'casa'>('modo', () => 'piso')

  if (import.meta.client) {
    onMounted(() => {
      const guardado = localStorage.getItem(STORAGE)
      if (guardado) {
        try {
          // vivienda aún no se edita en la app: siempre la de pesos.json
          pesos.value = { ...pesosPorDefecto(), ...JSON.parse(guardado), vivienda: pesosPorDefecto().vivienda }
        } catch { /* pesos guardados corruptos: se ignoran */ }
      }
      watch(pesos, v => localStorage.setItem(STORAGE, JSON.stringify(v)), { deep: true })
    })
  }

  const filas = computed(() => calcula(barrios, pesos.value, modo.value, pesosPorDefecto()))
  const filasPiso = computed(() => calcula(barrios, pesos.value, 'piso'))
  const filasCasa = computed(() => calcula(barrios, pesos.value, 'casa'))
  const personalizado = computed(() => JSON.stringify(pesos.value) !== JSON.stringify(pesosPorDefecto()))

  function restablecer() {
    pesos.value = pesosPorDefecto()
  }

  return { barrios, pesos, modo, filas, filasPiso, filasCasa, personalizado, restablecer, version: pesosJson.version, fecha: pesosJson.fecha }
}
