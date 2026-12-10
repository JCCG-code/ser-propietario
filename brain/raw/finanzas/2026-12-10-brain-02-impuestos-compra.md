# Impuestos de la compra en Andalucía

> Source: brain/finanzas/02-impuestos-compra.md (base de conocimiento anterior, investigación de Claude con sus fuentes citadas dentro; último commit fe666d3 más cambios sin commit del 2026-12-10)
> Collected: 2026-12-10
> Published: 2026-12-09

---
title: Impuestos de la compra en Andalucía
description: ITP, AJD e IVA al comprar vivienda en Andalucía (Ley 5/2021 de Tributos Cedidos, consolidada a 31/12/2025); garaje dentro de la vivienda habitual.
orden: 2
actualizado: 2026-12-09
---

# Impuestos de la compra (Andalucía)

Norma: **Ley 5/2021, de 20 de octubre, de Tributos Cedidos de Andalucía** (texto consolidado del BOE, última actualización publicada 31/12/2025; no consta ninguna modificación de 2026). Artículos 43 y 50: leídos en resumen; la Exposición de Motivos los confirma literalmente salvo donde se indica.

## 1. Segunda mano: ITP (Transmisiones Patrimoniales Onerosas)

| Caso | Tipo | Límite de valor | Artículo | Tipo de dato |
|---|---|---|---|---|
| General (cualquier inmueble) | **7 %** | — | art. 41 | [F] literal en Exposición de Motivos |
| Vivienda habitual, **cualquier comprador** | **6 %** | ≤ 150.000 € | art. 43.1.a | [F] literal en Exposición de Motivos |
| Vivienda habitual, comprador **menor de 35 años** | **3,5 %** | ≤ 150.000 € | art. 43.1.b | [F] resumen del artículo |
| Vivienda habitual, discapacidad en la familia o familia numerosa | 3,5 % | ≤ 250.000 € | art. 43.1.c–d | [F] |
| Víctimas de violencia doméstica o terrorismo, municipio con despoblación | 3,5 % | ≤ 150.000 € | art. 43.1.e–g | [F] |

- Por encima del límite se paga el **7 % sobre todo el precio** (no por tramos).
- Pareja o matrimonio: basta con que uno cumpla el requisito del tipo reducido [F].

## 2. Obra nueva: IVA + AJD

| Impuesto | Caso | Tipo | Tipo de dato |
|---|---|---|---|
| IVA | Vivienda + hasta **2 plazas de garaje** y anexos del mismo edificio, comprados en el mismo acto | **10 %** | [F] Ley del IVA art. 91.Uno.1.7º; DGT V1799-24 |
| IVA | Garaje comprado aparte, o a partir de la 3.ª plaza | 21 % | [F] |
| AJD | General | **1,2 %** | [F] art. 49, literal en Exposición de Motivos |
| AJD | Vivienda habitual ≤ 150.000 €, cualquier comprador | **1 %** | [F] art. 50, literal en Exposición de Motivos |
| AJD | Menor de 35, víctimas, despoblación (≤ 150.000 €) | 0,3 % | [F] resumen del artículo |
| AJD | Discapacidad o familia numerosa (≤ 250.000 €) | 0,1 % | [F] resumen del artículo |

## 3. Garaje y anexos dentro de la vivienda habitual

| Regla | Detalle | Tipo |
|---|---|---|
| Qué es vivienda habitual a estos efectos | Incluye las **plazas de garaje adquiridas conjuntamente, con un máximo de dos**, y anexos (jardín, piscina…) | [F] art. 2.3, literal |
| Límite de valor del tipo reducido | Se mide con la **suma** de vivienda + garaje + anexos comprados a la vez | [F] art. 43.3 en resumen; consulta de la Junta 07/2016 con el mismo criterio (norma anterior) |
| Garaje comprado en otra escritura | Tributa aparte al 7 % (segunda mano) o 21 % IVA (obra nueva), con su notaría y registro | [F] |

Consecuencia para la app: la cochera que se paga aparte se calcula **en la misma compra** (mismo impuesto, sin gastos extra) y su precio cuenta para el límite de 150.000 €. Comprarla por separado sale más caro.

## 4. Qué aplica la app (`shared/utils/coste.ts`) — corregido 2026-12-09

Hasta el 2026-12-09 la app aplicaba a todos el tipo de jóvenes (ITP 3,5 % / AJD 0,3 %). Ahora:

| Caso | Sin fecha de nacimiento o 35 años o más | Menor de 35 años |
|---|---|---|
| Segunda mano ≤ 150.000 € | ITP 6 % | ITP 3,5 % |
| Segunda mano > 150.000 € | ITP 7 % | ITP 7 % |
| Obra nueva ≤ 150.000 € (con IVA) | IVA 10 % + AJD 1 % | IVA 10 % + AJD 0,3 % |
| Obra nueva > 150.000 € | IVA 10 % + AJD 1,2 % | IVA 10 % + AJD 1,2 % |

- La edad sale de la **fecha de nacimiento** del perfil del usuario (Ajustes → «Sobre ti»; tabla privada `perfil`, fuera del volcado de Git). Se mide hoy; la ley la mide el día de la compra (devengo).
- El coste guardado en cada anuncio (`anuncio.compra`, común a todos) usa el tipo general; el de cada usuario lo recalcula la app (`conCoste` en `shared/utils/valora.ts`), con la cochera que se paga aparte dentro de la misma base.
- Sin modelar aún: discapacidad ≥ 33 %, familia numerosa o monoparental (3,5 % hasta 250.000 €) ni el reparto entre dos compradores de edades distintas.

## 5. Préstamo entre familiares

| Regla | Detalle | Tipo |
|---|---|---|
| ITP del préstamo | Sujeto pero **exento**; hay que presentar el modelo 600 | [F] |
| Sin intereses | Legal, pero Hacienda presume que es retribuido (presunción de onerosidad) salvo prueba; documentar la gratuidad | [F] |
| Riesgo | Hacienda puede tratarlo como **donación encubierta** si no se documenta o no se devuelve (casos de 7.000–9.000 € y más reclamados) | [F] |
| Buenas prácticas | Contrato firmado **antes** de entregar el dinero, transferencia bancaria (nunca efectivo), calendario de devoluciones y devolverlo de verdad | [F] |
