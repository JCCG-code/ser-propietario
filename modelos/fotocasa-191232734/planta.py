"""Piso en Plaza Conde de Gavia 7, Casco Histórico - Ribera - San Basilio (fotocasa:191232734).

Plano: plano.webp (foto 37 del anuncio, «Plano orientativo, no constituye documento
contractual»). Sin nombres de estancias ni m² por estancia, pero con cotas. Escala medida
con PIL sobre la cadena de cotas inferior (3,40 / 2,42 / 2,80 / 1,20 / 2,29 / 2,61) y las
verticales (0,90 + 1,83; 2,63 + 3,07; 2,81 + 2,90): 64 px = 1 m (±1,5 %). Las cotas 7,38 y
4,23 dan 62,7 px/m: el plano no es del todo coherente (~2 %); se sigue la cadena detallada.
Las cotas van a ejes de muro y cuadran con el modelo (baño 2,42 × 1,83 → 2,42 × 1,82 por ejes).

Supuestos:
- El plano tiene muros ligeramente oblicuos (edificio antiguo); aquí se han hecho ortogonales
  con su posición media (error ±10 cm). Los muros se dibujan finos (8 cm); los exteriores se
  engruesan hacia fuera a 20 cm sin cambiar las medidas interiores.
- Superficie útil del modelo ≈ 65 m² (≈ 71 m² por ejes); el anuncio dice 83 m² construidos.
- El patio de las fotos 11-13 no está dibujado: queda tras la puerta y la ventana del muro
  izquierdo de la cocina, sin medidas, así que no se modela.
- Uso de las estancias deducido de las fotos (no lo pone el plano): dormitorio doble a la
  izquierda, despacho junto al baño, salón-comedor arriba a la derecha, despacho/estudio y
  dormitorio sencillo abajo a la derecha (el segundo se pasa por el primero).
- Altura libre 2,60 m (el plano no la da). Norte desconocido.

Origen: esquina exterior inferior izquierda (interior de la fachada izquierda en x = 0,08);
X a la derecha, Y hacia arriba del plano; metros.

Ejecutar en Blender (por MCP o desde el editor de texto):
    import runpy; runpy.run_path(r"<repo>/modelos/fotocasa-191232734/planta.py", run_name="__main__")
"""

PUERTA = {"tipo": "puerta", "mat_hoja": "madera"}  # puertas de madera barnizada (fotos)

PLANTA = {
    "nombre": "fotocasa-191232734",
    "muros": [
        # ---- exteriores (20 cm, engrosados hacia fuera)
        {"nombre": "Muro.oeste", "rect": (-0.12, 0.98, 0.08, 6.26),
         "huecos": [{"a0": 2.95, "a1": 3.69, "tipo": "ventana"},      # dormitorio
                    {"a0": 4.28, "a1": 5.22, "tipo": "balconera"},    # puerta al patio (cocina)
                    {"a0": 5.32, "a1": 5.98, "tipo": "ventana"}]},    # cocina
        {"nombre": "Muro.norte_cocina", "rect": (0.08, 6.06, 4.56, 6.26)},
        {"nombre": "Muro.este_cocina", "rect": (4.36, 4.10, 4.56, 6.06)},
        {"nombre": "Muro.norte_pasillo", "rect": (4.36, 3.90, 7.54, 4.10)},
        {"nombre": "Muro.oeste_salon", "rect": (7.54, 3.90, 7.74, 5.70)},
        {"nombre": "Muro.norte_salon", "rect": (7.54, 5.70, 15.10, 5.90)},
        {"nombre": "Muro.este_salon", "rect": (14.90, 2.92, 15.10, 5.70),
         "huecos": [{"a0": 3.94, "a1": 5.06, "tipo": "ventana"}]},
        {"nombre": "Muro.este_dorm", "rect": (14.72, -0.12, 14.92, 2.92),
         "huecos": [{"a0": 1.15, "a1": 2.25, "tipo": "ventana"}]},
        {"nombre": "Muro.sur_dorm", "rect": (9.68, -0.12, 14.72, 0.08)},
        {"nombre": "Muro.oeste_dorm", "rect": (9.68, 0.08, 9.88, 1.18),
         "huecos": [{"a0": 0.22, "a1": 0.97, "tipo": "ventana"}]},
        {"nombre": "Muro.sur", "rect": (-0.12, 0.98, 9.68, 1.18),
         "huecos": [{"a0": 6.67, "a1": 7.45, "tipo": "ventana"},       # despacho
                    {"a0": 8.75, "a1": 9.45, "tipo": "puerta", "abierta": False,
                     "mat_hoja": "madera"}]},                         # entrada
        # ---- tabiques
        {"nombre": "Tabique.dorm_pasillo", "rect": (3.40, 1.18, 3.48, 4.12),
         "huecos": [{**PUERTA, "a0": 3.11, "a1": 3.94, "bisagra": "a1", "lado": -1}]},
        {"nombre": "Tabique.cocina", "rect": (0.08, 4.12, 4.36, 4.20),
         "huecos": [{**PUERTA, "a0": 3.52, "a1": 4.30, "bisagra": "a1", "lado": 1}]},
        {"nombre": "Tabique.pasillo_sur", "rect": (3.48, 2.92, 14.90, 3.00),
         "huecos": [{**PUERTA, "a0": 4.38, "a1": 5.10, "bisagra": "a1", "lado": -1},   # baño
                    {**PUERTA, "a0": 6.05, "a1": 6.80, "bisagra": "a0", "lado": -1},   # despacho
                    {"a0": 8.83, "a1": 9.69, "tipo": "paso"},                         # recibidor-salón
                    {**PUERTA, "a0": 11.09, "a1": 11.88, "bisagra": "a1", "lado": -1}]},  # estudio
        {"nombre": "Tabique.salon_pasillo", "rect": (7.66, 3.00, 7.74, 3.90),
         "huecos": [{**PUERTA, "a0": 3.02, "a1": 3.86, "bisagra": "a1", "lado": -1}]},
        {"nombre": "Tabique.bano_despacho", "rect": (5.82, 1.18, 5.90, 2.92)},
        {"nombre": "Tabique.despacho_recibidor", "rect": (8.58, 1.18, 8.66, 2.92)},
        {"nombre": "Tabique.recibidor_estudio", "rect": (9.80, 1.18, 9.88, 2.92)},
        {"nombre": "Tabique.dormitorios", "rect": (12.11, 0.08, 12.19, 2.92),
         "huecos": [{**PUERTA, "a0": 1.28, "a1": 2.02, "bisagra": "a1", "lado": 1}]},
    ],
    "suelos": [
        {"nombre": "oeste", "rect": (-0.12, 0.98, 4.36, 6.26)},
        {"nombre": "centro", "rect": (4.36, 0.98, 7.54, 4.10)},
        {"nombre": "recibidor", "rect": (7.54, 0.98, 9.68, 5.90)},
        {"nombre": "dormitorios", "rect": (9.68, -0.12, 14.92, 2.92)},
        {"nombre": "salon", "rect": (9.68, 2.92, 15.10, 5.90)},
        {"nombre": "bano", "rect": (3.48, 1.18, 5.82, 2.92), "mat": "suelo_bano", "z": 0.004},
    ],
    "techos": [(-0.12, 0.98, 4.36, 6.26), (4.36, 0.98, 7.54, 4.10), (7.54, 0.98, 9.68, 5.90),
               (9.68, -0.12, 14.92, 2.92), (9.68, 2.92, 15.10, 5.90)],
    "alicatados": [  # baño alicatado hasta el techo (fotos 25-28)
        {"rect": (3.48, 1.18, 5.82, 2.92), "puertas": [(4.38, 5.10)]},
    ],
    # Mobiliario: donde lo dibuja el plano (cocina y baño) o según las fotos; medidas estándar.
    "mobiliario": [
        # salón-comedor
        {"tipo": "mesa", "nombre": "Mesa_comedor", "rect": (8.40, 4.40, 10.00, 5.20)},
        {"tipo": "modelo", "nombre": "Silla_1", "modelo": "PH.silla_comedor", "x": 8.80, "y": 4.10, "angulo": 90},
        {"tipo": "modelo", "nombre": "Silla_2", "modelo": "PH.silla_comedor", "x": 9.60, "y": 4.10, "angulo": 90},
        {"tipo": "modelo", "nombre": "Silla_3", "modelo": "PH.silla_comedor", "x": 8.80, "y": 5.45, "angulo": 270},
        {"tipo": "modelo", "nombre": "Silla_4", "modelo": "PH.silla_comedor", "x": 9.60, "y": 5.45, "angulo": 270},
        {"tipo": "sofa", "nombre": "Sofa", "rect": (11.80, 4.80, 14.20, 5.70), "frente": "-y"},
        {"tipo": "alfombra", "nombre": "Alfombra", "rect": (12.20, 3.60, 13.80, 4.75)},
        {"tipo": "modelo", "nombre": "Mesa_centro", "modelo": "PH.mesa_centro", "x": 13.00, "y": 4.25,
         "angulo": 90, "z": 0.012},
        {"tipo": "mueble_tv", "nombre": "Mueble_TV", "rect": (12.10, 3.00, 13.90, 3.40), "frente": "+y"},
        {"tipo": "modelo", "nombre": "Planta_salon", "modelo": "PH.planta_maceta", "x": 14.50, "y": 3.40},
        # cocina (bancada donde la dibuja el plano: fregadero a la izquierda, placa en el centro)
        {"tipo": "cocina", "nombre": "Cocina", "rect": (0.08, 5.46, 4.28, 6.06), "frente": "-y",
         "modulos": [(0.45, "mueble"), (0.70, "fregadero"), (0.60, "lavadora"), (0.45, "mueble"),
                     (0.65, "placa"), (0.73, "mueble"), (0.62, "nevera")]},
        # dormitorio doble (izquierda)
        {"tipo": "cama", "nombre": "Cama_matrimonio", "rect": (1.40, 1.60, 3.40, 3.10), "cabecero": "+x"},
        {"tipo": "mesilla", "nombre": "Mesilla_dorm", "rect": (3.00, 1.18, 3.40, 1.58)},
        {"tipo": "armario", "nombre": "Armario_dorm", "rect": (0.08, 1.18, 0.68, 2.80), "frente": "+x"},
        # baño (piezas donde las dibuja el plano)
        {"tipo": "inodoro", "nombre": "Inodoro", "rect": (3.49, 2.40, 4.14, 2.80), "frente": "+x"},
        {"tipo": "lavabo", "nombre": "Lavabo", "rect": (3.49, 1.75, 3.99, 2.35), "frente": "+x"},
        {"tipo": "inodoro", "nombre": "Bide", "rect": (3.95, 1.19, 4.35, 1.74), "frente": "+y"},
        {"tipo": "ducha", "nombre": "Ducha", "rect": (5.10, 1.19, 5.81, 2.03),
         "mampara": (5.095, 1.19, 5.105, 2.03)},
        # despacho (junto al baño)
        {"tipo": "mesa", "nombre": "Escritorio_despacho", "rect": (6.30, 1.19, 7.80, 1.79)},
        {"tipo": "silla", "nombre": "Silla_despacho", "x": 7.05, "y": 2.10, "angulo": 270},
        # estudio (abajo a la derecha, de paso al dormitorio)
        {"tipo": "mesa", "nombre": "Escritorio_estudio", "rect": (10.20, 0.08, 11.60, 0.68)},
        {"tipo": "silla", "nombre": "Silla_estudio", "x": 10.90, "y": 0.95, "angulo": 270},
        # dormitorio sencillo
        {"tipo": "cama", "nombre": "Cama_individual", "rect": (12.50, 0.08, 14.50, 0.98), "cabecero": "+x"},
        {"tipo": "mesilla", "nombre": "Mesilla_individual", "rect": (14.30, 1.00, 14.70, 1.40)},
        {"tipo": "armario", "nombre": "Armario_individual", "rect": (13.20, 2.32, 14.72, 2.92), "frente": "-y"},
    ],
    "plafones": [(2.20, 5.13), (1.90, 2.65), (5.60, 3.45), (4.65, 2.05), (7.24, 2.05),
                 (9.23, 2.05), (9.20, 4.60), (12.90, 4.35), (11.00, 1.50), (13.45, 1.50)],
    # Acabados según las fotos: gres beige en diagonal, baño alicatado claro, encimera de madera.
    "texturas": {
        "suelo": ("interior_tiles", 1.6),
        "suelo_bano": ("interior_tiles", 1.2),
        "alicatado": ("long_white_tiles", 1.27),
        "encimera": ("oak_wood_planks", 1.2),
        "tela": ("poly_wool_herringbone", 0.27),
    },
    # El plano no indica el norte: se gira el cielo para que el sol entre por la ventana del salón (+X).
    "cielo": {"archivo": "qwantani_afternoon_puresky/qwantani_afternoon_puresky_2k.hdr", "giro_z": -46},
    # Sin entorno (calle, edificios): solo el piso, para que el paseo vaya más fluido.
    "paseo": {"desde": (9.23, 1.70), "mira_a": (9.23, 5.00)},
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
