// Ajustes del usuario actual (presupuesto, tope de reforma, webs, filtros de escaneo y pesos), guardados en la base de datos.
export interface Yo extends Ajustes {
  pesos: Pesos
  pesosPersonalizados: boolean
  pesosDeSerie: Pesos
}

export function useYo() {
  const { data: yo, refresh, status } = useFetch<Yo>('/api/yo', { key: 'yo' })

  async function guarda(cambios: Partial<Omit<Ajustes, 'pesos'>> & { pesos?: Pesos | null }) {
    await $fetch('/api/yo', { method: 'PUT', body: cambios })
    await refresh()
  }

  return { yo, refresh, status, guarda }
}
