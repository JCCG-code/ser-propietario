"""Insur Avora · Bloque 01 · Portal 03 · Planta P01 · Puerta C (obranuevaencordoba).

Plano: plano.jpg (Insur, «Vivienda 039», revisión 02 de 05/10/2026). Cotas medidas sobre la
imagen con su barra de escala (60,75 px = 1 m; 0 m en x=676,5 px, 4 m en x=919,5 px) y
comprobadas contra el cuadro de superficies del plano:
    cocina 7,01 m² → 7,07 · dormitorio 2 9,96 → 10,05 · dormitorio principal 13,96 → 14,1
    baño 2 3,26 → 3,38 · baño principal 3,88 → 4,06 · lavadero 1,64 → 1,61
    distribuidor 2,53 → 2,49 · terraza cubierta 5,67 → 5,85
    construida propia 75,07 → 73,3 por el contorno exterior dibujado.
Origen: esquina exterior inferior izquierda (puerta de entrada abajo, fachada con las
ventanas y la terraza arriba). X a la derecha, Y hacia la fachada.

Supuesto: altura libre 2,60 m (el plano no la da). El emplazamiento pone el norte arriba, así
que la fachada (+Y) mira al norte: el cielo se gira para que entre sol bajo de tarde de verano
por el noroeste, el único que llega a esa fachada. Bañera en el baño 2 y plato de ducha en el
principal, como los dibuja el plano. Acabados neutros (obra nueva sin fotos del piso ni memoria
de calidades): porcelánico imitación madera, gres en cocina, lavadero y baños. Error esperado ±5 cm.

Ejecutar en Blender (por MCP o desde el editor de texto):
    import runpy; runpy.run_path(r"<repo>/modelos/insur-avora-p3-1c/planta.py", run_name="__main__")
"""

PLANTA = {
    "nombre": "insur-avora-p3-1c",
    "muros": [
        # ---- exterior
        {"nombre": "Muro.sur", "rect": (0.0, 0.0, 10.798, 0.115),
         "huecos": [{"a0": 3.36, "a1": 4.31, "tipo": "puerta", "abierta": False, "mat_hoja": "madera"}]},
        {"nombre": "Muro.oeste", "rect": (0.0, 0.115, 0.148, 5.712)},
        {"nombre": "Fachada.terraza_salon", "rect": (0.0, 5.712, 3.374, 6.008),
         "huecos": [{"a0": 0.51, "a1": 1.93, "tipo": "corredera"}]},
        {"nombre": "Fachada.norte", "rect": (3.144, 6.815, 10.798, 7.144),
         "huecos": [{"a0": 3.57, "a1": 4.58, "tipo": "ventana"},
                    {"a0": 5.89, "a1": 7.29, "tipo": "ventana"},
                    {"a0": 8.59, "a1": 9.99, "tipo": "ventana"}]},
        {"nombre": "Muro.este", "rect": (10.634, 0.115, 10.798, 6.815)},
        # ---- tabiques
        {"nombre": "Tabique.salon_cocina", "rect": (3.374, 2.716, 3.473, 6.815),
         "huecos": [{"a0": 6.03, "a1": 6.79, "tipo": "balconera"}]},  # salida de la cocina a la terraza
        {"nombre": "Tabique.cocina_dormitorio2_sur", "rect": (3.473, 2.716, 7.934, 2.798),
         "huecos": [{"a0": 3.51, "a1": 4.31, "tipo": "puerta", "bisagra": "a0", "lado": 1},
                    {"a0": 5.37, "a1": 6.17, "tipo": "puerta", "bisagra": "a0", "lado": 1}]},
        {"nombre": "Tabique.cocina_dormitorio2", "rect": (5.235, 2.798, 5.333, 6.815)},
        {"nombre": "Tabique.dormitorios", "rect": (7.852, 2.798, 7.934, 6.815)},
        {"nombre": "Tabique.armario_dormitorio2", "rect": (6.272, 2.798, 6.370, 3.407)},
        {"nombre": "Tabique.suite", "rect": (7.226, 1.794, 7.325, 2.716),
         "huecos": [{"a0": 1.84, "a1": 2.67, "tipo": "puerta", "bisagra": "a0", "lado": 1}]},
        {"nombre": "Tabique.banos_norte", "rect": (4.444, 1.695, 10.634, 1.794),
         "huecos": [{"a0": 4.63, "a1": 5.43, "tipo": "puerta", "bisagra": "a0", "lado": -1},
                    {"a0": 5.79, "a1": 6.62, "tipo": "puerta", "bisagra": "a0", "lado": -1},
                    {"a0": 8.13, "a1": 8.97, "tipo": "puerta", "bisagra": "a0", "lado": -1}]},
        {"nombre": "Tabique.lavadero", "rect": (4.444, 0.115, 4.527, 1.695)},
        {"nombre": "Tabique.lavadero_bano2", "rect": (5.547, 0.115, 5.712, 1.695)},
        {"nombre": "Tabique.banos", "rect": (7.852, 0.115, 8.066, 1.695)},
        {"nombre": "Tabique.armario_ppal_a", "rect": (10.008, 3.325, 10.634, 3.407)},
        {"nombre": "Tabique.armario_ppal_b", "rect": (9.021, 1.794, 9.103, 2.403)},
    ],
    "suelos": [
        {"nombre": "general.a", "rect": (0.0, 0.0, 3.374, 6.008)},
        {"nombre": "general.b", "rect": (3.374, 0.0, 10.798, 7.144)},
        {"nombre": "cocina", "rect": (3.473, 2.798, 5.235, 6.815), "mat": "suelo_bano", "z": 0.004},
        {"nombre": "lavadero", "rect": (4.527, 0.115, 5.547, 1.695), "mat": "suelo_bano", "z": 0.004},
        {"nombre": "bano2", "rect": (5.712, 0.115, 7.852, 1.695), "mat": "suelo_bano", "z": 0.004},
        {"nombre": "bano_ppal", "rect": (8.066, 0.115, 10.634, 1.695), "mat": "suelo_bano", "z": 0.004},
    ],
    "techos": [(0.0, 0.0, 3.374, 6.008), (3.374, 0.0, 10.798, 7.144)],
    "alicatados": [  # baños alicatados hasta el techo (caras interiores)
        {"rect": (5.712, 0.115, 7.852, 1.695), "puertas": [(5.79, 6.62)]},
        {"rect": (8.066, 0.115, 10.634, 1.695), "puertas": [(8.13, 8.97)]},
    ],
    "terraza": {  # cubierta: la planta de arriba hace de techo
        "suelo": [(0.0, 6.008, 3.374, 7.835)],
        "barandilla": [(0.082, 7.79, 3.374, 7.835), (3.32, 7.144, 3.374, 7.79)],
        "muros": [(0.0, 6.008, 0.082, 7.835)],
        "vuelo": (0.0, 6.008, 3.374, 7.835),
    },
    # Mobiliario: posiciones del plano; medidas estándar (ver mobiliario.md).
    "mobiliario": [
        # salón
        {"tipo": "sofa", "nombre": "Sofa", "rect": (2.52, 3.31, 3.23, 5.50), "frente": "-x",
         "brazos": (True, False)},
        {"tipo": "chaise", "nombre": "Chaise", "rect": (1.91, 4.79, 2.52, 5.50), "frente": "-y",
         "brazo": "inicio"},
        {"tipo": "mesa_baja", "nombre": "Mesa_centro", "rect": (1.44, 3.56, 2.00, 4.49)},
        {"tipo": "mueble_tv", "nombre": "Mueble_TV", "rect": (0.148, 3.35, 0.55, 5.15), "frente": "+x"},
        {"tipo": "modelo", "nombre": "Planta_salon", "modelo": "PH.planta_maceta", "x": 0.42, "y": 5.42},
        # comedor
        {"tipo": "mesa", "nombre": "Mesa_comedor", "rect": (1.25, 0.76, 2.47, 1.63)},
        {"tipo": "modelo", "nombre": "Silla_1", "modelo": "PH.silla_comedor", "x": 1.58, "y": 1.78, "angulo": 270},
        {"tipo": "modelo", "nombre": "Silla_2", "modelo": "PH.silla_comedor", "x": 2.12, "y": 1.78, "angulo": 270},
        {"tipo": "modelo", "nombre": "Silla_3", "modelo": "PH.silla_comedor", "x": 1.58, "y": 0.61, "angulo": 90},
        {"tipo": "modelo", "nombre": "Silla_4", "modelo": "PH.silla_comedor", "x": 2.12, "y": 0.61, "angulo": 90},
        # cocina (bancada en el lado del dormitorio 2, de la puerta a la ventana)
        {"tipo": "cocina", "nombre": "Cocina", "rect": (4.635, 2.798, 5.235, 6.815), "frente": "-x",
         "modulos": [(0.65, "nevera"), (0.35, "mueble"), (0.60, "fregadero"), (0.60, "mueble"),
                     (0.60, "mueble"), (0.60, "placa"), (0.617, "mueble")]},
        # lavadero
        {"tipo": "cocina", "nombre": "Lavadero", "rect": (4.527, 0.115, 5.127, 0.715), "frente": "+y",
         "modulos": [(0.60, "lavadora")]},
        # dormitorio 2
        {"tipo": "cama", "nombre": "Cama_individual", "rect": (5.93, 5.50, 7.852, 6.42), "cabecero": "+x"},
        {"tipo": "mesilla", "nombre": "Mesilla_dorm2", "rect": (7.43, 4.98, 7.852, 5.45)},
        {"tipo": "armario", "nombre": "Armario_dorm2", "rect": (6.37, 2.798, 7.852, 3.358), "frente": "+y"},
        # dormitorio principal
        {"tipo": "cama", "nombre": "Cama_matrimonio", "rect": (8.68, 4.44, 10.634, 5.93), "cabecero": "+x"},
        {"tipo": "mesilla", "nombre": "Mesilla_ppal_1", "rect": (10.20, 5.98, 10.634, 6.45)},
        {"tipo": "mesilla", "nombre": "Mesilla_ppal_2", "rect": (10.20, 3.90, 10.634, 4.38)},
        {"tipo": "armario", "nombre": "Armario_ppal_1", "rect": (10.008, 2.403, 10.634, 3.325), "frente": "-x"},
        {"tipo": "armario", "nombre": "Armario_ppal_2", "rect": (9.103, 1.794, 10.634, 2.403), "frente": "+y"},
        # baño 2 (distribuidor)
        {"tipo": "lavabo", "nombre": "Lavabo_2", "rect": (5.712, 0.115, 6.32, 0.55), "frente": "+y"},
        {"tipo": "inodoro", "nombre": "Inodoro_2", "rect": (6.53, 0.115, 6.96, 0.70), "frente": "+y"},
        {"tipo": "banera", "nombre": "Banera_2", "rect": (7.16, 0.115, 7.852, 1.68), "grifo": "-y"},
        # baño principal (en suite)
        {"tipo": "lavabo", "nombre": "Lavabo_ppal", "rect": (8.066, 0.115, 8.87, 0.55), "frente": "+y"},
        {"tipo": "inodoro", "nombre": "Inodoro_ppal", "rect": (9.14, 0.115, 9.55, 0.70), "frente": "+y"},
        {"tipo": "ducha", "nombre": "Ducha_ppal", "rect": (9.81, 0.115, 10.634, 1.68),
         "mampara": (9.805, 0.115, 9.815, 1.05)},
        # terraza
        {"tipo": "mesa_redonda", "nombre": "Mesa_terraza", "x": 0.84, "y": 6.98, "diametro": 0.80},
        {"tipo": "silla", "nombre": "Silla_terraza_1", "x": 0.84, "y": 7.48, "angulo": 270},
        {"tipo": "silla", "nombre": "Silla_terraza_2", "x": 0.84, "y": 6.48, "angulo": 90},
        {"tipo": "modelo", "nombre": "Planta_terraza", "modelo": "PH.planta_maceta", "x": 2.95, "y": 7.45,
         "z": -0.01},
    ],
    "plafones": [(1.30, 4.30), (1.86, 1.20), (3.90, 1.40), (4.30, 4.80), (6.60, 4.60), (9.20, 4.90),
                 (6.20, 2.25), (6.80, 0.90), (9.30, 0.90), (5.04, 0.90), (1.70, 6.90)],
    # Texturas de Poly Haven (CC0) en _comun/texturas/: clave del material → (asset, metros que cubre)
    "texturas": {
        "suelo": ("oak_wood_planks", 1.2),
        "suelo_bano": ("interior_tiles", 1.9),
        "alicatado": ("long_white_tiles", 1.27),
        "suelo_terraza": ("floor_tiles_08", 1.5),
        "tela": ("poly_wool_herringbone", 0.27),
    },
    # Fachada (+Y) al norte: sol bajo de tarde de verano desde el noroeste (terraza y ventanas).
    "cielo": {"archivo": "qwantani_afternoon_puresky/qwantani_afternoon_puresky_2k.hdr", "giro_z": -171},
    # Sin entorno (calle, edificios): solo el piso, para que el paseo vaya más fluido.
    "paseo": {"desde": (3.85, 0.80), "mira_a": (1.30, 4.50)},
}


if __name__ == "__main__":
    import importlib
    import os
    import sys

    aqui = os.path.dirname(os.path.abspath(__file__))
    comun = os.path.join(aqui, "..", "_comun")
    if comun not in sys.path:
        sys.path.insert(0, comun)
    import exporta_web
    import vivienda

    importlib.reload(vivienda)
    importlib.reload(exporta_web)
    vivienda.construye(PLANTA, guardar_en=os.path.join(aqui, PLANTA["nombre"] + ".blend"))
    print(exporta_web.exporta(PLANTA, aqui))
