import { describe, expect, it, vi } from 'vitest'

// escaneos.ts usa utilidades que Nitro importa solo; para las funciones puras basta con no tocarlas
vi.stubGlobal('useDb', () => {
  throw new Error('sin base de datos en este test')
})
const { distanciaHuella, fotosIguales, metros } = await import('../server/utils/escaneos')

describe('fotos iguales (huellas dHash)', () => {
  it('cuenta los bits distintos entre dos huellas', () => {
    expect(distanciaHuella('ffffffffffffffff', 'ffffffffffffffff')).toBe(0)
    expect(distanciaHuella('0000000000000000', '000000000000000f')).toBe(4)
    expect(distanciaHuella('0000000000000000', 'ffffffffffffffff')).toBe(64)
  })
  it('dos anuncios comparten una foto si alguna huella está a ≤ 6 bits', () => {
    const a = ['00000000000000ff', 'aaaaaaaaaaaaaaaa']
    expect(fotosIguales(a, ['00000000000000fe', '1234567812345678'])).toBe(1)
    expect(fotosIguales(a, ['aaaaaaaaaaaaaaab', '00000000000000f0'])).toBe(2)
    expect(fotosIguales(a, ['5555555555555555'])).toBe(0)
  })
})

describe('distancia entre anuncios', () => {
  it('los dos anuncios de fotocasa del mismo piso (169.900 €) están a unos 200 m', () => {
    const d = metros({ lat: 37.885936616136334, lon: -4.818313656125361 }, { lat: 37.88524416333678, lon: -4.816025726333712 })
    expect(d).toBeGreaterThan(150)
    expect(d).toBeLessThan(300)
    expect(metros({ lat: null, lon: null }, { lat: 1, lon: 1 })).toBeNull()
  })
})
