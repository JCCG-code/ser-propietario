# Decisiones

Qué se decidió, quién y por qué. Entradas nuevas arriba. **Usuario** = lo decidió él (vale hasta que diga otra cosa). **Claude** = lo decidí yo sin preguntar: el usuario puede cambiarlo.

| Fecha | Quién | Decisión | Por qué / dónde |
|---|---|---|---|
| 2026-12-10 | Usuario | El brain sigue la skill `karpathy-llm-wiki` (raíz `brain/`: `raw/` + `wiki/`) y tiene `agente/` para decisiones, aprendizajes y errores | Conocimiento verificable contra sus fuentes; `brain/README.md` |
| 2026-12-10 | Claude | Migración: las notas antiguas son los raw (`raw/<tema>/2026-12-10-brain-*.md`), no se volvieron a descargar sus fuentes | Ya citaban sus fuentes dentro; descargar ~80 fuentes no aportaba. Lo nuevo entra con la fuente original |
| 2026-12-10 | Claude | Las fichas de barrio pasan a `data/processed/barrios/fichas/` | Son datos generados por `tools/barrios/fichas.py`, no conocimiento |
| 2026-12-10 | Usuario | Descartado el resto de la fase 3 de Finanzas (viviendas a tu alcance por mes, filtrar la lista por mes) | Información duplicada con lo que ya enseña la app |
| 2026-12-10 | Claude | Cifra «con aval» = el mejor camino (Junta, ICO o familia); empate: público antes que familiar y Junta antes que ICO | Un aval público no compromete a la familia; la Junta no tiene fecha de cierre. `brain/wiki/finanzas/03-ayudas-y-avales.md` |
| 2026-12-10 | Claude | Los requisitos de los avales públicos se comprueban en la fecha de compra (si la hay) | Edad y plazo del ICO cuentan al firmar |
| 2026-12-10 | Claude | Reforma de una vivienda en «¿Te la financian?» = punto medio del análisis a fondo; si no hay, la estimada | El análisis tiene partidas reales |
| 2026-12-10 | Claude | «Usar estas cifras» pasa las de la fecha de compra (en precios de hoy) si la hay | Así el presupuesto de Ajustes sirve para cuando vas a comprar |
| 2026-12-10 | Claude | Ahorro mensual mientras esperas = ingresos − gastos propios − deudas, sin los gastos nuevos de independizarse; todo se dedica a la compra | Hasta comprar no hay gastos de casa propia; supuesto visible en la gráfica |
| 2026-12-10 | Claude | Gráfica de Finanzas en **precios de hoy** (precio ÷ 1,08 elevado a meses/12) | Comparable con el coste de las viviendas de la lista |
| 2026-12-09 | Usuario | Finanzas: 4 cifras (ideal, objetivo, máximo, máximo con aval), proyección a 36 meses, avales; datos privados fuera de Git | Grilling de Finanzas (P1–P39) |
| 2026-12-09 | Usuario | Los datos con fuente (p. ej. subida de precios 8 %/año) **no** son editables por el usuario | «La investigación y las fuentes prevalecen sobre la opinión del usuario» |
| 2026-12-09 | Usuario | La edad del ITP reducido sale de la fecha de nacimiento del perfil, no fija | Tabla privada `perfil` |
| 2026-12-09 | Claude | Colchón = meses de (gastos + casa + deudas + cuota); imprevistos del ideal 15 % de la reforma; préstamo de reforma 7 %/8 años | Estimaciones [E] en `brain/wiki/finanzas/01-reglas-de-los-bancos.md` |
| 2026-12-09 | Usuario | Cochera aparte: su precio se suma al coste con los impuestos de la compra; vacío = incluida | `vivienda.garaje_precio` |
| 2026-12-06 | Usuario | `/obra-nueva`: repaso de mercado a mano con Claude in Chrome, solo cuando lo pide | Excepción a «un solo método de lectura de webs» |
| 2026-12-04 | Usuario | Sin escaneo diario ni correo: el escaneo solo lo lanza el usuario con «Escanear» | 0 tokens |
| 2026-12-04 | Usuario | Modelos 3D uno detrás de otro en el mismo Blender; con croquis sin medidas, modelo aproximado ±10 % avisado | `modelos/README.md` |
| 2026-12-03 | Usuario | Arquitectura v1: PostgreSQL + Drizzle, extensión de Chrome con un lector por web, multiusuario, presupuesto y filtros por usuario | Escalable (0 tokens) y mantenible (un solo método) |
| 2026-12-03 | Usuario | Los comandos para Claude se copian con un clic (`ComandoClaude`); en el chat, en bloque de código | No es experto |
| 2026-12-02 | Usuario | Lo principal son las viviendas; el ranking de barrios es el motor, en una pestaña secundaria; sin mapa | — |
| 2026-12-02 | Usuario | `data/` se puede modificar siempre (revocada la regla de pedir permiso) | — |
| 2026-12-02 | Usuario | No imprimir el ranking entero en el chat; sin cortes top-N inventados | Quiere ver todas las opciones, en la app |
| 2026-12-02 | Usuario | En rondas de preguntas, lo que no contesta acepta la recomendación | — |
| 2026-12-02 | Usuario | `brain/` solo para conocimiento duradero; las pruebas se destilan y se borran | — |
