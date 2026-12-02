"""Genera tools/viviendas/extractores/motor.js: versión compacta del motor para preseleccionar
viviendas DENTRO del navegador (así solo pasan por tokens las mejores).
Contiene la nota de cada barrio (piso/casa) con su centro, la de cada subzona de idealista y los pesos de vivienda.
Uso: python tools/viviendas/motor_js.py data   (lo llama también normaliza.py)"""
import json, sys, unicodedata

D = sys.argv[1] if len(sys.argv) > 1 else 'data'
B = f'{D}/processed/barrios'
rk = json.load(open(f'{B}/ranking.json', encoding='utf-8'))
acc = json.load(open(f'{B}/access.json', encoding='utf-8'))['lugares']
zi = json.load(open(f'{B}/zonas_idealista.json', encoding='utf-8'))
pv = json.load(open(f'{B}/pesos.json', encoding='utf-8'))['vivienda']


def n(s):
    return ''.join(c for c in unicodedata.normalize('NFD', s) if unicodedata.category(c) != 'Mn').lower()


# Reescalado 0-100 dentro de cada tipo (igual que app/utils/viviendas.ts): peor barrio 0, mejor 100.
_p = [r['nota_piso'] for r in rk]
_c = [r['nota_casa'] for r in rk if r.get('nota_casa') is not None]
rel = lambda v, xs: round(100 * (v - min(xs)) / (max(xs) - min(xs)))
nota = {r['nombre']: (rel(r['nota_piso'], _p), rel(r['nota_casa'], _c) if r.get('nota_casa') is not None else rel(r['nota_piso'], _p)) for r in rk}
barrios = [[b, round(acc[b]['lat'], 4), round(acc[b]['lon'], 4), *nota[b]] for b in nota]
zonas = {n(b): list(v) for b, v in nota.items()}
for b, z in zi['barrio_a_subzona'].items():
    if b in nota:
        zonas.setdefault(n(z), []).append(nota[b])
zonas = {k: (v if isinstance(v[0], int) else [round(sum(x[0] for x in v) / len(v)), round(sum(x[1] for x in v) / len(v))]) for k, v in zonas.items()}
js = ('// GENERADO por tools/viviendas/motor_js.py — no editar a mano.\n'
      f'window.__MOTOR = {json.dumps({"barrios": barrios, "zonas": zonas, "pesos": pv}, ensure_ascii=False, separators=(",", ":"))}\n')
open('tools/viviendas/extractores/motor.js', 'w', encoding='utf-8').write(js)
print('motor.js', len(js), 'bytes')
