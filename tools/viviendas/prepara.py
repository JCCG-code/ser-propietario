"""Resuelve las plantillas de data/viviendas/fuentes.json con los filtros actuales.
Imprime JSON: {filtros, fuentes: [solo activas, con abrir/llamada ya concretas]}. Lo usa /scan-living.
Uso: python tools/viviendas/prepara.py [fuente ...]"""
import json, sys
F = json.load(open('data/viviendas/fuentes.json', encoding='utf-8'))
f = F['filtros']
DORMS = {1: 'de-un-dormitorio,de-dos-dormitorios,de-tres-dormitorios,de-cuatro-cinco-habitaciones-o-mas',
         2: 'de-dos-dormitorios,de-tres-dormitorios,de-cuatro-cinco-habitaciones-o-mas',
         3: 'de-tres-dormitorios,de-cuatro-cinco-habitaciones-o-mas', 4: 'de-cuatro-cinco-habitaciones-o-mas'}
v = {'precio': int(f['precio_max_portal']), 'hab': int(f['hab_min']), 'dorms_idealista': DORMS[min(4, max(1, int(f['hab_min'])))]}
solo = set(sys.argv[1:])
out = []
for s in F['fuentes']:
    if not s.get('activa') or (solo and s['id'] not in solo):
        continue
    out.append({k: (x.format(**v) if isinstance(x, str) and k in ('abrir', 'llamada', 'comando') else x) for k, x in s.items()})
print(json.dumps({'filtros': f, 'fuentes': out}, ensure_ascii=False, indent=1))
