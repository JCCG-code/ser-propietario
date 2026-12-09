"""Constructor común de modelos de vivienda para Blender.

Cada vivienda describe su planta en `modelos/<vivienda>/planta.py` (cotas en metros,
origen en la esquina exterior inferior izquierda del plano, X a la derecha, Y hacia
arriba del plano) y llama a `construye(PLANTA)`. Todo lo geométrico sale de aquí, para
que las viviendas compartan materiales, muebles y forma de pasear.

Se ejecuta dentro de Blender (bpy). No depende de complementos.
"""

import math
import os

import bpy

COMUN = os.path.dirname(os.path.abspath(__file__))
TEXTURAS = os.path.join(COMUN, "texturas")
BIBLIOTECA = os.path.join(COMUN, "muebles.blend")

ALTO_TECHO = 2.60
ALTO_PUERTA = 2.10
OJOS = 1.65  # altura de la cámara de paseo

COLECCIONES = ["Estructura", "Carpinteria", "Suelos", "Mobiliario", "Luces", "Paseo"]


# --------------------------------------------------------------------------- escena

def limpia_escena():
    for o in list(bpy.data.objects):
        if o.library is None:  # los enlazados de muebles.blend no se tocan
            bpy.data.objects.remove(o, do_unlink=True)
    for c in list(bpy.data.collections):
        if c.library is None:
            bpy.data.collections.remove(c)
    for bloque in (bpy.data.meshes, bpy.data.materials, bpy.data.lights, bpy.data.cameras):
        for d in list(bloque):
            if d.users == 0 and d.library is None:
                bloque.remove(d)
    for nombre in COLECCIONES:
        c = bpy.data.collections.new(nombre)
        bpy.context.scene.collection.children.link(c)


def col(nombre):
    return bpy.data.collections[nombre]


# ------------------------------------------------------------------------ materiales

def _bsdf(mat):
    return next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")


def material(nombre, color, rugosidad=0.5, metal=0.0, alfa=1.0):
    """Material simple (color plano). `alfa` < 1 = vidrio (transparencia que EEVEE pinta bien)."""
    mat = bpy.data.materials.get(nombre) or bpy.data.materials.new(nombre)
    mat.use_nodes = True
    b = _bsdf(mat)
    b.inputs["Base Color"].default_value = (*color, 1.0)
    b.inputs["Roughness"].default_value = rugosidad
    b.inputs["Metallic"].default_value = metal
    if alfa < 1.0:
        b.inputs["Alpha"].default_value = alfa
        if hasattr(mat, "surface_render_method"):
            mat.surface_render_method = "BLENDED"
    mat.diffuse_color = (*color, 1.0)
    return mat


def material_pbr(nombre, asset, tamano):
    """Material con las texturas de Poly Haven guardadas en _comun/texturas/<asset>/.

    `tamano`: metros que cubre la textura en la realidad (los UV del constructor van en
    metros, así que la escala es 1 / tamano)."""
    carpeta = os.path.join(TEXTURAS, asset)
    archivos = os.listdir(carpeta)

    def busca(*claves):
        for f in archivos:
            fl = f.lower()
            if any(k in fl for k in claves):
                return os.path.join(carpeta, f)
        return None

    mat = bpy.data.materials.new(nombre)
    mat.use_nodes = True
    nt = mat.node_tree
    b = _bsdf(mat)
    tc = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (1 / tamano,) * 3
    nt.links.new(tc.outputs["UV"], mp.inputs["Vector"])

    def imagen(ruta, color):
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(ruta, check_existing=True)
        if not color:
            n.image.colorspace_settings.is_data = True
        nt.links.new(mp.outputs["Vector"], n.inputs["Vector"])
        return n

    if (f := busca("_diffuse", "_diff")):
        nt.links.new(imagen(f, True).outputs["Color"], b.inputs["Base Color"])
    if (f := busca("_rough")):
        nt.links.new(imagen(f, False).outputs["Color"], b.inputs["Roughness"])
    if (f := busca("_nor_gl")):
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(imagen(f, False).outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    return mat


def materiales_base():
    return {
        "pared": material("Pared", (0.86, 0.85, 0.82), 0.9),
        "techo": material("Techo", (0.92, 0.92, 0.91), 0.95),
        "suelo": material("Suelo", (0.55, 0.42, 0.30), 0.45),
        "suelo_bano": material("Suelo baño", (0.70, 0.69, 0.66), 0.35),
        "alicatado": material("Alicatado", (0.88, 0.88, 0.86), 0.2),
        "suelo_terraza": material("Suelo terraza", (0.62, 0.58, 0.52), 0.7),
        "aluminio": material("Aluminio", (0.18, 0.18, 0.19), 0.35, metal=1.0),
        "vidrio": material("Vidrio", (0.80, 0.90, 0.90), 0.02, alfa=0.12),
        "madera_puerta": material("Puerta lacada", (0.93, 0.93, 0.91), 0.35),
        "madera": material("Madera roble", (0.55, 0.40, 0.26), 0.5),
        "tela": material("Tela sofá", (0.45, 0.47, 0.48), 0.95),
        "tela_clara": material("Tela clara", (0.85, 0.82, 0.76), 0.95),
        "colchon": material("Ropa de cama", (0.93, 0.92, 0.90), 0.9),
        "lacado": material("Mueble lacado", (0.94, 0.94, 0.93), 0.3),
        "encimera": material("Encimera", (0.20, 0.20, 0.21), 0.25),
        "inox": material("Inox", (0.75, 0.75, 0.76), 0.25, metal=1.0),
        "loza": material("Loza", (0.97, 0.97, 0.97), 0.08),
        "negro": material("Negro", (0.02, 0.02, 0.02), 0.4),
        "barandilla": material("Barandilla", (0.12, 0.12, 0.12), 0.4, metal=0.8),
        "exterior": material("Fachada", (0.90, 0.88, 0.84), 0.9),
        "planta": material("Hojas", (0.12, 0.30, 0.10), 0.6),
        "calle": material("Calle", (0.33, 0.33, 0.32), 0.9),
        "cesped": material("Césped", (0.16, 0.26, 0.08), 0.9),
        "ventanas_vecinas": material("Ventanas vecinas", (0.10, 0.12, 0.15), 0.1),
    }


# ----------------------------------------------------------------------- primitivas

def caja(nombre, x0, y0, z0, x1, y1, z1, mat, coleccion, bisel=0.0):
    x0, x1 = sorted((x0, x1))
    y0, y1 = sorted((y0, y1))
    z0, z1 = sorted((z0, z1))
    me = bpy.data.meshes.new(nombre)
    v = [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
         (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]
    f = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    me.from_pydata(v, [], f)
    me.update()
    ob = bpy.data.objects.new(nombre, me)
    ob.data.materials.append(mat)
    col(coleccion).objects.link(ob)
    if bisel:
        m = ob.modifiers.new("Bisel", "BEVEL")
        m.width = bisel
        m.segments = 3
        m.limit_method = "ANGLE"
    _uv_cubo(ob)
    return ob


def _uv_cubo(ob):
    """UV en metros reales (proyección por caras), para que las texturas no se estiren."""
    me = ob.data
    uv = me.uv_layers.new(name="UV")
    for poly in me.polygons:
        n = poly.normal
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            if abs(n.z) > 0.5:
                uv.data[li].uv = (co.x, co.y)
            elif abs(n.x) > 0.5:
                uv.data[li].uv = (co.y, co.z)
            else:
                uv.data[li].uv = (co.x, co.z)


def cilindro(nombre, x, y, z0, z1, radio, mat, coleccion, lados=48):
    bpy.ops.mesh.primitive_cylinder_add(vertices=lados, radius=radio, depth=z1 - z0,
                                        location=(x, y, (z0 + z1) / 2))
    ob = bpy.context.active_object
    ob.name = nombre
    ob.data.materials.append(mat)
    for c in ob.users_collection:
        c.objects.unlink(ob)
    col(coleccion).objects.link(ob)
    bpy.ops.object.shade_smooth()
    return ob


def esfera(nombre, x, y, z, radio, mat, coleccion, escala=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=radio, location=(x, y, z))
    ob = bpy.context.active_object
    ob.name = nombre
    ob.scale = escala
    ob.data.materials.append(mat)
    for c in ob.users_collection:
        c.objects.unlink(ob)
    col(coleccion).objects.link(ob)
    bpy.ops.object.shade_smooth()
    return ob


# ------------------------------------------------------------------ muros y huecos

def muro(m, M):
    """m = {nombre, rect: (x0, y0, x1, y1), huecos: [...], exterior: bool}.

    Cada hueco: {a0, a1, tipo: puerta|balconera|ventana|corredera|paso, z0, z1,
    bisagra: 'a0'|'a1', lado: +1|-1 (hacia dónde abre, en el eje perpendicular),
    abierta: bool}. a0/a1 son coordenadas absolutas a lo largo del muro.
    """
    x0, y0, x1, y1 = m["rect"]
    eje_x = (x1 - x0) >= (y1 - y0)
    inicio, fin = (x0, x1) if eje_x else (y0, y1)
    huecos = sorted(m.get("huecos", []), key=lambda h: h["a0"])
    mat = M["pared"]

    def tramo(a, b, z0, z1, sufijo):
        if b - a < 1e-4 or z1 - z0 < 1e-4:
            return
        if eje_x:
            caja(f"{m['nombre']}{sufijo}", a, y0, z0, b, y1, z1, mat, "Estructura")
        else:
            caja(f"{m['nombre']}{sufijo}", x0, a, z0, x1, b, z1, mat, "Estructura")

    cursor = inicio
    for i, h in enumerate(huecos):
        tramo(cursor, h["a0"], 0, ALTO_TECHO, f".{i}")
        z0, z1 = _alturas(h)
        tramo(h["a0"], h["a1"], 0, z0, f".{i}.bajo")
        tramo(h["a0"], h["a1"], z1, ALTO_TECHO, f".{i}.dintel")
        carpinteria(m, h, eje_x, M)
        cursor = h["a1"]
    tramo(cursor, fin, 0, ALTO_TECHO, ".fin")


def _alturas(h):
    por_tipo = {"puerta": (0, ALTO_PUERTA), "paso": (0, ALTO_PUERTA),
                "balconera": (0, 2.20), "corredera": (0, 2.20), "ventana": (1.0, 2.20)}
    z0, z1 = por_tipo[h["tipo"]]
    return h.get("z0", z0), h.get("z1", z1)


def carpinteria(m, h, eje_x, M):
    x0, y0, x1, y1 = m["rect"]
    e0, e1 = (y0, y1) if eje_x else (x0, x1)  # grosor del muro
    centro = (e0 + e1) / 2
    a0, a1 = h["a0"], h["a1"]
    z0, z1 = _alturas(h)
    nombre = f"{m['nombre']}.{h['tipo']}.{a0:.2f}"
    marco = 0.05

    def c(n, a_0, a_1, e_0, e_1, z_0, z_1, mat, bisel=0.0):
        if eje_x:
            return caja(n, a_0, e_0, z_0, a_1, e_1, z_1, mat, "Carpinteria", bisel)
        return caja(n, e_0, a_0, z_0, e_1, a_1, z_1, mat, "Carpinteria", bisel)

    if h["tipo"] == "paso":
        return
    if h["tipo"] == "puerta":
        # cerco (tapajuntas a ras de muro) y hoja
        c(nombre + ".cerco_a", a0, a0 + 0.03, e0 - 0.01, e1 + 0.01, 0, z1, M["madera_puerta"])
        c(nombre + ".cerco_b", a1 - 0.03, a1, e0 - 0.01, e1 + 0.01, 0, z1, M["madera_puerta"])
        c(nombre + ".cerco_c", a0, a1, e0 - 0.01, e1 + 0.01, z1 - 0.03, z1, M["madera_puerta"])
        ancho = (a1 - a0) - 0.06
        grueso = 0.04
        if h.get("abierta", True):
            lado = h.get("lado", 1)
            bis = a0 + 0.03 if h.get("bisagra", "a0") == "a0" else a1 - 0.03
            cara = e1 if lado > 0 else e0
            a_h0, a_h1 = (bis, bis + grueso) if h.get("bisagra", "a0") == "a0" else (bis - grueso, bis)
            p = cara + lado * ancho
            c(nombre + ".hoja", a_h0, a_h1, min(cara, p), max(cara, p), 0.01, z1 - 0.03,
              M[h.get("mat_hoja", "madera_puerta")], 0.003)
        else:
            c(nombre + ".hoja", a0 + 0.03, a1 - 0.03, centro - grueso / 2, centro + grueso / 2,
              0.01, z1 - 0.03, M[h.get("mat_hoja", "madera_puerta")], 0.003)
        return

    # ventanas, balconeras y correderas: marco de aluminio + vidrio
    g = 0.07
    c(nombre + ".marco_a", a0, a0 + marco, centro - g / 2, centro + g / 2, z0, z1, M["aluminio"])
    c(nombre + ".marco_b", a1 - marco, a1, centro - g / 2, centro + g / 2, z0, z1, M["aluminio"])
    c(nombre + ".marco_inf", a0, a1, centro - g / 2, centro + g / 2, z0, z0 + marco, M["aluminio"])
    c(nombre + ".marco_sup", a0, a1, centro - g / 2, centro + g / 2, z1 - marco, z1, M["aluminio"])
    hojas = 2 if (a1 - a0) > 0.9 else 1
    paso = (a1 - a0) / hojas
    for k in range(1, hojas):
        a = a0 + k * paso
        c(f"{nombre}.montante{k}", a - 0.03, a + 0.03, centro - g / 2, centro + g / 2, z0, z1, M["aluminio"])
    c(nombre + ".vidrio", a0 + marco, a1 - marco, centro - 0.006, centro + 0.006,
      z0 + marco, z1 - marco, M["vidrio"])
    if h["tipo"] == "ventana":
        c(nombre + ".vierteaguas", a0 - 0.02, a1 + 0.02, e0 - 0.03, e1 + 0.03, z0 - 0.03, z0, M["encimera"])


# --------------------------------------------------------------------------- suelos

def suelos(planta, M):
    for s in planta["suelos"]:
        x0, y0, x1, y1 = s["rect"]
        z = s.get("z", 0.0)
        caja(f"Suelo.{s['nombre']}", x0, y0, -0.02, x1, y1, z, M[s.get("mat", "suelo")], "Suelos")
    for i, a in enumerate(planta.get("alicatados", [])):
        # piel de azulejo de 1 cm sobre las caras interiores del baño. Huecos por lado:
        # `puertas` = tramos (x0, x1) del lado superior (y1) libres hasta ALTO_PUERTA;
        # `huecos` = {"y0"|"y1"|"x0"|"x1": [(a0, a1) o (a0, a1, z_alto)]} en cualquier lado
        # (z_alto None = libre hasta el techo).
        x0, y0, x1, y1 = a["rect"]
        e = 0.01
        huecos = {k: list(v) for k, v in a.get("huecos", {}).items()}
        huecos.setdefault("y1", []).extend(a.get("puertas", []))
        lados = {"y0": (x0, x1, lambda p, q: (p, y0, q, y0 + e)),
                 "y1": (x0, x1, lambda p, q: (p, y1 - e, q, y1)),
                 "x0": (y0, y1, lambda p, q: (x0, p, x0 + e, q)),
                 "x1": (y0, y1, lambda p, q: (x1 - e, p, x1, q))}
        for lado, (ini, fin, r) in lados.items():
            cursor = ini
            for j, h in enumerate(sorted(huecos.get(lado, []))):
                p0, p1 = h[0], h[1]
                z_alto = h[2] if len(h) > 2 else ALTO_PUERTA
                caja(f"Alicatado.{i}.{lado}.{j}", *r(cursor, p0)[:2], 0.004, *r(cursor, p0)[2:], ALTO_TECHO,
                     M["alicatado"], "Estructura")
                if z_alto is not None and z_alto < ALTO_TECHO:
                    caja(f"Alicatado.{i}.{lado}.d{j}", *r(p0, p1)[:2], z_alto, *r(p0, p1)[2:], ALTO_TECHO,
                         M["alicatado"], "Estructura")
                cursor = p1
            caja(f"Alicatado.{i}.{lado}.fin", *r(cursor, fin)[:2], 0.004, *r(cursor, fin)[2:], ALTO_TECHO,
                 M["alicatado"], "Estructura")
    for i, t in enumerate(planta["techos"]):
        x0, y0, x1, y1 = t
        caja(f"Techo.{i}", x0, y0, ALTO_TECHO, x1, y1, ALTO_TECHO + 0.25, M["techo"], "Estructura")
        caja(f"Forjado.{i}", x0, y0, -0.30, x1, y1, -0.02, M["exterior"], "Estructura")


def terraza(planta, M):
    t = planta.get("terraza")
    if not t:
        return
    for i, r in enumerate(t["suelo"]):
        x0, y0, x1, y1 = r
        caja(f"Terraza.suelo.{i}", x0, y0, -0.30, x1, y1, -0.01, M["suelo_terraza"], "Suelos")
    for i, (x0, y0, x1, y1) in enumerate(t["barandilla"]):
        # peto bajo de obra + barandilla de vidrio con pasamanos
        caja(f"Terraza.peto.{i}", x0, y0, -0.01, x1, y1, 0.15, M["exterior"], "Estructura")
        eje_x = (x1 - x0) >= (y1 - y0)
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        if eje_x:
            caja(f"Terraza.vidrio.{i}", x0, cy - 0.006, 0.15, x1, cy + 0.006, 1.05, M["vidrio"], "Estructura")
            caja(f"Terraza.pasamanos.{i}", x0, cy - 0.03, 1.05, x1, cy + 0.03, 1.10, M["barandilla"], "Estructura")
        else:
            caja(f"Terraza.vidrio.{i}", cx - 0.006, y0, 0.15, cx + 0.006, y1, 1.05, M["vidrio"], "Estructura")
            caja(f"Terraza.pasamanos.{i}", cx - 0.03, y0, 1.05, cx + 0.03, y1, 1.10, M["barandilla"], "Estructura")
    for i, (x0, y0, x1, y1) in enumerate(t.get("muros", [])):
        caja(f"Terraza.muro.{i}", x0, y0, -0.01, x1, y1, ALTO_TECHO, M["exterior"], "Estructura")
    if t.get("vuelo"):
        x0, y0, x1, y1 = t["vuelo"]
        caja("Terraza.vuelo", x0, y0, ALTO_TECHO, x1, y1, ALTO_TECHO + 0.25, M["exterior"], "Estructura")


# ------------------------------------------------------------------------ mobiliario
# Cada mueble se coloca con su rectángulo en planta (x0, y0, x1, y1). `frente` indica
# hacia dónde mira (+x, -x, +y, -y): el respaldo o la parte trasera queda al otro lado.

def _orienta(x0, y0, x1, y1, frente):
    """Devuelve funciones para trabajar en coordenadas locales (u = ancho, v = fondo desde
    el frente hacia atrás) y pasarlas a un rectángulo en planta."""
    if frente in ("+y", "-y"):
        ancho, fondo = x1 - x0, y1 - y0
    else:
        ancho, fondo = y1 - y0, x1 - x0

    def r(u0, v0, u1, v1):
        if frente == "-y":   # frente hacia -y: v crece hacia +y
            return x0 + u0, y0 + v0, x0 + u1, y0 + v1
        if frente == "+y":
            return x0 + u0, y1 - v1, x0 + u1, y1 - v0
        if frente == "-x":
            return x0 + v0, y0 + u0, x0 + v1, y0 + u1
        return x1 - v1, y0 + u0, x1 - v0, y0 + u1  # +x
    return ancho, fondo, r


def mueble_caja(n, rect, z0, z1, mat, bisel=0.01):
    x0, y0, x1, y1 = rect
    return caja(n, x0, y0, z0, x1, y1, z1, mat, "Mobiliario", bisel)


def sofa(n, rect, frente, M, mat="tela", brazos=(True, True)):
    ancho, fondo, r = _orienta(*rect, frente)
    t = M[mat]
    mueble_caja(n + ".base", r(0, 0.05, ancho, fondo), 0.10, 0.40, t, 0.04)
    mueble_caja(n + ".respaldo", r(0, fondo - 0.20, ancho, fondo), 0.10, 0.82, t, 0.05)
    ua = 0.18 if brazos[0] else 0.0
    ub = ancho - (0.18 if brazos[1] else 0.0)
    if brazos[0]:
        mueble_caja(n + ".brazo_a", r(0, 0.05, 0.18, fondo), 0.10, 0.62, t, 0.05)
    if brazos[1]:
        mueble_caja(n + ".brazo_b", r(ancho - 0.18, 0.05, ancho, fondo), 0.10, 0.62, t, 0.05)
    plazas = max(1, round((ub - ua) / 0.75))
    w = (ub - ua) / plazas
    for k in range(plazas):
        mueble_caja(f"{n}.cojin{k}", r(ua + k * w + 0.01, 0.06, ua + (k + 1) * w - 0.01, fondo - 0.20),
                    0.40, 0.52, t, 0.05)
    for k, (u0, u1) in enumerate(((0.05, 0.12), (ancho - 0.12, ancho - 0.05))):
        mueble_caja(f"{n}.pata{k}a", r(u0, 0.08, u1, 0.15), 0, 0.10, M["negro"], 0)
        mueble_caja(f"{n}.pata{k}b", r(u0, fondo - 0.15, u1, fondo - 0.08), 0, 0.10, M["negro"], 0)


def chaise(n, rect, frente, M, mat="tela", brazo="fin"):
    """Pieza de chaise longue de un sofá en L (sin respaldo; `frente` = lado abierto).
    `brazo`: "fin" (al final del ancho, por defecto), "inicio" o None."""
    ancho, fondo, r = _orienta(*rect, frente)
    t = M[mat]
    mueble_caja(n + ".base", r(0, 0, ancho, fondo), 0.10, 0.40, t, 0.04)
    u0, u1 = (0.18 if brazo == "inicio" else 0.01), (ancho - 0.18 if brazo == "fin" else ancho - 0.01)
    mueble_caja(n + ".cojin", r(u0, 0.01, u1, fondo - 0.01), 0.40, 0.52, t, 0.05)
    if brazo == "fin":
        mueble_caja(n + ".brazo", r(ancho - 0.18, 0, ancho, fondo), 0.10, 0.62, t, 0.05)
    elif brazo == "inicio":
        mueble_caja(n + ".brazo", r(0, 0, 0.18, fondo), 0.10, 0.62, t, 0.05)


def mesa_baja(n, rect, M):
    x0, y0, x1, y1 = rect
    mueble_caja(n + ".tablero", rect, 0.36, 0.40, M["madera"], 0.005)
    for k, (a, b) in enumerate(((x0 + 0.04, y0 + 0.04), (x1 - 0.07, y0 + 0.04),
                                (x0 + 0.04, y1 - 0.07), (x1 - 0.07, y1 - 0.07))):
        mueble_caja(f"{n}.pata{k}", (a, b, a + 0.03, b + 0.03), 0, 0.36, M["negro"], 0)


def mesa(n, rect, M, alto=0.75, mat="madera"):
    """Mesa rectangular de comedor (tablero de 3 cm y cuatro patas)."""
    x0, y0, x1, y1 = rect
    mueble_caja(n + ".tablero", rect, alto - 0.03, alto, M[mat], 0.005)
    for k, (a, b) in enumerate(((x0 + 0.04, y0 + 0.04), (x1 - 0.08, y0 + 0.04),
                                (x0 + 0.04, y1 - 0.08), (x1 - 0.08, y1 - 0.08))):
        mueble_caja(f"{n}.pata{k}", (a, b, a + 0.04, b + 0.04), 0, alto - 0.03, M["negro"], 0)


def mueble_tv(n, rect, frente, M):
    ancho, fondo, r = _orienta(*rect, frente)
    mueble_caja(n, rect, 0.08, 0.50, M["lacado"], 0.005)
    mueble_caja(n + ".zocalo", r(0.05, 0.03, ancho - 0.05, fondo - 0.03), 0, 0.08, M["negro"], 0)
    # televisor de 55" (1,23 m de ancho) sobre el mueble, pegado a la pared
    u0 = (ancho - 1.23) / 2
    mueble_caja(n + ".tv", r(u0, fondo - 0.06, u0 + 1.23, fondo - 0.03), 0.95, 1.66, M["negro"], 0.003)


def mesa_redonda(n, x, y, diametro, M, alto=0.75, mat="madera"):
    cilindro(n + ".tablero", x, y, alto - 0.03, alto, diametro / 2, M[mat], "Mobiliario")
    cilindro(n + ".pie", x, y, 0.03, alto - 0.03, 0.04, M["negro"], "Mobiliario", 16)
    cilindro(n + ".base", x, y, 0, 0.03, 0.22, M["negro"], "Mobiliario", 32)


def silla(n, x, y, angulo, M, alto_asiento=0.46, mat="madera"):
    """Silla de 0,45 × 0,50 m centrada en (x, y); `angulo` en grados hacia donde mira."""
    piezas = []
    s = 0.45
    piezas.append(caja(n + ".asiento", -s / 2, -0.25, alto_asiento - 0.04, s / 2, 0.25, alto_asiento,
                       M[mat], "Mobiliario", 0.01))
    piezas.append(caja(n + ".respaldo", -s / 2, -0.25, alto_asiento, s / 2, -0.22, 0.86,
                       M[mat], "Mobiliario", 0.01))
    for k, (a, b) in enumerate(((-s / 2 + 0.02, -0.23), (s / 2 - 0.05, -0.23),
                                (-s / 2 + 0.02, 0.20), (s / 2 - 0.05, 0.20))):
        piezas.append(caja(f"{n}.pata{k}", a, b, 0, a + 0.03, b + 0.03, alto_asiento - 0.04,
                           M["negro"], "Mobiliario"))
    _agrupa(n, piezas, x, y, angulo - 90)


def taburete(n, x, y, M, alto=0.65):
    cilindro(n + ".asiento", x, y, alto - 0.05, alto, 0.18, M["madera"], "Mobiliario", 32)
    cilindro(n + ".pie", x, y, 0.03, alto - 0.05, 0.025, M["negro"], "Mobiliario", 12)
    cilindro(n + ".base", x, y, 0, 0.03, 0.17, M["negro"], "Mobiliario", 32)


def _agrupa(n, piezas, x, y, angulo):
    padre = bpy.data.objects.new(n, None)
    col("Mobiliario").objects.link(padre)
    for p in piezas:
        p.parent = padre
    padre.location = (x, y, 0)
    padre.rotation_euler = (0, 0, math.radians(angulo))


def cama(n, rect, cabecero, M):
    """`cabecero`: lado de la pared del cabecero (+x, -x, +y, -y)."""
    frente = {"+x": "-x", "-x": "+x", "+y": "-y", "-y": "+y"}[cabecero]
    ancho, fondo, r = _orienta(*rect, frente)
    mueble_caja(n + ".somier", r(0.02, 0.02, ancho - 0.02, fondo - 0.04), 0.12, 0.32, M["madera"], 0.01)
    mueble_caja(n + ".colchon", r(0.03, 0.03, ancho - 0.03, fondo - 0.05), 0.32, 0.55, M["colchon"], 0.04)
    mueble_caja(n + ".nordico", r(0, 0, ancho, fondo - 0.55), 0.40, 0.58, M["tela_clara"], 0.04)
    mueble_caja(n + ".cabecero", r(0, fondo - 0.05, ancho, fondo), 0, 1.10, M["tela"], 0.02)
    almohadas = 2 if ancho > 1.2 else 1
    w = (ancho - 0.10) / almohadas
    for k in range(almohadas):
        mueble_caja(f"{n}.almohada{k}", r(0.05 + k * w + 0.03, fondo - 0.50, 0.05 + (k + 1) * w - 0.03,
                                          fondo - 0.10), 0.55, 0.68, M["colchon"], 0.05)
    for k, (u0, u1) in enumerate(((0.03, 0.08), (ancho - 0.08, ancho - 0.03))):
        mueble_caja(f"{n}.pata{k}", r(u0, 0.03, u1, 0.08), 0, 0.12, M["negro"], 0)


def mesilla(n, rect, M):
    mueble_caja(n, rect, 0.08, 0.50, M["madera"], 0.005)
    x0, y0, x1, y1 = rect
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    cilindro(n + ".lampara.pie", cx, cy, 0.50, 0.80, 0.015, M["negro"], "Mobiliario", 12)
    cilindro(n + ".lampara.pantalla", cx, cy, 0.72, 0.90, 0.11, M["tela_clara"], "Mobiliario", 32)
    # sin luz: dentro de una pantalla cerrada no ilumina nada y cuesta en el paseo


def armario(n, rect, frente, M, alto=2.40):
    ancho, fondo, r = _orienta(*rect, frente)
    mueble_caja(n, rect, 0, alto, M["lacado"], 0.004)
    puertas = max(1, round(ancho / 0.5))
    w = ancho / puertas
    for k in range(1, puertas):
        mueble_caja(f"{n}.junta{k}", r(k * w - 0.002, -0.001, k * w + 0.002, 0.002), 0.02, alto - 0.02,
                    M["negro"], 0)
    for k in range(puertas):
        u = k * w + (w - 0.04 if k % 2 == 0 else 0.03)
        mueble_caja(f"{n}.tirador{k}", r(u, -0.02, u + 0.012, 0), 0.9, 1.3, M["inox"], 0)


def cocina(n, rect, frente, M, modulos, alto_altos=(1.45, 2.15)):
    """Bancada con `modulos` = lista de (ancho, tipo): mueble|fregadero|placa|lavadora|nevera."""
    ancho, fondo, r = _orienta(*rect, frente)
    u = 0.0
    for k, (w, tipo) in enumerate(modulos):
        nm = f"{n}.{k}.{tipo}"
        if tipo == "nevera":
            mueble_caja(nm, r(u, 0, u + w, fondo), 0, 2.15, M["lacado"], 0.004)
            mueble_caja(nm + ".junta", r(u, -0.001, u + w, 0.001), 0.88, 0.89, M["negro"], 0)
        else:
            mueble_caja(nm, r(u, 0.02, u + w, fondo), 0.10, 0.87, M["lacado"], 0.003)
            mueble_caja(nm + ".zocalo", r(u, 0.06, u + w, fondo), 0, 0.10, M["negro"], 0)
            mueble_caja(nm + ".encimera", r(u, -0.02, u + w, fondo), 0.87, 0.90, M["encimera"], 0.002)
            mueble_caja(nm + ".tirador", r(u + 0.05, -0.02, u + w - 0.05, 0), 0.80, 0.81, M["inox"], 0)
            if tipo == "fregadero":
                mueble_caja(nm + ".seno", r(u + 0.08, 0.08, u + w - 0.08, fondo - 0.12), 0.75, 0.905,
                            M["inox"], 0.01)
                mueble_caja(nm + ".grifo", r(u + w / 2 - 0.015, fondo - 0.10, u + w / 2 + 0.015, fondo - 0.07),
                            0.90, 1.20, M["inox"], 0.005)
            if tipo == "placa":
                mueble_caja(nm + ".vitro", r(u + 0.03, 0.05, u + w - 0.03, fondo - 0.05), 0.90, 0.905,
                            M["negro"], 0.002)
                mueble_caja(nm + ".campana", r(u, fondo - 0.35, u + w, fondo), 1.55, 1.60, M["inox"], 0.003)
                mueble_caja(nm + ".campana_tubo", r(u + w / 2 - 0.12, fondo - 0.25, u + w / 2 + 0.12, fondo),
                            1.60, ALTO_TECHO, M["inox"], 0.003)
            if tipo == "lavadora":
                x0_, y0_, x1_, y1_ = r(u + 0.05, -0.01, u + w - 0.05, 0)
                mueble_caja(nm + ".frente", (x0_, y0_, x1_, y1_), 0.12, 0.84, M["lacado"], 0.002)
            if tipo != "placa":
                mueble_caja(nm + ".alto", r(u, fondo - 0.35, u + w, fondo), alto_altos[0], alto_altos[1],
                            M["lacado"], 0.003)
        u += w


def isla(n, rect, M):
    mueble_caja(n + ".cuerpo", rect, 0.10, 0.87, M["lacado"], 0.003)
    x0, y0, x1, y1 = rect
    mueble_caja(n + ".zocalo", (x0 + 0.04, y0 + 0.04, x1 - 0.04, y1 - 0.04), 0, 0.10, M["negro"], 0)
    mueble_caja(n + ".encimera", (x0 - 0.02, y0 - 0.02, x1 + 0.02, y1 + 0.02), 0.87, 0.90, M["encimera"], 0.002)


def lavabo(n, rect, frente, M):
    ancho, fondo, r = _orienta(*rect, frente)
    mueble_caja(n + ".mueble", r(0, 0, ancho, fondo), 0.30, 0.82, M["madera"], 0.004)
    mueble_caja(n + ".encimera", r(-0.01, -0.01, ancho + 0.01, fondo), 0.82, 0.86, M["loza"], 0.01)
    mueble_caja(n + ".seno", r(0.10, 0.08, ancho - 0.10, fondo - 0.10), 0.78, 0.865, M["loza"], 0.02)
    mueble_caja(n + ".grifo", r(ancho / 2 - 0.015, fondo - 0.08, ancho / 2 + 0.015, fondo - 0.05),
                0.86, 1.05, M["inox"], 0.005)
    mueble_caja(n + ".espejo", r(0.02, fondo - 0.01, ancho - 0.02, fondo), 1.05, 1.85, M["inox"], 0.003)


def inodoro(n, rect, frente, M):
    ancho, fondo, r = _orienta(*rect, frente)
    mueble_caja(n + ".cisterna", r(0.02, fondo - 0.17, ancho - 0.02, fondo), 0.40, 0.80, M["loza"], 0.02)
    mueble_caja(n + ".pie", r(0.08, 0.15, ancho - 0.08, fondo - 0.10), 0, 0.38, M["loza"], 0.04)
    mueble_caja(n + ".taza", r(0.02, 0, ancho - 0.02, fondo - 0.10), 0.30, 0.40, M["loza"], 0.06)
    mueble_caja(n + ".tapa", r(0.03, 0.01, ancho - 0.03, fondo - 0.17), 0.40, 0.42, M["loza"], 0.04)


def ducha(n, rect, M, mampara=None):
    """Plato de ducha + rociador; `mampara` = rectángulo (x0, y0, x1, y1) del vidrio fijo."""
    x0, y0, x1, y1 = rect
    mueble_caja(n + ".plato", rect, 0, 0.04, M["loza"], 0.01)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    cilindro(n + ".rociador", cx, cy, 2.15, 2.16, 0.12, M["inox"], "Mobiliario", 32)
    if mampara:
        a, b, c_, d = mampara
        caja(n + ".mampara", a, b, 0.04, c_, d, 2.00, M["vidrio"], "Mobiliario")


def banera(n, rect, M, grifo="-y", alto=0.55, borde=0.07):
    """Bañera empotrada: fondo y cuatro bordes de loza; `grifo` = lado del grifo (+x, -x, +y, -y)."""
    x0, y0, x1, y1 = rect
    e = borde
    mueble_caja(n + ".fondo", rect, 0, 0.12, M["loza"], 0.01)
    for k, (a, b, c_, d) in enumerate(((x0, y0, x0 + e, y1), (x1 - e, y0, x1, y1),
                                       (x0 + e, y0, x1 - e, y0 + e), (x0 + e, y1 - e, x1 - e, y1))):
        mueble_caja(f"{n}.borde{k}", (a, b, c_, d), 0, alto, M["loza"], 0.01)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    g = {"-y": (cx, y0 + e / 2), "+y": (cx, y1 - e / 2), "-x": (x0 + e / 2, cy), "+x": (x1 - e / 2, cy)}[grifo]
    mueble_caja(n + ".grifo", (g[0] - 0.02, g[1] - 0.02, g[0] + 0.02, g[1] + 0.02), alto, alto + 0.18,
                M["inox"], 0.005)


def planta_maceta(n, x, y, M, alto=1.0):
    cilindro(n + ".maceta", x, y, 0, 0.35, 0.18, M["lacado"], "Mobiliario", 32)
    esfera(n + ".hojas", x, y, 0.35 + alto * 0.45, 0.30, M["planta"], "Mobiliario", (1, 1, alto * 1.4))


def alfombra(n, rect, M, mat="tela_clara"):
    mueble_caja(n, rect, 0, 0.012, M[mat], 0.003)


def tumbona(n, rect, frente, M):
    ancho, fondo, r = _orienta(*rect, frente)
    mueble_caja(n + ".base", r(0, 0, ancho, fondo), 0.15, 0.30, M["madera"], 0.01)
    mueble_caja(n + ".cojin", r(0.02, 0.02, ancho - 0.02, fondo * 0.7), 0.30, 0.36, M["tela_clara"], 0.02)
    mueble_caja(n + ".respaldo", r(0.02, fondo * 0.7, ancho - 0.02, fondo - 0.02), 0.30, 0.75,
                M["tela_clara"], 0.02)
    for k, (u0, v0) in enumerate(((0.03, 0.03), (ancho - 0.07, 0.03), (0.03, fondo - 0.07),
                                  (ancho - 0.07, fondo - 0.07))):
        mueble_caja(f"{n}.pata{k}", r(u0, v0, u0 + 0.04, v0 + 0.04), 0, 0.15, M["madera"], 0)


def modelo(n, modelo, x, y, angulo=0, M=None, z=0.0, escala=1.0):
    """Instancia un modelo de _comun/muebles.blend (colección `modelo`, enlazada, no copiada).
    Los modelos de la biblioteca miran a -Y; `angulo` es hacia dónde mira (0 = +X)."""
    col_m = bpy.data.collections.get(modelo)
    if col_m is None or col_m.library is None:
        with bpy.data.libraries.load(BIBLIOTECA, link=True, relative=True) as (origen, destino):
            destino.collections = [modelo]
        col_m = destino.collections[0]
    ob = bpy.data.objects.new(n, None)
    ob.instance_type = "COLLECTION"
    ob.instance_collection = col_m
    ob.location = (x, y, z)
    ob.rotation_euler = (0, 0, math.radians(angulo + 90))
    ob.scale = (escala,) * 3
    col("Mobiliario").objects.link(ob)
    return ob


MUEBLES = {
    "sofa": sofa, "chaise": chaise, "mesa_baja": mesa_baja, "mesa": mesa, "mueble_tv": mueble_tv,
    "cama": cama, "mesilla": mesilla, "armario": armario, "cocina": cocina, "isla": isla,
    "lavabo": lavabo, "inodoro": inodoro, "ducha": ducha, "banera": banera, "alfombra": alfombra,
    "tumbona": tumbona,
    "modelo": modelo,
}


# ------------------------------------------------------------------------ luz y paseo

def luz_puntual(n, x, y, z, vatios, color=(1.0, 0.9, 0.8), radio=0.05):
    d = bpy.data.lights.new(n, "POINT")
    d.energy = vatios
    d.color = color
    d.shadow_soft_size = radio
    ob = bpy.data.objects.new(n, d)
    ob.location = (x, y, z)
    col("Luces").objects.link(ob)
    return ob


def plafon(n, x, y, M, vatios=60):
    cilindro(n + ".plafon", x, y, ALTO_TECHO - 0.05, ALTO_TECHO, 0.15, M["loza"], "Luces", 32)
    luz_puntual(n, x, y, ALTO_TECHO - 0.12, vatios, (1.0, 0.88, 0.72), 0.12)


def sol_y_cielo(angulo_sol=(50, 0, 205), fuerza=4.0):
    """Sol físico + cielo procedural (sin descargas). Un HDRI de Poly Haven lo sustituye."""
    d = bpy.data.lights.new("Sol", "SUN")
    d.energy = fuerza
    d.angle = math.radians(0.6)
    d.color = (1.0, 0.95, 0.88)
    ob = bpy.data.objects.new("Sol", d)
    ob.rotation_euler = tuple(math.radians(a) for a in angulo_sol)
    col("Luces").objects.link(ob)
    w = bpy.context.scene.world or bpy.data.worlds.new("Mundo")
    bpy.context.scene.world = w
    w.use_nodes = True
    fondo = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    fondo.inputs["Color"].default_value = (0.55, 0.70, 0.95, 1)
    fondo.inputs["Strength"].default_value = 1.0


def cielo_hdri(archivo, giro_z=0.0, fuerza=1.0):
    """Cielo HDRI de _comun/texturas/. EEVEE extrae su sol y proyecta sombras. `giro_z`
    (grados) orienta el sol: elegirlo para que entre por las ventanas que interesen."""
    w = bpy.data.worlds.new("Cielo")
    bpy.context.scene.world = w
    w.use_nodes = True
    nt = w.node_tree
    fondo = next(n for n in nt.nodes if n.type == "BACKGROUND")
    fondo.inputs["Strength"].default_value = fuerza
    tc = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Rotation"].default_value[2] = math.radians(giro_z)
    env = nt.nodes.new("ShaderNodeTexEnvironment")
    env.image = bpy.data.images.load(os.path.join(TEXTURAS, archivo), check_existing=True)
    nt.links.new(tc.outputs["Generated"], mp.inputs["Vector"])
    nt.links.new(mp.outputs["Vector"], env.inputs["Vector"])
    nt.links.new(env.outputs["Color"], fondo.inputs["Color"])


def entorno(e, M):
    """Lo que se ve desde las ventanas: suelo de calle/jardín y bloques vecinos sencillos.
    e = {altura_planta: cota del suelo de la vivienda sobre la calle, bloques: [(x0, y0, x1, y1, alto)],
    jardin: (x0, y0, x1, y1)}"""
    z = -e.get("altura_planta", 3.2)
    caja("Entorno.calle", -60, -60, z - 0.1, 70, 70, z, M["calle"], "Estructura")
    if e.get("jardin"):
        x0, y0, x1, y1 = e["jardin"]
        caja("Entorno.jardin", x0, y0, z, x1, y1, z + 0.02, M["cesped"], "Estructura")
    # el propio edificio por debajo de la vivienda
    if e.get("planta_baja"):
        x0, y0, x1, y1 = e["planta_baja"]
        caja("Entorno.planta_baja", x0, y0, z, x1, y1, -0.30, M["exterior"], "Estructura")
    for i, (x0, y0, x1, y1, alto) in enumerate(e.get("bloques", [])):
        caja(f"Entorno.bloque.{i}", x0, y0, z, x1, y1, z + alto, M["exterior"], "Estructura")
        # bandas de ventanas: una por planta, en las cuatro caras
        plantas = int(alto // 3.0)
        for p in range(plantas):
            zb = z + p * 3.0 + 1.0
            caja(f"Entorno.bloque.{i}.ventanas.{p}", x0 - 0.02, y0 - 0.02, zb, x1 + 0.02, y1 + 0.02, zb + 1.3,
                 M["ventanas_vecinas"], "Estructura")


def camara_paseo(x, y, mira_a):
    cam = bpy.data.cameras.new("Paseo")
    cam.lens = 18
    cam.clip_start = 0.05
    ob = bpy.data.objects.new("Camara_paseo", cam)
    ob.location = (x, y, OJOS)
    dx, dy = mira_a[0] - x, mira_a[1] - y
    ob.rotation_euler = (math.radians(90), 0, math.atan2(dy, dx) - math.radians(90))
    col("Paseo").objects.link(ob)
    bpy.context.scene.camera = ob
    return ob


def ajustes_render():
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        pass
    ee = sc.eevee
    for attr, val in (("use_raytracing", True), ("use_shadows", True), ("use_fast_gi", True)):
        if hasattr(ee, attr):
            setattr(ee, attr, val)
    sc.render.resolution_x = 1920
    sc.render.resolution_y = 1080
    sc.view_settings.view_transform = "AgX" if "AgX" in [
        i.identifier for i in type(sc.view_settings).bl_rna.properties["view_transform"].enum_items] else \
        sc.view_settings.view_transform
    sc.unit_settings.system = "METRIC"
    # modo paseo: gravedad y altura de ojos
    wn = bpy.context.preferences.inputs.walk_navigation
    wn.use_gravity = True
    wn.view_height = OJOS
    wn.walk_speed = 1.4
    wn.jump_height = 0.4


def vista_paseo():
    """Deja los visores 3D mirando por la cámara de paseo, con sombreado «Rendered»."""
    for ventana in bpy.context.window_manager.windows:
        for area in ventana.screen.areas:
            if area.type != "VIEW_3D":
                continue
            esp = area.spaces.active
            esp.shading.type = "RENDERED"
            esp.overlay.show_overlays = False
            esp.region_3d.view_perspective = "CAMERA"
            esp.lens = 18


# --------------------------------------------------------------------------- todo

def construye(planta, guardar_en=None):
    limpia_escena()
    M = materiales_base()
    for clave, (asset, tamano) in planta.get("texturas", {}).items():
        M[clave] = material_pbr(f"{M[clave].name} ({asset})", asset, tamano)
    for m in planta["muros"]:
        muro(m, M)
    suelos(planta, M)
    terraza(planta, M)
    for spec in planta["mobiliario"]:
        spec = dict(spec)
        tipo = spec.pop("tipo")
        nombre = spec.pop("nombre")
        if tipo in MUEBLES:
            MUEBLES[tipo](nombre, M=M, **spec)
        elif tipo == "mesa_redonda":
            mesa_redonda(nombre, M=M, **spec)
        elif tipo == "silla":
            silla(nombre, M=M, **spec)
        elif tipo == "taburete":
            taburete(nombre, M=M, **spec)
        elif tipo == "planta":
            planta_maceta(nombre, M=M, **spec)
        else:
            raise ValueError(f"mueble desconocido: {tipo}")
    for i, (x, y) in enumerate(planta.get("plafones", [])):
        plafon(f"Plafon.{i}", x, y, M)
    if planta.get("cielo"):
        cielo_hdri(**planta["cielo"])
    else:
        sol_y_cielo(planta.get("sol", (50, 0, 205)))
    if planta.get("entorno"):
        entorno(planta["entorno"], M)
    camara_paseo(*planta["paseo"]["desde"], planta["paseo"]["mira_a"])
    ajustes_render()
    vista_paseo()
    if guardar_en:
        bpy.ops.wm.save_as_mainfile(filepath=guardar_en, relative_remap=True)
        bpy.ops.file.make_paths_relative()
        bpy.ops.wm.save_mainfile()
    return M
