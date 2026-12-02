---
title: Prueba 1 — 6 anuncios reales (2026-12-02)
---

# Prueba 1 — 6 anuncios de idealista

Búsqueda: Córdoba capital, ≥2 dormitorios, hasta 200–220k; elegidos para cubrir tipologías distintas. Datos del anuncio = lo que dice el vendedor (no verificado).

Coste de compra = precio × (1 + ITP) + 2.000 € de gastos (misma regla que `tools/barrios/score.py`). ITP 3,5 % si ≤150k (usuario 28 años), si no 7 %. Obra nueva: IVA 10 % + AJD.
Margen de reforma = 220.000 − coste de compra.

| # | Vivienda | Barrio (ranking) | Coste compra | Margen reforma | Veredicto calidad |
|---|---|---|---|---|---|
| 1 | Piso 1976, 127 m², Casco (Ollerías) | piso 64,5 (#42) | 194.600 € (+37.450 si garaje) | 25.400 € (≈200 €/m²) | 🟡 condicionado: estructura ❓ (1950–77) y casi sin margen |
| 2 | Piso 1968, 60 m², La Viñuela | piso 62,0 (#49) | 115.750 € | 104.250 € | 🟡 reformable si no hay aluminosis |
| 3 | Casa 1953, 97 m², Cañero, a reformar | casa 80,5 (#6) | 157.150 € | 62.850 € (≈650 €/m²) | 🟡 reformable, justo de presupuesto |
| 4 | Casa reformada, 73 m², Fray Albino, garaje | casa 74,4 (#12) | 149.900 € | 70.100 € | 🟡 a favor; seguridad (zona ERACIS) decide el usuario |
| 5 | Casa en parcela rústica, El Higuerón | casa 81,4 (#5) | — | — | 🔴 **descarte 6: no hipotecable** (lo dice el propio anuncio) |
| 6 | Obra nueva cooperativa, Huerta de la Reina | piso 68,4 (#18) | ≥ 190.900 € (la más barata, 1–2 hab) | ❓ | 🟢/🟡 en calidades; ❓ en precio final y riesgo de cooperativa |

## Qué funcionó

- **Descarte 6 (hipotecable)** detectó el caso de El Higuerón sin ambigüedad.
- **Pistas por época** dirigieron bien la atención: 1968 y 1976 → aluminosis/ITE; 1953 → autarquía, humedades.
- **Fichas de obra nueva**: la memoria de Goya se pudo puntuar elemento a elemento y salieron las trampas típicas ("o similar", solo preinstalación de clima, vidrio sin especificar).
- **Ranking**: en el Casco la nota baja de aparcamiento (27) se confirma — la cochera cuesta 35.000 € aparte. Cañero sale alto en casas y el anuncio encaja (casa con patio, precio razonable).

## Qué falló o falta (propuestas — no aplicadas, requieren tu sí)

| # | Problema | Dónde | Propuesta |
|---|---|---|---|
| P1 | El criterio de calidad usa el tope **1.200 €/m²**, pero el límite real suele ser el **presupuesto de 220k**: en el piso del Casco solo quedan ~200 €/m². | `brain/calidad/criterio-evaluacion.md` §5 | Añadir paso "margen de reforma = 220k − compra − impuestos − gastos" y que el veredicto use el menor de los dos topes |
| P2 | **Obra nueva no paga ITP sino IVA 10 % + AJD**; no está en el brain. Tampoco las **cooperativas** (precio no cerrado, avales de cantidades entregadas, préstamo promotor). | `brain/calidad/06-obra-nueva.md` | Añadir sección fiscal y de cooperativas (investigar y citar fuentes) |
| P3 | **El Higuerón es #3 en pisos / #5 en casas**, pero parte de su oferta es parcela rústica/proindiviso no hipotecable; además eso abarata su precio medio de idealista (1.165 €/m²) y le sube la nota de precio. | ranking (`score.py`, `criterio-ranking.md`) | Opción a: aviso en la ficha. Opción b: penalización por "riesgo legal/hipotecable" en zonas de parcelaciones (Higuerón, Alcolea, Villarrubia) |
| P4 | idealista pone la casa de Fray Albino en la subzona **"Campo de la Verdad"** (1.283 €/m²), el ranking asigna Fray Albino a **"Sector Sur – Santa Cruz"** (1.238 €/m²). | diccionario `M` de `score.py` | Diferencia pequeña; dejar como aviso, no cambiar |
| P5 | **Inundabilidad** (Fray Albino, Campo de la Verdad junto al río) está en `08-cordoba...` como "comprobar", pero no forma parte del ranking. | ranking | Valorar cruzar barrios con zonas inundables SNCZI (descarga nueva → requiere tu sí) |

## Resultado de las propuestas (respuesta del usuario, 2026-12-02)

| # | Decisión | Estado |
|---|---|---|
| P1 | El usuario no la entendió: no toda vivienda necesita reforma | Pendiente de aclarar |
| P2 | Sí | Hecho: `brain/calidad/06-obra-nueva.md` §4 (impuestos) y §5 (cooperativas) |
| P3 | Sí, y además El Higuerón tiene riesgo de inundación | Hecho: penalización por suelo rústico (ranking v3). El Higuerón baja del #3 al #56 en pisos |
| P4 | Sin cambios | — |
| P5 | Sí, que cuente en la nota y no solo como aviso | Hecho: penalización por zona inundable SNCZI (ranking v3) |
