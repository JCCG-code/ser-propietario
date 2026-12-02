"""Une los escaneos de todas las fuentes en data/viviendas/anuncios.json.

Para cada anuncio: datos básicos normalizados, barrio del motor, coste total estimado,
alarmas y triaje (candidata / descartada + motivos). Conserva lo que ya hubiera
(primera vez visto, historial de precio, análisis a fondo) y marca como «retirado»
lo que ya no aparece en el último escaneo de su fuente.

Uso: python tools/viviendas/normaliza.py data
  Lee  data/viviendas/raw/<fuente>-<fecha>*.json  (el más reciente de cada fuente)
       data/processed/barrios/{ranking,access,zonas_idealista}.json, data/raw/osm/bound.json
  Escribe data/viviendas/anuncios.json
"""
import json, os, re, sys, glob, datetime
from shapely.geometry import Point, LineString
from shapely.ops import unary_union, polygonize

DATA = sys.argv[1]
V = f'{DATA}/viviendas'
B = f'{DATA}/processed/barrios'
HOY = datetime.date.today().isoformat()

PRESUPUESTO, MAXIMO = 220_000, 240_000
GASTOS = 2_000          # notaría, registro, gestoría, tasación [E]
# Reforma orientativa por estado (€/m² construido) [E] — brain/calidad/07-costes-reforma.md
REFORMA = {'reformar': 650, 'actualizar': 250, 'buena': 80, 'reformado': 0, 'nueva': 0, 'desconocido': 150}
# Alarmas que descartan la vivienda (brain/calidad/criterio-evaluacion.md §3)
DESCARTA = {
    'no_hipotecable': 'El anuncio dice que no es hipotecable',
    'rustica': 'Suelo rústico, proindiviso o parcelación (difícil o imposible hipotecar)',
    'nuda_propiedad': 'Nuda propiedad o usufructo: no se puede vivir en ella',
    'ocupada': 'Vivienda ocupada',
    'subasta': 'Subasta o venta de crédito',
    'alquilada': 'Alquilada con inquilinos',
    'derecho_superficie': 'Derecho de superficie, no propiedad plena',
    'fuera_de_cordoba': 'Fuera de Córdoba capital',
}

FILTROS = json.load(open(f'{V}/fuentes.json', encoding='utf-8')).get('filtros', {})
ranking = {r['nombre']: r for r in json.load(open(f'{B}/ranking.json', encoding='utf-8'))}
acc = json.load(open(f'{B}/access.json', encoding='utf-8'))['lugares']
zi = json.load(open(f'{B}/zonas_idealista.json', encoding='utf-8'))
subzona_a_barrios = {}
for b, z in zi['barrio_a_subzona'].items():
    subzona_a_barrios.setdefault(z, []).append(b)
PEDANIAS = {n: (acc[n]['lat'], acc[n]['lon']) for n in ('El Higuerón', 'Villarubia', 'Alcolea') if n in acc}

# Polígonos de barrio (OSM admin_level 10)
polys = {}
for r in json.load(open(f'{DATA}/raw/osm/bound.json', encoding='utf-8'))['elements']:
    if r['tags'].get('admin_level') != '10':
        continue
    lines = [LineString([(p['lon'], p['lat']) for p in m['geometry']]) for m in r['members'] if m['type'] == 'way' and m.get('geometry')]
    pp = list(polygonize(unary_union(lines)))
    if pp:
        polys[r['tags']['name']] = unary_union(pp)


def sin_tildes(s):
    import unicodedata
    return ''.join(c for c in unicodedata.normalize('NFD', s or '') if unicodedata.category(c) != 'Mn').lower()


def barrio_por_coordenadas(lat, lon):
    if lat is None or lon is None:
        return None, None
    pt = Point(lon, lat)
    for n, p in polys.items():
        if p.contains(pt):
            return n, 'coordenadas'
    for n, (la, lo) in PEDANIAS.items():
        if ((la - lat) * 111) ** 2 + ((lo - lon) * 88) ** 2 <= 2.5 ** 2:   # radio 2,5 km
            return n, 'coordenadas (pedanía)'
    return None, 'coordenadas fuera de barrio'


def barrio_por_zona(zona):
    """Texto de zona del portal → barrio(s) del motor. Si la subzona agrupa varios barrios, devuelve la lista."""
    z = sin_tildes(zona)
    if not z:
        return None, []
    for n in ranking:                       # nombre de barrio exacto
        if sin_tildes(n) == z:
            return n, [n]
    for sz, bs in subzona_a_barrios.items():  # subzona de idealista
        if sin_tildes(sz) == z:
            return (bs[0] if len(bs) == 1 else None), bs
    for n in ranking:                       # barrio contenido en el texto
        if len(n) > 5 and sin_tildes(n) in z:
            return n, [n]
    if 'villarrubia' in z:
        return 'Villarubia', ['Villarubia']
    return None, []


def categoria(tipo):
    t = sin_tildes(tipo)
    if any(w in t for w in ('casa', 'chalet', 'house', 'adosad', 'pareado', 'cortijo', 'finca')):
        return 'casa'
    if any(w in t for w in ('garaje', 'parking', 'local', 'oficina', 'trastero', 'terreno', 'solar', 'nave')):
        return 'otro'
    return 'piso'


def estado_conservacion(it):
    m = it.get('marcas') or []
    if it.get('obra_nueva'):
        return 'nueva'
    c = it.get('conservacion_cod')
    if c == 4 or '+reformar' in m:
        return 'reformar'
    if c == 8 or '+reformado' in m:
        return 'reformado'
    if c in (1, 2, 3):
        # fotocasa: antigüedad 7 (50–70 años) o más → probablemente hay que actualizar instalaciones
        return 'actualizar' if (it.get('antiguedad_cod') or 0) >= 7 else 'buena'
    return 'desconocido'


def coste_compra(precio, obra_nueva, mas_iva):
    if obra_nueva:
        base = precio if mas_iva or mas_iva is None else precio / 1.10
        ajd = 0.003 if base * 1.10 <= 150_000 else 0.012   # 0,3 % menor de 35 y ≤150k (art. 50 Tributos Cedidos Andalucía)
        return round(base * 1.10 + base * ajd + GASTOS), 'IVA 10 % + AJD'
    itp = 0.035 if precio <= 150_000 else 0.07
    return round(precio * (1 + itp) + GASTOS), f'ITP {itp * 100:.1f} %'.replace('.', ',')


def url_abs(fuente, it):
    if fuente == 'idealista':
        return f"https://www.idealista.com/inmueble/{it['id']}/"
    if fuente == 'fotocasa':
        return 'https://www.fotocasa.es' + it['url'] if it.get('url', '').startswith('/') else it.get('url')
    return it.get('url')


def img_abs(fuente, img):
    if not img:
        return None
    if fuente == 'idealista':
        return 'https://img4.idealista.com/' + img
    if fuente == 'fotocasa':
        return f'https://static.fotocasa.es/images/ads/{img}?rule=web_412x257'
    return img


# --- Último escaneo de cada fuente: se juntan todos los lotes del día más reciente ---
por_fuente = {}
for f in sorted(glob.glob(f'{V}/raw/*.json')):
    d = json.load(open(f, encoding='utf-8'))
    dia = d['fecha'][:10]
    por_fuente.setdefault(d['fuente'], {}).setdefault(dia, []).append((os.path.basename(f), d))
ultimos = {}
for fuente, dias in por_fuente.items():
    dia = max(dias)
    lotes = dias[dia]
    items, vistos = [], set()
    for _, d in lotes:
        for it in d['items']:
            if it['id'] not in vistos:
                vistos.add(it['id']); items.append(it)
    total = max((d.get('total_portal') or 0) for _, d in lotes) or None
    ultimos[fuente] = {'fuente': fuente, 'fecha': max(d['fecha'] for _, d in lotes), '_fichero': ', '.join(n for n, _ in lotes),
                       'total_portal': total, 'paginas': ', '.join(str(d.get('paginas')) for _, d in lotes),
                       'errores': [e for _, d in lotes for e in (d.get('errores') or [])], 'items': items,
                       # Solo se dan por retirados los anuncios si el escaneo leyó casi todo el portal
                       'completo': total is None or len(items) >= 0.9 * total}

# Análisis a fondo (los escribe Claude con /scan-living analiza): data/viviendas/analisis/<fuente>-<id>.json
analisis = {}
for f in glob.glob(f'{V}/analisis/*.json'):
    x = json.load(open(f, encoding='utf-8'))
    analisis[x['clave']] = x

previo = {}
if os.path.exists(f'{V}/anuncios.json'):
    previo = {a['clave']: a for a in json.load(open(f'{V}/anuncios.json', encoding='utf-8'))['anuncios']}

anuncios = {}
for fuente, scan in ultimos.items():
    fecha_scan = scan['fecha'][:10]
    for it in scan['items']:
        clave = f"{fuente}:{it['id']}"
        old = previo.get(clave, {})
        precio = it.get('precio')
        obra_nueva = bool(it.get('obra_nueva')) or 'obra nueva' in sin_tildes(it.get('tipo'))
        cat = categoria(it.get('tipo') or '')
        barrio, como = barrio_por_coordenadas(it.get('lat'), it.get('lon'))
        candidatos = [barrio] if barrio else []
        if not barrio:
            barrio, candidatos = barrio_por_zona(it.get('zona') or it.get('titulo'))
            como = ('zona del anuncio' if barrio else ('zona del anuncio (varios barrios posibles)' if candidatos else 'sin barrio')) if not como else como
        estado = estado_conservacion(it)
        m2 = it.get('m2')
        reforma = round(REFORMA[estado] * m2) if m2 else None
        compra, impuestos = coste_compra(precio, obra_nueva, it.get('precio_mas_iva')) if precio else (None, None)
        total = compra + (reforma or 0) if compra else None
        marcas = list(dict.fromkeys(it.get('marcas') or []))
        alarmas = [m for m in marcas if not m.startswith('+')]

        motivos = [DESCARTA[a] for a in alarmas if a in DESCARTA]
        if cat == 'otro':
            motivos.append('No es una vivienda')
        if it.get('hab') is not None and it['hab'] < 2:
            motivos.append('Menos de 2 dormitorios')
        if compra and compra > MAXIMO:
            motivos.append(f'Solo la compra ya supera {MAXIMO:,} €'.replace(',', '.'))
        if not precio:
            motivos.append('Sin precio')
        # Filtros del usuario (modal «Escanear» → fuentes.json). Dato ausente = no descarta.
        casa = cat == 'casa'
        exterior = it.get('exterior') == 1 or any(m in marcas for m in ('+terraza', '+patio', '+balcon', '+jardin')) or casa
        accesible = it.get('ascensor') == 1 or re.search(r'bajo', it.get('planta') or '', re.I) or casa
        if FILTROS.get('tipo') in ('piso', 'casa') and (FILTROS['tipo'] == 'casa') != casa:
            motivos.append('Fuera de tus filtros: ' + ('solo casas' if FILTROS['tipo'] == 'casa' else 'solo pisos'))
        if FILTROS.get('hab_min', 2) > 2 and it.get('hab') is not None and it['hab'] < FILTROS['hab_min']:
            motivos.append(f"Fuera de tus filtros: menos de {FILTROS['hab_min']} dormitorios")
        if FILTROS.get('m2_min') and m2 and m2 < FILTROS['m2_min']:
            motivos.append(f"Fuera de tus filtros: menos de {FILTROS['m2_min']} m²")
        if FILTROS.get('banos_min', 1) > 1 and it.get('banos') is not None and it['banos'] < FILTROS['banos_min']:
            motivos.append(f"Fuera de tus filtros: menos de {FILTROS['banos_min']} baños")
        if FILTROS.get('coste_max_total') and total and total > FILTROS['coste_max_total'] and not (compra and compra > MAXIMO):
            motivos.append(f"Fuera de tus filtros: más de {FILTROS['coste_max_total']:,} € con todo".replace(',', '.'))
        if FILTROS.get('exterior') and not exterior:
            motivos.append('Fuera de tus filtros: sin exterior')
        if FILTROS.get('ascensor_o_bajo') and not accesible:
            motivos.append('Fuera de tus filtros: sin ascensor ni bajo')
        if FILTROS.get('garaje') and not (it.get('garaje') or '+garaje' in marcas):
            motivos.append('Fuera de tus filtros: sin cochera')
        if FILTROS.get('excluir_reformar') and estado == 'reformar':
            motivos.append('Fuera de tus filtros: para reformar')
        historial = old.get('historial_precio') or []
        if precio and (not historial or historial[-1]['precio'] != precio):
            historial = historial + [{'fecha': fecha_scan, 'precio': precio}]

        anuncios[clave] = {
            'clave': clave, 'fuente': fuente, 'id': it['id'], 'url': url_abs(fuente, it), 'img': img_abs(fuente, it.get('img')),
            'titulo': it.get('titulo') or f"{it.get('tipo') or 'Vivienda'} en {it.get('calle') + ', ' if it.get('calle') else ''}{it.get('zona') or ''}".strip(),
            'tipo': it.get('tipo'), 'categoria': cat, 'obra_nueva': obra_nueva, 'regimen': it.get('regimen'),
            'zona_portal': it.get('zona'), 'calle': it.get('calle'), 'lat': it.get('lat'), 'lon': it.get('lon'),
            'barrio': barrio, 'barrios_posibles': candidatos, 'barrio_metodo': como, 'en_ranking': bool(barrio in ranking or any(c in ranking for c in candidatos)),
            'precio': precio, 'm2': m2, 'hab': it.get('hab'), 'hab_opciones': it.get('hab_opciones'), 'banos': it.get('banos'),
            'planta': it.get('planta'), 'exterior': it.get('exterior'), 'ascensor': it.get('ascensor'), 'garaje': it.get('garaje') or ('mencionado' if '+garaje' in marcas else None),
            'estado': estado, 'marcas': marcas, 'alarmas': alarmas,
            'coste': {'compra': compra, 'impuestos': impuestos, 'reforma_estimada': reforma, 'total': total,
                      'nivel': None if total is None else ('ok' if total <= PRESUPUESTO else 'justo' if total <= MAXIMO else 'fuera')},
            'triaje': 'descartada' if motivos else 'candidata', 'motivos': motivos,
            'estado_anuncio': 'activo', 'primera_vez': old.get('primera_vez') or fecha_scan, 'ultima_vez': fecha_scan,
            'historial_precio': historial, 'analisis': analisis.get(clave), 'resumen': it.get('resumen'),
        }

# Lo que estaba y ya no aparece en el último escaneo de su fuente → retirado
for clave, a in previo.items():
    if clave not in anuncios and a['fuente'] in ultimos and ultimos[a['fuente']]['completo']:
        anuncios[clave] = {**a, 'estado_anuncio': 'retirado', 'retirado_desde': a.get('retirado_desde') or ultimos[a['fuente']]['fecha'][:10]}
    elif clave not in anuncios:
        anuncios[clave] = a

# Duplicados entre portales: mismo barrio (o zona), habitaciones, precio ±1 % y m² ±3
lista = sorted(anuncios.values(), key=lambda a: a['clave'])
grupos = {}
for a in lista:
    a['duplicados'] = []
for i, a in enumerate(lista):
    for b in lista[i + 1:]:
        if a['fuente'] == b['fuente'] or not (a['precio'] and b['precio'] and a['m2'] and b['m2']):
            continue
        mismo_sitio = (a['barrio'] and a['barrio'] == b['barrio']) or set(a['barrios_posibles']) & set(b['barrios_posibles'])
        if mismo_sitio and a['hab'] == b['hab'] and abs(a['precio'] - b['precio']) <= 0.01 * a['precio'] and abs(a['m2'] - b['m2']) <= 3:
            a['duplicados'].append(b['clave']); b['duplicados'].append(a['clave'])

resumen = {
    'actualizado': datetime.datetime.now().isoformat(timespec='seconds'),
    'fuentes': {f: {'fichero': s['_fichero'], 'fecha': s['fecha'], 'total_portal': s.get('total_portal'), 'leidos': len(s['items']), 'paginas': s.get('paginas'), 'errores': s.get('errores'), 'completo': s['completo']} for f, s in ultimos.items()},
    'total': len(lista), 'activos': sum(a['estado_anuncio'] == 'activo' for a in lista),
    'candidatas': sum(a['triaje'] == 'candidata' and a['estado_anuncio'] == 'activo' for a in lista),
    'sin_barrio': sum(not a['barrio'] and not a['barrios_posibles'] for a in lista),
}
json.dump({'resumen': resumen, 'anuncios': lista}, open(f'{V}/anuncios.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps(resumen, ensure_ascii=False, indent=1))

# Motor compacto para la preselección en el navegador
import subprocess
subprocess.run([sys.executable, os.path.join(os.path.dirname(__file__), 'motor_js.py'), DATA], check=False)
