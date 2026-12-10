# data/ — base de conocimiento del proyecto

> Claude puede modificar y regenerar `data/` libremente (decisión del usuario, 2026-12-02).

| Carpeta | Contenido | Origen | Fecha de descarga |
|---|---|---|---|
| `raw/osm/` | Límites de barrios/distritos, lugares, Ronda Oeste, servicios, árboles, vías principales (JSON de Overpass) | OpenStreetMap (ODbL) | 2026-12-02 |
| `raw/osm/queries/` | Consultas Overpass exactas que generaron cada JSON | — | 2026-12-02 |
| `raw/catastro/edificios/` | Edificios del Catastro (GML INSPIRE) por barrio; `_tN` = trozos de una misma zona | Catastro, WFS INSPIRE BU | 2026-12-02 |
| `raw/idealista/` | Precios de venta €/m² por distrito y subzona, noviembre 2026 (copiados del navegador, con URL por fila) | idealista | 2026-12-02 |
| `processed/barrios/` | `access.json` (tiempos andando/coche), `amen_stats.json` (servicios, verde, ruido proxy), `catastro_stats.json` (épocas y tipología), `ranking.json`/`ranking.csv` (67 zonas, con subíndices 0–100), `pesos.json` (pesos v3 + penalizaciones, editables por la app), `riesgo_stats.json` (inundable y suelo rústico), `poligonos.json` (contorno de cada barrio, para situar anuncios; `tools/barrios/poligonos.py`), `fichas/` (una ficha Markdown por barrio, `tools/barrios/fichas.py`; antes en `brain/barrios/fichas/`) | Scripts de `tools/barrios/` | 2026-12-02 |
| `processed/obra-nueva/` | Fotos fechadas de las promociones de obra nueva libre (no VPO) de Córdoba capital: `promociones-AAAA-MM-DD.json` (datos) y `.md` (tabla), con precio, estado, entrega y avisos | Skill `/obra-nueva` (navegando con Chrome: idealista, otros portales, promotoras, prensa) | 2026-12-04 |

Cómo se generan: `tools/barrios/README.md`. Cómo se interpretan: `brain/wiki/barrios/criterio-ranking.md`.

| Carpeta (añadido 2026-12-02) | Contenido | Origen |
|---|---|---|
| `raw/inundabilidad/` | `Zi_laminas_q10/q100/q500.json` — láminas de inundación del SNCZI, entorno de Córdoba | WFS MITECO |
| `raw/catastro/pedanias/` | 108 teselas de edificios del Catastro en un radio de ~1,5 km de El Higuerón, Villarrubia y Alcolea | `tools/barrios/pedanias_dl.py` |

## Viviendas

Las viviendas escaneadas **no** viven en ficheros: están en PostgreSQL (Docker, ver `docker-compose.yml` y `server/db/schema.ts`).
`viviendas/db.sql` es el volcado de la base de datos que se hace y se commitea tras cada escaneo (`pnpm db:dump`); para restaurarlo en una base de datos vacía: `pnpm db:restore`.
Las tablas con datos personales (`perfil`; lista en `TABLAS_PRIVADAS` de `scripts/db.mjs`) van al volcado sin sus filas: estas se guardan en `privado/privado.sql`, **fuera de Git**, y `pnpm db:restore` las carga si existe.
