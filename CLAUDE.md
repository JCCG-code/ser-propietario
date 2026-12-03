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
- Las viviendas escaneadas están en **PostgreSQL**, no en ficheros. `data/viviendas/db.sql` es su volcado (se commitea tras cada escaneo).

## Criterios del usuario

- Ciudad: Córdoba capital. Zona concreta: pendiente (se acotará en el análisis de barrios).
- Tipología: pisos (incl. bajos con patio, áticos, terrazas) **y casas** — al mismo nivel. Siempre ha vivido en casa.
- Mínimo **2 dormitorios**. Vive solo con dos gatos → **exterior obligatorio**: terraza, azotea, patio o jardín (el balcón no cuenta; 2026-12-03). Casa cuyo anuncio no lo dice → «por revisar»: lo marca él mirando las fotos.
- Lo que exige en sus filtros (exterior, cochera) **filtra, no puntúa**; y no es cosa del barrio, sino de cada vivienda.
- **Presupuesto total (compra + impuestos + gastos + reforma): 220.000 €** como objetivo. Hasta **240.000 €** solo para la minoría (~5 %) de casas/pisos que de verdad merezcan la pena; > 240k no.
- **Tope de reforma: 1.200 €/m²** (cifra de "reforma top" según su tío arquitecto). Por encima → descartar.
- Estas cifras son **su configuración** (tabla `usuario`, editable en Ajustes), no reglas de la app: cada usuario tendrá las suyas. En el código no hay presupuestos fijos.
- Ámbito de la app: solo Córdoba capital. Las reglas fiscales (ITP, IVA + AJD de Andalucía) y la reforma orientativa por estado sí son de la app (`server/utils/normaliza.ts`).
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
- Arrancar: `pnpm dev` (si el puerto 3000 está ocupado, Nuxt usa el 3001). Antes comprueba Docker Engine, arranca PostgreSQL (`docker compose`, puerto 5433, solo local, `restart: "no"`) y aplica migraciones; si Docker no está en marcha, para con un mensaje. `pnpm db:stop` para la base de datos.
- Comprobar: `pnpm lint`, `pnpm typecheck` y `pnpm test` (vitest: normaliza, valora y los lectores con páginas guardadas).
- **Base de datos**: tablas definidas solo en `server/db/schema.ts` (Drizzle). `pnpm db:generate` crea la migración y `pnpm db:migrate` la aplica. Las tablas comunes son `anuncio` (`fuente:id`), `cambio` y `escaneo`. Las de cada usuario cuelgan de `usuario` (de momento uno, sin inicio de sesión): ajustes, pesos, `vivienda`/`vivienda_anuncio` (agrupación y marcas), `duplicado` y `analisis`.
- **Valoración**: `shared/utils/valora.ts` (filtros, presupuesto y nota del usuario) y `shared/utils/ranking.ts` (motor de barrios). Se comparten entre la app y el servidor. La fórmula del motor debe coincidir con `tools/barrios/score.py`: **si cambia en uno, cambiarla en el otro.**
- **Escaneo = extensión de Chrome** (`extension/`, ver su README): un motor común (`sw.js`) y un lector probado por web (`extension/lectores/<id>.js`). Gasta 0 tokens. Un solo botón, «Escanear» (decisión del usuario 2026-12-03: leer el listado entero no gasta tokens, solo tiempo): por web, lee el listado entero (superficie, precio, dormitorios y baños ya van en la URL; en idealista también la cochera), guarda todas las nuevas que pasan los filtros del usuario, actualiza las guardadas que salen, calcula huellas de fotos y, si el listado se leyó entero, abre una a una las guardadas que no salieron → vivo, retirado o «no se sabe». La API de escaneos está en `server/api/escaneos/`; el proceso, en `server/utils/escaneos.ts`.
- **Misma casa en varios anuncios**: sugerencias que el usuario confirma (entre webs: mismos m², dormitorios y precio ±1 %; en la misma web: mismo precio, <500 m, m² ±10 %); fotos iguales (huella dHash que calcula la extensión) → se juntan solas en segunda mano. Obra nueva: obranuevaencordoba se parte en un anuncio por piso de la tabla de la promoción (con plano), y el piso de fotocasa/idealista se empareja con su fila. Edición a mano: juntar, separar, eliminar (= lista negra del usuario, se saca en Ajustes) y anuncio principal; todo con Ctrl+Z / Ctrl+Y (`app/composables/useDeshacer.ts`). No se guarda el texto de los anuncios (basta el enlace). Teléfono solo donde la web lo da sin registrar un contacto (obranuevaencordoba; en idealista y fotocasa, botón al anuncio).
- **Escaneo diario** (opcional, Ajustes): la extensión escanea sola a la hora elegida y el servidor manda un correo solo si hay novedades (ver `extension/README.md`).
- Un solo método de lectura (mantenibilidad): nada de curl, Python ni subagentes para descargar webs. Una web nueva = un lector nuevo (`/vivienda añade <url>`).
- Secciones: Viviendas (principal, en `/`, una tarjeta por vivienda, scroll infinito; detalle en `/viviendas/<id>`), Ajustes (`/ajustes`), Motor (`/motor`), Guía de calidad (pendiente). El texto en lenguaje llano irá en `content/`; `brain/` sigue siendo la fuente de verdad técnica.

## Trabajo futuro (fuera de alcance por ahora)

- ~~Ranking de barrios~~ → **terminado (2026-12-02; pesos v5 desde 2026-12-03: sin cochera, acceso con Ronda Oeste + A-4 + A-45)**: `brain/barrios/` + `data/processed/barrios/` (ranking completo de 67 zonas, `pesos.json` editable). Sin lista corta: el usuario quiere ver todas las opciones; la app permitirá cambiar pesos.
- ~~Rastreo de viviendas por subagentes~~ → sustituido (2026-12-03) por la extensión de Chrome + PostgreSQL. Claude: `/vivienda analiza <clave>` y `/vivienda añade <url>` (`.claude/skills/vivienda/SKILL.md`).
- v2: más webs (pisos.com, habitaclia, yaencontre, milanuncios, portales de bancos), inicio de sesión y varios usuarios.
- App: Guía de calidad en lenguaje llano (`content/`), publicar en internet sin ficheros `privado: true`.
