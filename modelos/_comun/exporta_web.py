"""Exporta una vivienda ya construida para pasearla en el navegador (app → Modelos 3D).

Escribe en `modelos/<vivienda>/web/`:
  vivienda.glb   la escena (glTF binario, texturas WebP dentro, luces puntuales)
  cielo.hdr      el cielo a 1k, ya girado: el visor no tiene que girar nada
  visor.json     punto de partida, altura de ojos y dirección del sol

Se ejecuta en Blender después de `vivienda.construye(...)`, con el .blend guardado:
    import runpy; runpy.run_path(r"<repo>/modelos/<vivienda>/planta.py", run_name="__main__")
(`planta.py` llama a construye y luego a exporta).

Coordenadas: Blender es Z arriba; glTF/three.js es Y arriba → (x, y, z) pasa a (x, z, -y).
"""

import datetime
import json
import math
import os

import bpy
import numpy as np

import vivienda

ANCHO_CIELO = 1024
CALIDAD_IMAGEN = 85

# Grupos que lee el visor (userData.grupo): Suelos = donde se pisa; Estructura, Carpinteria y
# Mobiliario = con lo que se choca; Luces = ni una cosa ni otra.
GRUPOS = ["Estructura", "Carpinteria", "Suelos", "Mobiliario", "Luces"]


def _a_three(x, y, z):
    return [round(x, 4), round(z, 4), round(-y, 4)]


def _etiqueta():
    for g in GRUPOS:
        c = bpy.data.collections.get(g)
        if c is None:
            continue
        for ob in c.all_objects:
            if ob.library is None:
                ob["grupo"] = g


def _cielo(planta, destino):
    """Reescala el HDRI a 1k y lo rota para que su mapeo en three.js (equirect estándar, sin
    giro) coincida con el de Blender con `giro_z`. Devuelve la dirección del sol en three.js."""
    c = planta.get("cielo")
    if not c:
        return None
    src = bpy.data.images.load(os.path.join(vivienda.TEXTURAS, c["archivo"]), check_existing=False)
    src.scale(ANCHO_CIELO, ANCHO_CIELO // 2)
    w, h = src.size
    px = np.empty(w * h * 4, dtype=np.float32)
    src.pixels.foreach_get(px)
    bpy.data.images.remove(src)
    px = px.reshape(h, w, 4)
    # Blender y three.js usan el mismo u = 0,5 − atan2(y, x)/2π (y de Blender = −z de three); el
    # giro_z del nodo Mapping desplaza la muestra en −giro/360  →  desplazar columnas
    s = round((-c.get("giro_z", 0.0) / 360.0) * w) % w
    px = np.roll(px, -s, axis=1)
    px[..., 3] = 1.0

    img = bpy.data.images.new("cielo_web", w, h, alpha=False, float_buffer=True)
    img.pixels.foreach_set(px.ravel())
    img.filepath_raw = destino
    img.file_format = "HDR"
    img.save()
    bpy.data.images.remove(img)

    lum = px[..., 0] * 0.2126 + px[..., 1] * 0.7152 + px[..., 2] * 0.0722
    j, i = np.unravel_index(np.argmax(lum), lum.shape)  # filas de abajo arriba
    u, v = (i + 0.5) / w, (j + 0.5) / h
    th, el = (u - 0.5) * 2 * math.pi, (v - 0.5) * math.pi
    d = [math.cos(th) * math.cos(el), math.sin(el), math.sin(th) * math.cos(el)]
    return {"dir": [round(a, 4) for a in d], "elevacion": round(math.degrees(el), 1)}


def exporta(planta, carpeta):
    """`carpeta` = modelos/<vivienda>/. El .blend tiene que estar guardado (lo hace construye)."""
    web = os.path.join(carpeta, "web")
    os.makedirs(web, exist_ok=True)
    _etiqueta()

    glb = os.path.join(web, "vivienda.glb")
    bpy.ops.export_scene.gltf(
        filepath=glb,
        export_format="GLB",
        export_apply=True,          # biseles y demás modificadores
        export_lights=True,         # plafones (puntuales); el sol lo pone el visor desde el cielo
        export_cameras=False,
        export_extras=True,         # userData.grupo
        export_image_format="WEBP",
        export_image_quality=CALIDAD_IMAGEN,
        use_visible=False,          # todo, aunque esté oculto en el visor de Blender
        use_selection=False,
    )

    sol = _cielo(planta, os.path.join(web, "cielo.hdr"))

    deps = bpy.context.evaluated_depsgraph_get()
    tris = 0
    for inst in deps.object_instances:
        if inst.object.type == "MESH":
            tris += sum(len(p.vertices) - 2 for p in inst.object.data.polygons)
    luces = sum(1 for o in bpy.data.objects if o.type == "LIGHT")

    (x, y), (mx, my) = planta["paseo"]["desde"], planta["paseo"]["mira_a"]
    info = {
        "version": 1,
        "nombre": planta["nombre"],
        "glb": "vivienda.glb",
        "cielo": "cielo.hdr" if sol else None,
        "sol": sol,
        "ojos": vivienda.OJOS,
        "alto_techo": vivienda.ALTO_TECHO,
        "inicio": {"pos": _a_three(x, y, 0.0), "mira": _a_three(mx, my, vivienda.OJOS)},
        "triangulos": tris,
        "luces": luces,
        "mb": round(os.path.getsize(glb) / 1e6, 1),
        "fecha": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
    }
    with open(os.path.join(web, "visor.json"), "w", encoding="utf-8") as f:
        json.dump(info, f, ensure_ascii=False, indent=2)
        f.write("\n")
    return info
