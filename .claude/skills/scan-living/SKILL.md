---
name: scan-living
description: Rastrea viviendas en venta en Córdoba capital (idealista, fotocasa, obranuevaencordoba y las webs de data/viviendas/fuentes.json) con varios subagentes, las une en data/viviendas/anuncios.json y resume novedades. También «/scan-living analiza <clave>» para el análisis a fondo de una vivienda, y «/scan-living añade <url>» para sumar una web nueva.
---

# /scan-living

La app (`app/`) enseña las viviendas de `data/viviendas/anuncios.json`. Esta skill lo mantiene al día.
Pipeline: **extraer** (por fuente, en lotes) → **unir** (`tools/viviendas/normaliza.py`) → **resumir**.

## Modos

| Invocación | Qué hace |
|---|---|
| `/scan-living` | Escaneo completo de todas las fuentes activas |
| `/scan-living <fuente>` | Solo esa fuente (p. ej. `/scan-living fotocasa`) |
| `/scan-living analiza <clave>` | Análisis a fondo de una vivienda (`fuente:id`) con el brain |
| `/scan-living añade <url>` | Añadir una web nueva como fuente |

## 1. Escaneo

1. Leer `data/viviendas/fuentes.json`. Ignorar las fuentes con `"activa": false`.
2. **Fuentes `modo: "script"`**: ejecutar su `comando` directamente con Bash, sin subagente.
3. **Fuentes `modo: "navegador"`**: idealista y fotocasa bloquean el acceso automatizado desde la terminal. Se leen desde el Chrome del usuario, como un usuario normal: **nunca** con curl, falsificando el User-Agent ni saltando captchas.
   - Lanzar **un subagente por lote** de `lote_paginas` páginas (`Agent`, `subagent_type: general-purpose`), con el prompt de §1.1.
   - Primer lote de cada fuente: páginas 1–`lote_paginas`. Su informe trae `total` (anuncios en el portal). Páginas totales = ⌈total / por_pagina⌉. Lanzar los lotes siguientes.
   - **Fuentes distintas en paralelo; lotes de una misma fuente, de uno en uno** (para no saturar el portal).
   - Si un subagente informa de **captcha o bloqueo**: parar esa fuente, no reintentar. Avisar al usuario en el resumen; puede que tenga que abrir el portal y resolverlo él.
4. Progreso para la barra de estado: `.claude/progreso/scan-<fuente>.json` → `{"label": "Scan <fuente>", "done": páginas_hechas, "total": páginas_totales}`. Borrarlo al acabar o al fallar.
5. Al terminar todas las fuentes: `PYTHONIOENCODING=utf-8 python tools/viviendas/normaliza.py data`.
6. **Resumen al usuario** (corto, sin listar cientos de viviendas):
   - Por fuente: leídos / total del portal y errores.
   - Candidatas activas y cuántas son nuevas desde el último escaneo.
   - Bajadas de precio en candidatas (`historial_precio`).
   - Retiradas.
   - Las 5–10 candidatas nuevas más interesantes según el motor: barrio con buena nota, coste ≤ 220k, cochera o exterior.
7. Commit en git: `scan: <fecha> — N candidatas` (solo `data/viviendas/`).

### 1.1 Prompt del subagente de un lote

Sustituir `<…>` con los valores de `fuentes.json`.

```
Extrae anuncios de <nombre> (páginas <DESDE>–<HASTA>) desde el Chrome del usuario.
Proyecto: C:/Users/jccua/Documents/claude-workspace/ser-propietario (usa rutas relativas a él).

1. Carga las herramientas de Chrome con ToolSearch (una sola llamada):
   select:mcp__claude-in-chrome__tabs_context_mcp,mcp__claude-in-chrome__tabs_create_mcp,mcp__claude-in-chrome__navigate,mcp__claude-in-chrome__javascript_tool,mcp__claude-in-chrome__tabs_close_mcp
2. tabs_context_mcp (createIfEmpty: true). Después crea TU pestaña con tabs_create_mcp y navega a: <abrir>
3. Lee tools/viviendas/extractores/comun.js y <extractor>, y ejecuta su contenido tal cual con javascript_tool en tu pestaña (primero comun.js, luego el extractor).
4. Ejecuta con javascript_tool: await <llamada con DESDE y HASTA sustituidos>
   Tarda unos segundos por página. Devuelve {paginas, items, total, errores}.
   Si "errores" menciona captcha o bloqueo: NO reintentes. Cierra la pestaña e informa.
5. Saca los datos por trozos de 60: javascript_tool → __trozo(0, 60), __trozo(60, 60), …
   Guarda cada trozo TAL CUAL (es una lista JSON) con Write en .cache/scan/<fuente>-<DESDE>-<n>.json (n = 0, 1, 2…).
   No resumas ni modifiques los datos.
6. Ejecuta: python tools/viviendas/junta_lote.py <fuente> <DESDE> <HASTA> <total> <paginas> [errores…]
7. Cierra tu pestaña con tabs_close_mcp.
8. Informa en una línea: fuente, páginas leídas, anuncios, total del portal, errores.
No abras anuncios individuales, no hagas clic en nada del portal, no rellenes formularios.
```

## 2. Análisis a fondo — `/scan-living analiza <clave>`

Para una vivienda concreta (la elige el usuario, o una candidata destacada).

1. Leer la vivienda en `data/viviendas/anuncios.json`.
2. Abrir el anuncio en Chrome y leer el texto completo, las características y la memoria de calidades si es obra nueva. Consultar el Catastro por dirección o referencia si se puede.
3. Aplicar `brain/calidad/criterio-evaluacion.md` completo: descartes, elementos A–E con 🟢🟡🔴❓, costes con `07-costes-reforma.md`, margen de presupuesto (§5 paso 4b) y lecciones (§7).
4. Escribir `data/viviendas/analisis/<fuente>-<id>.json`:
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
5. Ejecutar `normaliza.py` para que la app lo muestre.
6. Si se aprende algo nuevo y general, añadirlo a `brain/` con su fuente.

## 3. Añadir una fuente — `/scan-living añade <url>`

1. Ver cómo publica los anuncios esa web, con Chrome si hace falta.
   - **Sin protección antibots** (por ejemplo WordPress): script Python en `tools/viviendas/<id>.py`, con `modo: "script"`. Modelo: `obranueva.py`.
   - **Con protección**: extractor JS en `tools/viviendas/extractores/<id>.js`, con `modo: "navegador"`. Modelo: `fotocasa.js`. Debe rellenar `window.__scan.items` con los mismos campos.
2. Campos mínimos por anuncio: `id`, `precio`, `m2`, `hab`, `tipo`, `zona` o `lat`/`lon`, `img`, `url` (si no se deduce del id) y `marcas` (usar `__marcas(texto)`).
3. Si la URL de una vivienda no sale del id, ajustar `url_abs` / `img_abs` en `normaliza.py`.
4. Probar con 1–2 páginas, añadir la fuente a `fuentes.json` y confirmar al usuario.

## Reglas

- Respetar los portales: pausas de 2,5–4 s entre páginas (ya las ponen los extractores), lotes de una misma fuente en serie, sin reintentar captchas.
- Las fotos no se descargan: la app las enlaza desde el portal.
- `data/` se puede modificar libremente.
