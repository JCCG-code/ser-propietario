# Ranking de barrios de Córdoba

> Sources: Investigación de Claude para ser-propietario, 2026-12-02
> Raw: [ranking.md](../../raw/barrios/2026-12-10-brain-ranking.md)
> Updated: 2026-12-10

## Overview

Estado del ranking (pesos v3), dónde están los datos completos y avisos de fiabilidad.

> **Status: Outdated** (2026-12-03)
> Los pesos van por la v5 (2026-12-03): fuera el criterio aparcamiento/cochera y el acceso sube al 25 %. La fórmula vigente y el historial de versiones están en [Criterio del ranking de barrios](criterio-ranking.md) (investigación de Claude para ser-propietario).

**67 zonas** puntuadas: los 64 barrios oficiales (sin polígonos industriales) + Alcolea, Villarrubia y El Higuerón. Las pedanías y parcelaciones sin precio de idealista quedan fuera.

## Dónde está el ranking completo

| Qué | Dónde |
|---|---|
| Ranking completo con todos los subíndices | `data/processed/barrios/ranking.json` / `ranking.csv` (Excel, separador `;`) |
| Pesos (editables por la app) | `data/processed/barrios/pesos.json` |
| Ficha por barrio | `data/processed/barrios/fichas/<barrio>.md` |
| Fórmula | `criterio-ranking.md` |

El usuario quiere ver **todas** las opciones: no hay lista corta ni corte de "top N". La app mostrará el ranking completo y permitirá cambiar los pesos.

## Avisos de fiabilidad

1. **Precio por subzona, no por barrio**: idealista da ~25 subzonas; varios barrios comparten precio. En obra nueva (Camino de Turruñuelos, Huerta de Santa Isabel Oeste) el precio real es mayor que el asignado.
2. **Campo de la Verdad‑Miraflores**: el límite OSM recoge sobre todo la franja junto al río con edificios recientes (año mediano 2000, muestra de 337 viviendas); el barrio tradicional es de los 50–60. Su nota de construcción probablemente está inflada.
3. **Aparcamiento**: estimación por barrio; la cochera de cada vivienda se verifica en el anuncio.
4. **Seguridad**: binaria (zona desfavorecida sí/no), criterio en `criterio-ranking.md` §2.3.
5. **Verde**: arbolado OSM incompleto.
6. **Riesgo**: desde la v3 restan puntos la zona inundable (SNCZI) y el % de viviendas en suelo rústico. El Higuerón pasa del puesto 3 al 56 en pisos. Aun así, su precio medio sigue rebajado por las parcelas no hipotecables, así que su nota de precio está inflada. Villarrubia tiene bastante menos riesgo que El Higuerón, pero no cero (5 % de viviendas en zona T100, 5 % en suelo rústico).
7. **La nota es de la zona, no de la vivienda**: un barrio con nota media puede tener la mejor oportunidad (prueba 2026-12-02: piso de La Viñuela, barrio #49, era el que mejor cuadraba con el presupuesto). Nunca descartar una vivienda solo por la nota del barrio.
8. **Subzona de idealista ≠ barrio OSM en los bordes**: idealista ubica algunas casas de Fray Albino en «Campo de la Verdad» (1.283 €/m²), mientras el ranking asigna Fray Albino a «Sector Sur – Santa Cruz» (1.238 €/m²). Diferencia pequeña; al analizar un anuncio, usar el barrio real de la dirección.
9. **Acceso**: tiempos sin tráfico desde un punto del barrio. Alcolea (14,9') y Villarrubia (14,0') están en el límite de 15' a la Ronda.

## Pendiente

- Afinar precios con anuncios reales.
- Validación del usuario sobre el terreno.
- App Nuxt que muestre el ranking completo y permita cambiar pesos.
