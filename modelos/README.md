# Modelos 3D de viviendas (Blender)

Modelos para pasear por una vivienda a partir de su plano, en el navegador (ficha de la vivienda →
«Modelo 3D») o en Blender. Cada modelo va enlazado a un anuncio (columnas `anuncio.modelo*`). Se generan con código (`planta.py`), así que se pueden regenerar y
corregir sin tocar Blender a mano. Procedimiento completo: skill `/generate-blender-model`
(`.claude/skills/generate-blender-model/SKILL.md`).

## Estructura

```
modelos/
  _comun/
    vivienda.py      constructor común: muros, huecos, suelos, muebles, cielo, entorno
    exporta_web.py   exportador para el navegador (GLB + cielo + visor.json)
    muebles.blend    biblioteca de modelos de Poly Haven (colecciones PH.*), enlazada desde cada vivienda
    texturas/<id>/   texturas y cielos de Poly Haven (CC0), compartidos
  <vivienda>/
    plano.jpg        plano original (lo sube la app)
    origen.json      enlace de la imagen del plano y clave del anuncio
    planta.py        cotas en metros + mobiliario (lo único propio de cada vivienda)
    mobiliario.md    medidas del mobiliario colocado
    <vivienda>.blend el modelo (ligero: texturas y muebles van enlazados)
    web/             lo que pasea la app: vivienda.glb, cielo.hdr, visor.json
```

- `<vivienda>` = promoción + portal/planta/letra, en minúsculas con guiones (`alameda-azahara-p1-1b`).
- Los binarios (`.blend`, texturas) van en **Git LFS** (`.gitattributes`).
- Licencias: todo lo de Poly Haven es CC0.

## Vivienda nueva

En la ficha de la vivienda, sección «Modelo 3D»: copiar el comando y pegarlo en Claude Code,
`/generate-blender-model <clave-del-anuncio>`. Claude busca el plano (el del anuncio o uno de sus
fotos), decide si se puede medir y, si no, anota el motivo en el anuncio
(`node scripts/modelo.mjs no-se-puede …`).

Regenerar a mano (Blender abierto con su servidor MCP, o desde su editor de texto):
```python
import runpy; runpy.run_path(r"<repo>/modelos/<vivienda>/planta.py", run_name="__main__")
```
Construye la escena, guarda `<vivienda>.blend` y exporta `web/`.

Un mueble nuevo de Poly Haven se añade a `muebles.blend` como colección `PH.<nombre>`, en el
origen y mirando a −Y, y se coloca con `{"tipo": "modelo", "modelo": "PH.<nombre>", ...}`.

## Pasear en el navegador

Ficha de la vivienda → «Modelo 3D» (dentro de la ficha o a pantalla completa, `/modelos/<vivienda>`). Clic para empezar; W A S D o flechas
para andar, ratón para mirar, Mayús para ir más rápido, Esc para soltar el ratón. Choca con
paredes y muebles, sube escalones bajos y no sale de los suelos; los cristales de balconeras y
correderas se atraviesan como si estuvieran abiertos.

## Pasear en Blender

1. Abrir `<vivienda>.blend`. Arranca en la cámara de paseo con sombreado «Rendered».
2. Menú **View → Navigation → Walk Navigation** (atajo `Mayús + º`, la tecla a la izquierda del 1).
3. Controles:

| Tecla | Acción |
|---|---|
| W A S D | andar |
| ratón | mirar |
| Mayús (mantener) | ir más rápido |
| Tab | gravedad (andar por el suelo) on/off |
| E / Q | subir / bajar (sin gravedad) |
| clic izquierdo / Intro | quedarse ahí |
| clic derecho / Esc | volver a donde estaba |

Altura de ojos 1,65 m. Las paredes no frenan (Blender no tiene colisiones en este modo).
