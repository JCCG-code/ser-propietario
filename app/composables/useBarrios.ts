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
          pesos.value = { ...pesosPorDefecto(), ...JSON.parse(guardado) }
        } catch { /* pesos guardados corruptos: se ignoran */ }
      }
      watch(pesos, v => localStorage.setItem(STORAGE, JSON.stringify(v)), { deep: true })
    })
  }

  const filas = computed(() => calcula(barrios, pesos.value, modo.value, pesosPorDefecto()))
  const personalizado = computed(() => JSON.stringify(pesos.value) !== JSON.stringify(pesosPorDefecto()))

  function restablecer() {
    pesos.value = pesosPorDefecto()
  }

  return { barrios, pesos, modo, filas, personalizado, restablecer, version: pesosJson.version, fecha: pesosJson.fecha }
}
