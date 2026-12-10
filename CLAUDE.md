# ser-propietario

App personal para buscar y comprar vivienda en **Córdoba capital (España)**: cada anuncio guardado lleva su veredicto. El usuario no es experto.

**Idioma: responder siempre en español** (chat, resúmenes y mensajes de commit), aunque el contexto o las herramientas estén en inglés.

## Mapa del repo

| Qué | Dónde | Léelo antes de tocarlo |
|---|---|---|
| **Brain** de Claude: wiki con fuentes (`raw/` inmutable → `wiki/` compilado) y registro del agente | `brain/` | `brain/README.md`, `brain/wiki/index.md` |
| Decisiones, aprendizajes y errores del agente | `brain/agente/` | los tres, antes de empezar una tarea grande |
| Criterio de calidad constructiva (**fuente de verdad**) | `brain/wiki/calidad/` | `brain/wiki/calidad/resumen.md`, `criterio-evaluacion.md` |
| Reglas de finanzas: bancos, impuestos, avales, gastos, mercado (con fuentes) | `brain/wiki/finanzas/` | `brain/wiki/finanzas/resumen.md` |
| Ranking de barrios (el «motor») | `brain/wiki/barrios/`, `tools/barrios/`, `data/processed/barrios/` | `tools/barrios/README.md` |
| Datos descargados y derivados | `data/` | `data/README.md` |
| App Nuxt 4 + Nuxt UI 4 | `app/` (páginas, componentes), `server/` (API, utils, db), `shared/utils/` (común a ambos) | — |
| Base de datos (PostgreSQL + Drizzle) | `server/db/schema.ts`, migraciones en `server/db/migrations/` | — |
| Escaneo de webs (extensión de Chrome) | `extension/` | `extension/README.md` |
| Modelos 3D (Blender + visor web) | `modelos/`, `app/components/VisorPaseo.vue` | `modelos/README.md` |
| Skills de Claude | `.claude/skills/` | `vivienda` (analiza, añade web), `obra-nueva` (repaso de promociones), `generate-blender-model`, `run-project`, `karpathy-llm-wiki` (el brain; instalada con `npx skills`, ver `skills-lock.json`) |
| Tests | `tests/` (vitest) | — |

Búsquedas: `.ignore` deja fuera de Grep/Glob lo pesado (descargas, fixtures HTML, texturas, binarios 3D). Se puede leer igualmente dando la ruta.

## Comandos

- Arrancar: skill `run-project` (Docker → PostgreSQL en el 5433 → `pnpm dev --port 3001`; el 3000 es de otro proyecto). `pnpm db:stop` para la base de datos.
- Comprobar siempre tras cambiar código: `pnpm lint`, `pnpm typecheck`, `pnpm test`.
- Base de datos: tablas **solo** en `server/db/schema.ts`; `pnpm db:generate` crea la migración y `pnpm db:migrate` la aplica. Volcado: `pnpm db:dump` → `data/viviendas/db.sql` (se commitea tras cada escaneo).
- Consulta a mano: `docker compose exec -T db psql -U ser -d ser_propietario -c "…"`.

## Reglas

- **Calidad:** antes de analizar un anuncio, visita, obra nueva o reforma, partir de `brain/wiki/calidad/criterio-evaluacion.md`, las fichas `brain/wiki/calidad/0*.md` y `caso-referencia-casa-actual.md`. Lo nuevo que se investigue entra en `brain/wiki/calidad/` con su fuente (ver la regla del brain).
- **`brain/`** es el brain de Claude (`brain/README.md`). Conocimiento con la skill **`karpathy-llm-wiki`**, raíz `brain/`: la fuente se guarda tal cual en `brain/raw/<tema>/` (inmutable) y se compila en `brain/wiki/<tema>/` (tablas de columnas fijas, **[F]** dato con fuente / **[E]** estimación, cada cifra literal en su raw, `> Privado: sí` = no publicar), con `wiki/index.md` y `wiki/log.md` al día. Comprobar con `python .claude/skills/karpathy-llm-wiki/scripts/check_evidence.py brain`. Solo conocimiento duradero: las pruebas del sistema se destilan y se borran.
- **Registro del agente** (`brain/agente/`), sin esperar a que lo pidan y con fecha, entrada nueva arriba: `decisiones.md` cada decisión del usuario o mía sin preguntar (marcada «Claude» para que pueda revisarla); `aprendizajes.md` lo que conviene recordar del proyecto, las herramientas o el usuario; `errores.md` cada error mío, con su causa y qué hago ahora. Leerlos antes de una tarea grande. Nada personal del usuario: va a Git.
- **`data/`** se puede modificar y regenerar libremente (2026-12-02). Las descargas de `data/raw/` son lentas: no repetirlas sin motivo.
- **Un solo método de lectura de webs:** la extensión. Nada de curl, Python ni subagentes para leer webs de anuncios; una web nueva = un lector nuevo (`/vivienda añade <url>`). El escaneo gasta 0 tokens y solo lo lanza el usuario con «Escanear» (sin escaneo diario ni correo, 2026-12-04). Excepción: `/obra-nueva`, repaso de mercado a mano con Claude in Chrome cuando lo pide el usuario (2026-12-06).
- **Nada personal en el código:** presupuesto, tope de reforma, filtros y pesos son configuración del usuario (tabla `usuario`, Ajustes). Los datos personales que cambian las cuentas (fecha de nacimiento → tipo de ITP/AJD) van en tablas **privadas** (`perfil`): fuera de `db.sql` y de Git, copia en `data/privado/`. Sí son de la app las reglas fiscales de Andalucía (`shared/utils/coste.ts`) y la reforma orientativa (`server/utils/normaliza.ts`).
- **Motor de barrios:** la fórmula de `shared/utils/ranking.ts` debe coincidir con `tools/barrios/score.py`. Si cambia en uno, cambiarla en el otro.
- **Comandos para Claude en la app** (`/vivienda analiza …`, `/generate-blender-model …`): siempre con el componente `ComandoClaude` (clic = copiar). En el chat, solo y en bloque de código.
- **Ranking:** no imprimirlo entero en el chat (resumir cambios); completo solo en ficheros. Sin cortes top-N inventados: el usuario quiere ver todas las opciones.
- En rondas de preguntas, lo que el usuario no contesta acepta la recomendación.

## Criterios del usuario (su configuración actual)

- Pisos (bajos con patio, áticos, terrazas) **y casas**, al mismo nivel. Mínimo **2 dormitorios**.
- Vive solo con dos gatos → **exterior obligatorio**: terraza, azotea, patio o jardín (el balcón no cuenta). Casa cuyo anuncio no lo dice → «por revisar» (lo marca él viendo las fotos).
- Lo que exige (exterior, cochera) **filtra, no puntúa**, y es de cada vivienda, no del barrio. Los dos se pueden marcar a mano en la ficha (`vivienda.exterior`, `vivienda.garaje`) y lo marcado manda sobre el anuncio. Cochera que se paga aparte: su precio (`vivienda.garaje_precio`) se suma al coste con los impuestos de la compra; vacío = incluida en el precio (decisión del usuario, 2026-12-09).
- **Presupuesto total** (compra + impuestos + gastos + reforma): **220.000 €**; hasta **240.000 €** solo para el ~5 % que de verdad merezca la pena.
- **Tope de reforma: 1.200 €/m²**; por encima, descartar.
- Importan **material y calidad**, no la época.

## La app

- **Lo principal son las viviendas** (`/`, una tarjeta por vivienda; ficha en `/viviendas/<id>`). El ranking de barrios es el motor del veredicto, en la pestaña secundaria «Motor». Sin mapa.
- Otras secciones: Finanzas (`/finanzas`, cuánto te puedes permitir), Ajustes (`/ajustes`), Guía de calidad (pendiente: lenguaje llano en `content/`).
- **Tablas:** comunes `anuncio` (clave `fuente:id`), `cambio`, `escaneo`; de cada usuario (cuelgan de `usuario`; de momento uno, sin inicio de sesión) `vivienda`/`vivienda_anuncio` (agrupación y marcas), `duplicado`, `analisis`; privada `perfil`. `anuncio.compra` lleva el coste con el impuesto general; el de cada usuario (su edad, cochera aparte) lo calcula `valora`.
- **Misma casa en varios anuncios:** sugerencias que confirma el usuario (entre webs: mismos m², dormitorios y precio ±1 %; misma web: mismo precio, <500 m, m² ±10 %). Fotos iguales (huella dHash) → se juntan solas en segunda mano. Obra nueva: obranuevaencordoba da un anuncio por piso (con su plano) y el piso de idealista/fotocasa se empareja con su fila. A mano: juntar, separar, eliminar (= lista negra, en Ajustes) y anuncio principal, con Ctrl+Z / Ctrl+Y (`app/composables/useDeshacer.ts`).
- No se guarda el texto de los anuncios (basta el enlace) ni se descargan sus fotos. Teléfono solo donde la web lo da sin registrarse (obranuevaencordoba).

## Modelos 3D

- Pasear por una vivienda a partir de su plano, en el navegador (three.js) o en Blender (decisión del usuario, 2026-12-04).
- Desde la ficha de la vivienda (sección «Modelo 3D»): el usuario copia `/generate-blender-model <clave-del-anuncio>` y lo genera el subagente `modelador-3d` (`.claude/agents/`, Blender 5 + MCP `blender`) para no llenar la conversación; todo el procedimiento está en esa skill.
- **Uno detrás de otro** en el mismo Blender (decisión del usuario, 2026-12-04): cola en `anuncio.modelo_estado` (`en_cola` → `generando` → `generado`/`no_se_puede`/`bloqueado`) con `scripts/modelo.mjs cola|turno|paso`; la ficha enseña la cola y el paso (1–8) y se actualiza sola.
- Plano puesto a mano (enlace de la web roto): `modelos/<slug>/plano.*` + `origen.json` con el `anuncio`; la app lo enseña en «Ver plano» en vez del de la web. El modelo se enlaza al **anuncio** (columnas `anuncio.modelo*`, comunes a todos los usuarios) con `scripts/modelo.mjs`, y la tarjeta lleva la etiqueta «3D».
- Solo con un **plano medible** (escala, cotas o m² por estancia): con fotos sueltas no se genera y se anota el motivo, que la ficha enseña. Con un **croquis sin medidas** se hace un modelo **aproximado** (±10 %) si hay m² del anuncio y piezas de tamaño conocido (bañera, puertas…), y la ficha lo avisa (decisión del usuario, 2026-12-04). Las fotos solo orientan los acabados; los muebles son estándar. Sin entorno exterior (paseo fluido).
- Cada vivienda: `modelos/<slug>/planta.py` → `_comun/vivienda.py` (construye el `.blend`) → `_comun/exporta_web.py` (`web/`: GLB + cielo + visor.json). `mobiliario.md` con las medidas de los muebles (lo pidió el usuario).

## Pendiente

- Sección **Finanzas** (`/finanzas`, diseño acordado 2026-12-09): hechas la fase 1 (investigación, `brain/wiki/finanzas/`) y las entregas 2a (asistente por pasos y cuatro cifras de hoy, `shared/utils/finanzas.ts`; datos en `perfil.finanzas`, privados) y 2b (gráfica de 0 a 36 meses en precios de hoy con la fecha de compra, `proyecta`; «Usar estas cifras» pasa las de la fecha de compra si la hay; máximo con aval en Ajustes, `usuario.presupuesto_con_aval`, y nivel «Con aval» en la lista). Fase 3 hecha: «¿Te la financian?» en la ficha (`financiaVivienda`, `ViviendasFinanciacion`: cada nivel hoy o en qué mes, tasación −10 %, aviso de los 150.000 € del ITP) y la cuota en la tarjeta (`useFinanzas`). Lo que quedaba de la fase 3 (viviendas a tu alcance por mes, filtrar la lista por mes) se descarta: duplica lo que ya enseña la app (decisión del usuario, 2026-12-10). Fase 4 hecha: avales públicos (Junta e ICO) comprobados solos con `avalesPublicos` (datos nuevos en Ayudas: bruto anual, patrimonio neto, primera vivienda, empadronamiento, residencia, menores); la cifra con aval usa el mejor camino (Junta, ICO o familia) y dice cuál; el ICO deja de contar en 2028. Finanzas completa; queda revisar los requisitos de los avales y el interés de mercado cuando cambien.
- v2: más webs (pisos.com, habitaclia, yaencontre, milanuncios, bancos), inicio de sesión y varios usuarios.
- Guía de calidad en lenguaje llano y publicar en internet sin ficheros `privado: true`.
