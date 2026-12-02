"""Descarga edificios Catastro en un radio amplio (~1,5 km) de cada pedanía, en teselas.
Uso: python pedanias_dl.py data/processed/barrios data/raw/catastro/pedanias"""
import json, sys, os, time, urllib.request
D, C = sys.argv[1:3]
acc = json.load(open(f'{D}/access.json', encoding='utf-8'))['lugares']
PED = ['El Higuerón', 'Villarubia', 'Alcolea']
H = 0.0135; S = 0.0045  # medio lado (lat) y tamaño de tesela
tasks = []
for n in PED:
    la, lo = acc[n]['lat'], acc[n]['lon']; HL = H * 1.27
    y = la - H
    while y < la + H - 1e-9:
        x = lo - HL
        while x < lo + HL - 1e-9:
            tasks.append((n, y, x, min(y + S, la + H), min(x + S * 1.27, lo + HL))); x += S * 1.27
        y += S
prog = '.claude/progreso/catastro-pedanias.json'
for i, (n, y0, x0, y1, x1) in enumerate(tasks):
    fn = f'{C}/{n.replace(" ", "_")}_{y0:.4f}_{x0:.4f}.xml'
    json.dump({'label': 'Catastro pedanías', 'done': i, 'total': len(tasks), 'note': n}, open(prog, 'w'))
    if os.path.exists(fn) and os.path.getsize(fn) > 500: continue
    url = f'https://ovc.catastro.meh.es/INSPIRE/wfsBU.aspx?service=wfs&version=2.0.0&request=GetFeature&typeNames=BU:Building&srsName=EPSG::4326&bbox={y0:.5f},{x0:.5f},{y1:.5f},{x1:.5f}'
    for a in range(3):
        try:
            open(fn, 'wb').write(urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'ser-propietario-research/0.1'}), timeout=180).read()); break
        except Exception as e: print('retry', fn, e, file=sys.stderr); time.sleep(5)
    time.sleep(1)
os.remove(prog); print(len(tasks), 'teselas')
