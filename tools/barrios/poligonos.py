"""Exporta los polígonos de barrio (OSM admin_level 10) a data/processed/barrios/poligonos.json,
para que la app (server/utils/zona.ts) sitúe cada anuncio en su barrio sin depender de Python.
Formato: { "<barrio>": [[[lon, lat], ...], ...] }  (lista de anillos exteriores; 5 decimales ≈ 1 m)
Uso: python tools/barrios/poligonos.py data"""
import json, sys
from shapely.geometry import LineString, MultiPolygon
from shapely.ops import unary_union, polygonize

D = sys.argv[1] if len(sys.argv) > 1 else 'data'
out = {}
for r in json.load(open(f'{D}/raw/osm/bound.json', encoding='utf-8'))['elements']:
    if r['tags'].get('admin_level') != '10':
        continue
    lines = [LineString([(p['lon'], p['lat']) for p in m['geometry']]) for m in r['members'] if m['type'] == 'way' and m.get('geometry')]
    pp = list(polygonize(unary_union(lines)))
    if not pp:
        continue
    g = unary_union(pp)
    partes = g.geoms if isinstance(g, MultiPolygon) else [g]
    out[r['tags']['name']] = [[[round(x, 5), round(y, 5)] for x, y in p.exterior.coords] for p in partes]
json.dump(out, open(f'{D}/processed/barrios/poligonos.json', 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
print(len(out), 'barrios con polígono')
