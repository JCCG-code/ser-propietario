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

- `brain/` (antes `docs/`) es el **brain** de Claude: registro técnico, denso. Las pruebas del sistema son temporales: lo aprendido se pasa al brain y la prueba se borra.
- Markdown con frontmatter y tablas uniformes (columnas fijas), pensado para leerse con **Nuxt Content**.
- Distinguir siempre **dato con fuente** de **estimación/inferencia**.
- Ficheros con `privado: true` en frontmatter **no** deben publicarse en la web.

## App (Nuxt 4 + Nuxt UI 4)

- **Lo principal son las opciones de vivienda** (anuncios que el usuario considera): cada una con su veredicto. El ranking de barrios es el **motor** que alimenta ese veredicto; va en una pestaña secundaria («Motor») para ajustarlo, no es protagonista. Sin mapa.
- La raíz del proyecto es la app Nuxt: código en `app/` (estructura de Nuxt 4), dependencias con **pnpm**.
- Arrancar: `pnpm dev` (si el puerto 3000 está ocupado, Nuxt usa el 3001). Comprobar: `pnpm lint` y `pnpm typecheck`.
- La app lee directamente `data/processed/barrios/ranking.json` y `pesos.json`. Recalcula el ranking en el navegador (`app/utils/ranking.ts`) con la misma fórmula que `tools/barrios/score.py`. **Si cambia la fórmula en uno, cambiarla en el otro.**
- Secciones: Viviendas (principal, en `/`, con scroll infinito, no paginador; detalle en `/viviendas/<fuente>/<id>`; lee `data/viviendas/anuncios.json` vía `server/api/viviendas.get.ts`; nota = zona·dinero·extras con pesos `vivienda` de `pesos.json`, en `app/utils/viviendas.ts`), Motor = ranking de barrios (hecho, en `/motor`), Guía de calidad (pendiente). El texto en lenguaje llano irá en `content/`; `brain/` sigue siendo la fuente de verdad técnica.
- Los pesos que el usuario cambie en la app se guardan en `localStorage` del navegador, no en `pesos.json`.

## Trabajo futuro (fuera de alcance por ahora)

- ~~Ranking de barrios~~ → **terminado (2026-12-02, pesos v3 con penalización por inundable y suelo rústico)**: `brain/barrios/` + `data/processed/barrios/` (ranking completo de 67 zonas, `pesos.json` editable). Sin lista corta: el usuario quiere ver todas las opciones; la app permitirá cambiar pesos.
- Rastreo de viviendas: skill `/scan-living` (`.claude/skills/scan-living/SKILL.md`), fuentes en `data/viviendas/fuentes.json`, scripts en `tools/viviendas/`. idealista y fotocasa solo desde Chrome (nunca curl). Los filtros se editan en la app (botón «Escanear») y se guardan en `fuentes.json`. Puente web → Claude Code por ficheros en `.claude/puente/` (`/scan-living escucha`, `tools/viviendas/escucha.sh`, `server/api/scan/`).
- App: Guía de calidad en lenguaje llano (`content/`), publicar en internet sin ficheros `privado: true`.
