---
name: obra-nueva
description: Repaso a mano de todas las promociones de obra nueva libre (no VPO) a la venta en Córdoba capital, con precio, estado y fecha de entrega, navegando con Chrome por portales, webs de promotoras y prensa. Guarda una foto fechada en data/processed/obra-nueva/ y dice qué ha cambiado desde la anterior. Uso «/obra-nueva».
---

# /obra-nueva

Busca **todas** las promociones de obra nueva que se venden ahora en Córdoba capital y que **no son VPO**, cuándo se podrá entrar a vivir y cuáles caben en el presupuesto del usuario. La compara con la foto anterior.

**No es el escaneo de la app.** El escaneo lo hace la extensión (`extension/`, 0 tokens, lector `obranuevaencordoba`) y solo guarda lo que pasa los filtros del usuario. Esta skill es una revisión de mercado que gasta tokens y la lanza el usuario cuando quiere. Fue una excepción a «un solo método de lectura de webs», decidida por el usuario el 2026-12-06. Se navega **solo con Claude in Chrome**: nada de curl, Python ni subagentes.

## Pasos

1. **Partir de la última foto.** Leer el `promociones-AAAA-MM-DD.json` más reciente de `data/processed/obra-nueva/` y la configuración del usuario (tabla `usuario`: presupuesto ideal, objetivo y máximo; filtros de dormitorios y m²).
2. **Listado base: idealista.** Abrir `https://www.idealista.com/venta-obranueva/cordoba-cordoba/` y recorrer todas las páginas. De cada promoción sacar el id del anuncio (`/obra-nueva/<id>/`), el nombre, la zona, el precio «desde», los dormitorios y el texto de estado («en construcción», «llaves en…», «licencia concedida», «terminada»).
   - Si la salida de `javascript_tool` sale bloqueada, devolver solo texto, sin URL con parámetros.
   - Entrar en la ficha de las promociones nuevas o que hayan cambiado, para ver la promotora, la entrega y si es **VPO, cooperativa o apartamentos turísticos**.
3. **Contrastar con otros portales:**
   - yaencontre: `https://www.yaencontre.com/promocion/obra-nueva/cordoba`
   - fotocasa: promociones de obra nueva en Córdoba capital
   - viviendasnuevas.com: `https://viviendasnuevas.com/cordoba/cordoba`
   - `obranuevaencordoba.es`: a veces está caída (502); si es así, anotarlo y seguir.
   - Añadir lo que no esté en idealista.
4. **Webs de las promotoras.** Mirar en sus webs si tienen algo en Córdoba que no salga en los portales: Grupo Insur, Neinor Homes, Metrovacesa, Vía Célere, Aelca, Habitat Inmobiliaria, Grupo Magtel, Efico, Urbanable, Soldit, GADA, Inmobiliaria Domus, BLUE y cualquier promotora nueva que aparezca en los portales. Ahí suele estar la **fecha de entrega**, que los portales casi nunca dan.
5. **Prensa** (WebSearch, modo standard): «promoción viviendas Córdoba licencia», «inicio obras viviendas Córdoba <año>». Sirve para encontrar promociones que aún no están en portales y para fechar las obras. Ojo con los resultados de Córdoba (Argentina).
6. **Filtrar:**
   - Fuera las **VPO**, que van solo en `excluidas_vpo`.
   - Las **cooperativas** y los **apartamentos turísticos** se quedan, pero marcados en `aviso`: una cooperativa tiene más riesgo de retraso y sobrecoste, y un apartamento turístico no es vivienda.
   - También se marca en `aviso` lo que no cumple los mínimos del usuario (p. ej. «solo 1 dormitorio»).
7. **Guardar la foto de hoy** en `data/processed/obra-nueva/`:
   - `promociones-<hoy>.json`, con el mismo esquema que la anterior: `fecha`, `fuentes`, `sin_promociones`, `excluidas_vpo` y `promociones[]` con `nombre`, `promotora`, `zona`, `desde`, `iva_aparte`, `dorm`, `estado`, `entrega`, `aviso` y `fuente` (`idealista:<id>` o URL).
   - `promociones-<hoy>.md` con la misma tabla, para leerla.
   - `entrega: null` = no lo publican. No inventar fechas: poner solo lo que diga una fuente.
   - Las fotos anteriores no se borran.
8. **Responder en el chat, en español y breve:**
   - **Cambios** desde la foto anterior: promociones nuevas, las que han desaparecido (vendidas o retiradas), cambios de precio y fechas de entrega nuevas o que se mueven.
   - **Las que caben en el presupuesto.** En obra nueva el total es precio × 1,10 (IVA) + AJD + gastos (`server/utils/normaliza.ts`); con el presupuesto actual, el «desde» tiene que rondar ≲195.000 € para 220.000 € y ≲213.000 € para 240.000 €. Recalcularlo con la configuración del usuario.
   - Las que tengan fecha de entrega.
   - Avisos: cooperativas, turísticos y las que no cumplen los mínimos.
   - Al final, la ruta del fichero y una lista «Fuentes:» con enlaces markdown.
   - No imprimir la lista entera si es larga: está en el fichero.
9. Si una promoción interesa, el análisis a fondo de su anuncio va con `/vivienda analiza <clave>`, que se le da al usuario en un bloque de código. Lo que se aprenda y sea general entra con la skill `karpathy-llm-wiki` (*Ingest*, raíz `brain/`): fuente en `brain/raw/calidad/` y lección en `brain/wiki/calidad/criterio-evaluacion.md` §7.

## Reglas

- Respetar las webs: unos segundos entre páginas y sin abrir decenas de pestañas a la vez. Si sale un captcha, parar y avisar; nunca saltarlo.
- No aceptar cookies que no sean necesarias, no rellenar formularios de contacto y no dar datos del usuario.
- Distinguir el **dato con fuente** de la **estimación**.
