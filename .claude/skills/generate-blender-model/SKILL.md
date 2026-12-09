---
name: generate-blender-model
description: Genera con Blender (MCP `blender`) el modelo 3D de la vivienda de un anuncio a partir de su plano —el del anuncio o uno de sus fotos— y lo enlaza con el anuncio para pasearlo en primera persona desde su ficha de la app. Si no hay un plano que se pueda medir, no lo genera y anota el motivo. Uso «/generate-blender-model <clave-del-anuncio>»; el comando lo copia el usuario desde la ficha de la vivienda.
context: fork
agent: modelador-3d
---

# /generate-blender-model <clave-del-anuncio>

Del plano de un anuncio a un paseo en su ficha de la app:

**anuncio** → ¿hay plano medible? (si no: se anota el motivo y se para) → `planta.py` (cotas en metros) → Blender construye `<slug>.blend` → se exporta `web/` → se enlaza con el anuncio → la ficha lo pasea.

Todo se genera con código y se puede repetir. **Nada se toca a mano en Blender:** cualquier corrección va en `planta.py` y se vuelve a ejecutar.

| Pieza | Dónde |
|---|---|
| Datos del anuncio, cola, pasos y resultado | `node scripts/modelo.mjs info|cola|turno|paso|generado|no-se-puede|suelta <clave> …` |
| Cola y progreso en la app | `server/api/modelos/cola.get.ts` (la ficha la consulta cada 4 s) |
| Constructor común (muros, huecos, suelos, muebles, luces, cielo) | `modelos/_comun/vivienda.py` |
| Exportador web (GLB + cielo + visor.json) | `modelos/_comun/exporta_web.py` |
| Biblioteca de muebles de Poly Haven (colecciones `PH.*`) | `modelos/_comun/muebles.blend` |
| Texturas y cielos (CC0) | `modelos/_comun/texturas/<id>/` |
| Ejemplo completo | `modelos/alameda-azahara-p1-1b/` (sobre todo su `planta.py`) |
| En la app | sección «Modelo 3D» de la ficha (`app/components/viviendas/Modelo3D.vue`), visor `app/components/VisorPaseo.vue`, pantalla completa `app/pages/modelos/[slug].vue` |
| Ficheros web servidos | `server/api/modelos/[slug]/web/[fichero].get.ts` |

## Pasos

### Cola: un modelo detrás de otro en el mismo Blender
Hay **un solo Blender** y cada generación borra su escena: nunca dos a la vez.
1. Lo primero de todo: `node scripts/modelo.mjs cola <clave>`.
2. `node scripts/modelo.mjs turno <clave>` (timeout de Bash 600000). Espera hasta 9 min: si sale «ESPERA …» (código 2), volver a llamarlo hasta que salga «TURNO». Sin turno no se toca Blender ni `modelos/_comun/`.
3. Al empezar cada paso 1–8: `node scripts/modelo.mjs paso <clave> <n> "<qué hace, en llano>"` (p. ej. `4 "Midiendo el plano y escribiendo planta.py"`). La ficha enseña «paso n de 8» y la barra de estado de Claude Code también. Si un paso dura mucho (revisiones del 6), volver a llamar a `paso` con el mismo número para dar señales de vida: con 20 min sin señales la cola lo da por parado y pasa al siguiente.
4. Terminar **siempre** soltando el turno: `generado` (paso 7), `no-se-puede` (paso 2) o, si algo bloquea (Blender no responde, captcha, error que no se puede arreglar), `suelta <clave> "<qué falta, para el usuario>"`.

### 0. Blender
Llamar a `get_addon_status` (MCP `blender`). Si no responde, pedir al usuario que:
- abra Blender 5;
- en el visor 3D, pulse N → pestaña «MCP for Blender» → «Start MCP Server».

Si el MCP no está ni registrado:
- `claude mcp add blender -e DISABLE_TELEMETRY=true -- uvx mcp-for-blender`
- `uvx mcp-for-blender install-addon`

La app y su base de datos tienen que estar en marcha (skill `run-project`).

### 1. Conseguir el plano
`node scripts/modelo.mjs info <clave>` da el anuncio: `plano`, `url`, `imgs`, m², dormitorios, baños, planta, promoción y unidad, y el modelo si ya tiene.

- **Con `plano`** (obra nueva de obranuevaencordoba): es el enlace de la imagen o del PDF.
- **Sin `plano`:** abrir `url` en el Chrome del usuario (skill `claude-in-chrome`, como en `/vivienda analiza`) y buscar el plano entre las fotos. idealista y fotocasa lo etiquetan como «Plano» en la galería. Si hay captcha, parar y avisar; nunca saltarlo.
- **Descargar** la imagen del plano a `modelos/<slug>/plano.<ext>` con `curl -L -f -o …`. Es un fichero suelto, no la lectura de una web de anuncios. Escribir `origen.json` con `{"url": <imagen>, "anuncio": <clave>, "fecha": ISO}`.
- **PDF:** usar la página de la vivienda.
- **Plano puesto a mano** (`modelos/<slug>/plano.*` ya existe, p. ej. porque el enlace de la web está roto): usarlo tal cual. La app lo sirve en «Ver plano» (`/api/modelos/<slug>/plano`) gracias al `anuncio` de `origen.json`.
- **Ya generado** (`modelo_estado = generado`): reutilizar su carpeta y su `planta.py` (revisar, ejecutar y exportar), salvo que el plano haya cambiado.

**Slug de la carpeta** (minúsculas con guiones):
- obra nueva: promoción + portal/planta/letra de `unidad` (`alameda-azahara-p1-1b`);
- segunda mano: `fuente-id` (`idealista-123456`).

### 2. ¿Se puede generar? Decidir y, si no, parar
Solo se genera con un **plano legible** y **medible**. Medible quiere decir:
- que tenga barra de escala o cotas;
- o, al menos, los m² de cada estancia, para sacar la escala y comprobarla;
- o, si es un **croquis sin medidas**, que se pueda hacer un **modelo aproximado** (abajo).

#### Modelo aproximado (croquis sin escala, cotas ni m² por estancia)
Decisión del usuario, 2026-12-04: mejor un modelo orientativo que ninguno. Se hace si se cumplen las dos cosas:
- el anuncio da los m² totales;
- el croquis dibuja **piezas de tamaño conocido**. Fiables: bañera (1,60–1,70 m), plato de ducha (0,70–0,90 m), encimera (0,60 m de fondo), cama de matrimonio (1,35–1,50 × 1,90–2,00 m). Poco fiables: puertas, porque los croquis dibujan unas la hoja (≈0,72 m) y otras el paso (0,80): dan un margen de 0,70–0,85 m, no un valor.

Escala, **una sola para todo el plano** (nunca estancia por estancia):
1. Escala A, por superficie: área en píxeles del contorno exterior dibujado = m² del anuncio, tomados como **construidos** (en idealista y fotocasa casi siempre lo son; si el anuncio dice «útiles», usar el área interior). La terraza cuenta solo si el anuncio la incluye; si no se sabe, calcularla con y sin terraza.
2. Escala B, por piezas: la mediana de las piezas conocidas que se puedan medir (al menos dos).
3. Si A y B difieren ≤ 10 %, usar la media. Si difieren más y B sale de **piezas fiables**, usar B y decirlo en el informe. Si B solo sale de puertas, usar A y comprobar que con A las puertas quedan entre 0,70 y 0,85 m; si no quedan, no se puede. Si no hay ninguna pieza medible, no se puede: «El croquis no tiene escala, cotas ni piezas de tamaño conocido».
   **Control obligatorio:** con la escala elegida, los m² útiles tienen que salir entre el 75 y el 90 % de los construidos del anuncio. Si se salen, la escala está mal (fotocasa:190117467, 2026-12-04: las puertas a 0,80 m dieron 92 m² útiles en 89 construidos).
4. Al enlazar, marcarlo: `node scripts/modelo.mjs generado <clave> <slug> --aproximado "<cómo se sacó la escala, en una frase>"`. La ficha enseña «Medidas aproximadas (±10 %)» con esa frase.
5. En el informe: escala A, escala B, cuál se usó y los m² útiles que salen por estancia.

Las fotos solas no bastan: unas pocas fotos gran angular de habitaciones sueltas no dan la distribución ni las medidas. Inventarla engañaría al valorar la vivienda (decisión del usuario, 2026-12-04).

Si no se puede:
- anotarlo: `node scripts/modelo.mjs no-se-puede <clave> "<motivo en una frase llana>"`;
- decírselo al usuario y **parar**. La ficha enseña el motivo.

Motivos típicos: «El anuncio no tiene plano entre sus fotos», «El croquis no tiene escala, cotas ni piezas de tamaño conocido», «El plano es un croquis ilegible».

Si sí se puede, medir:
- Sacar la escala de la barra o de las cotas midiendo en píxeles con PIL, con un script en el scratchpad.
- **Comprobar la escala con los m² de cada estancia (±5 %)** y con los m² del anuncio. Si no cuadra, se ha medido mal.

### 3. Acabados según las fotos
Mirar las fotos del anuncio: las `imgs` de `info` y la galería en Chrome si ya está abierta. Sacar de ellas:
- suelo (madera, gres claro u oscuro, terrazo);
- color de las paredes;
- cocina (color de los muebles y la encimera);
- baños (alicatado, plato o bañera).

Elegir lo más parecido de `_comun/texturas/` o de Poly Haven (clave `texturas` y materiales de `planta.py`). Es orientativo, no una copia. Los muebles siguen siendo estándar. En obra nueva sin fotos del piso, usar la memoria de calidades si el anuncio la da; si no, acabados neutros.

### 4. Escribir `modelos/<slug>/planta.py`
Copiar el del ejemplo y cambiar los datos:
- **Ejes:** origen en la esquina exterior inferior izquierda; X a la derecha; Y hacia arriba del plano; metros.
- **`muros`:** rectángulos `(x0, y0, x1, y1)` con sus `huecos`.
  - Tipos de hueco: `puerta`, `paso`, `balconera`, `ventana`, `corredera`.
  - `a0`/`a1` son coordenadas absolutas a lo largo del muro.
  - Las puertas llevan `bisagra`/`lado` según el plano.
- **Resto de la planta:** `suelos` (con `mat`), `techos`, `alicatados` (baños, con `puertas`) y `terraza` (suelo, barandilla, muros, vuelo).
- **`mobiliario`:** donde lo dibuja el plano, con medidas estándar.
  - Tipos en `MUEBLES` de `vivienda.py`, más `mesa_redonda`, `silla`, `taburete` y `planta`.
  - `{"tipo": "modelo", "modelo": "PH.<nombre>", …}` para los de la biblioteca.
- **Luz y acabados:**
  - `plafones`: uno por estancia.
  - `texturas`: clave de material → `(asset, metros que cubre)`.
  - `cielo`: HDRI y `giro_z`. Elegir el giro para que el sol entre por la fachada principal o la terraza.
- **`paseo`:**
  - `desde`: un punto libre junto a la entrada, sin muebles a menos de 0,3 m;
  - `mira_a`: hacia la estancia principal.
- **Docstring:** apuntar la escala medida, la comprobación de m² y lo supuesto (altura libre 2,60 m, norte).
- **Bloque `__main__`:** el mismo del ejemplo, que construye, guarda el `.blend` y llama a `exporta_web.exporta(PLANTA, aqui)`.

**Prohibido:**
- **Sin entorno exterior** (calle, edificios vecinos): el usuario quiere el paseo fluido.
- **Sin mallas pesadas:**
  - nada nuevo de cientos de miles de triángulos (decimar lo que no se vea);
  - sin mapas de desplazamiento;
  - sin luces dentro de pantallas de lámpara (no iluminan).

**Reutilizar `_comun/`.** Algo nuevo de Poly Haven se guarda así:
- texturas en `_comun/texturas/<id>/` (1k–2k), con rutas relativas;
- muebles en `_comun/muebles.blend` como colección `PH.<nombre>`, en el origen y mirando a −Y.

### 5. Construir y exportar
Con `execute_blender_code`:
```python
import runpy; runpy.run_path(r"<repo>/modelos/<slug>/planta.py", run_name="__main__")
```
Hace dos cosas y tarda unos 20 s:
- construye la escena y guarda `<slug>.blend`, con texturas y muebles enlazados (no copiados);
- exporta a `modelos/<slug>/web/`:
  - `vivienda.glb`: glTF binario, texturas WebP dentro, luces puntuales, `userData.grupo` por objeto;
  - `cielo.hdr`: 1k, ya girado como en Blender;
  - `visor.json`: inicio del paseo, altura de ojos, dirección del sol, triángulos, MB.

Lo que imprime es el `visor.json`. Comprobar con él los límites de abajo.

### 6. Revisar en Blender (`look`)
- **Vista cenital sin techos**, comparada con el plano: ocultar `Techo*` y `Terraza.vuelo` solo para mirar y volver a mostrarlos.
- **Dos o tres vistas desde dentro** con la cámara de paseo.
- **Si algo falla** (muros, puertas que chocan con muebles o un mueble fuera de sitio), corregir `planta.py` y repetir el paso 5.

### 7. Enlazar y revisar en el navegador
- Enlazar: `node scripts/modelo.mjs generado <clave> <slug>` (comprueba que existe `web/visor.json`).
- Abrir `http://localhost:3001/modelos/<slug>` con Chrome (skill `claude-in-chrome`) y hacer una captura.
- Mirar que:
  - carga sin errores en la consola;
  - se ve el interior con luz;
  - el cielo se ve por las ventanas;
  - el sol entra por el mismo lado que en Blender.
- El paseo con ratón (pointer lock) lo prueba el usuario. Claude no puede capturar el ratón.

### 8. Mobiliario
- Escribir `modelos/<slug>/mobiliario.md` con la tabla `estancia · mueble · medidas (cm)`, solo de lo que ha puesto Claude.
- Dar la misma tabla en el chat (lo pidió el usuario).

### 9. Cerrar
- Decir al usuario que el modelo está en la ficha de su vivienda (sección «Modelo 3D», con pantalla completa); la tarjeta de la lista lleva la etiqueta «3D».
- Decirle también qué archivo `.blend` puede abrir en Blender si quiere.
- No hacer commit salvo que lo pida. Los binarios van por Git LFS (`.gitattributes`).

## Límites para que el paseo vaya fluido

| Qué | Objetivo | Si se pasa |
|---|---|---|
| Triángulos (`visor.json`) | ≤ 200.000 | decimar modelos de Poly Haven, menos segmentos en cilindros |
| `vivienda.glb` | ≤ 15 MB | texturas a 1k, reutilizar materiales |
| Luces puntuales | ≤ 12 | una por estancia; ninguna escondida |

## Cómo lee el visor la escena

Lo hace `VisorPaseo.vue` y no hay que tocarlo para cada vivienda.

**Grupos** (`userData.grupo`, sale de la colección de Blender):
- `Suelos`: lo que se pisa. Fuera de un suelo no se puede andar.
- `Estructura`, `Carpinteria` y `Mobiliario`: con lo que se choca, a 0,35 m y 1,20 m del suelo.
- `Luces`: no se choca.

Un objeto nuevo tiene que ir en su colección (el constructor ya lo hace).

**Moverse:**
- Escalones de hasta 0,45 m se suben solos. Para bajar hay gravedad.
- Velocidad 1,4 m/s y ×2,2 con Mayús. Cuerpo de 0,25 m de radio.

**Luz:**
- Tono AgX, como en Blender.
- El sol es una luz direccional con sombras, en la dirección del punto más brillante del HDR.
- El cielo da luz ambiente (`CIELO`).
- Los plafones son luces puntuales (`LUZ_INTERIOR`).

**Ejes:** Blender `(x, y, z)` = three.js `(x, z, −y)`. `exporta_web.py` ya los convierte.
