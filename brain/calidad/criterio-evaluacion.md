---
title: Criterio de evaluación
description: Regla para emitir el veredicto sobre una vivienda existente, una reforma o una obra nueva.
orden: 1
actualizado: 2026-12-02
---

# Criterio de evaluación

## 1. Sistema de notas por elemento

| Nota | Significado | Consecuencia |
|---|---|---|
| 🟢 | Material/solución buena, durable, adecuada al clima de Córdoba | Suma a favor |
| 🟡 | Aceptable o reformable dentro de presupuesto | Se suma su coste de reforma |
| 🔴 | Alarma: riesgo estructural, sanitario o coste desproporcionado | Ver descartes |
| ❓ | Desconocido / no visible | Preguntar o tratar como 🟡 con coste de peor caso |

## 2. Elementos evaluados (y su peso)

| Grupo | Elementos | Peso | Por qué |
|---|---|---|---|
| **A. Estructura** | Cimentación, estructura vertical, forjados | Crítico | No se reforma razonablemente; un 🔴 aquí es descarte |
| **B. Envolvente** | Fachada/muros, aislamiento, cubierta, humedades | Alto | Confort en verano de Córdoba; caro de corregir (afecta a comunidad en pisos) |
| **C. Carpinterías** | Ventanas, vidrios, persianas, protección solar | Medio | Reformable por vivienda, coste acotado |
| **D. Instalaciones** | Electricidad, fontanería, saneamiento, clima | Medio | Reformable; ojo a las comunes (bajantes, montantes) |
| **E. Acabados** | Suelos, tabiques, puertas, revestimientos | Bajo | Estéticos / reemplazables |

## 3. Descartes automáticos (cualquiera → 🔴 vivienda)

1. **🔴 en grupo A** sin diagnóstico técnico favorable (aluminosis activa, corrosión de armaduras con desprendimientos, flechas/grietas estructurales activas, vigas de madera atacadas, asientos de cimentación).
2. **Coste de reforma necesaria > 1.200 €/m² útiles** (suma de partidas 🟡/❓ de `07-costes-reforma.md`), **o coste total (compra + impuestos + gastos + reforma) > 240.000 €**.
3. **Humedad estructural no resuelta**: capilaridad severa en muros de tierra/tapial con revestimientos de cemento, o filtraciones de cubierta comunitaria sin acuerdo de reparación.
4. **Derramas comunitarias grandes previstas** (fachada, cubierta, estructura) que el comprador no pueda o quiera asumir — en pisos, el estado del edificio cuenta tanto como el de la vivienda.
5. **Elementos con amianto** de gran superficie no retirados (cubiertas de fibrocemento, depósitos), salvo que se presupueste la retirada dentro del tope.
6. **No hipotecable**: ampliaciones/plantas no legalizadas (realidad ≠ Catastro/Registro), sin licencia de ocupación/primera ocupación, cargas registrales anómalas, o vivienda en suelo rústico no regularizada (sin declaración AFO ni suelo urbano). Requisito del usuario: toda vivienda debe poder financiarse con hipoteca.

## 4. Veredicto final

Tras pasar los descartes:

| Veredicto | Condición |
|---|---|
| **🟢 Bien construida** | Grupos A y B en 🟢; como mucho 2 elementos 🟡 en C/D/E |
| **🟡 Reformable — reformar sobre esta estructura es lo correcto** | Grupo A 🟢; B en 🟢/🟡; suma de reformas ≤ 1.200 €/m² (ideal ≤ 600 €/m² para mantener margen) |
| **🔴 A evitar** | Algún descarte, o grupo B mayoritariamente 🔴, o >4 elementos ❓ sin forma de aclararlos |

Matiz de margen: el tope de 1.200 €/m² es el **techo absoluto** ("reforma top"). Una vivienda que solo cuadra rozando el tope tiene poco margen ante imprevistos (habituales en reforma: 10–20 % [E]). Preferir viviendas cuya reforma necesaria quede por debajo de ~800 €/m² [E].

## 5. Procedimiento (para analizar un anuncio / visita)

1. **Datos de partida**: año de construcción (Catastro), tipología, m², planta, orientación, si está en el Conjunto Histórico.
2. **Pistas por época** (tabla abajo) → qué buscar con prioridad.
3. **Evaluar cada elemento** con las fichas 01–05 → nota 🟢🟡🔴❓.
4. **Sumar costes** de 🟡/❓ con `07-costes-reforma.md`. Si no hay nada 🟡/❓ (calidades aseguradas), no hay reforma y este paso no aplica.
4b. **Margen de reforma por presupuesto** (solo si hace falta reforma): `margen = 220.000 − (precio + impuestos + gastos)`. Impuestos: ITP 3,5 % si ≤ 150k (usuario < 35 años), si no 7 %; obra nueva IVA 10 % + AJD (`06-obra-nueva.md` §4). Gastos ≈ 2.000 € [E]. El tope efectivo de reforma es el **menor** entre 1.200 €/m² y `margen / m²`. Estirar hasta **240.000 €** solo si la vivienda es excepcional (~5 % de los casos); > 240k → descartar.
5. **Aplicar descartes** y emitir veredicto con justificación por elemento.
6. **Comparar con `caso-referencia-casa-actual.md`**: ¿mejor, igual o peor que la referencia?

## 6. Pistas por época (solo orientativas)

La época no puntúa; sirve para saber dónde mirar primero.

| Periodo | Qué es probable encontrar | Qué vigilar primero |
|---|---|---|
| < 1940 | Muros de carga de tapial, mampostería o ladrillo macizo con cal; forjados de madera (rollizos/vigas + cañizo o tablazón); cubierta de teja árabe | Humedad por capilaridad, madera (pudrición, termita, carcoma), revocos de cemento sobre muros de tierra, plomo en fontanería |
| 1940–1960 | Ladrillo macizo, primeras viguetas de hormigón, forjados mixtos; calidad muy variable (autarquía) | Escasez de cemento → hormigones pobres; plomo; sin aislamiento |
| 1950–1977 | Viguetas pretensadas prefabricadas, algunas con **cemento aluminoso** (prohibido en viguetas en 1977, EP-77) [F]; hormigón armado con recubrimientos escasos | **Aluminosis**, carbonatación y corrosión de armaduras; fibrocemento; plomo/galvanizado; electricidad sin toma de tierra |
| 1979–2006 | NBE-CT-79: algo de aislamiento (escaso), ladrillo con cámara; hormigón armado; viguetas pretensadas | Aislamiento insuficiente, carpinterías de aluminio sin RPT, vidrio simple; fibrocemento en bajantes hasta 2002 (prohibición del amianto) [F] |
| 2006–2019 | CTE: aislamiento obligatorio, mejores carpinterías | Ejecución (puentes térmicos, aislamientos mal colocados), boom 2003–2008 con calidades justas |
| 2020+ | CTE DB-HE 2019 (edificios de consumo casi nulo) | Cumplimiento real vs memoria de calidades; "o similar" |

## 7. Lecciones de la prueba con anuncios reales (2026-12-02)

| Lección | Consecuencia |
|---|---|
| El propio anuncio puede declarar «no hipotecable» (rústica, proindiviso, pendiente de inscripción) | Leer el texto completo antes de evaluar materiales: el descarte 6 se aplica primero |
| Edificios 1950–77 casi siempre quedan con grupo A en ❓ (aluminosis) | Pedir ITE/IEE del edificio antes de visitar; sin ella, el veredicto es «condicionado» |
| «Estructura y cubierta bien conservadas» lo dice el vendedor | Tratarlo como ❓ hasta que lo vea un técnico propio |
| El ITP salta de 3,5 % a 7 % en 150.000 €: una casa a 149.900 € ahorra ~5.000 € frente a una a 151.000 € | Fijarse en precios justo por encima de 150k: puede compensar negociar por debajo |
| La cochera ofrecida aparte en el centro histórico cuesta ~35.000 € + ITP | En el casco, sumarla al coste total si se quiere cochera |
| Memorias de obra nueva con «o similar», «Climalit o similar», solo preinstalación de A/A | Pedir U y factor solar de ventanas y contar 2–5k de climatización |
| Los m² de la ficha de idealista no siempre cuadran con el texto (idealista:113009333: ficha 100 m², texto «dos plantas de 97 m²») | Confirmar los m² en el Catastro; para el tope por m² usar los útiles de la vivienda, sin contar la cochera |
| «No están incluidos los honorarios de la Agencia» en el texto (2026-12-03) | Preguntar si los paga el comprador; en ese caso sumar ~3 % + IVA al coste total |
| Anuncio «para derribar» / «oportunidad de inversión» (idealista:108028426, 2026-12-03) | Grupo A 🔴 por declaración del vendedor. Comparar reformar (800–1.200 €/m²) con derribar y construir (1.300–1.800 €/m², `07-costes-reforma.md`): con el precio de un solar en ciudad, casi nunca cabe en 240k |
| Las coordenadas de idealista son aproximadas (en la consulta al Catastro salen parcelas de varias calles a < 25 m) | No dar por buena una ref. catastral sacada solo de las coordenadas: pedir la dirección |
| Casas de 1990–2005 «para entrar a vivir» con certificado G y sin calefacción | Estructura 🟢, pero contar ventanas + climatización + azotea (~20–40k) como reforma necesaria |
