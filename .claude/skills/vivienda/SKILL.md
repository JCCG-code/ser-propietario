---
name: vivienda
description: Trabajo de Claude sobre las viviendas de «Ser propietario» (Córdoba capital). «/vivienda analiza <clave>» hace el análisis a fondo de un anuncio con el brain de calidad y lo guarda en la base de datos; «/vivienda añade <url>» escribe y prueba el lector de una web nueva para la extensión. El escaneo NO es de Claude: lo hace la extensión de Chrome desde la app (0 tokens).
---

# /vivienda

El escaneo de webs lo hace la **extensión de Chrome** (`extension/`), lanzada desde la app con «Escanear». No gasta tokens y Claude no interviene. Esta skill cubre lo que sí necesita a Claude.

| Invocación | Qué hace |
|---|---|
| `/vivienda analiza <clave>` | Análisis a fondo de un anuncio (`fuente:id`) con el brain de calidad (§1) |
| `/vivienda añade <url>` | Lector nuevo para una web, con su test (§2) |

Base de datos: PostgreSQL en Docker (`pnpm db:up`). Tablas en `server/db/schema.ts`. Para consultar a mano:
`docker compose exec -T db psql -U ser -d ser_propietario -c "select clave, precio, barrio from anuncio where …"`.

## 1. Análisis a fondo — `/vivienda analiza <clave>`

1. Leer el anuncio de la base de datos (tabla `anuncio`, columna `clave`) y la configuración del usuario (tabla `usuario`: presupuesto y `reforma_tope_m2`).
2. Abrir el anuncio en Chrome y leer el texto completo, las características y la memoria de calidades si es obra nueva. Consultar el Catastro por dirección o referencia si se puede.
   - **Obra nueva de obranuevaencordoba: leer también el dossier comercial.** Está en la página de la promoción («Puedes descargarte el dossier comercial … clicando este enlace», suele ser un PDF de Dropbox). Trae las calidades detalladas (estructura, fachada, cubierta, ventanas, instalaciones), mucho más que la «Memoria de calidades» de una página, y los planos de todos los pisos con la letra pequeña (licencia, fase de venta). Si el usuario ya lo tiene en `Descargas`, usar esa copia: `pdftotext -layout` y leer las páginas de texto (los planos se reconocen por «SUPERFICIE ÚTIL VIVIENDA»). Si el dossier y la memoria se contradicen, anotarlo como pregunta.
3. Aplicar `brain/wiki/calidad/criterio-evaluacion.md` completo: descartes, elementos A–E con 🟢🟡🔴❓, costes con `07-costes-reforma.md`, margen frente al presupuesto **del usuario** (§5 paso 4b) y lecciones (§7).
4. Escribir el análisis en un fichero temporal (en el scratchpad) con este formato y guardarlo con `node scripts/analisis.mjs <fichero>`:
   ```json
   {
     "clave": "fuente:id", "fecha": "AAAA-MM-DD",
     "veredicto": "verde|amarillo|rojo|condicionado",
     "titular": "una frase en lenguaje llano",
     "resumen": "2-4 frases en lenguaje llano",
     "elementos": [{"grupo": "A", "elemento": "Estructura", "nota": "🟢|🟡|🔴|❓", "porque": "…"}],
     "reforma": {"partidas": [{"partida": "…", "min": 0, "max": 0}], "total_min": 0, "total_max": 0},
     "coste_total": {"min": 0, "max": 0},
     "preguntas": ["qué preguntar o pedir al vendedor"],
     "a_favor": ["…"], "en_contra": ["…"]
   }
   ```
5. La app lo muestra en la ficha de la vivienda al recargar.
6. Si se aprende algo nuevo y general, entra en el brain con la skill `karpathy-llm-wiki` (*Ingest*, raíz `brain/`): la fuente a `brain/raw/calidad/` (si sale del propio análisis, un extracto con la clave del anuncio y la fecha) y la lección al artículo (`criterio-evaluacion.md` §7). Si me equivoqué en algo, a `brain/agente/errores.md`.

## 2. Añadir una web — `/vivienda añade <url>`

Todas las webs se leen igual: con la extensión, desde el Chrome del usuario. Lo único propio de cada web es su **lector** (`extension/lectores/<id>.js`). El formato está en `extension/README.md`; el modelo más simple es `obranuevaencordoba.js` y el más completo es `idealista.js`.

1. Ver con Chrome cómo publica los anuncios: listado paginado, JSON embebido o sitemap, y cómo se ve un anuncio borrado.
2. Escribir `extension/lectores/<id>.js` con `inicio`, `pagina`, `anuncio`, `parseListado` y `parseAnuncio`. Cada item debe llevar los campos de `ItemLeido` (`server/utils/normaliza.ts`): como mínimo `id`, `url` (absoluta), `precio`, `m2`, `hab`, `tipo`, `zona` o `lat`/`lon`, `img` y `marcas` (con `__comun.marcas(texto)`).
3. Registrarlo en la extensión:
   - en `manifest.json` → `host_permissions`;
   - en `sw.js` → `importScripts`;
   - en la app → `shared/utils/webs.ts`.
4. Guardar páginas reales como pruebas: con la extensión recargada y la app abierta, ejecutar en la consola de la app `fixture('<id>', 'listado', '<url>')`, y lo mismo con `anuncio-vivo` y `anuncio-retirado`. Añadir el caso a `tests/lectores.test.ts` y pasar `pnpm test`.
5. Subir la versión en `manifest.json` y avisar al usuario de que recargue la extensión en `chrome://extensions`. La web queda disponible en Ajustes para todos los usuarios.

Los modelos 3D para pasear tienen su propia skill: `/generate-blender-model <plano>`.

## Reglas

- Respetar las webs: 3–5 s entre páginas (lo pone `sw.js`), una web detrás de otra. Si hay captcha, la extensión para y avisa: nunca intentar saltarlo.
- Las fotos no se descargan: la app las enlaza desde la web.
- No volver a escanear con subagentes ni con curl: todo el escaneo pasa por la extensión.
