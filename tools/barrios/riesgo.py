"""Riesgo por zona: % viviendas en zona inundable SNCZI (T10/T100/T500) y % en suelo rústico
(referencia catastral 14900A... = rústica → parcelaciones, riesgo de no ser hipotecable).
Barrios: muestra Catastro de catastro.py. Pedanías: muestra amplia (~1,5 km) de pedanias_dl.py.
Uso: python riesgo.py data/raw data/processed/barrios"""
import json, re, sys, os
from shapely.geometry import Point, shape, LineString
from shapely.ops import unary_union, polygonize
from shapely.prepared import prep
R, OUT = sys.argv[1:3]
CB, CP = f'{R}/catastro/edificios', f'{R}/catastro/pedanias'
PED = ['El Higuerón', 'Villarubia', 'Alcolea']
rk = [r['nombre'] for r in json.load(open(f'{OUT}/ranking.json', encoding='utf-8'))]
Z = {}
for T in ['q10', 'q100', 'q500']:
    d = json.load(open(f'{R}/inundabilidad/Zi_laminas_{T}.json', encoding='utf-8'))
    Z[T] = prep(unary_union([shape(f['geometry']).buffer(0) for f in d['features']]))
b = json.load(open(f'{R}/osm/bound.json', encoding='utf-8'))
polys = {}
for r in b['elements']:
    if r['tags'].get('admin_level') != '10': continue
    lines = [LineString([(p['lon'], p['lat']) for p in m['geometry']]) for m in r['members'] if m['type'] == 'way' and m.get('geometry')]
    pp = list(polygonize(unary_union(lines)))
    if pp: polys[r['tags']['name']] = unary_union(pp)
res = {}
for n in rk:
    if n in PED:
        files = [os.path.join(CP, f) for f in os.listdir(CP) if f.startswith(n.replace(' ', '_') + '_')]; poly = None
    else:
        base = re.sub(r"[^A-Za-z0-9]+", "_", n)
        files = [os.path.join(CB, f) for f in os.listdir(CB) if f == base + '.xml' or f.startswith(base + '_t')]; poly = polys.get(n)
    s = '\n'.join(open(f, encoding='latin-1').read() for f in files)
    seen = set(); W = 0; w = dict(q10=0, q100=0, q500=0, rustica=0)
    for part in s.split('<bu-ext2d:Building ')[1:]:
        gid = re.search(r'gml:id="ES\.SDGC\.BU\.([^"]+)"', part)
        if not gid or gid.group(1) in seen: continue
        seen.add(gid.group(1))
        use = re.search(r'currentUse>([^<]*)', part)
        if not use or 'residential' not in use.group(1): continue
        dw = re.search(r'numberOfDwellings>(\d+)', part); pl = re.search(r'posList[^>]*>([^<]+)', part)
        if not (dw and pl): continue
        c = list(map(float, pl.group(1).split()[:2])); pt = Point(c[1], c[0])
        if poly is not None and not poly.contains(pt): continue
        d = int(dw.group(1)); W += d
        for T in ['q10', 'q100', 'q500']:
            if Z[T].contains(pt): w[T] += d
        if re.match(r'\d{5}A', gid.group(1)): w['rustica'] += d
    res[n] = {'viviendas_muestra': W, 'muestra': 'radio ~1,5 km' if n in PED else 'barrio', **{('inund_' + k if k != 'rustica' else 'suelo_rustico'): round(100 * v / W, 1) if W else None for k, v in w.items()}}
    if n in PED or any(v for k, v in res[n].items() if k.startswith(('inund', 'suelo')) and v): print(n, res[n])
json.dump(res, open(f'{OUT}/riesgo_stats.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
