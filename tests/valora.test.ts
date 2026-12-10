import { describe, expect, it } from 'vitest'
import ranking from '../data/processed/barrios/ranking.json'
import pesos from '../data/processed/barrios/pesos.json'
import type { Barrio, Pesos } from '../shared/utils/ranking'
import { costeCompra } from '../shared/utils/coste'
import { creaMotor, esAccesible, evalua, exteriorDe, puntua, tieneGaraje, valora, type Ajustes, type AnuncioApp } from '../shared/utils/valora'

const aj = (o: Partial<Ajustes> = {}): Ajustes => ({
  nombre: 'x',
  presupuesto: { ideal: 200000, objetivo: 220000, maximo: 240000 },
  reforma_tope_m2: 1200,
  webs: [],
  filtros: { precio_max_portal: 225000, hab_min: 2, tipo: 'ambos', m2_min: 0, banos_min: 1, exterior: false, ascensor_o_bajo: false, garaje: false, excluir_reformar: false },
  pesos: null,
  nacimiento: null,
  ...o
})

const anuncio = (o: Partial<AnuncioApp> = {}): AnuncioApp => ({
  clave: 'f:1', fuente: 'f', id: '1', url: null, img: null, titulo: 't', tipo: 'Piso', categoria: 'piso', obra_nueva: false, precio_mas_iva: null, regimen: null,
  zona_portal: null, calle: null, barrio: 'Ciudad Jardín', barrios_posibles: ['Ciudad Jardín'], barrio_metodo: null,
  precio: 180000, m2: 90, hab: 3, hab_opciones: null, banos: 2, planta: null, exterior: 1, ascensor: 1, garaje: null,
  estado: 'buena', marcas: [], alarmas: [], coste: { compra: 194600, impuestos: null, reforma_estimada: 7200, total: 201800 },
  estado_anuncio: 'activo', primera_vez: '', ultima_vez: '', retirado_desde: null, ultima_revision: null, dudas: 0, historial_precio: [], texto: null,
  ...o
})

describe('valora (para cada usuario)', () => {
  it('exterior = terraza, azotea, patio o jardín; ni balcón ni «exterior» del portal; casa sin mención → revisar', () => {
    expect(exteriorDe(anuncio({ marcas: ['+terraza'] }))).toBe('si')
    expect(exteriorDe(anuncio({ marcas: ['+balcon'], exterior: 1 }))).toBe('no')
    expect(exteriorDe(anuncio({ categoria: 'casa' }))).toBe('revisar')
    expect(exteriorDe(anuncio({ categoria: 'casa' }), false)).toBe('no')
    expect(exteriorDe(anuncio({ marcas: ['+patio'] }), false)).toBe('no') // manda lo que marca el usuario
    const conFiltro = aj({ filtros: { ...aj().filtros, exterior: true } })
    expect(evalua(anuncio({ marcas: ['+balcon'] }), conFiltro).triaje).toBe('descartada')
    expect(evalua(anuncio({ categoria: 'casa' }), conFiltro).triaje).toBe('candidata') // por revisar no descarta
  })

  it('accesible: ascensor, bajo o casa; obra nueva sin dato de ascensor cuenta como accesible (CTE)', () => {
    expect(esAccesible(anuncio({ ascensor: null }))).toBe(false)
    expect(esAccesible(anuncio({ ascensor: null, obra_nueva: true }))).toBe(true)
    expect(esAccesible(anuncio({ ascensor: 0, obra_nueva: true }))).toBe(false) // si la web dice que no, manda la web
    expect(esAccesible(anuncio({ ascensor: null, planta: 'Bajo' }))).toBe(true)
  })

  it('cochera: la que marca el usuario manda sobre la del anuncio; la opcional no cuenta', () => {
    expect(tieneGaraje(anuncio({ garaje: 'incluido' }))).toBe(true)
    expect(tieneGaraje(anuncio({ garaje: 'opcional' }))).toBe(false)
    expect(tieneGaraje(anuncio({ garaje: 'opcional' }), { garaje: true })).toBe(true)
    expect(tieneGaraje(anuncio({ garaje: 'incluido' }), { garaje: false })).toBe(false)
    expect(tieneGaraje(anuncio({ garaje: null }), { garajePrecio: 12000 })).toBe(true) // con precio aparte, la tiene
    const conFiltro = aj({ filtros: { ...aj().filtros, garaje: true } })
    expect(evalua(anuncio({ garaje: null }), conFiltro).triaje).toBe('descartada')
    expect(evalua(anuncio({ garaje: null }), conFiltro, { garaje: true }).triaje).toBe('candidata')
    const m = creaMotor(ranking as unknown as Barrio[], pesos as unknown as Pesos, aj().presupuesto)
    expect(puntua(anuncio({ garaje: null }), m, { garaje: true }).notaExtras).toBeGreaterThan(puntua(anuncio({ garaje: null }), m).notaExtras)
  })

  it('cochera aparte: su precio entra en la misma compra (mismos impuestos) y se suma al coste; sin precio, incluida', () => {
    const m = creaMotor(ranking as unknown as Barrio[], pesos as unknown as Pesos, aj().presupuesto)
    const a = anuncio({ precio: 180000, coste: { compra: costeCompra(180000, false, null).compra, impuestos: 'ITP 7,0 %', reforma_estimada: 7200, total: costeCompra(180000, false, null).compra + 7200 } })
    expect(valora(a, aj(), m).coste.total).toBe(a.coste.total)
    const con = valora(a, aj(), m, { garajePrecio: 15000 })
    expect(con.coste.cochera).toBe(Math.round(15000 * 1.07))
    expect(con.coste.total).toBe(a.coste.total! + con.coste.cochera!)
    // Cruzar los 150.000 € cambia el ITP de toda la compra (3,5 % → 7 %)
    const b = anuncio({ precio: 140000, coste: { compra: costeCompra(140000, false, null).compra, impuestos: 'ITP 3,5 %', reforma_estimada: 0, total: costeCompra(140000, false, null).compra } })
    expect(valora(b, aj(), m, { garajePrecio: 15000 }).coste.total).toBe(costeCompra(155000, false, null).compra)
    // Más caro con la cochera: puede salirse del presupuesto
    const justo = anuncio({ precio: 205000, coste: { compra: costeCompra(205000, false, null).compra, impuestos: 'ITP 7,0 %', reforma_estimada: 0, total: costeCompra(205000, false, null).compra } })
    expect(valora(justo, aj(), m).nivel).toBe('justo')
    expect(valora(justo, aj(), m, { garajePrecio: 20000 }).nivel).toBe('fuera')
  })

  it('el impuesto depende de la edad del comprador (perfil): menor de 35, ITP 3,5 % hasta 150.000 €', () => {
    const m = creaMotor(ranking as unknown as Barrio[], pesos as unknown as Pesos, aj().presupuesto)
    const a = anuncio({ precio: 140000, coste: { compra: 0, impuestos: null, reforma_estimada: 0, total: 0 } })
    expect(valora(a, aj(), m).coste).toMatchObject({ compra: Math.round(140000 * 1.06 + 2000), impuestos: 'ITP 6,0 %' }) // sin fecha: general
    const joven = aj({ nacimiento: `${new Date().getFullYear() - 28}-01-01` })
    expect(valora(a, joven, m).coste).toMatchObject({ compra: Math.round(140000 * 1.035 + 2000), impuestos: 'ITP 3,5 %' })
    const mayor = aj({ nacimiento: `${new Date().getFullYear() - 40}-01-01` })
    expect(valora(a, mayor, m).coste.impuestos).toBe('ITP 6,0 %')
  })

  it('lo que exiges en tus filtros (cochera, exterior) no suma nota: todas lo tienen', () => {
    const p = pesos as unknown as Pesos
    const exige = creaMotor(ranking as unknown as Barrio[], p, aj().presupuesto, { garaje: true, exterior: true })
    const con = puntua(anuncio({ garaje: 'incluido', marcas: ['+terraza'] }), exige)
    const sin = puntua(anuncio({ garaje: null, marcas: [] }), exige)
    expect(con.notaExtras).toBe(sin.notaExtras)
  })

  it('el presupuesto es del usuario: el mismo piso cabe o se sale según sus ajustes', () => {
    expect(evalua(anuncio(), aj()).nivel).toBe('ok')
    const corto = evalua(anuncio(), aj({ presupuesto: { ideal: 150000, objetivo: 170000, maximo: 190000 } }))
    expect(corto.deshabilitada).toBe(true)
    expect(corto.motivos.join()).toContain('190.000')
  })

  it('con aval: entre el máximo y el máximo con aval no se descarta (nivel «aval», nota de dinero 0)', () => {
    const P = { ideal: 150000, objetivo: 170000, maximo: 190000 }
    const conAval = evalua(anuncio(), aj({ presupuesto: { ...P, conAval: 210000 } }))
    expect([conAval.nivel, conAval.deshabilitada, conAval.triaje]).toEqual(['aval', false, 'candidata'])
    const corto = evalua(anuncio(), aj({ presupuesto: { ...P, conAval: 195000 } }))
    expect([corto.nivel, corto.deshabilitada]).toEqual(['fuera', true])
    expect(corto.motivos.join()).toContain('195.000')
    const m = creaMotor(ranking as unknown as Barrio[], pesos as unknown as Pesos, { ...P, conAval: 210000 })
    expect(puntua(anuncio(), m).notaDinero).toBe(0)
  })

  it('dormitorios son un mínimo: 3 cumple «mínimo 2»; 1 no', () => {
    expect(evalua(anuncio({ hab: 3 }), aj()).triaje).toBe('candidata')
    expect(evalua(anuncio({ hab: 1 }), aj()).triaje).toBe('descartada')
  })

  it('alarmas objetivas descartan siempre', () => {
    expect(evalua(anuncio({ alarmas: ['ocupada'] }), aj()).motivos).toContain('Vivienda ocupada')
  })

  it('más barato puntúa más en dinero; la nota va de 0 a 100', () => {
    const m = creaMotor(ranking as unknown as Barrio[], pesos as unknown as Pesos, aj().presupuesto)
    const caro = puntua(anuncio({ coste: { compra: 0, impuestos: null, reforma_estimada: 0, total: 235000 } }), m)
    const barato = puntua(anuncio({ coste: { compra: 0, impuestos: null, reforma_estimada: 0, total: 190000 } }), m)
    expect(barato.notaDinero).toBe(100)
    expect(caro.notaDinero).toBeLessThan(barato.notaDinero)
    expect(barato.nota).toBeGreaterThan(caro.nota)
    expect(barato.nota).toBeLessThanOrEqual(100)
  })
})
