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
| `/scan-living … max N` | Cambia el máximo de nuevas por web en este escaneo (10 por defecto) |
| `/scan-living escucha` | Conecta esta sesión con la app: el botón «Escanear» de la web lanza el escaneo (§4) |
| `/scan-living analiza <clave>` | Análisis a fondo de una vivienda (`fuente:id`) con el brain |
| `/scan-living añade <url>` | Añadir una web nueva como fuente |

## 1. Escaneo

1. `python tools/viviendas/prepara.py [fuente…]`: devuelve los filtros y las fuentes activas con las URLs ya resueltas (las plantillas `{precio}`, `{hab}` y `{dorms_idealista}` de `fuentes.json`). Usar `abrir`, `llamada` y `comando` de su salida. Los filtros se editan desde la app o a mano en `data/viviendas/fuentes.json`.
2. **Fuentes `modo: "script"`**: ejecutar su `comando` directamente con Bash, sin subagente.
3. **Fuentes `modo: "navegador"`**: idealista y fotocasa bloquean el acceso automatizado desde la terminal. Se leen desde el Chrome del usuario, como un usuario normal: **nunca** con curl, falsificando el User-Agent ni saltando captchas.
   - **Un subagente por fuente** (`Agent`, `subagent_type: general-purpose`), con el prompt de §1.1. Fuentes distintas en paralelo.
   - **Ahorro de tokens**: el subagente lee TODAS las páginas dentro del navegador (eso no gasta tokens), pero solo saca de él las `filtros.max_por_escaneo` (10) mejores **nuevas**, más las que hayan bajado de precio. Descartar y puntuar (`__selecciona`, con `motor.js`) también se hace en el navegador.
   - Cada escaneo trae las 10 siguientes mejores que aún no se hayan enviado. Lo enviado se recuerda en el localStorage del portal.
   - Si un subagente informa de **captcha o bloqueo**: parar esa fuente, no reintentar. Avisar al usuario en el resumen; puede que tenga que abrir el portal y resolverlo él.
   - Si cambian los pesos del motor: `normaliza.py` regenera `motor.js` (o `python tools/viviendas/motor_js.py data`).
4. Progreso para la barra de estado: `.claude/progreso/scan-<fuente>.json` → `{"label": "Scan <fuente>", "done": páginas_leídas, "total": páginas_totales}`. Borrarlo al acabar o al fallar.
5. Al terminar todas las fuentes: `PYTHONIOENCODING=utf-8 python tools/viviendas/normaliza.py data`.
6. **Resumen al usuario** (corto):
   - Por fuente: anuncios leídos en el portal, descartados, válidos aún sin enviar, enviados y errores.
   - Las nuevas seleccionadas, con barrio, precio, coste total y nota.
   - Bajadas de precio.
7. Commit en git: `scan: <fecha> — N nuevas` (solo `data/viviendas/`).

### 1.1 Prompt del subagente de una fuente

Sustituir `<…>` con los valores de la salida de `prepara.py`.

```
Escanea <nombre> desde el Chrome del usuario y quédate solo con las <max_por_escaneo> mejores nuevas.
Proyecto: C:/Users/jccua/Documents/claude-workspace/ser-propietario (usa rutas relativas a él).

1. Carga las herramientas de Chrome con ToolSearch (una sola llamada):
   select:mcp__claude-in-chrome__tabs_context_mcp,mcp__claude-in-chrome__tabs_create_mcp,mcp__claude-in-chrome__navigate,mcp__claude-in-chrome__javascript_tool,mcp__claude-in-chrome__computer,mcp__claude-in-chrome__tabs_close_mcp
2. tabs_context_mcp (createIfEmpty: true). Después crea TU pestaña con tabs_create_mcp y navega a: <abrir>
3. Lee y ejecuta tal cual con javascript_tool, en este orden: tools/viviendas/extractores/comun.js, motor.js y <extractor>.
4. Lanza la lectura sin esperar: javascript_tool → __lanza(<llamada>)
5. Cada ~20 s (computer → wait 10, dos veces), consulta __estado(). Actualiza .claude/progreso/scan-<fuente>.json con
   {"label": "Scan <fuente>", "done": paginas, "total": ceil(total / <por_pagina>)}. Sigue hasta que fin sea true.
   Si "errores" menciona captcha o bloqueo: NO reintentes. Borra el progreso, cierra la pestaña e informa.
6. javascript_tool → <seleccion> (tal cual sale de prepara.py: lleva el máximo y los filtros del usuario). Apunta lo que devuelve.
7. Saca los seleccionados con javascript_tool → __trozo(i, 2) para i = 0, 2, 4… (la herramienta corta las respuestas largas hacia los 1.000 caracteres: de 2 en 2 cabe; si aun así sale cortado, de 1 en 1).
   Guarda cada trozo TAL CUAL con Write en .cache/scan/<fuente>-1-<n>.json (n = 0, 1, 2…). No lo resumas ni lo modifiques.
   8. Ejecuta: python tools/viviendas/junta_lote.py <fuente> 1 <paginas> <total> <paginas> [errores…]
9. Solo si el paso 8 ha ido bien: javascript_tool → __confirma()
10. Borra .claude/progreso/scan-<fuente>.json y cierra tu pestaña con tabs_close_mcp.
11. Informa en pocas líneas: lo que devolvió __selecciona, páginas leídas, total del portal y errores.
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

## 4. Puente con la app — `/scan-living escucha`

La app (`/`, botón «Escanear») no puede hablar directamente con Claude Code: se comunican por ficheros en `.claude/puente/` (gitignored).

1. Lanzar con Bash, **en segundo plano** (`run_in_background: true`): `bash tools/viviendas/escucha.sh`
   - Mientras espera no gasta tokens. Escribe un latido en `.claude/puente/escucha.json` cada 5 s; la app lo ve y muestra «Claude conectado».
   - Decir al usuario en una línea que la sesión queda escuchando y que deje Claude Code y Chrome abiertos.
2. Cuando la web pide un escaneo, escribe `.claude/puente/peticion.json` (`{"estado": "pendiente", "pedido": …, "fuentes": null | [ids]}`). El script termina y su salida despierta a esta sesión.
3. Al despertar:
   - Poner `"estado": "en_curso"` en `peticion.json`.
   - Hacer el escaneo de §1 con las fuentes pedidas (todas las activas si `fuentes` es null). Los filtros ya están guardados en `fuentes.json`. La app enseña el progreso leyendo `.claude/progreso/scan-*.json`.
   - Al acabar, escribir `.claude/puente/resultado.json` (`{"fecha": "AAAA-MM-DD HH:MM", "resumen": "una línea: N nuevas, M bajadas, errores"}`) y **borrar** `peticion.json`. La app detecta que ha terminado y recarga las viviendas.
   - Si falla: borrar `peticion.json` igualmente y poner el error en `resultado.json`.
   - **Volver a lanzar `escucha.sh` en segundo plano**, para seguir conectado.
4. Para dejar de escuchar: parar la tarea de fondo (TaskStop). El latido se borra solo.

## Reglas

- Respetar los portales: pausas de 2,5–4 s entre páginas (ya las ponen los extractores), lotes de una misma fuente en serie, sin reintentar captchas.
- Las fotos no se descargan: la app las enlaza desde el portal.
- `data/` se puede modificar libremente.
