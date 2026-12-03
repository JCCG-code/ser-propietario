import { describe, expect, it } from 'vitest'
import ranking from '../data/processed/barrios/ranking.json'
import pesos from '../data/processed/barrios/pesos.json'
import type { Barrio, Pesos } from '../shared/utils/ranking'
import { creaMotor, esAccesible, evalua, exteriorDe, puntua, type Ajustes, type AnuncioApp } from '../shared/utils/valora'

const aj = (o: Partial<Ajustes> = {}): Ajustes => ({
  nombre: 'x',
  presupuesto: { ideal: 200000, objetivo: 220000, maximo: 240000 },
  reforma_tope_m2: 1200,
  webs: [],
  filtros: { precio_max_portal: 225000, hab_min: 2, tipo: 'ambos', m2_min: 0, banos_min: 1, exterior: false, ascensor_o_bajo: false, garaje: false, excluir_reformar: false },
  pesos: null,
  escaneo_diario: null,
  correo: null,
  ...o
})

const anuncio = (o: Partial<AnuncioApp> = {}): AnuncioApp => ({
  clave: 'f:1', fuente: 'f', id: '1', url: null, img: null, titulo: 't', tipo: 'Piso', categoria: 'piso', obra_nueva: false, regimen: null,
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
