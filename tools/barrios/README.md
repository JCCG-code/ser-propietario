# tools/barrios — scripts del ranking de barrios

> Todos escriben en `data/` (Claude puede regenerarlo libremente, ver `CLAUDE.md`). Las descargas son lentas: no repetirlas sin motivo.

Ejecutar desde la raíz del proyecto, en este orden. Requiere Python 3 y `shapely` (`pip install shapely`).

| # | Script | Lee | Escribe | Red |
|---|---|---|---|---|
| 1 | `ovp.py <consulta> <salida>` | `data/raw/osm/queries/*.txt` | `data/raw/osm/*.json` | Overpass API (con reintentos y servidores espejo) |
| 2 | `access.py data/raw/osm data/processed/barrios` | `bound.json`, `admin.json`, `entries.json`, `autovia.json` | `processed/barrios/access.json` | OSRM `routing.openstreetmap.de` (pie y coche) |
| 3 | `amen.py data/raw/osm data/processed/barrios` | `access.json`, `amen.json`, `trees.json`, `roads.json` | `processed/barrios/amen_stats.json` | — |
| 4 | `catastro.py data/raw/osm data/raw/catastro/edificios data/processed/barrios` | `access.json`, `bound.json` | `raw/catastro/edificios/*.xml` (solo si faltan), `processed/barrios/catastro_stats.json` | Catastro INSPIRE WFS (solo para XML que falten) |
| 5 | `score.py data/processed/barrios` | `access.json`, `amen_stats.json`, `catastro_stats.json`, **`pesos.json`** | `processed/barrios/ranking.json`, `ranking.csv` | — |
| 5a | `pedanias_dl.py data/processed/barrios data/raw/catastro/pedanias` | `access.json` | `raw/catastro/pedanias/*.xml` (108 teselas, radio ~1,5 km) | ~12 min |
| 5b | `riesgo.py data/raw data/processed/barrios` | `raw/inundabilidad/*.json`, catastro, `ranking.json` (lista de zonas) | `processed/barrios/riesgo_stats.json` | — |
| 6 | `fichas.py data/processed/barrios data/processed/barrios/fichas` | `ranking.json` | `data/processed/barrios/fichas/*.md` | — |

Correspondencia consulta → fichero OSM:

| Consulta (`queries/`) | Fichero |
|---|---|
| `bound.txt` | `bound.json` — límites de distritos (admin_level 9) y barrios (10) |
| `entries.txt` | `entries.json` — nodos de entrada a la Ronda Oeste (A‑3050) |
| `autovia.txt` | `autovia.json` — nodos de entrada a las autovías A‑4 y A‑45 (enlaces con calles normales) |
| `ronda.txt` | `ronda.json` — vías de la Ronda Oeste / túnel de los Omeyas |
| `amen.txt` | `amen.json` — supermercados, farmacias, salud, veterinarios, bares, parques |
| `trees.txt` | `trees.json` — árboles mapeados (cobertura incompleta) |
| `roads.txt` | `roads.json` — vías principales (proxy de ruido) |
| `admin.txt` | `admin.json` — barrios, pedanías y urbanizaciones (nodos `place`) |

Los precios de idealista (`data/raw/idealista/precios-venta-2026-11.csv`) se leyeron a mano en el navegador (idealista bloquea descargas automáticas); la asignación barrio → subzona está en `score.py` (diccionario `M`).

Catastro: si el servidor da error con una zona grande, `catastro.py` la pide en 4 trozos (`<barrio>_t0..t3.xml`).

Los pesos del ranking están en `data/processed/barrios/pesos.json` (v5: sin aparcamiento, acceso con autovías). Tras cambiar el riesgo, relanzar `score.py` (paso 5) y `fichas.py`. Inundabilidad descargada con WFS SNCZI: `https://gis.miteco.gob.es/geoserver/agua/wfs?...typeNames=agua:Zi_laminas_q100&outputFormat=application/json&srsName=EPSG:4326&bbox=37.75,-5.0,38.0,-4.6,urn:ogc:def:crs:EPSG::4326`. Barrios sin precio de idealista se excluyen en `score.py`.
