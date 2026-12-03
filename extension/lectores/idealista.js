// Lector de idealista. Formato común de todos los lectores (ver extension/README.md):
//   inicio(filtros)              URL donde abrir la pestaña
//   pagina(n, filtros, memo)     lee la página n del listado → { items, total, totalPaginas, fin, memo, captcha, error }
//   anuncio(objetivo)            abre un anuncio guardado → { estado: vivo|retirado|desconocido, precio, motivo, captcha }
//   parseListado / parseAnuncio  funciones puras (HTML → datos), probadas con páginas guardadas en __fixtures__
globalThis.__lectores.idealista = {
  id: 'idealista',
  nombre: 'idealista',
  origen: 'https://www.idealista.com',
  porPagina: 30,

  ruta(f) {
    const d = Math.min(4, Math.max(1, f.hab_min))
    const dorms = ['de-un-dormitorio', 'de-dos-dormitorios', 'de-tres-dormitorios', 'de-cuatro-cinco-habitaciones-o-mas'].slice(d - 1).join(',')
    // Superficie mínima: idealista admite cualquier cifra en la URL (comprobado 2026-12-03 con 75)
    const m2 = f.m2_min > 0 ? `metros-cuadrados-mas-de_${f.m2_min},` : ''
    // Baños mínimos y cochera (comprobado 2026-12-03: 1.303 → 820 con 2 baños, → 208 con garaje). El filtro «garaje»
    // de idealista incluye el opcional, así que no deja fuera nada que el servidor aceptaría.
    const b = Math.min(3, Math.max(1, f.banos_min ?? 1))
    const banos = b > 1 ? ',' + ['un-bano', 'dos-banos', 'tres-banos-o-mas'].slice(b - 1).join(',') : ''
    const garaje = f.garaje ? ',garaje' : ''
    return `/venta-viviendas/cordoba-cordoba/con-precio-hasta_${f.precio_max_portal},${m2}${dorms}${banos}${garaje}/`
  },
  inicio(f) {
    return this.origen + this.ruta(f)
  },

  parseListado(html) {
    const C = globalThis.__comun
    const d = C.html(html)
    const total = C.num(d.querySelector('h1')?.textContent)
    const items = []
    for (const a of d.querySelectorAll('article.item[data-element-id]')) {
      const tx = s => C.texto(a.querySelector(s))
      const titulo = tx('a.item-link')
      const det = [...a.querySelectorAll('.item-detail')].map(x => C.texto(x))
      const planta = det.find(x => /planta|bajo|entreplanta|sótano/i.test(x)) || ''
      const desc = `${tx('.item-description')} ${tx('.item-parking')} ${titulo}`
      const m = titulo.match(/^(.+?) en (.+), Córdoba$/)
      const partes = (m?.[2] || '').split(', ')
      const id = a.dataset.elementId
      // idealista solo trae la foto principal en el listado (la huella se calcula con ella)
      const img = a.querySelector('img[src*="image.master"], .item-gallery img, img')
      const foto = img?.getAttribute('src') || img?.getAttribute('data-src') || null
      items.push({
        id,
        url: `${this.origen}/inmueble/${id}/`,
        titulo,
        tipo: m?.[1] || titulo.split(' en ')[0] || null,
        zona: partes[partes.length - 1] || null,
        calle: partes.length > 1 ? partes.slice(0, -1).join(', ') : null,
        precio: C.num(tx('.item-price')),
        m2: C.num(det.find(x => /m²/.test(x))),
        hab: C.num(det.find(x => /hab/.test(x))),
        planta: planta || null,
        exterior: /exterior/i.test(planta) ? 1 : /interior/i.test(planta) ? 0 : null,
        ascensor: /con ascensor/i.test(planta) ? 1 : /sin ascensor/i.test(planta) ? 0 : null,
        garaje: /garaje incluido/i.test(desc) ? 'incluido' : /garaje opc/i.test(desc) ? 'opcional' : null,
        img: foto,
        imgs: foto ? [foto] : [],
        anunciante: a.querySelector('.logo-branding img, picture.logo-branding img')?.getAttribute('alt') || null,
        telefono: null, // idealista lo esconde tras «Ver teléfono» y cuenta como contacto con el anunciante: no se pide
        marcas: C.marcas(desc) // el texto se lee solo para buscar marcas; no se guarda (basta el enlace)
      })
    }
    return { items, total, captcha: !items.length && C.esCaptcha(html) }
  },

  async pagina(n, f, memo) {
    const C = globalThis.__comun
    const vistos = new Set(memo?.vistos ?? [])
    const url = this.origen + this.ruta(f) + (n > 1 ? `pagina-${n}.htm` : '')
    const r = await C.descarga(url)
    const p = this.parseListado(r.html)
    if (p.captcha) return { captcha: true, items: [] }
    if (r.status >= 400) return { error: `HTTP ${r.status} en la página ${n}`, items: [] }
    // idealista redirige a la última página si te pasas: parar si se repite el primer anuncio
    if (!p.items.length || vistos.has(p.items[0].id)) return { items: [], total: p.total, fin: true, memo }
    for (const it of p.items) vistos.add(it.id)
    const totalPaginas = p.total ? Math.ceil(p.total / this.porPagina) : null
    return { items: p.items, total: p.total, totalPaginas, fin: (p.total && vistos.size >= p.total) || (totalPaginas && n >= totalPaginas), memo: { vistos: [...vistos] } }
  },

  // Coordenadas de la ficha: el mapa estático de «Ubicación» lleva center=lat,lon. Con la dirección oculta, idealista
  // dibuja un círculo (path) de ~240 m alrededor de ese punto: es aproximada, pero basta para saber el barrio.
  coordenadas(html) {
    const m = html.match(/maps\/api\/staticmap\?[^"'\s]*?center=(-?\d+\.\d+)(?:%2C|,)(-?\d+\.\d+)/)
    if (!m) return {}
    const lat = Number(m[1])
    const lon = Number(m[2])
    // Fuera del entorno de Córdoba no se fía (sería el mapa de otra cosa)
    if (!(lat > 37.6 && lat < 38.1 && lon > -5.1 && lon < -4.5)) return {}
    return { lat, lon }
  },

  // Datos de la ficha que el listado no trae: baños y coordenadas (y cochera y extras, más fiables que las líneas de
  // descripción del listado).
  detalles(d, html) {
    const C = globalThis.__comun
    const coords = this.coordenadas(html)
    const caract = [...d.querySelectorAll('.details-property li, .details-property-feature-one li, .details-property-feature-two li')].map(li => C.texto(li))
    if (!caract.length) return coords
    const todo = caract.join(' · ')
    const banos = Number(todo.match(/(\d+)\s*baños?\b/i)?.[1]) || null
    const garaje = /plaza de garaje incluida/i.test(todo) ? 'incluido' : /plaza de garaje/i.test(todo) ? 'opcional' : 'no'
    const marcas = C.marcas(todo).filter(m => m.startsWith('+') && !['+reformar', '+reformado', '+garaje'].includes(m))
    return { banos, garaje, marcas, ...coords }
  },

  parseAnuncio(html, { status, urlFinal, id }) {
    const C = globalThis.__comun
    if (status === 404 || status === 410) return { estado: 'retirado', motivo: `HTTP ${status}` }
    const d = C.html(html)
    const precio = C.num(d.querySelector('.info-data-price, .price-features__container .txt-bold')?.textContent)
    const cuerpo = C.texto(d.querySelector('main') ?? d.body)
    if (/(anuncio|inmueble)[^.]{0,60}(ya no est[aá]|no est[aá] (disponible|publicado|activo)|(ha sido|fue) (dado de baja|eliminado|retirado|desactivado))/i.test(cuerpo)) {
      return { estado: 'retirado', motivo: 'La web dice que el anuncio ya no está' }
    }
    if (urlFinal && id && !urlFinal.includes(`/inmueble/${id}`)) return { estado: 'retirado', motivo: 'El anuncio redirige a otra página' }
    if (precio) return { estado: 'vivo', precio, ...this.detalles(d, html) }
    if (C.esCaptcha(html)) return { estado: 'desconocido', captcha: true, motivo: 'captcha' }
    return { estado: 'desconocido', motivo: 'Página no reconocida' }
  },

  async anuncio(o) {
    const r = await globalThis.__comun.descarga(o.url ?? `${this.origen}/inmueble/${o.id}/`)
    return this.parseAnuncio(r.html, { status: r.status, urlFinal: r.urlFinal, id: o.id })
  }
}
