"""Edificio Conecta · Escalera 2 · Planta 2ª · C (obranuevaencordoba).

Plano: plano.pdf (Castelló Arquitectos, página 36 del dossier; lo puso el usuario porque el
enlace del anuncio está roto). Cotas sacadas de la geometría vectorial del PDF.

Escala: 40,08 pt = 1 m (1/50 en A3 impreso en A4). OJO: la barra gráfica del plano está mal
(marca 20 pt = 1 m, la mitad): con ella el salón saldría de 100 m². La escala buena se comprueba
con las superficies del plano: salón-cocina 25,70 m² → 25,7; dormitorio 10,10 → 10,1;
dormitorio 13,65 → 13,65 (incluye el pasillo de entrada al dormitorio); distribuidor 2,20 → 2,20;
baños 4,25 / 4,05 → 4,28 / 4,04. Útil total 59,95 m² (suma de estancias). Error esperado ±3 cm.

Terraza: el plano la dibuja de 3,75 × 1,15 m (4,3 m²) y la rotula 3,50 m²; se modela lo dibujado.
Origen: esquina exterior inferior izquierda; X a la derecha, Y hacia arriba del plano (la fachada
con terraza y ventanas queda abajo, en Y = 0; la entrada por el rellano, arriba).
Norte: el símbolo del plano apunta a la izquierda y algo hacia arriba (≈162° desde +X), así que la
fachada mira al OSO y recibe el sol de tarde. Altura libre supuesta 2,60 m (el plano no la da).
Ventanas de dormitorios supuestas con antepecho (1,0 m); el salón sale a la terraza por corredera.
Acabados: el anuncio no tiene fotos del interior ni memoria de calidades → neutros (suelo tipo
roble, baños de azulejo blanco y gres gris).

Ejecutar en Blender (por MCP o desde el editor de texto):
    import runpy; runpy.run_path(r"<repo>/modelos/conecta-esc2-2c/planta.py", run_name="__main__")
"""

PLANTA = {
    "nombre": "conecta-esc2-2c",
    "muros": [
        # ---- envolvente
        {"nombre": "Muro.oeste", "rect": (0.00, 1.42, 0.10, 7.86)},
        {"nombre": "Pilar.oeste", "rect": (0.00, 5.86, 0.30, 6.26)},
        {"nombre": "Muro.norte", "rect": (0.00, 7.76, 9.33, 7.86),
         "huecos": [{"a0": 0.20, "a1": 1.10, "tipo": "puerta", "abierta": False, "mat_hoja": "madera"}]},
        {"nombre": "Muro.norte_trasdosado", "rect": (1.42, 7.69, 7.73, 7.76)},
        {"nombre": "Muro.bano1_fondo", "rect": (6.78, 7.46, 7.73, 7.69)},
        {"nombre": "Pilar.noreste", "rect": (8.93, 6.96, 9.33, 7.76)},
        {"nombre": "Muro.este", "rect": (9.23, 0.27, 9.33, 6.96)},
        {"nombre": "Pilar.este", "rect": (9.12, 0.52, 9.33, 0.92)},
        {"nombre": "Fachada.salon", "rect": (0.00, 1.15, 4.18, 1.42),
         "huecos": [{"a0": 0.85, "a1": 3.05, "tipo": "corredera"}]},
        {"nombre": "Fachada.dormitorios", "rect": (3.93, 0.00, 9.33, 0.27),
         "huecos": [{"a0": 4.48, "a1": 5.98, "tipo": "ventana"},
                    {"a0": 7.12, "a1": 8.62, "tipo": "ventana"}]},
        # ---- interiores
        {"nombre": "Tabique.salon_dorm1", "rect": (4.08, 1.15, 4.18, 6.06),
         "huecos": [{"a0": 5.10, "a1": 5.90, "tipo": "puerta", "bisagra": "a1", "lado": 1}]},
        {"nombre": "Muro.cocina_bano1", "rect": (4.28, 7.09, 4.83, 7.69)},
        {"nombre": "Muro.cocina_bano1_b", "rect": (4.68, 6.06, 4.83, 7.09)},
        {"nombre": "Tabique.distrib_norte", "rect": (4.08, 5.96, 7.73, 6.06),
         "huecos": [{"a0": 4.89, "a1": 5.69, "tipo": "puerta", "bisagra": "a0", "lado": 1}]},
        {"nombre": "Muro.bano1_este", "rect": (7.63, 6.06, 7.73, 7.46)},
        {"nombre": "Pilar.centro", "rect": (6.38, 5.86, 6.78, 6.26)},
        {"nombre": "Tabique.distrib_dorm1", "rect": (4.18, 4.86, 6.38, 4.96),
         "huecos": [{"a0": 5.53, "a1": 6.33, "tipo": "puerta", "bisagra": "a1", "lado": -1}]},
        {"nombre": "Tabique.dormitorios", "rect": (6.38, 0.27, 6.48, 5.86),
         "huecos": [{"a0": 5.01, "a1": 5.81, "tipo": "puerta", "bisagra": "a1", "lado": 1}]},
        {"nombre": "Pilar.dormitorios", "rect": (6.32, 0.52, 6.72, 0.92)},
        {"nombre": "Tabique.dorm2_bano2", "rect": (7.38, 4.96, 9.23, 5.06)},
        {"nombre": "Tabique.bano2_entrada", "rect": (7.38, 5.06, 7.48, 5.96),
         "huecos": [{"a0": 5.11, "a1": 5.91, "tipo": "puerta", "bisagra": "a1", "lado": 1}]},
    ],
    "suelos": [
        {"nombre": "general.a", "rect": (0.00, 1.15, 4.18, 7.86)},
        {"nombre": "general.b", "rect": (4.18, 0.00, 9.33, 5.96)},
        {"nombre": "general.c", "rect": (4.18, 5.96, 4.83, 7.86)},
        {"nombre": "bano1", "rect": (4.83, 6.06, 7.63, 7.69), "mat": "suelo_bano", "z": 0.004},
        {"nombre": "bano2", "rect": (7.73, 5.06, 9.23, 7.76), "mat": "suelo_bano", "z": 0.004},
        {"nombre": "bano2_entrada", "rect": (7.48, 5.06, 7.73, 5.96), "mat": "suelo_bano", "z": 0.004},
    ],
    "techos": [(0.00, 1.15, 4.18, 7.86), (4.18, 0.00, 9.33, 5.96), (4.18, 5.96, 9.33, 7.86)],
    "alicatados": [  # baños alicatados hasta el techo (caras interiores)
        {"rect": (4.83, 6.06, 7.63, 7.69), "huecos": {"y0": [(4.89, 5.69)]}},
        {"rect": (7.73, 5.06, 9.23, 7.76), "huecos": {"x0": [(5.06, 5.96, None)]}},
        {"rect": (7.48, 5.06, 7.73, 5.96), "huecos": {"x0": [(5.11, 5.91)], "x1": [(5.06, 5.96, None)]}},
    ],
    "terraza": {
        "suelo": [(0.00, 0.00, 4.18, 1.15)],
        "barandilla": [(0.18, 0.00, 3.93, 0.06)],
        "muros": [(0.00, 0.00, 0.18, 1.15), (3.93, 0.27, 4.18, 1.15)],
        "vuelo": (0.00, 0.00, 4.18, 1.15),
    },
    # Mobiliario: posiciones del plano; medidas estándar (ver mobiliario.md).
    "mobiliario": [
        # cocina (bancada en L; reparto de módulos supuesto)
        {"tipo": "cocina", "nombre": "Cocina", "rect": (1.42, 7.09, 4.08, 7.69), "frente": "-y",
         "modulos": [(0.60, "nevera"), (0.61, "mueble"), (0.60, "placa"), (0.60, "mueble"), (0.25, "mueble")]},
        {"tipo": "cocina", "nombre": "Cocina_retorno", "rect": (4.08, 6.06, 4.68, 7.09), "frente": "-x",
         "modulos": [(0.51, "lavadora"), (0.52, "fregadero")]},
        # comedor
        {"tipo": "mesa", "nombre": "Mesa_comedor", "rect": (0.10, 4.36, 1.60, 5.16)},
        {"tipo": "modelo", "nombre": "Silla_1", "modelo": "PH.silla_comedor", "x": 0.50, "y": 5.32, "angulo": 270},
        {"tipo": "modelo", "nombre": "Silla_2", "modelo": "PH.silla_comedor", "x": 1.21, "y": 5.32, "angulo": 270},
        {"tipo": "modelo", "nombre": "Silla_3", "modelo": "PH.silla_comedor", "x": 0.50, "y": 4.20, "angulo": 90},
        {"tipo": "modelo", "nombre": "Silla_4", "modelo": "PH.silla_comedor", "x": 1.21, "y": 4.20, "angulo": 90},
        # salón
        {"tipo": "mueble_tv", "nombre": "Mueble_TV", "rect": (0.10, 2.00, 0.48, 3.31), "frente": "+x"},
        {"tipo": "sofa", "nombre": "Sofa", "rect": (3.34, 1.47, 4.08, 3.99), "frente": "-x"},
        {"tipo": "chaise", "nombre": "Chaise", "rect": (2.79, 3.06, 3.34, 3.78), "frente": "-y",
         "brazo": "inicio"},
        {"tipo": "mesa_baja", "nombre": "Mesa_centro", "rect": (2.18, 1.81, 2.78, 2.76)},
        {"tipo": "alfombra", "nombre": "Alfombra", "rect": (1.20, 1.60, 3.20, 3.00)},
        {"tipo": "modelo", "nombre": "Planta_salon", "modelo": "PH.planta_maceta", "x": 0.45, "y": 1.78},
        # dormitorio pequeño
        {"tipo": "cama", "nombre": "Cama_individual", "rect": (4.18, 0.29, 5.09, 2.28), "cabecero": "-y"},
        {"tipo": "mesilla", "nombre": "Mesilla_dorm", "rect": (5.14, 0.29, 5.53, 0.65)},
        # dormitorio principal
        {"tipo": "cama", "nombre": "Cama_matrimonio", "rect": (7.23, 1.37, 9.22, 2.87), "cabecero": "+x"},
        {"tipo": "mesilla", "nombre": "Mesilla_ppal_1", "rect": (8.82, 2.93, 9.22, 3.32)},
        {"tipo": "mesilla", "nombre": "Mesilla_ppal_2", "rect": (8.82, 0.93, 9.22, 1.32)},
        # baño 1 (distribuidor)
        {"tipo": "lavabo", "nombre": "Lavabo_1", "rect": (4.85, 7.18, 5.72, 7.69), "frente": "-y"},
        {"tipo": "inodoro", "nombre": "Inodoro_1", "rect": (6.08, 7.00, 6.48, 7.69), "frente": "-y"},
        {"tipo": "ducha", "nombre": "Ducha_1", "rect": (6.78, 6.06, 7.63, 7.46),
         "mampara": (6.775, 6.76, 6.785, 7.46)},
        # baño 2 (dormitorio principal)
        {"tipo": "ducha", "nombre": "Ducha_2", "rect": (7.73, 7.00, 8.91, 7.76),
         "mampara": (7.73, 6.995, 8.33, 7.005)},
        {"tipo": "inodoro", "nombre": "Inodoro_2", "rect": (8.55, 6.28, 9.22, 6.68), "frente": "-x"},
        {"tipo": "lavabo", "nombre": "Lavabo_2", "rect": (8.71, 5.28, 9.22, 5.84), "frente": "-x"},
        # terraza
        {"tipo": "mesa_redonda", "nombre": "Mesa_terraza", "x": 2.30, "y": 0.60, "diametro": 0.60},
        {"tipo": "silla", "nombre": "Silla_terraza_1", "x": 1.75, "y": 0.60, "angulo": 0},
        {"tipo": "silla", "nombre": "Silla_terraza_2", "x": 2.85, "y": 0.60, "angulo": 180},
        {"tipo": "modelo", "nombre": "Planta_terraza", "modelo": "PH.planta_maceta", "x": 0.55, "y": 0.60,
         "z": -0.01},
    ],
    "plafones": [(2.00, 2.60), (0.85, 4.76), (2.75, 6.40), (5.25, 5.40), (5.25, 2.90),
                 (7.80, 3.40), (5.80, 6.75), (8.30, 6.00)],
    # Texturas de Poly Haven (CC0) en _comun/texturas/: clave del material → (asset, metros que cubre)
    "texturas": {
        "suelo": ("oak_wood_planks", 1.2),
        "suelo_bano": ("interior_tiles", 1.9),
        "alicatado": ("long_white_tiles", 1.27),
        "suelo_terraza": ("floor_tiles_08", 1.5),
        "tela": ("poly_wool_herringbone", 0.27),
    },
    # Fachada (−Y) al OSO: se gira el cielo para que el sol de tarde entre por la terraza y las ventanas.
    "cielo": {"archivo": "qwantani_afternoon_puresky/qwantani_afternoon_puresky_2k.hdr", "giro_z": 59},
    # Sin entorno (calle, edificios): solo el piso, para que el paseo vaya más fluido.
    "paseo": {"desde": (0.65, 7.15), "mira_a": (2.20, 2.00)},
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
