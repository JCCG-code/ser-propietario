"""Piso en Viñuela-Rescatado · planta 1ª · 3 dormitorios, 1 baño (fotocasa:190117467).

MODELO APROXIMADO (±10 %). Plano: plano.webp, croquis de la inmobiliaria sin escala, cotas,
m² por estancia ni muebles. Escala única para todo el plano:
- Escala A (superficie): contorno exterior dibujado = 353.741 px² (con la terraza, que está
  metida en el volumen del edificio) = 89 m² construidos del anuncio → 0,01586 m/px
  (0,01630 m/px si la terraza no contara).
- Escala B (piezas): solo hay puertas (huecos de 41–46 px, mediana 45 px), que no son pieza
  fiable (los croquis dibujan unas la hoja y otras el paso). A 0,80 m de paso darían
  0,01778 m/px, un 12 % más que A.
- Se usa A (regla de la skill: si B solo sale de puertas, manda A). Comprobación de puertas con
  A: paso 0,70–0,73 m (lavadero 0,65 m), entrada 0,84 m → dentro de 0,70–0,85 salvo la del
  lavadero, que suele ser más estrecha.
- Control de útiles: suma de estancias ≈ 73,5 m² útiles = 83 % de los 89 construidos (75–90 %).
  Terraza aparte, ≈ 4,4 m².
- Primera versión (2026-12-04) con B: daba 92 m² útiles en 89 construidos; descartada.

Supuestos: altura libre 2,60 m; el croquis no dibuja la puerta del baño (se pone de 0,70 m
desde el distribuidor); terraza cubierta con peto y barandilla en fachada; norte desconocido
(se gira el cielo para que el sol de tarde entre por la terraza, +Y). Acabados neutros: no se
vieron las fotos del anuncio. Muebles estándar (el croquis no dibuja ninguno).

Origen: esquina exterior inferior izquierda (pico del lavadero en x=2,57); X a la derecha,
Y hacia la terraza. Conversión: x = (px − 250) · 0,01586; y = (971 − py) · 0,01586.

Ejecutar en Blender (por MCP o desde el editor de texto):
    import runpy; runpy.run_path(r"<repo>/modelos/fotocasa-190117467/planta.py", run_name="__main__")
"""

PLANTA = {
    "nombre": "fotocasa-190117467",
    "muros": [
        # ---- exterior
        {"nombre": "Fachada.hab2", "rect": (4.16, 12.89, 8.28, 12.99),
         "huecos": [{"a0": 5.25, "a1": 7.33, "tipo": "ventana"}]},
        {"nombre": "Muro.este_norte", "rect": (8.18, 7.60, 8.28, 12.89)},
        {"nombre": "Muro.sur_bano", "rect": (5.31, 7.60, 8.18, 7.71),
         "huecos": [{"a0": 6.44, "a1": 7.17, "tipo": "ventana", "z0": 1.30}]},
        {"nombre": "Muro.oeste_salon", "rect": (0.00, 8.39, 0.11, 11.80)},
        {"nombre": "Muro.escalon", "rect": (0.00, 8.39, 0.46, 8.49)},
        {"nombre": "Muro.oeste", "rect": (0.35, 2.68, 0.46, 8.39)},
        {"nombre": "Muro.sur_recibidor", "rect": (0.35, 2.68, 2.87, 2.81),
         "huecos": [{"a0": 0.71, "a1": 1.54, "tipo": "puerta", "abierta": False, "mat_hoja": "madera"}]},
        {"nombre": "Muro.oeste_cocina", "rect": (2.57, 0.00, 2.68, 2.81)},
        {"nombre": "Muro.sur", "rect": (2.57, 0.00, 4.95, 0.11)},
        {"nombre": "Muro.este_lavadero", "rect": (4.84, 0.11, 4.95, 2.03),
         "huecos": [{"a0": 0.44, "a1": 1.46, "tipo": "ventana"}]},
        {"nombre": "Muro.sur_hab1", "rect": (4.84, 1.92, 8.33, 2.03),
         "huecos": [{"a0": 5.66, "a1": 7.39, "tipo": "ventana"}]},
        {"nombre": "Muro.este_hab1", "rect": (8.22, 1.92, 8.33, 5.79)},
        {"nombre": "Muro.norte_hab1", "rect": (0.35, 5.68, 8.33, 5.79),
         "huecos": [{"a0": 0.71, "a1": 1.41, "tipo": "puerta", "bisagra": "a0", "lado": 1}]},
        {"nombre": "Muro.este_hab3", "rect": (5.31, 5.79, 5.41, 9.66),
         "huecos": [{"a0": 6.09, "a1": 7.39, "tipo": "ventana"},
                    {"a0": 8.85, "a1": 9.55, "tipo": "puerta", "bisagra": "a1", "lado": 1}]},
        {"nombre": "Fachada.salon_terraza", "rect": (0.00, 11.70, 4.25, 11.80),
         "huecos": [{"a0": 0.43, "a1": 3.74, "tipo": "corredera"}]},
        # ---- tabiques
        {"nombre": "Tabique.hab2_oeste", "rect": (4.16, 9.66, 4.25, 12.99)},
        {"nombre": "Tabique.hab2_sur", "rect": (4.25, 9.66, 8.18, 9.77),
         "huecos": [{"a0": 4.38, "a1": 5.08, "tipo": "puerta", "bisagra": "a0", "lado": 1}]},
        {"nombre": "Tabique.machon", "rect": (4.16, 8.20, 4.25, 8.58)},
        {"nombre": "Tabique.hab3_norte", "rect": (1.97, 8.20, 5.31, 8.29),
         "huecos": [{"a0": 4.47, "a1": 5.15, "tipo": "puerta", "bisagra": "a1", "lado": -1}]},
        {"nombre": "Tabique.hab3_oeste", "rect": (1.97, 5.79, 2.08, 8.20)},
        {"nombre": "Tabique.cocina_norte", "rect": (2.76, 4.69, 4.84, 4.81)},
        {"nombre": "Tabique.cocina_oeste", "rect": (2.76, 2.81, 2.87, 4.69),
         "huecos": [{"a0": 3.90, "a1": 4.62, "tipo": "puerta", "bisagra": "a1", "lado": 1}]},
        {"nombre": "Tabique.cocina_hab1", "rect": (4.84, 2.03, 4.93, 5.68),
         "huecos": [{"a0": 4.88, "a1": 5.60, "tipo": "puerta", "bisagra": "a1", "lado": 1}]},
        {"nombre": "Tabique.lavadero", "rect": (2.68, 1.57, 4.84, 1.68),
         "huecos": [{"a0": 2.76, "a1": 3.39, "tipo": "puerta", "bisagra": "a0", "lado": -1},
                    {"a0": 3.66, "a1": 4.50, "tipo": "ventana"}]},
    ],
    "suelos": [
        {"nombre": "salon", "rect": (0.00, 8.39, 4.16, 11.80)},
        {"nombre": "este", "rect": (4.16, 7.60, 8.28, 12.99)},
        {"nombre": "pasillo_hab3", "rect": (0.35, 5.68, 4.16, 8.39)},
        {"nombre": "hab3_este", "rect": (4.16, 5.68, 5.41, 7.60)},
        {"nombre": "centro", "rect": (0.35, 2.68, 8.33, 5.68)},
        {"nombre": "sur", "rect": (2.57, 0.00, 4.95, 2.68)},
        {"nombre": "hab1_sur", "rect": (4.95, 1.92, 8.33, 2.68)},
        {"nombre": "bano", "rect": (5.41, 7.71, 8.18, 9.66), "mat": "suelo_bano", "z": 0.004},
        {"nombre": "cocina", "rect": (2.87, 1.68, 4.84, 4.69), "mat": "suelo_bano", "z": 0.004},
        {"nombre": "lavadero", "rect": (2.68, 0.11, 4.84, 1.57), "mat": "suelo_bano", "z": 0.004},
    ],
    "techos": [(0.00, 8.39, 4.16, 11.80), (4.16, 7.60, 8.28, 12.99), (0.35, 5.68, 4.16, 8.39),
               (4.16, 5.68, 5.41, 7.60), (0.35, 2.68, 8.33, 5.68), (2.57, 0.00, 4.95, 2.68),
               (4.95, 1.92, 8.33, 2.68)],
    "alicatados": [  # baño alicatado hasta el techo; puerta en x0, ventana en y0
        {"rect": (5.41, 7.71, 8.18, 9.66), "puertas": [],
         "huecos": {"x0": [(8.85, 9.55)], "y0": [(6.44, 7.17, 2.20)]}},
    ],
    "terraza": {
        "suelo": [(0.11, 11.80, 4.16, 12.89)],
        "barandilla": [(0.00, 12.89, 4.16, 12.99)],
        "muros": [(0.00, 11.80, 0.11, 12.99)],
        "vuelo": (0.00, 11.70, 4.16, 12.99),
    },
    # Mobiliario: el croquis no dibuja muebles; medidas estándar (ver mobiliario.md).
    "mobiliario": [
        # salón
        {"tipo": "mueble_tv", "nombre": "Mueble_TV", "rect": (0.11, 9.50, 0.51, 11.10), "frente": "+x"},
        {"tipo": "sofa", "nombre": "Sofa", "rect": (1.85, 9.35, 2.75, 11.35), "frente": "-x"},
        {"tipo": "alfombra", "nombre": "Alfombra", "rect": (0.75, 9.60, 1.75, 11.10)},
        {"tipo": "modelo", "nombre": "Mesa_centro", "modelo": "PH.mesa_centro", "x": 1.25, "y": 10.35,
         "angulo": 0, "z": 0.012},
        {"tipo": "mesa_redonda", "nombre": "Mesa_comedor", "x": 3.50, "y": 10.70, "diametro": 0.80},
        {"tipo": "modelo", "nombre": "Silla_1", "modelo": "PH.silla_comedor", "x": 3.50, "y": 11.20, "angulo": 270},
        {"tipo": "modelo", "nombre": "Silla_2", "modelo": "PH.silla_comedor", "x": 3.50, "y": 10.20, "angulo": 90},
        {"tipo": "modelo", "nombre": "Planta_salon", "modelo": "PH.planta_maceta", "x": 0.40, "y": 11.40},
        # dormitorio 2 (norte)
        {"tipo": "cama", "nombre": "Cama_hab2", "rect": (6.18, 10.60, 8.18, 12.10), "cabecero": "+x"},
        {"tipo": "mesilla", "nombre": "Mesilla_hab2_1", "rect": (7.73, 12.15, 8.18, 12.55)},
        {"tipo": "mesilla", "nombre": "Mesilla_hab2_2", "rect": (7.73, 10.15, 8.18, 10.55)},
        {"tipo": "armario", "nombre": "Armario_hab2", "rect": (4.25, 10.80, 4.85, 12.60), "frente": "+x"},
        # dormitorio 3 (centro)
        {"tipo": "cama", "nombre": "Cama_hab3", "rect": (2.08, 5.90, 4.08, 6.80), "cabecero": "-x"},
        {"tipo": "mesilla", "nombre": "Mesilla_hab3", "rect": (2.08, 6.85, 2.48, 7.25)},
        {"tipo": "armario", "nombre": "Armario_hab3", "rect": (2.08, 7.60, 3.48, 8.20), "frente": "-y"},
        # dormitorio 1 (sur)
        {"tipo": "cama", "nombre": "Cama_hab1", "rect": (6.22, 3.10, 8.22, 4.60), "cabecero": "+x"},
        {"tipo": "mesilla", "nombre": "Mesilla_hab1_1", "rect": (7.77, 4.65, 8.22, 5.05)},
        {"tipo": "mesilla", "nombre": "Mesilla_hab1_2", "rect": (7.77, 2.65, 8.22, 3.05)},
        {"tipo": "armario", "nombre": "Armario_hab1", "rect": (4.93, 2.10, 5.53, 4.30), "frente": "+x"},
        # baño
        {"tipo": "lavabo", "nombre": "Lavabo", "rect": (6.15, 9.16, 6.85, 9.66), "frente": "-y"},
        {"tipo": "inodoro", "nombre": "Inodoro", "rect": (6.95, 9.00, 7.35, 9.66), "frente": "-y"},
        {"tipo": "ducha", "nombre": "Ducha", "rect": (7.38, 7.71, 8.18, 9.31),
         "mampara": (7.375, 8.50, 7.385, 9.31)},
        # cocina
        {"tipo": "cocina", "nombre": "Cocina", "rect": (4.24, 1.68, 4.84, 4.28), "frente": "-x",
         "modulos": [(0.60, "nevera"), (0.80, "fregadero"), (0.60, "placa"), (0.60, "mueble")]},
        # lavadero
        {"tipo": "cocina", "nombre": "Lavadero", "rect": (3.64, 0.11, 4.84, 0.71), "frente": "+y",
         "modulos": [(0.60, "lavadora"), (0.60, "mueble")]},
        # terraza
        {"tipo": "mesa_redonda", "nombre": "Mesa_terraza", "x": 1.30, "y": 12.35, "diametro": 0.70},
        {"tipo": "silla", "nombre": "Silla_terraza_1", "x": 0.65, "y": 12.35, "angulo": 0},
        {"tipo": "silla", "nombre": "Silla_terraza_2", "x": 1.95, "y": 12.35, "angulo": 180},
    ],
    "plafones": [(2.10, 10.10), (6.20, 11.30), (4.78, 8.95), (6.80, 8.70), (3.70, 7.00),
                 (1.20, 7.00), (1.60, 3.80), (3.60, 3.20), (6.60, 3.80), (3.70, 0.85)],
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
    "paseo": {"desde": (1.12, 3.30), "mira_a": (1.20, 10.70)},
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
