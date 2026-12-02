# ser-propietario

Proyecto personal de búsqueda y compra de vivienda en **Córdoba capital (España)**.

## Fuente de verdad

`brain/calidad/` es la **fuente de verdad** sobre calidad constructiva: materiales, criterio de evaluación, costes de reforma, obra nueva. Antes de analizar cualquier anuncio, visita, obra nueva o reforma, partir de:

1. `brain/calidad/criterio-evaluacion.md` — regla de veredicto (🟢/🟡/🔴, descartes, tope de reforma).
2. Las fichas por elemento (`brain/calidad/0*.md`).
3. `brain/calidad/caso-referencia-casa-actual.md` — patrón de calibración ("algo así no está mal").

Si se investiga algo nuevo, se **añade o corrige en `brain/calidad/`** (con fuente), no solo en la conversación.

## `data/` — datos descargados y derivados

- `data/raw/` guarda las descargas originales (OSM, Catastro, idealista, SNCZI). Son lentas: no repetirlas sin motivo.
- `data/processed/` guarda las métricas derivadas y los rankings.
- Claude puede modificar y regenerar `data/` libremente (decisión del usuario, 2026-12-02).
- Scripts que generan `data/`: `tools/barrios/` (ver su README).

## Criterios del usuario

- Ciudad: Córdoba capital. Zona concreta: pendiente (se acotará en el análisis de barrios).
- Tipología: pisos (incl. bajos con patio, áticos, terrazas) **y casas** — al mismo nivel. Siempre ha vivido en casa.
- Mínimo **2 dormitorios**. Vive solo con dos gatos → **exterior deseable** (balcón, terraza, patio).
- **Presupuesto total (compra + impuestos + gastos + reforma): 220.000 €** como objetivo. Hasta **240.000 €** solo para la minoría (~5 %) de casas/pisos que de verdad merezcan la pena; > 240k no.
- **Tope de reforma: 1.200 €/m²** (cifra de "reforma top" según su tío arquitecto). Por encima → descartar.
- Lo que importa es **material y calidad**, no la época.
- El usuario no es experto.

## Convenciones de `brain/`

- `brain/` (antes `docs/`) es el **brain** de Claude: registro técnico, denso. Pruebas y análisis de anuncios van en `pruebas/`, no aquí.
- Markdown con frontmatter y tablas uniformes (columnas fijas), pensado para leerse con **Nuxt Content**.
- Distinguir siempre **dato con fuente** de **estimación/inferencia**.
- Ficheros con `privado: true` en frontmatter **no** deben publicarse en la web.

## Trabajo futuro (fuera de alcance por ahora)

- **Web Nuxt + Nuxt UI** que consuma `brain/` y explique en lenguaje llano para no expertos.
- ~~Ranking de barrios~~ → **terminado (2026-12-02, pesos v3 con penalización por inundable y suelo rústico)**: `brain/barrios/` + `data/processed/barrios/` (ranking completo de 67 zonas, `pesos.json` editable). Sin lista corta: el usuario quiere ver todas las opciones; la app permitirá cambiar pesos.
- **Web Nuxt + Nuxt UI**: debe mostrar el ranking completo y permitir cambiar los pesos (`pesos.json`) recalculando con los subíndices de `ranking.json`.
