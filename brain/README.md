# brain/

La memoria duradera de Claude en este proyecto. Dos partes:

| Carpeta | Qué es | Quién escribe | Cómo |
|---|---|---|---|
| `raw/<tema>/` | Fuentes **inmutables**: lo que se lee (normas, webs oficiales, informes) copiado tal cual, con su URL y fecha. Nunca se edita. | Claude | Skill `karpathy-llm-wiki` → *Ingest* |
| `wiki/<tema>/` | Conocimiento compilado de esas fuentes: artículos con tablas, cada dato con su raw. `wiki/index.md` (índice) y `wiki/log.md` (registro). | Claude | Skill `karpathy-llm-wiki` → *Ingest*, *Query*, *Lint* |
| `agente/` | Cómo trabaja Claude aquí: **decisiones**, **aprendizajes** y **errores**, fechados. No necesita fuente externa. | Claude | A mano, al momento (ver abajo) |

Temas del wiki: `calidad` (fuente de verdad de los análisis), `finanzas`, `barrios`. Las fichas de cada barrio son datos generados: `data/processed/barrios/fichas/`.

## El wiki (skill `karpathy-llm-wiki`)

- La raíz del wiki es **`brain/`** (la skill habla de `raw/` y `wiki/` en la raíz del proyecto: aquí están dentro de `brain/`).
- Investigar algo nuevo = *Ingest*: la fuente a `raw/<tema>/AAAA-MM-DD-slug.md`, y lo que aporta, al artículo que toque (o uno nuevo). Cada número, fecha o cita del artículo tiene que estar **literal** en su raw.
- Comprobar: `python .claude/skills/karpathy-llm-wiki/scripts/check_evidence.py brain` (con `PYTHONIOENCODING=utf-8` en Windows). Da falsos positivos con decimales con coma («2,55 %») y URLs: se juzgan uno a uno.
- Convenciones que siguen valiendo: **[F]** = dato con fuente, **[E]** = estimación nuestra con su razonamiento; tablas de columnas fijas; `> Privado: sí` en la cabecera = no publicar.
- Migración (2026-12-10): las notas anteriores están en `raw/<tema>/2026-12-10-brain-*.md` tal como estaban, con sus fuentes citadas dentro. Lo que se investigue a partir de ahora entra con la fuente original en `raw/`.

## agente/

| Fichero | Se apunta | Ejemplo |
|---|---|---|
| [decisiones.md](agente/decisiones.md) | Lo que se decide y por qué: del usuario (con su fecha) o mía sin preguntar (marcada, para que el usuario pueda revisarla) | «Usar estas cifras» pasa las de la fecha de compra |
| [aprendizajes.md](agente/aprendizajes.md) | Lo que he aprendido del proyecto, de las herramientas o del usuario y conviene recordar | La página de Finanzas guarda sola: no escribir en sus campos al probar |
| [errores.md](agente/errores.md) | Errores míos: qué pasó, por qué y qué hago ahora para no repetirlo | Texto que no contaba todo lo que sumaba |

Entradas nuevas **arriba**, con fecha. Una decisión que cambia otra no la borra: la marca como sustituida. **Nada personal** del usuario (edad, sueldo, familia): esto va a Git.
