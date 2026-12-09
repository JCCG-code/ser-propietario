import { describe, expect, it } from 'vitest'
import { barrioPorCoordenadas, barrioPorZona, categoria, normaliza } from '../server/utils/normaliza'
import { costeCompra, edad, esJoven } from '../shared/utils/coste'

describe('normaliza (reglas de Córdoba, comunes a todos los usuarios)', () => {
  it('ITP (Ley 5/2021 Andalucía): 6 % hasta 150.000 € (3,5 % menores de 35) y 7 % por encima, más 2.000 € de gastos', () => {
    expect(costeCompra(150000, false, null)).toEqual({ compra: 161000, impuestos: 'ITP 6,0 %' })
    expect(costeCompra(150000, false, null, true)).toEqual({ compra: 157250, impuestos: 'ITP 3,5 %' })
    expect(costeCompra(200000, false, null)).toEqual({ compra: 216000, impuestos: 'ITP 7,0 %' })
    expect(costeCompra(200000, false, null, true)).toEqual({ compra: 216000, impuestos: 'ITP 7,0 %' }) // por encima, igual para todos
  })

  it('obra nueva: IVA 10 % + AJD 1,2 % (1 % hasta 150.000 €; 0,3 % menores de 35)', () => {
    expect(costeCompra(200000, true, true)).toEqual({ compra: Math.round(200000 * 1.1 + 200000 * 0.012 + 2000), impuestos: 'IVA 10 % + AJD 1,2 %' })
    expect(costeCompra(120000, true, true).compra).toBe(Math.round(120000 * 1.1 + 120000 * 0.01 + 2000))
    expect(costeCompra(120000, true, true, true).compra).toBe(Math.round(120000 * 1.1 + 120000 * 0.003 + 2000))
  })

  it('edad y tipo reducido de jóvenes (menor de 35 el día de la compra)', () => {
    expect(edad('1998-06-15', new Date(2026, 5, 14))).toBe(27)
    expect(edad('1998-06-15', new Date(2026, 5, 15))).toBe(28)
    expect(esJoven('1991-12-10', new Date(2026, 11, 9))).toBe(true) // 34 años
    expect(esJoven('1991-12-09', new Date(2026, 11, 9))).toBe(false) // cumple 35 ese día
    expect(esJoven(null)).toBe(false)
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
    expect(f.compra).toBe(Math.round(100000 * 1.06 + 2000)) // coste general (sin tipo reducido); el de cada usuario lo calcula valora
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
