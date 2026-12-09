"""Residencial Alameda de Azahara · Portal 1 · Planta 1ª · B (obranuevaencordoba).

Plano: plano.jpg (Castelló Arquitectos). Cotas medidas sobre la imagen con su barra de
escala (63,3 px = 1 m; 0 m en x=69 px, 3 m en x=259 px) y comprobadas contra las
superficies del plano (salón-cocina 25,10 m² → 25,4; hall 4,00 → 4,06; baños 3,00/3,85 →
3,1/3,9). Origen: esquina exterior inferior izquierda; X a la derecha, Y hacia la terraza.
Altura libre supuesta 2,60 m (el plano no la da). Error esperado: ±5 cm.

Ejecutar en Blender (por MCP o desde el editor de texto):
    import runpy; runpy.run_path(r"<repo>/modelos/alameda-azahara-p1-1b/planta.py", run_name="__main__")
"""

PLANTA = {
    "nombre": "alameda-azahara-p1-1b",
    "muros": [
        # ---- exterior
        {"nombre": "Muro.oeste", "rect": (-0.12, -0.12, 0.13, 7.63)},
        {"nombre": "Muro.sur_cocina", "rect": (0.13, -0.12, 3.60, 0.12)},
        {"nombre": "Fachada.salon", "rect": (-0.12, 7.39, 3.44, 7.63),
         "huecos": [{"a0": 0.76, "a1": 3.33, "tipo": "corredera"}]},
        {"nombre": "Pilar.salon", "rect": (3.44, 7.27, 3.73, 8.34)},
        {"nombre": "Muro.sur_hall", "rect": (3.73, -0.12, 5.12, 0.12),
         "huecos": [{"a0": 3.97, "a1": 4.87, "tipo": "puerta", "abierta": False, "mat_hoja": "madera"}]},
        {"nombre": "Fachada.dormitorios", "rect": (3.73, 8.07, 9.77, 8.34),
         "huecos": [{"a0": 4.47, "a1": 5.94, "tipo": "balconera"},
                    {"a0": 7.28, "a1": 8.78, "tipo": "balconera"}]},
        {"nombre": "Muro.este", "rect": (9.51, 1.82, 9.77, 8.07)},
        {"nombre": "Muro.sur_banos", "rect": (5.12, 1.82, 9.51, 2.05)},
        # ---- tabiques
        {"nombre": "Tabique.salon", "rect": (3.60, 0.12, 3.73, 8.07),
         "huecos": [{"a0": 2.29, "a1": 3.08, "tipo": "puerta", "bisagra": "a1", "lado": -1}]},
        {"nombre": "Tabique.hall_banos", "rect": (5.02, 0.12, 5.12, 3.68)},
        {"nombre": "Tabique.hall_distrib", "rect": (3.73, 3.21, 5.02, 3.29),
         "huecos": [{"a0": 3.81, "a1": 4.60, "tipo": "puerta", "bisagra": "a0", "lado": 1}]},
        {"nombre": "Tabique.dorm_sur", "rect": (3.73, 4.66, 6.71, 4.76),
         "huecos": [{"a0": 3.81, "a1": 4.60, "tipo": "puerta", "bisagra": "a0", "lado": 1}]},
        {"nombre": "Tabique.distrib_ppal", "rect": (6.10, 3.76, 6.18, 4.66),
         "huecos": [{"a0": 3.80, "a1": 4.62, "tipo": "puerta", "bisagra": "a1", "lado": 1}]},
        {"nombre": "Tabique.dorm_ppal", "rect": (6.71, 4.76, 6.81, 8.07)},
        {"nombre": "Tabique.banos_norte", "rect": (5.12, 3.68, 9.51, 3.76),
         "huecos": [{"a0": 5.31, "a1": 5.94, "tipo": "puerta", "bisagra": "a1", "lado": -1},
                    {"a0": 7.24, "a1": 7.87, "tipo": "puerta", "bisagra": "a1", "lado": -1}]},
        {"nombre": "Tabique.banos", "rect": (7.00, 2.05, 7.13, 3.68)},
    ],
    "suelos": [
        {"nombre": "general.a", "rect": (-0.12, -0.12, 3.73, 7.63)},
        {"nombre": "general.b", "rect": (3.73, -0.12, 5.12, 8.34)},
        {"nombre": "general.c", "rect": (5.12, 1.82, 9.77, 8.34)},
        {"nombre": "bano1", "rect": (5.12, 2.05, 7.00, 3.68), "mat": "suelo_bano", "z": 0.004},
        {"nombre": "bano2", "rect": (7.13, 2.05, 9.51, 3.68), "mat": "suelo_bano", "z": 0.004},
    ],
    "techos": [(-0.12, -0.12, 3.73, 7.63), (3.73, -0.12, 5.12, 8.34), (5.12, 1.82, 9.77, 8.34)],
    "alicatados": [  # baños alicatados hasta el techo (caras interiores)
        {"rect": (5.12, 2.05, 7.00, 3.68), "puertas": [(5.31, 5.94)]},
        {"rect": (7.13, 2.05, 9.51, 3.68), "puertas": [(7.24, 7.87)]},
    ],
    "terraza": {
        "suelo": [(-0.12, 7.63, 3.44, 9.64), (3.44, 8.34, 9.77, 9.64)],
        "barandilla": [(-0.12, 9.58, 9.77, 9.64)],
        "muros": [(-0.24, 7.39, -0.12, 9.64), (9.77, 8.07, 9.89, 9.64)],
        "vuelo": (-0.24, 7.39, 9.89, 9.64),
    },
    # Mobiliario: posiciones del plano; medidas estándar (ver mobiliario.md).
    "mobiliario": [
        # salón
        {"tipo": "sofa", "nombre": "Sofa", "rect": (0.13, 4.27, 1.03, 6.90), "frente": "+x",
         "brazos": (False, True)},
        {"tipo": "chaise", "nombre": "Chaise", "rect": (1.03, 4.27, 1.73, 5.17), "frente": "+y"},
        {"tipo": "alfombra", "nombre": "Alfombra", "rect": (1.15, 5.25, 2.75, 6.85)},
        {"tipo": "modelo", "nombre": "Mesa_centro", "modelo": "PH.mesa_centro", "x": 1.75, "y": 5.95,
         "angulo": 0, "z": 0.012},
        {"tipo": "mueble_tv", "nombre": "Mueble_TV", "rect": (3.20, 5.25, 3.60, 7.05), "frente": "-x"},
        {"tipo": "modelo", "nombre": "Planta_salon", "modelo": "PH.planta_maceta", "x": 0.42, "y": 7.05},
        # comedor
        {"tipo": "mesa_redonda", "nombre": "Mesa_comedor", "x": 1.36, "y": 3.48, "diametro": 0.90},
        {"tipo": "modelo", "nombre": "Silla_1", "modelo": "PH.silla_comedor", "x": 1.91, "y": 3.48, "angulo": 180},
        {"tipo": "modelo", "nombre": "Silla_2", "modelo": "PH.silla_comedor", "x": 0.81, "y": 3.48, "angulo": 0},
        {"tipo": "modelo", "nombre": "Silla_3", "modelo": "PH.silla_comedor", "x": 1.36, "y": 4.03, "angulo": 270},
        {"tipo": "modelo", "nombre": "Silla_4", "modelo": "PH.silla_comedor", "x": 1.36, "y": 2.93, "angulo": 90},
        # cocina
        {"tipo": "cocina", "nombre": "Cocina", "rect": (0.13, 0.12, 3.60, 0.72), "frente": "+y",
         "modulos": [(0.60, "nevera"), (0.60, "fregadero"), (0.60, "placa"), (0.45, "mueble"),
                     (0.60, "lavadora"), (0.62, "mueble")]},
        {"tipo": "isla", "nombre": "Barra", "rect": (0.13, 1.55, 2.50, 2.15)},
        {"tipo": "taburete", "nombre": "Taburete_1", "x": 1.31, "y": 1.35},
        {"tipo": "taburete", "nombre": "Taburete_2", "x": 1.99, "y": 1.35},
        # dormitorio
        {"tipo": "cama", "nombre": "Cama_individual", "rect": (4.70, 7.15, 6.70, 8.05), "cabecero": "+x"},
        {"tipo": "mesilla", "nombre": "Mesilla_dorm", "rect": (6.30, 6.70, 6.70, 7.10)},
        {"tipo": "armario", "nombre": "Armario_dorm", "rect": (5.18, 4.76, 6.71, 5.36), "frente": "+y"},
        # dormitorio principal
        {"tipo": "cama", "nombre": "Cama_matrimonio", "rect": (7.51, 5.97, 9.51, 7.47), "cabecero": "+x"},
        {"tipo": "mesilla", "nombre": "Mesilla_ppal_1", "rect": (9.06, 7.52, 9.51, 7.92)},
        {"tipo": "mesilla", "nombre": "Mesilla_ppal_2", "rect": (9.06, 5.52, 9.51, 5.92)},
        {"tipo": "armario", "nombre": "Armario_ppal_1", "rect": (8.10, 3.76, 9.51, 4.36), "frente": "+y"},
        {"tipo": "armario", "nombre": "Armario_ppal_2", "rect": (8.91, 4.36, 9.51, 5.30), "frente": "-x"},
        # baño 1 (distribuidor)
        {"tipo": "lavabo", "nombre": "Lavabo_1", "rect": (5.13, 2.05, 5.83, 2.55), "frente": "+y"},
        {"tipo": "inodoro", "nombre": "Inodoro_1", "rect": (6.30, 3.05, 7.00, 3.45), "frente": "-x"},
        {"tipo": "ducha", "nombre": "Ducha_1", "rect": (6.20, 2.05, 7.00, 2.85),
         "mampara": (6.195, 2.05, 6.205, 2.85)},
        # baño 2 (en suite)
        {"tipo": "lavabo", "nombre": "Lavabo_2", "rect": (7.14, 2.05, 7.84, 2.55), "frente": "+y"},
        {"tipo": "inodoro", "nombre": "Inodoro_2", "rect": (8.10, 2.05, 8.50, 2.75), "frente": "+y"},
        {"tipo": "ducha", "nombre": "Ducha_2", "rect": (8.76, 2.05, 9.51, 3.65),
         "mampara": (8.755, 2.05, 8.765, 3.10)},
        # terraza
        {"tipo": "mesa_redonda", "nombre": "Mesa_terraza", "x": 1.60, "y": 8.75, "diametro": 0.80},
        {"tipo": "silla", "nombre": "Silla_terraza_1", "x": 0.70, "y": 9.10, "angulo": 0},
        {"tipo": "silla", "nombre": "Silla_terraza_2", "x": 0.70, "y": 8.35, "angulo": 0},
        {"tipo": "modelo", "nombre": "Planta_terraza", "modelo": "PH.planta_maceta", "x": 9.35, "y": 9.25,
         "z": -0.01, "escala": 1.2},
    ],
    "plafones": [(1.80, 5.80), (1.36, 3.48), (1.80, 1.10), (4.37, 1.60), (4.60, 4.20),
                 (5.20, 6.40), (8.00, 6.00), (6.00, 2.90), (8.30, 2.90)],
    # Texturas de Poly Haven (CC0) en _comun/texturas/: clave del material → (asset, metros que cubre)
    "texturas": {
        "suelo": ("oak_wood_planks", 1.2),
        "suelo_bano": ("interior_tiles", 1.9),
        "alicatado": ("long_white_tiles", 1.27),
        "suelo_terraza": ("floor_tiles_08", 1.5),
        "tela": ("poly_wool_herringbone", 0.27),
    },
    # El plano no indica el norte: se gira el cielo para que el sol de tarde entre por la terraza (+Y).
    "cielo": {"archivo": "qwantani_afternoon_puresky/qwantani_afternoon_puresky_2k.hdr", "giro_z": -136},
    # Sin entorno (calle, edificios): solo el piso, para que el paseo vaya más fluido.
    "paseo": {"desde": (2.60, 2.40), "mira_a": (1.50, 8.00)},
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
