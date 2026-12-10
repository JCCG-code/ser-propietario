// Filtros de la lista de viviendas, guardados en la URL (/?vista=me-interesan&nota=80-100…): sobreviven a recargas,
// se pueden guardar como enlace y funcionan con atrás/adelante. Los valores por defecto no se escriben en la URL.
// No confundir con los filtros de búsqueda (Ajustes), que deciden qué viviendas se guardan al escanear.

export type Vista = 'todas' | 'me-interesan' | 'analizadas' | 'descartadas' | 'barrios'
export type TipoLista = 'todas' | 'piso' | 'casa'
export type CosteLista = 'todo' | 'ok' | 'justo' | 'aval' // coste con todo frente al presupuesto del usuario
export type HabLista = 'todas' | '3' | '4' // mínimo de dormitorios (el de 2 ya lo pone Ajustes)
export type EstadoLista = 'todos' | 'nueva' | 'reformado' | 'buena' | 'reformar'
export type OrdenLista = 'nota' | 'zona' | 'precio' | 'coste' | 'eurm2' | 'm2' | 'hab' | 'nuevas'
// Orden de los barrios en la vista «Por barrios» (dentro de cada barrio, las viviendas siguen el orden de la lista)
export type OrdenBarrios = 'zona' | 'mejor' | 'cuantas' | 'coste' | 'nombre'

const DIR: Record<OrdenLista, 'asc' | 'desc'> = { nota: 'desc', zona: 'desc', precio: 'asc', coste: 'asc', eurm2: 'asc', m2: 'desc', hab: 'desc', nuevas: 'desc' }
const DIR_BARRIOS: Record<OrdenBarrios, 'asc' | 'desc'> = { zona: 'desc', mejor: 'desc', cuantas: 'desc', coste: 'asc', nombre: 'asc' }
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

  const vista = texto<Vista>('vista', 'todas', ['todas', 'me-interesan', 'analizadas', 'descartadas', 'barrios'])
  const tipo = texto<TipoLista>('tipo', 'todas', ['todas', 'piso', 'casa'])
  const exterior = bandera('exterior')
  const cochera = bandera('cochera')
  const cambios = bandera('cambios')
  const duplicados = bandera('repetidas')
  const revisarExterior = bandera('revisar-exterior') // casas cuyo anuncio no dice si tienen patio/terraza
  const coste = texto<CosteLista>('coste', 'todo', ['todo', 'ok', 'justo', 'aval'])
  const hab = texto<HabLista>('hab', 'todas', ['todas', '3', '4'])
  const estado = texto<EstadoLista>('estado', 'todos', ['todos', 'nueva', 'reformado', 'buena', 'reformar'])
  // Superficie mínima en m² (0 = cualquiera)
  const m2 = computed<number>({
    get: () => {
      const n = Number(q('m2'))
      return Number.isFinite(n) && n > 0 ? n : 0
    },
    set: v => pon({ m2: v > 0 ? String(v) : null })
  })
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

  // Orden de los barrios (vista «Por barrios»): en la URL como ?barrios=nombre&sbarrios=desc
  const ordenBarrios = computed<OrdenBarrios>(() => {
    const v = q('barrios') as OrdenBarrios | null
    return v && v in DIR_BARRIOS ? v : 'zona'
  })
  const sentidoBarrios = computed<'asc' | 'desc'>(() => {
    const v = q('sbarrios')
    return v === 'asc' || v === 'desc' ? v : DIR_BARRIOS[ordenBarrios.value]
  })
  function ordenaBarrios(o: OrdenBarrios, s: 'asc' | 'desc' = DIR_BARRIOS[o]) {
    pon({ barrios: o === 'zona' ? null : o, sbarrios: s === DIR_BARRIOS[o] ? null : s })
  }

  // Filtros que reducen la lista (para el contador «Filtros (n)» y los chips)
  const notaFiltrada = computed(() => nota.value[0]! > 0 || nota.value[1]! < 100)
  const activos = computed(() => [exterior.value, cochera.value, cambios.value, notaFiltrada.value, revisarExterior.value, coste.value !== 'todo', hab.value !== 'todas', m2.value > 0, estado.value !== 'todos'].filter(Boolean).length)
  function limpia() {
    pon({ 'tipo': null, 'coste': null, 'exterior': null, 'cochera': null, 'cambios': null, 'nota': null, 'q': null, 'revisar-exterior': null, 'hab': null, 'm2': null, 'estado': null })
  }

  return { vista, tipo, coste, exterior, cochera, cambios, duplicados, revisarExterior, hab, m2, estado, busca, nota, notaFiltrada, orden, sentido, ordena, ordenBarrios, sentidoBarrios, ordenaBarrios, activos, limpia }
}
