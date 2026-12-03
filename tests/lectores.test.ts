// @vitest-environment jsdom
// Cada lector se prueba con páginas reales guardadas en extension/lectores/__fixtures__/ (ver extension/README.md).
// Si una web cambia su diseño, falla aquí y no a mitad de un escaneo. Para actualizar una página guardada:
// en la app (con la extensión instalada) → consola → fixture('<web>', '<nombre>', '<url>').
import { existsSync, readFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { beforeAll, describe, expect, it } from 'vitest'

const DIR = resolve(__dirname, '../extension/lectores/__fixtures__')
const pagina = (n: string) => readFileSync(resolve(DIR, `${n}.html`), 'utf-8')
const meta = (n: string) => JSON.parse(readFileSync(resolve(DIR, `${n}.json`), 'utf-8')) as { url: string, status: number, urlFinal: string }
const hay = (n: string) => existsSync(resolve(DIR, `${n}.html`))

type Lector = Record<string, (...a: unknown[]) => unknown>
let L: Record<string, Lector>

beforeAll(async () => {
  await import('../extension/lectores/comun.js')
  await import('../extension/lectores/idealista.js')
  await import('../extension/lectores/fotocasa.js')
  await import('../extension/lectores/obranuevaencordoba.js')
  L = (globalThis as unknown as { __lectores: Record<string, Lector> }).__lectores
})

interface Item { id: string, url: string, precio: number | null, m2: number | null, hab: number | null, img: string | null, marcas: string[] }

function compruebaItems(items: Item[]) {
  expect(items.length).toBeGreaterThan(0)
  for (const it of items) {
    expect(it.id).toBeTruthy()
    expect(it.url).toMatch(/^https:\/\//)
    expect(Array.isArray(it.marcas)).toBe(true)
  }
  // La mayoría tiene precio, superficie y dormitorios: si no, el lector se ha roto
  const conPrecio = items.filter(i => i.precio && i.precio > 10000).length
  expect(conPrecio / items.length).toBeGreaterThan(0.9)
  expect(items.filter(i => i.m2).length / items.length).toBeGreaterThan(0.8)
}

const anuncioId = (url: string) => url.match(/\/(\d+)\/?(?:d)?(?:[?#].*)?$/)?.[1] ?? url.replace(/\/$/, '').split('/').pop()!

describe.each(['idealista', 'fotocasa'])('%s', (web) => {
  it('lee el listado', () => {
    expect(hay(`${web}-listado`), `falta la página guardada ${web}-listado`).toBe(true)
    const r = L[web]!.parseListado!(pagina(`${web}-listado`)) as { items: Item[], total: number | null, captcha: boolean }
    expect(r.captcha).toBe(false)
    expect(r.total).toBeGreaterThan(0)
    compruebaItems(r.items)
  })

  it('reconoce un anuncio vivo y su precio', () => {
    expect(hay(`${web}-anuncio-vivo`), `falta la página guardada ${web}-anuncio-vivo`).toBe(true)
    const m = meta(`${web}-anuncio-vivo`)
    const r = L[web]!.parseAnuncio!(pagina(`${web}-anuncio-vivo`), { status: m.status, urlFinal: m.urlFinal, id: anuncioId(m.url) }) as { estado: string, precio: number }
    expect(r.estado).toBe('vivo')
    expect(r.precio).toBeGreaterThan(10000)
  })

  it.runIf(web === 'idealista')('lee de la ficha lo que el listado no trae: baños, cochera, extras y coordenadas', () => {
    const m = meta(`${web}-anuncio-vivo`)
    const r = L[web]!.parseAnuncio!(pagina(`${web}-anuncio-vivo`), { status: m.status, urlFinal: m.urlFinal, id: anuncioId(m.url) }) as { banos: number, garaje: string, marcas: string[], lat: number, lon: number }
    expect(r.banos).toBe(2)
    expect(r.garaje).toBe('no')
    expect(r.marcas).toContain('+terraza')
    // Centro del mapa de «Ubicación» (aproximada: idealista dibuja un círculo alrededor)
    expect(r.lat).toBeCloseTo(37.897381, 5)
    expect(r.lon).toBeCloseTo(-4.781523, 5)
  })

  it('reconoce un anuncio retirado', () => {
    expect(hay(`${web}-anuncio-retirado`), `falta la página guardada ${web}-anuncio-retirado`).toBe(true)
    const m = meta(`${web}-anuncio-retirado`)
    const r = L[web]!.parseAnuncio!(pagina(`${web}-anuncio-retirado`), { status: m.status, urlFinal: m.urlFinal, id: anuncioId(m.url) }) as { estado: string }
    expect(r.estado).toBe('retirado')
  })
})

describe('obranuevaencordoba', () => {
  it('lee el sitemap de promociones', () => {
    expect(hay('obranuevaencordoba-sitemap')).toBe(true)
    const urls = L.obranuevaencordoba!.parseSitemap!(pagina('obranuevaencordoba-sitemap')) as string[]
    expect(urls.length).toBeGreaterThan(0)
    for (const u of urls) expect(u).toMatch(/^https:\/\/obranuevaencordoba\.es\//)
  })

  it('parte la promoción en un anuncio por piso, con su plano y el teléfono', () => {
    expect(hay('obranuevaencordoba-ficha')).toBe(true)
    const m = meta('obranuevaencordoba-ficha')
    const pisos = L.obranuevaencordoba!.parseFicha!(pagina('obranuevaencordoba-ficha'), m.url) as (Item & { obra_nueva: number, unidad: string, plano: string | null, promocion: string, telefono: string | null })[]
    expect(pisos.length).toBeGreaterThan(1)
    expect(new Set(pisos.map(p => p.id)).size).toBe(pisos.length)
    for (const p of pisos) {
      expect(p.id).toMatch(/^[a-z0-9-]+\/[a-z0-9-]+$/)
      expect(p.obra_nueva).toBe(1)
      expect(p.precio).toBeGreaterThan(10000)
      expect(p.unidad).toBeTruthy()
      expect(p.promocion).toBeTruthy()
    }
    expect(pisos.filter(p => p.plano).length / pisos.length).toBeGreaterThan(0.8)
    // Planta, del nombre del piso («ESC1.PRIMERO B» → 1ª planta, «ESC5.ATICO C» → Ático)
    const planta = (u: string) => (pisos.find(p => p.unidad === u) as { planta?: string } | undefined)?.planta
    expect(planta('ESC1.PRIMERO B')).toBe('1ª planta')
    expect(planta('ESC2.SEGUNDO A')).toBe('2ª planta')
    expect(planta('ESC5.ATICO C')).toBe('Ático')
    expect(pisos[0]!.telefono).toMatch(/^\+?\d{9,}$/)
    // Revisar: el piso sigue vivo mientras su fila esté en la tabla
    const r = L.obranuevaencordoba!.parseAnuncio!(pagina('obranuevaencordoba-ficha'), { status: 200, url: m.url, id: pisos[0]!.id }) as { estado: string, precio: number }
    expect(r).toMatchObject({ estado: 'vivo', precio: pisos[0]!.precio })
    const x = L.obranuevaencordoba!.parseAnuncio!(pagina('obranuevaencordoba-ficha'), { status: 200, url: m.url, id: 'otra/piso-que-no-existe' }) as { estado: string }
    expect(x.estado).toBe('retirado')
  })
})
