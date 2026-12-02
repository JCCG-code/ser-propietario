"""Junta los trozos que un subagente de /scan-living ha guardado y escribe el fichero del lote.
Uso: python tools/viviendas/junta_lote.py FUENTE DESDE HASTA TOTAL_PORTAL PAGINAS_LEIDAS [ERRORES...]
  Lee  .cache/scan/<fuente>-<desde>-*.json  (cada uno es una lista JSON de anuncios)
  Escribe data/viviendas/raw/<fuente>-<fecha>-p<desde>-<hasta>.json y borra los trozos."""
import json, sys, glob, os, datetime
fuente, desde, hasta, total, leidas = sys.argv[1:6]
errores = sys.argv[6:]
trozos = sorted(glob.glob(f'.cache/scan/{fuente}-{desde}-*.json'), key=lambda f: int(f.rsplit('-', 1)[1].split('.')[0]))
items, vistos = [], set()
for f in trozos:
    for it in json.load(open(f, encoding='utf-8')):
        if it['id'] not in vistos:
            vistos.add(it['id']); it.setdefault('marcas', []); items.append(it)
hoy = datetime.date.today().isoformat()
os.makedirs('data/viviendas/raw', exist_ok=True)
out = f'data/viviendas/raw/{fuente}-{hoy}-p{int(desde):03d}-{int(hasta):03d}.json'
json.dump({'fuente': fuente, 'fecha': datetime.datetime.now().isoformat(timespec='seconds'), 'total_portal': int(total) if total.isdigit() else None,
           'paginas': f'{desde}-{leidas}', 'errores': errores, 'items': items}, open(out, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
for f in trozos:
    os.remove(f)
print(out, len(items), 'anuncios')
