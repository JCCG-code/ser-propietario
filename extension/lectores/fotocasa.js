// Lector de fotocasa (formato común: ver idealista.js y extension/README.md).
// El listado trae los datos en JSON dentro de <script id="__initial_props__">.
globalThis.__lectores.fotocasa = {
  id: 'fotocasa',
  nombre: 'fotocasa',
  origen: 'https://www.fotocasa.es',
  porPagina: 31,

  ruta: '/es/comprar/viviendas/cordoba-capital/todas-las-zonas/l',
  query(f) {
    // minBathrooms comprobado 2026-12-03 (1.557 → 1.006 con 2). La cochera no va en la URL: la filtra el servidor.
    return `maxPrice=${f.precio_max_portal}&minRooms=${f.hab_min}${f.m2_min ? `&minSurface=${f.m2_min}` : ''}${f.banos_min > 1 ? `&minBathrooms=${f.banos_min}` : ''}`
  },
  inicio(f) {
    return `${this.origen}${this.ruta}?${this.query(f)}`
  },

  propsDe(html) {
    const d = globalThis.__comun.html(html)
    const s = d.getElementById('__initial_props__')
    if (!s) return null
    try {
      return JSON.parse(s.textContent)
    } catch {
      return null
    }
  },

  item(r) {
    const C = globalThis.__comun
    const f = Object.fromEntries((r.features || []).map(x => [x.key, x.value]))
    const desc = r.description || ''
    const marcas = C.marcas(desc)
    if (r.isBareOwnership) marcas.push('nuda_propiedad')
    if (r.isOccupied) marcas.push('ocupada')
    if (r.isAuctioned) marcas.push('subasta')
    if (r.isRentedWithTenants) marcas.push('alquilada')
    for (const [k, m] of Object.entries({ terrace: '+terraza', balcony: '+balcon', yard: '+patio', private_garden: '+jardin', parking: '+garaje', storage_room: '+trastero', swimming_pool: '+piscina' })) if (f[k]) marcas.push(m)
    const det = r.detail?.['es-ES']
    const fotos = (r.multimedia || []).filter(m => m.type === 'image' && m.src).slice(0, 5).map(m => `${m.src.replace(/\?.*/, '')}?rule=web_412x257`)
    const img = fotos[0]
    return {
      id: String(r.id),
      url: det ? (det.startsWith('/') ? this.origen + det : det) : null,
      tipo: r.buildingSubtype || r.buildingType || null,
      zona: (r.address?.neighborhood || r.location || '').trim() || null,
      calle: r.address?.street || null,
      lat: r.coordinates?.latitude ?? null,
      lon: r.coordinates?.longitude ?? null,
      precio: r.rawPrice ?? C.num(r.price),
      m2: f.surface ?? null,
      hab: f.rooms ?? null,
      banos: f.bathrooms ?? null,
      ascensor: f.elevator ? 1 : null,
      garaje: f.parking ? 'incluido' : null,
      // Códigos de fotocasa. Verificados: conservación 2 Muy bien, 3 Bien, 4 A reformar, 8 Reformado; antigüedad 7 = 50–70 años.
      // Resto de antigüedad por secuencia [E]: 1 <1, 2 1–5, 3 5–10, 4 10–20, 5 20–30, 6 30–50, 8 70–100, 9 >100 años.
      antiguedad_cod: f.antiquity ?? null,
      conservacion_cod: f.conservationStatus ?? null,
      obra_nueva: r.isNewConstruction ? 1 : 0,
      img: img ?? null,
      imgs: fotos,
      // fotocasa no da el teléfono: lo muestra al pulsar «Ver teléfono» (número de seguimiento, cuenta como contacto)
      telefono: null,
      anunciante: r.clientAlias || null,
      // Obra nueva: fotocasa anuncia el piso concreto e indica a qué promoción pertenece
      promocion: r.promotionTitle || null,
      marcas: [...new Set(marcas)] // el texto se lee solo para buscar marcas; no se guarda (basta el enlace)
    }
  },

  parseListado(html) {
    const props = this.propsDe(html)
    const res = props?.initialSearch?.result
    if (!res) return { items: [], total: null, captcha: globalThis.__comun.esCaptcha(html), sinDatos: true }
    return { items: (res.realEstates || []).map(r => this.item(r)), total: res.count ?? null, captcha: false }
  },

  async pagina(n, f, memo) {
    const C = globalThis.__comun
    const vistos = new Set(memo?.vistos ?? [])
    const r = await C.descarga(`${this.origen}${this.ruta}${n > 1 ? `/${n}` : ''}?${this.query(f)}`)
    const p = this.parseListado(r.html)
    if (p.captcha) return { captcha: true, items: [] }
    if (p.sinDatos) return { error: `Página ${n} sin datos (¿ha cambiado fotocasa?)`, items: [] }
    // fotocasa repite la última página si te pasas: parar si no hay anuncios nuevos
    const nuevos = p.items.filter(it => !vistos.has(it.id))
    if (!nuevos.length) return { items: [], total: p.total, fin: true, memo }
    for (const it of nuevos) vistos.add(it.id)
    const totalPaginas = p.total ? Math.ceil(p.total / this.porPagina) : null
    return { items: nuevos, total: p.total, totalPaginas, fin: (p.total && vistos.size >= p.total) || (totalPaginas && n >= totalPaginas), memo: { vistos: [...vistos] } }
  },

  parseAnuncio(html, { status, urlFinal, id }) {
    const C = globalThis.__comun
    if (status === 404 || status === 410) return { estado: 'retirado', motivo: `HTTP ${status}` }
    const d = C.html(html)
    const cuerpo = C.texto(d.querySelector('main') ?? d.body)
    if (/(anuncio|inmueble)[^.]{0,60}(ya no est[aá]|no est[aá] (disponible|publicado|activo)|(ha sido|fue) (dado de baja|eliminado|retirado|desactivado)|no existe)/i.test(cuerpo)) {
      return { estado: 'retirado', motivo: 'La web dice que el anuncio ya no está' }
    }
    if (urlFinal && id && !urlFinal.includes(`/${id}`)) return { estado: 'retirado', motivo: 'El anuncio redirige a otra página' }
    const props = this.propsDe(html)
    // Ficha (2026-12): __initial_props__.realEstateAdDetailEntityV2.price.amount
    const re = props?.realEstate ?? props?.initialRealEstate ?? props?.detail?.realEstate
    let precio = props?.realEstateAdDetailEntityV2?.price?.amount ?? re?.rawPrice ?? re?.price?.amount ?? null
    if (precio == null) {
      const m = html.match(new RegExp(`"id"\\s*:\\s*"?${id}"?[\\s\\S]{0,3000}?"rawPrice"\\s*:\\s*(\\d+)`)) || html.match(/"rawPrice"\s*:\s*(\d+)/)
      precio = m ? Number(m[1]) : null
    }
    if (typeof precio === 'string') precio = C.num(precio)
    if (precio) return { estado: 'vivo', precio }
    if (C.esCaptcha(html)) return { estado: 'desconocido', captcha: true, motivo: 'captcha' }
    return { estado: 'desconocido', motivo: 'Página no reconocida' }
  },

  async anuncio(o) {
    const r = await globalThis.__comun.descarga(o.url)
    return this.parseAnuncio(r.html, { status: r.status, urlFinal: r.urlFinal, id: o.id })
  }
}
