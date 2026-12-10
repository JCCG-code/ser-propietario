# Criterio del ranking de barrios

> Source: brain/barrios/criterio-ranking.md (base de conocimiento anterior, investigación de Claude con sus fuentes citadas dentro; último commit fe666d3 más cambios sin commit del 2026-12-10)
> Collected: 2026-12-10
> Published: 2026-12-03

---
title: Criterio del ranking de barrios
description: Fórmula de puntuación de barrios de Córdoba capital (pesos v5), fuentes de cada indicador y su fiabilidad.
orden: 1
actualizado: 2026-12-03
pesos: v5
---

# Criterio del ranking de barrios

## 1. Restricciones del usuario

| Restricción | Valor |
|---|---|
| Presupuesto total (compra + impuestos + gastos + reforma) | **220.000 €** objetivo · 230–240k solo si compensa · > 240k descartado |
| Edad del usuario | 28 años → **ITP 3,5 %** si vivienda habitual ≤ 150.000 € (art. 43.1.b Tributos Cedidos Andalucía) [F]; si no, 7 %. Proyecto de subir el límite a 200.000 € (prensa: 2027) — **pendiente de BOJA** |
| Mínimo | 2 dormitorios (supuesto de trabajo: ~75 m² construidos para piso) |
| Hipotecable | Obligatorio (ver `../calidad/criterio-evaluacion.md`, descarte 6) |
| Acceso | Al centro **andando** (tolera hasta 45 min); en coche a una **vía rápida**: Ronda Oeste (túnel de los Omeyas) o autovía A-4 / A-45 — **muy importante** |
| Cochera | **Requisito** en sus filtros de búsqueda (Ajustes): todas las viviendas guardadas la tienen, así que no puntúa al barrio |
| Ámbito | Barrios oficiales (OSM admin_level 10, sin polígonos industriales) + Alcolea + Villarrubia + El Higuerón. **Pedanías y parcelaciones sin precio de idealista: excluidas** |

## 2. Fórmula (pesos v5 — 2026-12-03)

Los pesos viven en `data/processed/barrios/pesos.json` y **son editables** (la futura app permitirá cambiarlos y recalcular; los subíndices 0–100 de cada barrio están en `ranking.json`).

**Nota piso (0–100)** = Σ peso × subíndice

| Criterio | Peso | Subíndice |
|---|---|---|
| Construcción | **27 %** | §2.1 |
| Precio | **21 %** | §2.2 |
| Seguridad | **16 %** | §2.3 |
| Acceso | **25 %** | §2.5 |
| Resto de calidad de vida | **11 %** | §2.6 |

Los pesos se normalizan (suman 100 %) en `score.py` y en `shared/utils/ranking.ts`.

**Nota piso** = Σ peso × subíndice **− penalización por riesgo** (§2.7, hasta −40).

**Nota casa (0–115)** = Nota piso + 15 × (% de viviendas unifamiliares). Solo si el barrio tiene ≥ 10 % de unifamiliares.

Historial: v4 → **v5** (petición del usuario, 2026-12-03): fuera el criterio aparcamiento/cochera (la cochera ya es filtro de búsqueda, no distingue barrios); acceso = 50 % Tendillas andando + 50 % coche a la vía rápida más cercana (antes solo Ronda Oeste; ahora también A-4 y A-45) y sube al 25 %; el resto se reparte en la proporción que tenía. Efecto: el casco histórico este (San Pedro, La Magdalena, Ribera…) sube mucho (ya no lo penaliza la cochera y está a ~2–3 min de la A-4 por el puente del Arenal); barrios nuevos del norte y oeste (El Brillante, Asomadilla, Electromecánicas…) bajan. v2 → v3 (petición del usuario): la zona inundable y el riesgo de no ser hipotecable (parcelaciones en suelo rústico) restan puntos. v1 (30 construcción / 25 precio / 25 vida / 20 acceso, con seguridad y aparcamiento dentro de vida y veterinario incluido) → v2 por petición del usuario: aparcamiento/cochera determinante, seguridad muy importante, sombra poco relevante si el aislamiento es correcto, veterinario fuera, servicios poco relevantes (con coche y cerca de la Ronda se llega a todo).

### 2.1 Construcción — Catastro INSPIRE

`Σ (% viviendas en tramo × factor)`: ≥ 2006 → 1,00 · 1980–2005 → 0,75 · 1960–1979 → 0,45 · 1940–1959 → 0,40 · < 1940 → 0,50. Motivos en `../calidad/criterio-evaluacion.md` §6. Mide la época como indicador de material probable; la calidad real se evalúa vivienda a vivienda.

### 2.2 Precio — idealista, noviembre 2026

`100 × (2.600 − €/m²) / 1.500`, acotado a 0–100. Cada barrio se asigna a la subzona de idealista que lo contiene (diccionario `M` en `tools/barrios/score.py`).

### 2.3 Seguridad

100 por defecto; **30** si el barrio está en el mapa de zonas desfavorecidas de la Estrategia Regional Andaluza para la Cohesión e Inclusión Social (Junta de Andalucía, BOJA 172, 5‑9‑2018), que en Córdoba capital incluye "Barriada Las Palmeras", "Distrito Sur Córdoba" y "Las Moreras"; lo recoge el Ayuntamiento en el BOP de Córdoba de 15‑11‑2023 (nº 4.884/2023). Criterio aplicado: Palmeras, Moreras, Sector Sur, Polígono Guadalquivir y Fray Albino. (La delimitación exacta de "Distrito Sur" es por secciones censales no publicadas en esos documentos; el usuario decidió mantener este criterio.)

### 2.4 Aparcamiento / cochera — retirado en v5

Era `30 + 0,4 × % viviendas post‑1980 + 0,4 × % unifamiliares` (× 0,5 en el Distrito Centro). Se quitó porque el usuario exige cochera en sus filtros de búsqueda: todas las viviendas guardadas la tienen y estimar la probabilidad por barrio ya no aporta.

### 2.5 Acceso — rutas OSRM sobre OpenStreetMap

50 % andando a las Tendillas (≤ 15 min → 100; 45 min → 0) + 50 % coche a la entrada más cercana de una **vía rápida** (≤ 5 min → 100; ≥ 15 min → 0): Ronda Oeste A‑3050 (consulta `entries.txt`) o autovías A‑4 y A‑45 (consulta `autovia.txt`: enlaces `motorway_link` con calles normales, 13 entradas tras juntar las de < 400 m). Rutas OSRM sobre OpenStreetMap, tiempos sin tráfico. `access.json` guarda `coche_ronda_min`, `coche_autovia_min` y `coche_via_rapida_min` (el mínimo). [dato OSM/OSRM, descargado 2026-12-03]

### 2.6 Resto de calidad de vida

| Subfactor | Peso | Indicador | Fiabilidad |
|---|---|---|---|
| Ruido | 45 % | 100 − 2,5 × bares a ≤ 300 m (máx −50) − vía principal cercana (< 75 m: −40; < 150 m: −25; < 300 m: −10) | Media (proxy) |
| Servicios | 35 % | supermercados ≤ 800 m (máx 40) + farmacias ≤ 800 m (máx 30) + salud (≤ 500 m: 30; ≥ 1.500 m: 0) | Alta |
| Árboles y sombra | 20 % | parques ≤ 500 m (máx 70) + árboles mapeados ≤ 400 m (máx 30) | Baja (OSM incompleto) |

Todos los indicadores se miden desde el punto representativo del barrio.

### 2.7 Riesgo (penalización) — `riesgo_stats.json`

Se calcula sobre las viviendas de la muestra del Catastro: en los barrios, las del polígono del barrio; en las pedanías (El Higuerón, Villarrubia, Alcolea), las que están en un radio de unos 1,5 km, para incluir sus parcelaciones.

| Riesgo | Indicador (0–100) | Resta máxima | Fuente |
|---|---|---|---|
| Inundable | `2 × %T10 + 1 × %(T100 − T10) + 0,5 × %(T500 − T100)` de viviendas dentro de la lámina de inundación | **20** | SNCZI, MITECO (WFS `agua:Zi_laminas_q10/q100/q500`, estudios del primer ciclo, 2014–2015) |
| Suelo rústico | `3 × %` de viviendas con referencia catastral rústica (`14900A…`) → proxy de parcelación irregular, a menudo **no hipotecable** | **20** | Catastro INSPIRE |

Resta = 20 × riesgo inundable/100 + 20 × riesgo de suelo rústico/100. Los máximos se pueden editar en `pesos.json` → `penalizaciones`.

Limitaciones:
- El SNCZI modela **inundación fluvial** (crecidas de ríos y arroyos). **No** incluye los encharcamientos por lluvia intensa (inundación pluvial) ni los episodios recientes no cartografiados. En febrero de 2026 hubo desalojos en parcelaciones junto al río (prensa: El Debate, 10‑2‑2026).
- Una vivienda en suelo rústico no es ilegal por definición (por ejemplo, los cortijos), pero en las pedanías lo habitual es la parcelación.
- En cada anuncio se comprueba con la nota simple y la tasación si es hipotecable (`../calidad/criterio-evaluacion.md`, descarte 6).

## 3. Fuentes

- Barrios y distritos: OpenStreetMap (admin_level 9 y 10, municipio INE 14021).
- Construcción: Catastro, WFS INSPIRE de edificios.
- Precio: idealista, informes de precio de venta, noviembre 2026 (`data/raw/idealista/precios-venta-2026-11.csv`).
- Servicios, verde, ruido: OpenStreetMap vía Overpass.
- Rutas: OSRM FOSSGIS (`routing.openstreetmap.de`).
- Inundabilidad: SNCZI (MITECO), `https://gis.miteco.gob.es/geoserver/agua/wfs`.
- Seguridad: Junta de Andalucía, Estrategia Regional Andaluza para la Cohesión e Inclusión Social (2018), y BOP de Córdoba 15‑11‑2023.
- Datos, scripts y reproducibilidad: `data/README.md`, `tools/barrios/README.md`.
