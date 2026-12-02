// Viviendas del último /scan-living, valoradas con el motor, más las marcas personales del usuario.

export interface MiMarca {
  estado?: 'favorita' | 'visitada' | 'descartada'
  nota?: string
}

const STORAGE = 'ser-propietario:mis-viviendas'

export function useViviendas() {
  const { data, status, refresh } = useFetch<{ resumen: ResumenScan | null, anuncios: Anuncio[] }>('/api/viviendas', {
    key: 'viviendas',
    default: () => ({ resumen: null, anuncios: [] })
  })
  const { pesos, filasPiso, filasCasa } = useBarrios()

  const mias = useState<Record<string, MiMarca>>('mis-viviendas', () => ({}))
  if (import.meta.client) {
    onMounted(() => {
      try {
        mias.value = { ...JSON.parse(localStorage.getItem(STORAGE) || '{}'), ...mias.value }
      } catch { /* ignorar */ }
      watch(mias, v => localStorage.setItem(STORAGE, JSON.stringify(v)), { deep: true })
    })
  }

  const viviendas = computed<Valorada[]>(() => {
    const piso = new Map(filasPiso.value.map(f => [f.nombre, f]))
    const casa = new Map(filasCasa.value.map(f => [f.nombre, f]))
    const rPiso = rango(filasPiso.value)
    const rCasa = rango(filasCasa.value.filter(f => f.nota != null))
    return (data.value?.anuncios ?? []).map(a => valora(a, pesos.value, piso, casa, rPiso, rCasa))
  })

  function marcar(clave: string, cambio: Partial<MiMarca>) {
    const actual = { ...(mias.value[clave] ?? {}), ...cambio }
    if (!actual.estado && !actual.nota) {
      const { [clave]: _, ...resto } = mias.value
      mias.value = resto
    } else {
      mias.value = { ...mias.value, [clave]: actual }
    }
  }

  return { viviendas, resumen: computed(() => data.value?.resumen ?? null), status, refresh, mias, marcar }
}
