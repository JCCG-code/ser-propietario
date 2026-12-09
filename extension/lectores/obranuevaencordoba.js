// Lector de obranuevaencordoba.es (WordPress). Formato común: ver idealista.js y extension/README.md.
// No tiene listado paginado: la página 1 lee el sitemap de promociones y cada página siguiente, una ficha.
// Cada fila de la tabla de precios de la promoción es un anuncio (un piso concreto: «ESC1.PRIMERO B», con su plano),
// con id «<promoción>/<piso>». Si la ficha no tiene tabla, la promoción entera es un anuncio.
// La web también anuncia promociones de la costa: se marcan «fuera_de_cordoba».
globalThis.__lectores.obranuevaencordoba = {
  id: 'obranuevaencordoba',
  nombre: 'Obra nueva en Córdoba',
  origen: 'https://obranuevaencordoba.es',

  inicio() {
    return `${this.origen}/`
  },

  parseSitemap(xml) {
    return [...xml.matchAll(/<loc>([^<]+)<\/loc>/g)].map(m => m[1].trim()).filter(u => u.replace(/\/$/, '').split('/').length > 4)
  },

  parseFicha(html, url) {
    const C = globalThis.__comun
    const d = C.html(html)
    for (const s of d.querySelectorAll('script, style')) s.remove()
    const t = C.texto(d.body)
    const ini = t.indexOf('Descripción')
    const fins = [t.indexOf('Precios y planos', ini), t.indexOf('Buscar Promociones', ini)].filter(i => i > 0)
    const fin = fins.length ? Math.min(...fins) : ini + 4000
    const cuerpo = ini >= 0 ? t.slice(ini, fin) : ''
    const titulo = (d.querySelector('title')?.textContent || '').split('|')[0].split(' - Obra Nueva')[0].trim()
    const euros = (s) => {
      const x = String(s ?? '').replace(/\D/g, '')
      return x ? Number(x) : null
    }
    const m2 = (s) => {
      s = String(s ?? '').trim()
      if (!/^[\d.,]+$/.test(s)) return null
      return s.includes(',') ? Number(s.replace(/\./g, '').replace(',', '.')) : Number(s)
    }

    // Tablas de precios (tablepress). Las columnas cambian entre promociones: se localizan por la cabecera.
    const unidades = []
    for (const tabla of d.querySelectorAll('table.tablepress, table[class*="tablepress"]')) {
      const trs = [...tabla.querySelectorAll('tr')]
      const filas = trs.map(tr => [...tr.querySelectorAll('td, th')].map(c => C.texto(c)))
      if (!filas.length) continue
      const cab = filas[0].map(h => h.toLowerCase())
      const col = (...ws) => {
        const i = cab.findIndex(h => ws.some(w => h.includes(w)))
        return i < 0 ? null : i
      }
      const ih = col('dormit', 'habitac')
      const ib = col('baño')
      const im = col('construida')
      const ip = col('precio')
      const ig = col('garaje', 'aparcamiento')
      if (ih == null || ip == null) continue
      for (const [k, c] of filas.entries()) {
        if (k === 0 || c.length <= Math.max(ih, ip) || !/^\d+$/.test(c[ih])) continue
        const plano = [...trs[k].querySelectorAll('a[href]')].find(a => /plano/i.test(a.textContent) || /\.(pdf|jpe?g|png|webp)$/i.test(a.getAttribute('href')))
        unidades.push({
          // La web a veces pega la URL dos veces seguidas («https://…jpghttps://…jpg»): quedarse con la última.
          plano: plano?.getAttribute('href')?.match(/https?:\/\/(?:(?!https?:\/\/).)+$/)?.[0] || plano?.getAttribute('href') || null,
          nombre: c[0],
          hab: Number(c[ih]),
          banos: ib != null && /^\d+$/.test(c[ib] ?? '') ? Number(c[ib]) : null,
          m2: im != null ? m2(c[im]) : null,
          precio: euros(c[ip]),
          mas_iva: /IVA/.test(c[ip]),
          garaje: ig != null && c[ig] != null ? /^s/i.test(c[ig]) : null
        })
      }
    }
    // Etiqueta de cabecera: "Libre 186.000€ / + IVA" o "VPO 171.000€ / + IVA"
    const reg = t.match(/(Libre|VPO)\s+([\d.]+)\s*€\s*\/\s*(\+\s*IVA)?/)
    const pm = cuerpo.match(/[Pp]recios?\s+(?:desde|a partir de)\s*:?\s*([\d.]+)\s*(?:€|euros)\s*(\+\s*IVA)?/)
    const la = html.match(/(?:lat|latitude)["']?\s*[:=]\s*["']?(-?\d+\.\d+)/)
    const lo = html.match(/(?:lng|lon|longitude)["']?\s*[:=]\s*["']?(-?\d+\.\d+)/)
    const lat = la ? Number(la[1]) : null
    const lon = lo ? Number(lo[1]) : null
    const enCordoba = lat != null && lon != null && lat >= 37.78 && lat <= 38.0 && lon >= -4.98 && lon <= -4.6
    const ficha = t.slice(Math.max(0, ini - 400), fin)
    const marcas = [
      ...C.marcas(cuerpo).filter(k => !k.startsWith('+')),
      ...C.marcas(ficha).filter(k => k.startsWith('+') && k !== '+reformar' && k !== '+reformado')
    ]
    if (!enCordoba) marcas.push('fuera_de_cordoba')
    if (reg?.[1] === 'VPO' && !marcas.includes('vpo')) marcas.unshift('vpo')
    const garajeFicha = /garaje\s*:?\s*s[íi]\b|garaje\s+(y\s+trastero\s+)?(incluid|vinculad)/i.test(ficha)
    // Teléfono de la comercializadora (enlace tel: con un número de verdad)
    const tel = [...d.querySelectorAll('a[href^="tel:"]')].map(a => a.getAttribute('href').slice(4).replace(/[^\d+]/g, '')).find(n => n.replace(/\D/g, '').length >= 9) || null
    const img = d.querySelector('meta[property="og:image"]')?.getAttribute('content') || null
    const slug = url.replace(/\/$/, '').split('/').pop()
    const comun = {
      url,
      tipo: 'Obra nueva',
      regimen: reg?.[1] ?? null,
      lat,
      lon,
      obra_nueva: 1,
      img,
      imgs: img ? [img] : [],
      telefono: tel,
      promocion: titulo,
      marcas: [...new Set(marcas)]
    }
    if (!unidades.length) {
      // Sin tabla: la promoción entera, con el precio «desde» del texto
      return [{
        ...comun,
        id: slug,
        titulo,
        precio: pm ? euros(pm[1]) : null,
        precio_mas_iva: !!(pm && pm[2]),
        hab_opciones: null,
        garaje: garajeFicha ? 'incluido' : null
      }]
    }
    // Planta, del nombre del piso: «ESC1. 2º C» → «2ª planta», «BAJO A» → «Bajo»; «ESC1.PRIMERO B» → «1ª planta»
    const ORD = { primero: 1, segundo: 2, tercero: 3, cuarto: 4, quinto: 5, sexto: 6, septimo: 7, octavo: 8 }
    const plantaDe = (nombre) => {
      const s = nombre.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()
      if (/\bbajo\b/.test(s)) return 'Bajo'
      if (/atico/.test(s)) return 'Ático'
      const n = s.match(/(?:^|[\s.])(\d{1,2})\s*[ºª°o]/)?.[1] ?? ORD[s.match(/primero|segundo|tercero|cuarto|quinto|sexto|septimo|octavo/)?.[0]]
      return n ? `${n}ª planta` : null
    }
    // Ascensor: solo si la descripción lo dice (la lista de «Características» de la web es una plantilla y no sirve)
    const ascensor = /sin ascensor/i.test(cuerpo) ? 0 : /ascensor/i.test(cuerpo) ? 1 : null
    const pieza = s => s.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')
    return unidades.filter(u => u.precio).map(u => ({
      ...comun,
      id: `${slug}/${pieza(u.nombre)}`,
      titulo: `${titulo} · ${u.nombre}`,
      unidad: u.nombre,
      planta: plantaDe(u.nombre),
      ascensor,
      plano: u.plano,
      precio: u.precio,
      precio_mas_iva: u.mas_iva,
      hab: u.hab,
      m2: u.m2,
      banos: u.banos,
      garaje: u.garaje === true || (u.garaje == null && garajeFicha) ? 'incluido' : null
    }))
  },

  async pagina(n, _f, memo) {
    const C = globalThis.__comun
    if (n === 1) {
      const r = await C.descarga(`${this.origen}/opalestate_property-sitemap.xml`)
      if (r.status >= 400) return { error: `HTTP ${r.status} en el sitemap`, items: [] }
      const urls = this.parseSitemap(r.html)
      return { items: [], total: urls.length, totalPaginas: urls.length + 1, fin: !urls.length, memo: { urls } }
    }
    const urls = memo?.urls ?? []
    const url = urls[n - 2]
    if (!url) return { items: [], fin: true, memo }
    const r = await C.descarga(url)
    if (r.status >= 400) return { items: [], total: urls.length, totalPaginas: urls.length + 1, fin: n - 1 >= urls.length, memo, aviso: `HTTP ${r.status} en ${url}` }
    return { items: this.parseFicha(r.html, url), total: urls.length, totalPaginas: urls.length + 1, fin: n - 1 >= urls.length, memo }
  },

  // Un piso de la promoción: sigue vivo si su fila sigue en la tabla (con su precio); si la ficha sigue pero la fila no, se vendió
  parseAnuncio(html, { status, url, id }) {
    if (status === 404 || status === 410) return { estado: 'retirado', motivo: `HTTP ${status}` }
    const items = this.parseFicha(html, url)
    const it = items.find(x => x.id === id) ?? (items.length === 1 && !items[0].unidad ? items[0] : null)
    if (it?.precio) return { estado: 'vivo', precio: it.precio }
    if (/vendid[oa]s?\s+(todas|todo|100)|promoci[oó]n\s+(vendida|agotada|finalizada)/i.test(html)) return { estado: 'retirado', motivo: 'Promoción vendida o finalizada' }
    if (items.some(x => x.unidad)) return { estado: 'retirado', motivo: 'Ese piso ya no está en la tabla de la promoción' }
    return { estado: 'desconocido', motivo: 'La ficha no tiene precio' }
  },

  async anuncio(o) {
    const r = await globalThis.__comun.descarga(o.url)
    return this.parseAnuncio(r.html, { status: r.status, url: o.url, id: o.id })
  }
}
