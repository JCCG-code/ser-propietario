# Calidad constructiva — índice

> Source: brain/calidad/README.md (base de conocimiento anterior, investigación de Claude con sus fuentes citadas dentro; último commit fe666d3 más cambios sin commit del 2026-12-10)
> Collected: 2026-12-10
> Published: 2026-12-02

---
title: Calidad constructiva — índice
description: Fuente de verdad para evaluar materiales y calidad de viviendas (existentes y obra nueva) en Córdoba capital.
orden: 0
actualizado: 2026-12-02
---

# Calidad constructiva — índice

Objetivo: ante una vivienda (piso o casa, cualquier época) o una obra nueva, poder emitir un veredicto:

- **"Está hecha con buenos materiales."**
- **"Reformar sobre esta estructura es lo correcto"** (o no).
- **"Esta obra nueva se está construyendo con buenos materiales."**

El eje es el **material y su calidad**, no la época. La época solo sirve como pista para saber qué buscar (ver tabla de pistas en `criterio-evaluacion.md`).

## Ficheros

| Fichero | Contenido |
|---|---|
| [criterio-evaluacion.md](criterio-evaluacion.md) | Regla de veredicto, sistema 🟢🟡🔴, descartes automáticos, procedimiento de evaluación |
| [01-estructura-y-cimentacion.md](01-estructura-y-cimentacion.md) | Cimentación, estructura vertical, forjados |
| [02-envolvente.md](02-envolvente.md) | Muros y fachadas, aislamiento, cubiertas, humedades |
| [03-carpinterias-y-proteccion-solar.md](03-carpinterias-y-proteccion-solar.md) | Ventanas, vidrios, persianas, protección solar |
| [04-instalaciones.md](04-instalaciones.md) | Electricidad, fontanería, saneamiento, climatización, gas |
| [05-acabados-interiores.md](05-acabados-interiores.md) | Suelos, tabiquería, revestimientos, puertas |
| [06-obra-nueva.md](06-obra-nueva.md) | Memoria de calidades, trampas, visita de obra y entrega (versión simple) |
| [07-costes-reforma.md](07-costes-reforma.md) | Costes por partida y criterio compensa/no compensa con tope 1.200 €/m² |
| [08-cordoba-clima-y-normativa.md](08-cordoba-clima-y-normativa.md) | Zona climática B4, calor, casco histórico (PEPCH), radón, termitas |
| [caso-referencia-casa-actual.md](caso-referencia-casa-actual.md) | Casa actual del usuario como patrón de calibración (**privado**) |
| [fuentes.md](fuentes.md) | Todas las fuentes consultadas |

## Formato de ficha (uniforme en 01–05)

Cada elemento se describe con una tabla de columnas fijas:

| Material / solución | Nota | Cómo identificarlo | Riesgos | Acción | Coste orientativo |
|---|---|---|---|---|---|

- **Nota**: 🟢 bueno · 🟡 aceptable/reformable · 🔴 alarma (descartar o diagnóstico técnico obligatorio).
- **Coste**: marcado `[F]` si tiene fuente, `[E]` si es estimación propia a contrastar con presupuestos.

## Convenciones

- `[F]` = dato con fuente (ver `fuentes.md`). `[E]` = estimación / inferencia técnica.
- Frontmatter compatible con Nuxt Content. `privado: true` = no publicar.
