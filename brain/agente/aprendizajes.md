# Aprendizajes

Lo que conviene recordar para trabajar mejor aquí: del proyecto, de las herramientas y del usuario. Entradas nuevas arriba.

| Fecha | Tema | Aprendizaje | Cómo aplicarlo |
|---|---|---|---|
| 2026-12-10 | Herramientas | `check_evidence.py` (skill del wiki) no entiende los números en español: «2,55 %» lo parte y da falsos positivos | Juzgar cada sospechoso contra el raw; no reescribir cifras para contentar al script |
| 2026-12-10 | Herramientas | `npx skills add` avisa de riesgo (Snyk) en skills de terceros | Leer SKILL.md y scripts antes de usarlos; buscar red, `subprocess`, `eval` |
| 2026-12-10 | Usuario | Prefiere no duplicar información: si algo ya se ve en otra parte de la app, no lo quiere otra vez | Antes de añadir una vista, comprobar si ya existe la información |
| 2026-12-10 | Finanzas | Con aval, lo que frena casi siempre es la **cuota** (35 % de los ingresos), no la entrada: cambiar de aval no sube la cifra | Explicarlo con la cuenta (cuota máxima → préstamo) cuando pregunte por qué no sube |
| 2026-12-10 | Finanzas | El límite de 150.000 € del ITP reducido pesa mucho (3,5 % → 7 %) | Avisar en las viviendas justo por encima, con lo que se ahorra negociando |
| 2026-12-10 | App | La página `/finanzas` guarda sola cada cambio, y la gráfica guarda la fecha de compra al hacer clic | Al probar con Chrome, mirar y pasar el ratón, sin hacer clic ni escribir en sus campos |
| 2026-12-10 | App | `useFetch` con la misma clave comparte datos: la página de Finanzas refresca `finanzas` al guardar para que fichas y tarjetas lo vean | Reutilizar la clave al leer los mismos datos desde otro sitio |
| 2026-12-10 | Herramientas | El tema de Nuxt UI tiene `primary` y `success` en verde: no valen para distinguir series | Gráficas con la paleta categórica validada (skill dataviz) |
| 2026-12-10 | Entorno | Docker Desktop suele estar cerrado al empezar; `pnpm dev` falla sin él | Skill `run-project`: abrir Docker primero |
| 2026-12-10 | Código | `pnpm lint` ya da 6 avisos antiguos en `app/pages/ajustes.vue` (orden de `v-model`) | No confundirlos con avisos nuevos |
