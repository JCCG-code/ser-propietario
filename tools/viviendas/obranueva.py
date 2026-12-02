"""Extractor de obranuevaencordoba.es (WordPress, sin protección): lee el sitemap de promociones
y cada ficha, incluida la tabla de precios por tipología. Escribe
data/viviendas/raw/obranuevaencordoba-<fecha>.json con el mismo formato que los extractores del navegador.
La web también anuncia promociones de la costa: se marcan con 'fuera_de_cordoba'.
Uso: python tools/viviendas/obranueva.py data/viviendas/raw"""
import json, re, sys, html, time, datetime, urllib.request

OUT = sys.argv[1]
UA = {'User-Agent': 'ser-propietario-research/0.1 (uso personal)'}
ALARMAS = {
    'no_hipotecable': r'no\s+(es\s+)?hipotecable|fondos\s+propios',
    'rustica': r'r[úu]stic|proindivis|parcelaci[óo]n',
    'vpo': r'\bVPO\b|protecci[óo]n\s+oficial|precio\s+tasado',
    'cooperativa': r'cooperativa',
}
PISTAS = {
    '+terraza': r'terraza', '+patio': r'\bpatio\b', '+jardin': r'jard[íi]n\s+privad',
    '+garaje': r'garaje|cochera|plaza\s+de\s+aparcamiento', '+piscina': r'piscina', '+trastero': r'trastero',
}
RE_LAT = re.compile(r'''(?:lat|latitude)["']?\s*[:=]\s*["']?(-?\d+\.\d+)''')
RE_LON = re.compile(r'''(?:lng|lon|longitude)["']?\s*[:=]\s*["']?(-?\d+\.\d+)''')
RE_PRECIO = re.compile(r'[Pp]recios?\s+(?:desde|a partir de)\s*:?\s*([\d.]+)\s*(?:€|euros)\s*(\+\s*IVA)?')


def get(u):
    return urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=60).read().decode('utf-8', 'ignore')


def texto(s):
    s = re.sub(r'<script.*?</script>|<style.*?</style>', ' ', s, flags=re.S)
    return re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', ' ', s))).strip()


def euros(s):
    d = re.sub(r'\D', '', s or '')
    return int(d) if d else None


def m2(s):
    s = (s or '').strip()
    if not re.fullmatch(r'[\d.,]+', s):
        return None
    return float(s.replace('.', '').replace(',', '.')) if ',' in s else float(s)


urls = [u for u in re.findall(r'<loc>([^<]+)</loc>', get('https://obranuevaencordoba.es/opalestate_property-sitemap.xml'))
        if u.rstrip('/').count('/') > 3]
items = []
for u in urls:
    s = get(u)
    t = texto(s)
    ini = t.find('Descripción')
    fins = [i for i in (t.find('Precios y planos', ini), t.find('Buscar Promociones', ini)) if i > 0]
    fin = min(fins) if fins else ini + 4000
    cuerpo = t[ini:fin] if ini >= 0 else ''
    titulo = html.unescape(re.search(r'<title>([^<]+)', s).group(1)).split('|')[0].split(' - Obra Nueva')[0].strip()

    # Tablas de precios (tablepress). Las columnas cambian entre promociones: se localizan por la cabecera.
    unidades = []
    for tabla in re.findall(r'<table[^>]*tablepress[^>]*>(.*?)</table>', s, flags=re.S):
        filas = [[texto(x) for x in re.findall(r'<t[dh][^>]*>(.*?)</t[dh]>', f, flags=re.S)] for f in re.findall(r'<tr[^>]*>(.*?)</tr>', tabla, flags=re.S)]
        if not filas:
            continue
        cab = [h.lower() for h in filas[0]]
        col = lambda *ws: next((i for i, h in enumerate(cab) if any(w in h for w in ws)), None)
        ih, ib, im, ip, ig = col('dormit', 'habitac'), col('baño'), col('construida'), col('precio'), col('garaje', 'aparcamiento')
        if ih is None or ip is None:
            continue
        for c in filas[1:]:
            if len(c) <= max(ih, ip) or not c[ih].isdigit():
                continue
            unidades.append({'nombre': c[0], 'hab': int(c[ih]),
                             'banos': int(c[ib]) if ib is not None and ib < len(c) and c[ib].isdigit() else None,
                             'm2': m2(c[im]) if im is not None and im < len(c) else None,
                             'precio': euros(c[ip]), 'mas_iva': 'IVA' in c[ip],
                             'garaje': (c[ig].lower().startswith('s') if ig is not None and ig < len(c) else None)})
    # Etiqueta de cabecera: "Libre 186.000€ / + IVA" o "VPO 171.000€ / + IVA"
    reg = re.search(r'(Libre|VPO)\s+([\d.]+)\s*€\s*/\s*(\+\s*IVA)?', t)
    validas = sorted([x for x in unidades if x['hab'] >= 2 and x['precio']], key=lambda x: x['precio'])
    base = validas[0] if validas else None
    pm = RE_PRECIO.search(cuerpo)
    if not pm and reg and reg.group(3):
        pm = None
    doms = sorted({x['hab'] for x in unidades}) or None

    la = float(RE_LAT.search(s).group(1)) if RE_LAT.search(s) else None
    lo = float(RE_LON.search(s).group(1)) if RE_LON.search(s) else None
    en_cordoba = la is not None and lo is not None and 37.78 <= la <= 38.0 and -4.98 <= lo <= -4.6
    img = re.search(r'<meta property="og:image" content="([^"]+)"', s)
    ficha = t[max(0, ini - 400):fin]
    marcas = [k for k, r in ALARMAS.items() if re.search(r, cuerpo, re.I)] + [k for k, r in PISTAS.items() if re.search(r, ficha, re.I)]
    if not en_cordoba:
        marcas.append('fuera_de_cordoba')
    if reg and reg.group(1) == 'VPO' and 'vpo' not in marcas:
        marcas.insert(0, 'vpo')

    items.append({
        'id': u.rstrip('/').split('/')[-1], 'url': u, 'titulo': titulo, 'tipo': 'Obra nueva',
        'precio': base['precio'] if base else (euros(pm.group(1)) if pm else None),
        'precio_mas_iva': base['mas_iva'] if base else bool(pm and pm.group(2)),
        'regimen': reg.group(1) if reg else None,
        'hab': base['hab'] if base else None, 'm2': base['m2'] if base else None, 'banos': base['banos'] if base else None,
        'hab_opciones': doms, 'unidades': unidades,
        'lat': la, 'lon': lo, 'obra_nueva': 1,
        'garaje': 'incluido' if (base and base.get('garaje')) or re.search(r'garaje\s*:?\s*s[íi]\b|garaje\s+(y\s+trastero\s+)?(incluid|vinculad)', ficha, re.I) else None,
        'img': img.group(1) if img else None, 'marcas': marcas, 'resumen': cuerpo[:700],
    })
    x = items[-1]
    print(x['id'], en_cordoba, x['precio'], x['hab'], doms, len(unidades), marcas, flush=True)
    time.sleep(1)

fecha = datetime.date.today().isoformat()
json.dump({'fuente': 'obranuevaencordoba', 'fecha': datetime.datetime.now().isoformat(timespec='seconds'),
           'total_portal': len(urls), 'paginas': 1, 'errores': [], 'items': items},
          open(f'{OUT}/obranuevaencordoba-{fecha}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(len(items), 'promociones')
