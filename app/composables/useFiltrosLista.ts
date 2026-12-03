// Filtros de la lista de viviendas, guardados en la URL (/?vista=me-interesan&nota=80-100…): sobreviven a recargas,
// se pueden guardar como enlace y funcionan con atrás/adelante. Los valores por defecto no se escriben en la URL.
// No confundir con los filtros de búsqueda (Ajustes), que deciden qué viviendas se guardan al escanear.

export type Vista = 'todas' | 'me-interesan' | 'descartadas'
export type TipoLista = 'todas' | 'piso' | 'casa'
export type CosteLista = 'todo' | 'ok' | 'justo'
export type OrdenLista = 'nota' | 'zona' | 'precio' | 'coste' | 'eurm2' | 'm2' | 'hab' | 'nuevas'

const DIR: Record<OrdenLista, 'asc' | 'desc'> = { nota: 'desc', zona: 'desc', precio: 'asc', coste: 'asc', eurm2: 'asc', m2: 'desc', hab: 'desc', nuevas: 'desc' }
const CLAVE_ORDEN = 'ser-propietario:orden'

export function useFiltrosLista() {
  const route = useRoute()
  const router = useRouter()

  const q = (k: string) => {
    const v = route.query[k]
    return typeof v === 'string' ? v : null
  }
  function pon(cambios: Record<string, string | null>) {
    const query = Object.fromEntries(Object.entries({ ...route.query, ...cambios }).filter(([, v]) => v != null && v !== ''))
    void router.replace({ query })
  }
  function texto<T extends string>(k: string, def: T, validos: readonly T[]) {
    return computed<T>({
      get: () => {
        const v = q(k) as T | null
        return v && validos.includes(v) ? v : def
      },
      set: v => pon({ [k]: v === def ? null : v })
    })
  }
  function bandera(k: string) {
    return computed<boolean>({ get: () => q(k) === '1', set: v => pon({ [k]: v ? '1' : null }) })
  }

  const vista = texto<Vista>('vista', 'todas', ['todas', 'me-interesan', 'descartadas'])
  const tipo = texto<TipoLista>('tipo', 'todas', ['todas', 'piso', 'casa'])
  const coste = texto<CosteLista>('coste', 'todo', ['todo', 'ok', 'justo'])
  const exterior = bandera('exterior')
  const cochera = bandera('cochera')
  const cambios = bandera('cambios')
  const duplicados = bandera('repetidas')
  const busca = computed<string>({ get: () => q('q') ?? '', set: v => pon({ q: v.trim() ? v : null }) })
  const nota = computed<number[]>({
    get: () => {
      const m = q('nota')?.match(/^(\d{1,3})-(\d{1,3})$/)
      return m ? [Math.min(100, Number(m[1])), Math.min(100, Number(m[2]))] : [0, 100]
    },
    set: ([a = 0, b = 100]) => pon({ nota: a === 0 && b === 100 ? null : `${a}-${b}` })
  })

  // Orden: el de la URL; si no hay, el último que eligió el usuario en este navegador
  const ordenGuardado = useState<{ orden: OrdenLista, sentido: 'asc' | 'desc' } | null>('orden-guardado', () => null)
  if (import.meta.client && !ordenGuardado.value) {
    try {
      const g = JSON.parse(localStorage.getItem(CLAVE_ORDEN) || 'null')
      if (g?.orden in DIR) ordenGuardado.value = { orden: g.orden, sentido: g.sentido === 'asc' ? 'asc' : 'desc' }
    } catch { /* nada guardado */ }
  }
  const orden = computed<OrdenLista>(() => {
    const v = q('orden') as OrdenLista | null
    return v && v in DIR ? v : ordenGuardado.value?.orden ?? 'nota'
  })
  const sentido = computed<'asc' | 'desc'>(() => {
    const v = q('sentido')
    if (v === 'asc' || v === 'desc') return v
    return q('orden') ? DIR[orden.value] : ordenGuardado.value?.sentido ?? DIR[orden.value]
  })
  function ordena(o: OrdenLista, s: 'asc' | 'desc' = DIR[o]) {
    pon({ orden: o === 'nota' ? null : o, sentido: s === DIR[o] ? null : s })
    ordenGuardado.value = { orden: o, sentido: s }
    if (import.meta.client) localStorage.setItem(CLAVE_ORDEN, JSON.stringify(ordenGuardado.value))
  }

  // Filtros que reducen la lista (para el contador «Filtros (n)» y los chips)
  const notaFiltrada = computed(() => nota.value[0]! > 0 || nota.value[1]! < 100)
  const activos = computed(() => [exterior.value, cochera.value, cambios.value, notaFiltrada.value].filter(Boolean).length)
  function limpia() {
    pon({ tipo: null, coste: null, exterior: null, cochera: null, cambios: null, nota: null, q: null })
  }

  return { vista, tipo, coste, exterior, cochera, cambios, duplicados, busca, nota, notaFiltrada, orden, sentido, ordena, activos, limpia }
}
