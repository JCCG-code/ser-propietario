import { describe, expect, it } from 'vitest'
import {
  ahorroDelMes, alMes, avalesPublicos, avalistaNuevo, calculaFinanzas, financiaVivienda, cuotaHipoteca, examinaAval, finanzasPorDefecto, limpiaFinanzas, mediana,
  mensualDe, partidaNueva, prestamoPorCuota, primeroQueLlega, proyecta, type DatosFinanzas
} from '../shared/utils/finanzas'

const HOY = new Date(2026, 11, 9) // 2026-12-09

// Una persona: 2.000 €/mes fijos y 60.000 € ahorrados, sin gastos propios (solo los nuevos y los de la casa por defecto)
function datos(o: (d: DatosFinanzas) => void = () => {}): DatosFinanzas {
  const d = finanzasPorDefecto()
  d.titulares[0]!.ingresos = [partidaNueva('Nómina', { importe: 2000 })]
  d.titulares[0]!.ahorros = 60000
  o(d)
  return d
}

describe('finanzas: piezas', () => {
  it('cuota de un préstamo (sistema francés) y su inversa', () => {
    expect(cuotaHipoteca(100000, 3, 30)).toBeCloseTo(421.6, 1)
    expect(prestamoPorCuota(cuotaHipoteca(150000, 2.8, 25), 2.8, 25)).toBeCloseTo(150000, 0)
    expect(cuotaHipoteca(0, 3, 30)).toBe(0)
    expect(prestamoPorCuota(-100, 3, 30)).toBe(0)
  })

  it('cada partida al mes: periodo, fechas, lo variable y lo puntual', () => {
    expect(alMes(partidaNueva('Paga', { importe: 1200, periodo: 'semestral' }), '2026-12')).toBe(200)
    expect(alMes(partidaNueva('Seguro', { importe: 600, periodo: 'anual' }), '2026-12')).toBe(50)
    expect(alMes(partidaNueva('Regalo', { importe: 3000, periodo: 'puntual' }), '2026-12')).toBe(0)
    expect(alMes(partidaNueva('Futuro', { importe: 100, desde: '2027-03' }), '2026-12')).toBe(0)
    expect(alMes(partidaNueva('Acabado', { importe: 100, hasta: '2026-11' }), '2026-12')).toBe(0)
    const comisiones = partidaNueva('Comisiones', { importe: 500, variable: true, minimo: 200 })
    expect([alMes(comisiones, '2026-12'), alMes(comisiones, '2026-12', 'minimo'), alMes(comisiones, '2026-12', 'fijo')]).toEqual([500, 200, 0])
  })

  it('mediana', () => {
    expect(mediana([])).toBe(0)
    expect(mediana([3, 1, 2])).toBe(2)
    expect(mediana([4, 1, 3, 2])).toBe(2.5)
  })

  it('limpia lo que llega: números, periodos, fechas y valores por defecto', () => {
    const d = limpiaFinanzas({ titulares: [{ nombre: ' Ana ', nacimiento: '2015-01-01', ingresos: [{ importe: '1500', periodo: 'semanal', hasta: '2027-13' }], ahorros: -5 }], hipoteca: { tin: 'x', anos: 99 } })
    const t = d.titulares[0]!
    expect(t.nombre).toBe('Ana')
    expect(t.nacimiento).toBeNull() // menor de 18
    expect(t.ingresos[0]).toMatchObject({ importe: 1500, periodo: 'mensual', hasta: null })
    expect(t.ahorros).toBe(0)
    expect(d.hipoteca).toEqual({ tin: null, anos: 40 })
    expect(d.nuevos.map(n => n.id)).toEqual(['luz', 'agua', 'internet', 'comida', 'mascotas'])
    expect(limpiaFinanzas('basura')).toEqual(finanzasPorDefecto())
  })
})

describe('finanzas: las cuatro cifras', () => {
  it('ideal ≤ objetivo ≤ máximo ≤ con aval, y cada una cumple su regla', () => {
    const d = datos(x => (x.aval = { activo: true, avalistas: [{ ...avalistaNuevo('Madre'), edad: 45, ingresos: 3000, patrimonio: 200000 }] }))
    const r = calculaFinanzas(d, 0, HOY)
    const { ideal, objetivo, maximo } = r.cifras
    expect(ideal.coste).toBeGreaterThan(0)
    expect(ideal.coste).toBeLessThanOrEqual(objetivo.coste)
    expect(objetivo.coste).toBeLessThanOrEqual(maximo.coste)
    expect(maximo.coste).toBeLessThanOrEqual(r.aval!.cifra.coste)
    for (const [c, tope] of [[ideal, 0.25], [objetivo, 0.30], [maximo, 0.35]] as const) {
      expect(c.esfuerzo!).toBeLessThanOrEqual(tope + 1e-9)
      expect(c.ahorroNecesario).toBeLessThanOrEqual(60000)
      expect(c.prestamo).toBeLessThanOrEqual(0.8 * c.precio + 1e-6)
    }
    expect(r.aval!.cifra.prestamo).toBeGreaterThan(0.8 * r.aval!.cifra.precio) // el aval financia más del 80 %
    expect(r.aval!.semaforo.color).toBe('verde')
  })

  it('el ideal y el objetivo no cuentan lo variable; el máximo, por su mínimo', () => {
    const d = datos(x => x.titulares[0]!.ingresos.push(partidaNueva('Comisiones', { importe: 500, variable: true, minimo: 200 })))
    const m = mensualDe(d, 0, HOY)
    expect([m.ingresosFijos, m.ingresosBanco, m.ingresosHabituales]).toEqual([2000, 2200, 2500])
    const r = calculaFinanzas(d, 0, HOY)
    expect(r.cifras.objetivo.ingresos).toBe(2000)
    expect(r.cifras.maximo.ingresos).toBe(2200)
  })

  it('con pocos ahorros lo frena el ahorro; sin ingresos, la cuota', () => {
    expect(calculaFinanzas(datos(x => (x.titulares[0]!.ahorros = 30000)), 0, HOY).cifras.maximo.limita).toBe('ahorro')
    const sinIngresos = calculaFinanzas(datos(x => (x.titulares[0]!.ingresos = [])), 0, HOY).cifras.maximo
    expect(sinIngresos.limita).toBe('cuota')
    expect(sinIngresos.prestamo).toBe(0)
  })

  it('la reforma sale de los ahorros (o de un préstamo, que cuenta como deuda) y el ideal guarda un 15 % para imprevistos', () => {
    const sin = calculaFinanzas(datos(), 0, HOY).cifras
    const con = calculaFinanzas(datos(), 20000, HOY).cifras
    expect(con.maximo.precio).toBeLessThan(sin.maximo.precio)
    expect(con.ideal.imprevistos).toBe(3000)
    const prestamo = calculaFinanzas(datos(x => (x.reforma.prestamo = true)), 20000, HOY)
    expect(prestamo.mensual.deudas).toBeGreaterThan(0)
    expect(prestamo.cifras.maximo.reforma).toBe(0)
  })

  it('el préstamo de la familia suma a los ahorros y su cuota es deuda', () => {
    const m = mensualDe(datos(x => (x.familia = { activo: true, importe: 20000, cuota: 150, hasta: '2035-12' })), 0, HOY)
    expect(m.ahorros).toBe(80000)
    expect(m.deudas).toBe(150)
  })

  it('el plazo se recorta para acabar antes de los 75, y la edad decide el ITP reducido', () => {
    const mayor = mensualDe(datos(x => (x.titulares[0]!.nacimiento = '1970-01-01')), 0, HOY)
    expect([mayor.edadMayor, mayor.anos, mayor.plazoRecortado, mayor.joven]).toEqual([56, 19, true, false])
    const joven = mensualDe(datos(x => (x.titulares[0]!.nacimiento = '1998-03-01')), 0, HOY)
    expect([joven.anos, joven.joven]).toEqual([30, true])
  })

  it('si los ahorros no cubren ni el colchón y la reforma, no llega y dice cuánto falta', () => {
    const c = calculaFinanzas(datos(x => (x.titulares[0]!.ahorros = 1000)), 50000, HOY).cifras.objetivo
    expect(c.precio).toBe(0)
    expect(c.falta).toBeGreaterThan(50000 - 1000)
  })

  it('dice qué lo subiría', () => {
    const c = calculaFinanzas(datos(x => (x.titulares[0]!.ahorros = 30000)), 0, HOY).cifras.maximo
    expect(c.mejoras.map(x => x.texto)).toContain('Con 10.000 € más de ahorro')
    expect(c.mejoras.every(x => x.coste > c.coste)).toBe(true)
  })
})

describe('finanzas: examen del avalista (prudente)', () => {
  const cifra = { cuota: 800, prestamo: 200000, precio: 200000 }
  const padre = { ...avalistaNuevo('Padre'), edad: 45, ingresos: 3000, patrimonio: 200000 }
  it('verde si cumple; rojo con morosidad, sin patrimonio o si no alcanza para la cuota; ámbar si es mayor', () => {
    expect(examinaAval([padre], cifra, 30).color).toBe('verde')
    expect(examinaAval([{ ...padre, morosidad: true }], cifra, 30).color).toBe('rojo')
    expect(examinaAval([{ ...padre, patrimonio: 0 }], cifra, 30).color).toBe('rojo')
    expect(examinaAval([{ ...padre, ingresos: 900, deudas: 200 }], cifra, 30).color).toBe('rojo')
    expect(examinaAval([{ ...padre, edad: 60 }], cifra, 30).color).toBe('ambar') // 90 años al acabar
    expect(examinaAval([], cifra, 30).color).toBe('rojo')
  })
})

describe('finanzas: en el tiempo', () => {
  it('lo que ahorras al mes mientras esperas: sin los gastos nuevos de independizarte, con lo puntual de ese mes', () => {
    const d = datos((x) => {
      x.titulares[0]!.gastos = [partidaNueva('Coche', { importe: 300 }), partidaNueva('Viaje', { importe: 1000, periodo: 'puntual', desde: '2027-03' })]
      x.titulares[0]!.ingresos.push(partidaNueva('Paga', { importe: 2000, periodo: 'puntual', desde: '2027-06' }))
      x.titulares[0]!.prestamos = [{ id: 'p', nombre: 'Coche', cuota: 100, hasta: '2027-01' }]
    })
    expect(ahorroDelMes(d, '2026-12')).toBe(2000 - 300 - 100)
    expect(ahorroDelMes(d, '2027-03')).toBe(2000 - 300 - 1000)
    expect(ahorroDelMes(d, '2027-06')).toBe(2000 + 2000 - 300)
  })

  it('37 puntos (hoy y 36 meses); hoy coincide con las cifras de hoy', () => {
    const d = datos()
    const ps = proyecta(d, 10000, HOY)
    expect(ps).toHaveLength(37)
    expect([ps[0]!.mes, ps[36]!.mes]).toEqual(['2026-12', '2029-12'])
    expect(ps[0]!.maximo).toBeCloseTo(calculaFinanzas(d, 10000, HOY).cifras.maximo.coste, -3)
    expect(ps[0]!.aval).toBeNull()
  })

  it('quien hoy no llega, llega cuando ahorra lo que le falta', () => {
    const d = datos(x => (x.titulares[0]!.ahorros = 1000))
    const ps = proyecta(d, 10000, HOY)
    expect(ps[0]!.maximo).toBe(0)
    const llega = primeroQueLlega(ps, 'maximo')
    expect(llega?.k).toBeGreaterThan(0)
    expect(ps[36]!.maximo).toBeGreaterThan(0)
    // El ahorro crece mes a mes y las cifras no bajan mientras se ahorre
    expect(ps[36]!.ahorros).toBeGreaterThan(ps[0]!.ahorros)
  })

  it('en precios de hoy: con los mismos ahorros y sin ahorrar nada, la subida de precios te quita poder de compra', () => {
    const d = datos(x => x.titulares[0]!.gastos.push(partidaNueva('Todo', { importe: 2000 })))
    const ps = proyecta(d, 0, HOY)
    expect(ps[12]!.ahorros).toBe(ps[0]!.ahorros)
    expect(ps[12]!.maximo).toBeLessThan(ps[0]!.maximo)
  })

  it('con avalistas, también la cifra con aval; la fecha de compra se guarda como mes', () => {
    const d = datos(x => (x.aval = { activo: true, avalistas: [avalistaNuevo('Madre')] }))
    expect(proyecta(d, 0, HOY)[0]!.aval).toBeGreaterThan(0)
    expect(limpiaFinanzas({ fechaCompra: '2027-09' }).fechaCompra).toBe('2027-09')
    expect(limpiaFinanzas({ fechaCompra: 'pronto' }).fechaCompra).toBeNull()
  })
})

describe('finanzas: ¿te financian esta vivienda?', () => {
  const piso = { precio: 100000, obraNueva: false, masIva: null, garaje: 0, reforma: 0 }

  it('con ahorro de sobra cabe en el ideal; la cuota y la hipoteca son las del 80 %', () => {
    const f = financiaVivienda(datos(), piso, HOY)
    expect(f.mejor).toBe('ideal')
    expect(f.encajes.ideal!.prestamo).toBe(80000)
    expect(f.encajes.ideal!.cuota).toBeCloseTo(cuotaHipoteca(80000, 2.8, 30), 5)
    expect(f.cuando).toEqual({})
    expect(f.aval).toBeNull()
  })

  it('el mismo cálculo que las cifras generales: lo que cabe en el máximo, cabe aquí', () => {
    const d = datos(x => (x.titulares[0]!.ahorros = 30000))
    const max = calculaFinanzas(d, 10000, HOY).cifras.maximo
    const f = financiaVivienda(d, { ...piso, precio: max.precio, reforma: 10000 }, HOY)
    expect(f.encajes.maximo!.falta).toBe(0)
    expect(financiaVivienda(d, { ...piso, precio: max.precio + 5000, reforma: 10000 }, HOY).encajes.maximo!.falta).toBeGreaterThan(0)
  })

  it('sin ahorro suficiente: hoy no, y dice en qué mes; con aval cabe antes', () => {
    const d = datos((x) => {
      x.titulares[0]!.ahorros = 15000
      x.aval = { activo: true, avalistas: [{ ...avalistaNuevo('Madre'), edad: 45, ingresos: 3000, patrimonio: 200000 }] }
    })
    const f = financiaVivienda(d, { ...piso, precio: 120000 }, HOY)
    expect(f.mejor).toBe('aval')
    expect(f.encajes.maximo!.falta).toBeGreaterThan(0)
    expect(f.cuando.maximo).toMatch(/^20\d\d-\d\d$/)
    expect(f.aval?.color).toBe('verde')
  })

  it('tasación un 10 % por debajo: el préstamo baja y lo pones tú', () => {
    const f = financiaVivienda(datos(), piso, HOY)
    expect(f.encajes.ideal!.tasacion).toBeCloseTo(8000, 0)
  })

  it('obra nueva sin IVA en el precio: el banco presta sobre el precio sin IVA', () => {
    const f = financiaVivienda(datos(), { ...piso, obraNueva: true, masIva: true }, HOY)
    expect(f.encajes.ideal!.prestamo).toBe(80000)
    expect(f.encajes.ideal!.compra).toBeGreaterThan(110000)
  })
})

describe('finanzas: avales públicos (Junta e ICO)', () => {
  // 28 años, primera vivienda, empadronado en Andalucía, 30.000 € brutos y 25.000 € de patrimonio
  const joven = (o: (d: DatosFinanzas) => void = () => {}) => datos((x) => {
    x.titulares[0]!.nacimiento = '1998-03-24'
    x.titulares[0]!.ahorros = 30000
    x.titulares[0]!.bruto = 30000
    x.titulares[0]!.patrimonio = 25000
    x.publicos = { primeraVivienda: true, andalucia: true, residencia: true, menores: 0 }
    o(x)
  })

  it('sin contestar, faltan datos; con todo, cumple los dos', () => {
    expect(avalesPublicos(datos(), HOY).ico.cumple).toBeNull()
    const ap = avalesPublicos(joven(), HOY)
    expect([ap.junta.cumple, ap.ico.cumple]).toEqual([true, true])
  })

  it('el ICO: ingresos brutos, patrimonio, edad al firmar y fecha de cierre', () => {
    expect(avalesPublicos(joven(x => (x.titulares[0]!.bruto = 40000)), HOY).ico.cumple).toBe(false)
    expect(avalesPublicos(joven(x => (x.titulares[0]!.patrimonio = 160000)), HOY).ico.cumple).toBe(false)
    expect(avalesPublicos(joven(), new Date(2028, 0, 15)).ico.cumple).toBe(false) // ya no se firma
    expect(avalesPublicos(joven(x => (x.titulares[0]!.nacimiento = '1989-01-01')), HOY).ico.cumple).toBe(false) // 37 años
    expect(avalesPublicos(joven(x => (x.titulares[0]!.nacimiento = '1989-01-01')), HOY).junta.cumple).toBe(true) // hasta 40
    // Con menores a cargo, sin límite de edad y más ingresos
    const familia = avalesPublicos(joven((x) => {
      x.titulares[0]!.nacimiento = '1980-01-01'
      x.titulares[0]!.bruto = 39000
      x.publicos.menores = 1
    }), HOY)
    expect(familia.ico.cumple).toBe(true)
  })

  it('la Junta pide primera vivienda y empadronamiento en Andalucía', () => {
    expect(avalesPublicos(joven(x => (x.publicos.andalucia = false)), HOY).junta.cumple).toBe(false)
    expect(avalesPublicos(joven(x => (x.publicos.primeraVivienda = false)), HOY).ico.cumple).toBe(false)
  })

  it('sin avalistas, el aval público da la cuarta cifra (sin examen familiar)', () => {
    const r = calculaFinanzas(joven(), 0, HOY)
    expect(r.aval?.via).toBe('junta')
    expect(r.aval?.semaforo).toBeNull()
    expect(r.aval!.cifra.coste).toBeGreaterThan(r.cifras.maximo.coste)
    expect(calculaFinanzas(datos(), 0, HOY).aval).toBeNull()
  })

  it('el precio máximo del aval: el ICO solo hasta 225.000 €, y con la familia también se enseña su examen', () => {
    const solo = joven(x => (x.publicos.andalucia = false)) // solo ICO
    const f = financiaVivienda(solo, { precio: 240000, obraNueva: false, masIva: null, garaje: 0, reforma: 0 }, HOY)
    expect(f.via).toBeNull()
    expect(f.encajes.aval).toBeUndefined()
    expect(financiaVivienda(solo, { precio: 200000, obraNueva: false, masIva: null, garaje: 0, reforma: 0 }, HOY).via).toBe('ico')
    const conFamilia = calculaFinanzas(joven(x => (x.aval = { activo: true, avalistas: [{ ...avalistaNuevo('Padre'), edad: 68, ingresos: 2400, patrimonio: 200000 }] })), 0, HOY)
    expect(conFamilia.aval?.via).toBe('junta')
    expect(conFamilia.aval?.semaforo?.color).toBe('ambar')
  })

  it('en la gráfica, el ICO desaparece en 2028 si no hay otro camino', () => {
    const ps = proyecta(joven(x => (x.publicos.andalucia = false)), 0, HOY)
    expect(ps.find(p => p.mes === '2027-12')?.viaAval).toBe('ico')
    expect(ps.find(p => p.mes === '2028-01')?.aval).toBeNull()
  })
})
