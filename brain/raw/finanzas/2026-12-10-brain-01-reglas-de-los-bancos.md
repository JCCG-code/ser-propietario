# Reglas de los bancos para conceder una hipoteca

> Source: brain/finanzas/01-reglas-de-los-bancos.md (base de conocimiento anterior, investigación de Claude con sus fuentes citadas dentro; último commit fe666d3 más cambios sin commit del 2026-12-10)
> Collected: 2026-12-10
> Published: 2026-12-09

---
title: Reglas de los bancos para conceder una hipoteca
description: Porcentaje de ingresos, financiación sobre el precio, edad y plazo, contrato, avalista, tipos de interés y gastos de la hipoteca (España, 2026).
orden: 1
actualizado: 2026-12-09
---

# Reglas de los bancos

Ninguna de estas cifras es **ley**: son la práctica habitual de la banca y las recomendaciones del supervisor. Cada banco tiene su política de riesgos; la app las usa como referencia prudente.

## 1. Cuánto de tus ingresos puede ir a deudas (tasa de esfuerzo)

| Regla | Cifra | Tipo | Fuente / nota |
|---|---|---|---|
| Cuota de la hipoteca + otras deudas sobre ingresos netos estables | ≤ 30–35 % | [F] | Recomendación habitual atribuida al Banco de España; no es límite legal. Algunas fuentes: 30 % un titular, 35 % pareja |
| Uso en la app: máximo / objetivo / ideal | 35 % / 30 % / 25 % | [E] | Decisión de diseño (grilling P6): el máximo es lo que suele aprobar un banco; objetivo e ideal dejan margen |
| Qué ingresos cuentan | Estables: nómina, pensión; variables con antigüedad, por su media o mínimo | [F] | Los bancos descuentan lo no recurrente; la app usa lo variable por su **mínimo** |

## 2. Cuánto del precio financian

| Regla | Cifra | Tipo | Fuente / nota |
|---|---|---|---|
| Financiación máxima habitual | 80 % del **menor** entre precio y tasación | [F] | Práctica bancaria (no ley); la media real ronda el 72 % |
| Si la tasación sale por debajo del precio | La diferencia la pone el comprador | [F] | Por eso la app avisa con «tasación −10 %» |
| Ahorro previo que piden en la práctica | ≈ 30 % del precio (20 % entrada + 10–12 % impuestos y gastos) | [F] | Prensa 2026: «sin cerca del 30 % ahorrado, comprar se complica» |
| Reforma | Casi nunca entra en la hipoteca: se paga con ahorros | [F] | Por eso la app la separa de la entrada |
| Con aval (familiar o público) | Hasta 95–100 % del precio de compra | [F] | Ver `03-ayudas-y-avales.md`. Impuestos y gastos siguen siendo del comprador |

## 3. Edad y plazo

| Regla | Cifra | Tipo | Fuente / nota |
|---|---|---|---|
| Edad al terminar de pagar | Normalmente ≤ 75 años (algunos 70, otros 80) | [F] | No hay límite legal; política de cada banco |
| Plazo habitual | Hasta 30 años (algunos 35–40) | [F] | La app usa 30 años por defecto, recortado por la edad |

## 4. Estabilidad del empleo (avisos, no bloqueos)

| Situación | Qué suele pasar | Tipo |
|---|---|---|
| Contrato indefinido con antigüedad ≥ 1–2 años | Perfil preferido | [F] |
| Contrato temporal | Rechazo frecuente o peores condiciones | [F] |
| Autónomo con < 2 años de declaraciones | Rechazo frecuente; piden 2 declaraciones de IRPF | [F] |
| Aparecer en ficheros de morosos (ASNEF, CIRBE en mora) | Rechazo | [F] |

## 5. El avalista personal (por ejemplo, los padres)

| Lo que mira el banco | Detalle | Tipo |
|---|---|---|
| Ingresos estables | Que alcancen para pagar la cuota si el titular no paga | [F] |
| Patrimonio libre de cargas | Idealmente una vivienda pagada | [F] |
| Historial | Sin deudas impagadas ni ficheros de morosos | [F] |
| Edad | El aval dura toda la hipoteca; jubilado con buena pensión y patrimonio sí, edad muy avanzada con pensión baja no | [F] |
| Responsabilidad | Normalmente **solidaria**: el banco puede reclamar al avalista directamente, con todo su patrimonio | [F] |
| Uso en la app (prudente) | El aval sube la financiación hasta el 100 % del precio, pero **no** suma los ingresos del avalista a los del titular; la cuota sigue en el 35 % del titular | [E] |

Algunos bancos sí suman ingresos de titular y avalista; la app lo menciona pero no cuenta con ello.

Examen que hace la app [E] (no hay umbral fijo: depende del banco). Si avalan varias personas, se estudian juntas (ingresos, deudas y patrimonio sumados):

| Semáforo | Cuándo |
|---|---|
| Rojo («No se aprobaría») | Alguien en ficheros de morosos; sus ingresos menos sus deudas no alcanzan para tu cuota; sin patrimonio libre de cargas |
| Ámbar («Depende del banco») | Tu cuota más sus deudas pasa del 35 % de sus ingresos; su patrimonio libre es menor que la parte avalada (lo que pasa del 80 % del precio); el más joven tendría más de 80 años al acabar la hipoteca; falta su edad |
| Verde («Lo aprobaría») | Ninguno de los anteriores |

## 6. Tipos de interés (referencia, diciembre 2026)

| Dato | Valor | Tipo | Fuente |
|---|---|---|---|
| Tipo medio de préstamos hipotecarios > 3 años, vivienda libre (todas las modalidades), octubre 2026 | 3,236 % | [F] | Banco de España, BOE 19/11/2026 |
| Euríbor a 1 año, octubre 2026 | 3,239 % | [F] | Prensa económica (no en esa resolución del BdE) |
| Ofertas de hipoteca fija, noviembre 2026 | desde 2,55 % TIN | [F] | Rankings de prensa |
| Media de hipotecas fijas formalizadas (una plataforma), noviembre 2026 | 2,53 % TIN | [F] | Trioteca; el 93 % de las firmadas fueron a tipo fijo |
| Valor por defecto de la app (fijo, con vinculaciones habituales) | 2,8 % TIN | [E] | Entre las mejores ofertas (2,55 %) y la media del BdE (3,24 %, que incluye variables y mixtas) |

## 7. Quién paga los gastos de la hipoteca (Ley 5/2019)

| Gasto | Quién paga | Tipo |
|---|---|---|
| Tasación | **Comprador** (puede elegir tasadora homologada) | [F] |
| Copias de la escritura que pida | Comprador | [F] |
| Notaría, registro y gestoría **de la hipoteca**, AJD de la hipoteca | Banco | [F] |
| Notaría, registro y gestoría **de la compraventa** | Comprador (incluidos en los 2.000 € de gastos de la app) | [F] |
| Cancelación registral al terminar | Comprador (criterio del Supremo) | [F] |
| Coste de una tasación | ≈ 300–500 € | [E] |

## 8. Préstamo para la reforma

| Dato | Valor | Tipo | Nota |
|---|---|---|---|
| Interés por defecto de un préstamo personal para la reforma | 7 % TIN, 8 años | [E] | Sin fuente consultada: el usuario pone el de su oferta. Su cuota cuenta como deuda para el banco |
