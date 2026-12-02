// Extractor de fotocasa. Requiere comun.js. Ejecutar en una pestaña de www.fotocasa.es.
// Uso: await __fotocasa(RUTA, QUERY, desde, hasta) — RUTA sin "/N", p. ej. '/es/comprar/viviendas/cordoba-capital/todas-las-zonas/l'
window.__fotocasa = async (ruta, query, desde = 1, hasta = 999, pausa = 2500) => {
  const S = window.__scan; S.fuente = 'fotocasa'
  for (let p = desde; p <= hasta; p++) {
    const url = (p === 1 ? ruta : ruta + '/' + p) + (query ? '?' + query : '')
    let h
    try { h = await (await fetch(url, { credentials: 'include' })).text() } catch (e) { S.errores.push(p + ': ' + e); break }
    const d = new DOMParser().parseFromString(h, 'text/html')
    const s = d.getElementById('__initial_props__')
    if (!s) { S.errores.push(p + ': sin datos'); break }
    const res = JSON.parse(s.textContent).initialSearch?.result
    if (!S.total) S.total = res?.count ?? null
    const rs = res?.realEstates || []
    if (!rs.length) break
    // fotocasa repite la última página si te pasas: parar si no hay ids nuevos
    if (rs.every(r => S.items.some(x => x.id === String(r.id)))) break
    for (const r of rs) {
      const f = Object.fromEntries((r.features || []).map(x => [x.key, x.value]))
      const desc = r.description || ''
      const marcas = window.__marcas(desc)
      if (r.isBareOwnership) marcas.push('nuda_propiedad')
      if (r.isOccupied) marcas.push('ocupada')
      if (r.isAuctioned) marcas.push('subasta')
      if (r.isRentedWithTenants) marcas.push('alquilada')
      for (const [k, m] of Object.entries({ terrace: '+terraza', balcony: '+balcon', yard: '+patio', private_garden: '+jardin', parking: '+garaje', storage_room: '+trastero', swimming_pool: '+piscina' })) if (f[k]) marcas.push(m)
      S.items.push({
        id: String(r.id),
        url: r.detail?.['es-ES'] || null,
        tipo: r.buildingSubtype || r.buildingType,
        zona: (r.address?.neighborhood || r.location || '').trim(),
        distrito: r.address?.district || null,
        calle: r.address?.street || null,
        lat: r.coordinates?.latitude ?? null,
        lon: r.coordinates?.longitude ?? null,
        precio: r.rawPrice ?? window.__num(r.price),
        m2: f.surface ?? null,
        hab: f.rooms ?? null,
        banos: f.bathrooms ?? null,
        planta_cod: f.floor ?? null,
        ascensor: f.elevator ? 1 : null,
        garaje: f.parking ? 'incluido' : null,
        // Códigos de fotocasa. Verificados: conservación 2 Muy bien, 3 Bien, 4 A reformar, 8 Reformado; antigüedad 7 = 50–70 años.
        // Resto de antigüedad por secuencia [E]: 1 <1, 2 1–5, 3 5–10, 4 10–20, 5 20–30, 6 30–50, 8 70–100, 9 >100 años.
        antiguedad_cod: f.antiquity ?? null,
        conservacion_cod: f.conservationStatus ?? null,
        obra_nueva: r.isNewConstruction ? 1 : 0,
        img: (r.multimedia?.find(m => m.type === 'image')?.src || '').replace(/^https:\/\/static\.fotocasa\.es\/images\/ads\//, '').replace(/\?.*/, '') || null,
        marcas: [...new Set(marcas)]
      })
    }
    S.paginas = p
    if (S.total && S.items.length >= S.total) break
    await window.__espera(pausa + Math.random() * 1500)
  }
  return { paginas: S.paginas, items: S.items.length, total: S.total, errores: S.errores }
}
