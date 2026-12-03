import { describe, expect, it } from 'vitest'
import { barrioPorCoordenadas, barrioPorZona, categoria, costeCompra, normaliza } from '../server/utils/normaliza'

describe('normaliza (reglas de Córdoba, comunes a todos los usuarios)', () => {
  it('ITP 3,5 % hasta 150.000 € y 7 % por encima, más 2.000 € de gastos', () => {
    expect(costeCompra(150000, false, null)).toEqual({ compra: 157250, impuestos: 'ITP 3,5 %' })
    expect(costeCompra(200000, false, null)).toEqual({ compra: 216000, impuestos: 'ITP 7,0 %' })
  })

  it('obra nueva: IVA 10 % + AJD', () => {
    expect(costeCompra(200000, true, true).impuestos).toBe('IVA 10 % + AJD')
    expect(costeCompra(200000, true, true).compra).toBe(Math.round(200000 * 1.1 + 200000 * 0.012 + 2000))
  })

  it('tipo de vivienda', () => {
    expect(categoria('Chalet adosado')).toBe('casa')
    expect(categoria('Plaza de garaje')).toBe('otro')
    expect(categoria('Piso')).toBe('piso')
  })

  it('barrio por coordenadas (polígonos de OSM) y por texto de zona', () => {
    expect(barrioPorCoordenadas(37.8816, -4.7936).barrio).toBe('Ciudad Jardín')
    expect(barrioPorCoordenadas(null, null).barrio).toBeNull()
    expect(barrioPorZona('Ciudad Jardín').barrio).toBe('Ciudad Jardín')
    expect(barrioPorZona('zona que no existe').posibles).toEqual([])
  })

  it('arma la fila del anuncio con clave fuente:id, alarmas y reforma orientativa', () => {
    const f = normaliza('fotocasa', { id: '123', url: 'https://x', tipo: 'Piso', zona: 'Ciudad Jardín', precio: 100000, m2: 80, conservacion_cod: 4, marcas: ['ocupada', '+terraza'] })
    expect(f.clave).toBe('fotocasa:123')
    expect(f.alarmas).toEqual(['ocupada'])
    expect(f.conservacion).toBe('reformar')
    expect(f.reformaEstimada).toBe(650 * 80)
    expect(f.compra).toBe(Math.round(100000 * 1.035 + 2000))
  })
})

describe('limpiaPagina (privacidad de las páginas de prueba)', async () => {
  const { limpiaPagina } = await import('../server/utils/limpiaPagina')
  it('quita email, nombre y campos de contacto del usuario sin romper el JSON de la página', () => {
    const r = limpiaPagina(String.raw`<html username="Ana Pérez"><input name="contact-name" value="Ana Pérez"> ana@gmail.com <script>{"t":"a\ninfo@x.es","userName":"Ana"}</script> <b>var u = { userName: "Ana P", email: 'x' }</b>`)
    expect(r).not.toContain('Ana')
    expect(r).not.toContain('ana@gmail.com')
    expect(JSON.parse(r.match(/<script>(.*)<\/script>/)![1]!).t).toBe('a\ninfo@x.es')
  })
})

describe('títulos legibles (fotocasa da el tipo en inglés)', async () => {
  const { tituloLegible, tipoLegible } = await import('../shared/utils/titulos')
  it('traduce tipo y título, y usa el barrio de la app', () => {
    expect(tipoLegible('House_Chalet')).toBe('Casa o chalet')
    expect(tituloLegible({ titulo: 'Flat en Poniente-Norte - Miralbaida - Parque Azahara', tipo: 'Flat', barrio: 'Parque Azahara' })).toBe('Piso en Parque Azahara')
    expect(tituloLegible({ titulo: 'Piso en calle Mayor, Centro', tipo: 'Piso', barrio: 'Centro' })).toBe('Piso en calle Mayor, Centro')
    expect(tituloLegible({ titulo: null, tipo: 'Flat', barrio: 'Centro' })).toBe('Piso en Centro')
  })
})
