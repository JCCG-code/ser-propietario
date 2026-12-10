# Finanzas — índice

> Source: brain/finanzas/README.md (base de conocimiento anterior, investigación de Claude con sus fuentes citadas dentro; último commit fe666d3 más cambios sin commit del 2026-12-10)
> Collected: 2026-12-10
> Published: 2026-12-09

---
title: Finanzas — índice
description: Reglas con fuente para orientar el presupuesto de compra (ideal, objetivo, máximo, máximo con aval) en Córdoba capital.
orden: 0
actualizado: 2026-12-09
---

# Finanzas — índice

Base de conocimiento de la sección **Finanzas** de la app (diseño acordado con el usuario el 2026-12-09): de los ingresos, gastos, ahorros y ayudas del comprador salen cuatro cifras de «coste con todo» — **ideal, objetivo, máximo y máximo con aval** — y su evolución mes a mes.

Aquí solo hay **reglas del mundo** (bancos, impuestos, ayudas públicas, mercado). Los datos económicos del usuario **nunca** van al brain: viven en sus tablas privadas, fuera de Git.

- **[F]** = dato con fuente (ver `fuentes.md`). **[E]** = estimación nuestra, con su razonamiento.
- Lo que sale de una fuente **no lo cambia la opinión del usuario** (decisión del usuario, 2026-12-09): se actualiza revisando la fuente.
- Cifras fechadas: revisar cada año (impuestos, avales, IPREM, intereses) o cuando cambie la norma.

## Ficheros

| Fichero | Contenido |
|---|---|
| [01-reglas-de-los-bancos.md](01-reglas-de-los-bancos.md) | Cuánto prestan y a quién: % de ingresos, % del precio, edad y plazo, contrato, avalista, intereses, gastos de la hipoteca |
| [02-impuestos-compra.md](02-impuestos-compra.md) | ITP, AJD e IVA en Andalucía; garaje dentro de la vivienda habitual; qué aplica hoy la app |
| [03-ayudas-y-avales.md](03-ayudas-y-avales.md) | Aval de la Junta (Garantía Vivienda Andalucía), aval del ICO, avalista familiar, préstamo familiar |
| [04-gastos-de-vivir-y-de-la-casa.md](04-gastos-de-vivir-y-de-la-casa.md) | Gastos nuevos al independizarse y gastos fijos de tener la vivienda (IBI, seguros…) |
| [05-mercado-cordoba.md](05-mercado-cordoba.md) | Evolución de precios en Córdoba capital y subida que usa la proyección (8 %/año) |
| [fuentes.md](fuentes.md) | Todas las fuentes consultadas, con fecha |

## Cómo usa esto la app

El cálculo está en `shared/utils/finanzas.ts` (con tests en `tests/finanzas.test.ts`) y la sección en `/finanzas`.

| Pieza de la app | Regla que usa | Fichero |
|---|---|---|
| Máximo / objetivo / ideal | % de ingresos 35 / 30 / 25; financiación 80 %; colchón 3 / 6 / 6 meses de gastos (con la cuota y la casa); el ideal guarda además un 15 % de la reforma para imprevistos (`brain/calidad/07-costes-reforma.md`: 10–20 %); ideal y objetivo sin ingresos variables, máximo con su mínimo | 01 |
| Máximo con aval | Financiación hasta 100 % del precio; examen del avalista; avales públicos | 01, 03 |
| Coste con todo | Impuestos y gastos de compra | 02 |
| «Lo que te queda cada mes» | Gastos de vivir solo y de la casa | 04 |
| Proyección en el tiempo | Subida de precios 8 %/año | 05 |
