import ranking from '../../data/processed/barrios/ranking.json'
import pesosJson from '../../data/processed/barrios/pesos.json'

// Motor de barrios. Los pesos son del usuario (base de datos); si no los ha cambiado, los de serie (pesos.json).
export function useBarrios() {
  const barrios = ranking as unknown as Barrio[]
  const { yo, guarda } = useYo()
  const deSerie = computed<Pesos | null>(() => yo.value?.pesosDeSerie ?? null)
  const pesos = useState<Pesos>('pesos', () => structuredClone(pesosJson as unknown as Pesos))
  const modo = useState<'piso' | 'casa'>('modo', () => 'piso')

  // Al llegar los del servidor, se usan; los cambios del usuario se guardan (con una pequeña espera).
  const cargados = useState('pesos-cargados', () => '')
  watch(() => yo.value?.pesos, (p) => {
    if (p && JSON.stringify(p) !== cargados.value) {
      cargados.value = JSON.stringify(p)
      pesos.value = structuredClone(p)
    }
  }, { immediate: true })
  if (import.meta.client) {
    let t: ReturnType<typeof setTimeout> | undefined
    watch(pesos, (p) => {
      const s = JSON.stringify(p)
      if (!yo.value || s === cargados.value) return
      clearTimeout(t)
      t = setTimeout(async () => {
        cargados.value = s
        await guarda({ pesos: deSerie.value && estable(p) === estable(deSerie.value) ? null : p })
      }, 600)
    }, { deep: true })
  }

  const filas = computed(() => calcula(barrios, pesos.value, modo.value, deSerie.value ?? undefined))
  // Comparación sin depender del orden de las claves (la base de datos, jsonb, las reordena)
  const estable = (x: unknown): string => Array.isArray(x)
    ? `[${x.map(estable).join(',')}]`
    : x && typeof x === 'object'
      ? `{${Object.keys(x).sort().map(k => `${k}:${estable((x as Record<string, unknown>)[k])}`).join(',')}}`
      : JSON.stringify(x)
  const personalizado = computed(() => !!deSerie.value && estable(pesos.value) !== estable(deSerie.value))

  function restablecer() {
    if (deSerie.value) pesos.value = structuredClone(deSerie.value)
  }

  return { barrios, pesos, modo, filas, personalizado, restablecer, version: pesosJson.version, fecha: pesosJson.fecha }
}
