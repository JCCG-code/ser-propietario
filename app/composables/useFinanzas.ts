// Datos de Finanzas del usuario (privados) para las viviendas: ¿te la financian? (ficha) y la cuota (tarjeta).
// La misma clave que la página /finanzas, que la refresca al guardar.
export function useFinanzas() {
  const { data } = useFetch<DatosFinanzas>('/api/finanzas', { key: 'finanzas' })
  const datos = computed(() => (data.value ? limpiaFinanzas(data.value) : null))
  // Sin ingresos ni ahorros aún no hay nada que calcular
  const empezado = computed(() => !!datos.value && datos.value.titulares.some(t => t.ahorros > 0 || t.ingresos.some(i => i.importe > 0)))

  /** Lo que cuenta de la vivienda para financiarla. Reforma: la del análisis a fondo (punto medio) o la estimada. */
  function compraDe(v: ViviendaValorada): CompraVivienda | null {
    const p = v.principal
    if (!p.precio) return null
    const r = v.analisis?.reforma
    return {
      precio: p.precio,
      obraNueva: p.obra_nueva,
      masIva: p.precio_mas_iva,
      garaje: v.garajePrecio ?? 0,
      reforma: r ? Math.round((r.total_min + r.total_max) / 2) : p.coste.reforma_estimada ?? 0
    }
  }

  /** Hoy, sin proyección (rápido: para cada tarjeta). */
  function hoy(v: ViviendaValorada) {
    const c = compraDe(v)
    return c && datos.value && empezado.value ? financiaVivienda(datos.value, c, new Date(), 0) : null
  }

  return { datos, empezado, compraDe, hoy }
}
