// Extractor de idealista. Requiere comun.js. Ejecutar en una pestaña de www.idealista.com.
// Uso: await __idealista(BASE, desde, hasta)  — BASE = ruta de búsqueda sin "pagina-N.htm".
window.__idealista = async (base, desde = 1, hasta = 999, pausa = 2500) => {
  const S = window.__scan; S.fuente = 'idealista'
  for (let p = desde; p <= hasta; p++) {
    const url = p === 1 ? base : base + 'pagina-' + p + '.htm'
    let h
    try { h = await (await fetch(url, { credentials: 'include' })).text() } catch (e) { S.errores.push(p + ': ' + e); break }
    const d = new DOMParser().parseFromString(h, 'text/html')
    if (!S.total) S.total = window.__num(d.querySelector('h1')?.textContent)
    const arts = [...d.querySelectorAll('article.item[data-element-id]')]
    if (!arts.length) { if (/captcha|datadome|geo\.captcha/i.test(h)) S.errores.push(p + ': captcha'); break }
    // idealista redirige a la última página si te pasas: parar si se repite el primer id
    if (S.items.some(x => x.id === arts[0].dataset.elementId)) break
    for (const a of arts) {
      const tx = s => a.querySelector(s)?.textContent.replace(/\s+/g, ' ').trim() || ''
      const titulo = tx('a.item-link')
      const det = [...a.querySelectorAll('.item-detail')].map(x => x.textContent.replace(/\s+/g, ' ').trim())
      const planta = det.find(x => /planta|bajo|entreplanta|sótano/i.test(x)) || ''
      const desc = tx('.item-description') + ' ' + tx('.item-parking') + ' ' + titulo
      const m = titulo.match(/^(.+?) en (.+), Córdoba$/)
      const partes = (m?.[2] || '').split(', ')
      S.items.push({
        id: a.dataset.elementId,
        tipo: m?.[1] || titulo.split(' en ')[0],
        zona: partes[partes.length - 1],
        calle: partes.length > 1 ? partes.slice(0, -1).join(', ') : null,
        precio: window.__num(tx('.item-price')),
        m2: window.__num(det.find(x => /m²/.test(x))),
        hab: window.__num(det.find(x => /hab/.test(x))),
        planta: planta || null,
        exterior: /exterior/i.test(planta) ? 1 : /interior/i.test(planta) ? 0 : null,
        ascensor: /con ascensor/i.test(planta) ? 1 : /sin ascensor/i.test(planta) ? 0 : null,
        garaje: /garaje incluido/i.test(desc) ? 'incluido' : /garaje opc/i.test(desc) ? 'opcional' : null,
        img: (a.querySelector('.item-gallery img, img')?.getAttribute('src') || '').replace(/^https:\/\/img\d?\.idealista\.com\//, '') || null,
        marcas: window.__marcas(desc)
      })
    }
    S.paginas = p
    if (S.total && S.items.length >= S.total) break
    await window.__espera(pausa + Math.random() * 1500)
  }
  return { paginas: S.paginas, items: S.items.length, total: S.total, errores: S.errores }
}
