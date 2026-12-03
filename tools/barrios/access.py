import json, sys, time, urllib.request, math
from shapely.geometry import Polygon, MultiPolygon, Point
from shapely.ops import unary_union, polygonize
from shapely.geometry import LineString
R=sys.argv[1]; OUT=sys.argv[2]
b=json.load(open(f'{R}/bound.json',encoding='utf-8'))
areas={}
for r in b['elements']:
    lines=[LineString([(p['lon'],p['lat']) for p in m['geometry']]) for m in r['members'] if m['type']=='way' and m.get('geometry')]
    polys=list(polygonize(unary_union(lines)))
    if not polys: continue
    g=unary_union(polys)
    areas[r['tags']['name']]=dict(level=r['tags']['admin_level'],geom=g)
barrios={n:v for n,v in areas.items() if v['level']=='10' and not n.startswith('Polígono Industrial')}
dists={n:v['geom'] for n,v in areas.items() if v['level']=='9'}
places={}
for n,v in barrios.items():
    c=v['geom'].representative_point(); dist=[d for d,g in dists.items() if g.contains(c)]
    places[n]=dict(tipo='barrio',distrito=dist[0] if dist else '',lat=c.y,lon=c.x,area_ha=round(v['geom'].area*111000*88000/1e4,1))
pe=json.load(open(f'{R}/admin.json',encoding='utf-8'))
for e in pe['elements']:
    t=e['tags']
    if e['type']=='node' and t.get('place') in ('village','hamlet'):
        places[t['name']]=dict(tipo='pedania/urbanizacion',distrito='',lat=e['lat'],lon=e['lon'],area_ha=None)
ent=json.load(open(f'{R}/entries.json',encoding='utf-8'))['elements']
E=[]
for e in sorted(ent,key=lambda e:e['lat']):
    if all(math.hypot(e['lat']-a,(e['lon']-o)*0.79)>0.004 for a,o in E): E.append((e['lat'],e['lon']))
# Entradas a las autovías A-4 (Madrid-Sevilla) y A-45 (Málaga): consulta autovia.txt (v5, petición del usuario 2026-12-03)
A=[]
for e in sorted(json.load(open(f'{R}/autovia.json',encoding='utf-8'))['elements'],key=lambda e:e['lat']):
    if all(math.hypot(e['lat']-a,(e['lon']-o)*0.79)>0.004 for a,o in A): A.append((e['lat'],e['lon']))
TEND=(37.88475,-4.77944)
names=list(places)
def table(profile,srcs,dsts):
    coords=';'.join(f'{lo},{la}' for la,lo in srcs+dsts)
    url=f'https://routing.openstreetmap.de/routed-{profile}/table/v1/driving/{coords}?sources='+';'.join(map(str,range(len(srcs))))+'&destinations='+';'.join(str(len(srcs)+i) for i in range(len(dsts)))+'&annotations=duration,distance'
    for a in range(5):
        try:
            return json.loads(urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'ser-propietario-research/0.1'}),timeout=120).read())
        except Exception as ex: print('retry',ex,file=sys.stderr); time.sleep(5)
    raise SystemExit('routing failed')
out={}
for i in range(0,len(names),40):
    chunk=names[i:i+40]; src=[(places[n]['lat'],places[n]['lon']) for n in chunk]
    f=table('foot',src,[TEND]); c=table('car',src,E+A)
    for k,n in enumerate(chunk):
        p=places[n]
        p['andar_tendillas_min']=round(f['durations'][k][0]/60) if f['durations'][k][0] is not None else None
        p['andar_tendillas_km']=round(f['distances'][k][0]/1000,2) if f['distances'][k][0] is not None else None
        ds=[x for x in c['durations'][k][:len(E)] if x is not None]
        da=[x for x in c['durations'][k][len(E):] if x is not None]
        p['coche_ronda_min']=round(min(ds)/60,1) if ds else None
        p['coche_autovia_min']=round(min(da)/60,1) if da else None
        # Vía rápida = la más cercana de las dos (Ronda Oeste o autovía)
        vs=[x for x in (p['coche_ronda_min'],p['coche_autovia_min']) if x is not None]
        p['coche_via_rapida_min']=min(vs) if vs else None
    time.sleep(1)
json.dump(dict(entradas_ronda=E,entradas_autovia=A,lugares=places),open(f'{OUT}/access.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
print(len(E),'entradas Ronda Oeste,',len(A),'entradas autovía');
for n,p in sorted(places.items(),key=lambda x:(x[1]['tipo'],x[1]['andar_tendillas_min'] or 999)):
    print(f"{p['tipo'][:6]} | {n[:40]:40} | {p['distrito'][:22]:22} | andar {p['andar_tendillas_min']} min {p['andar_tendillas_km']} km | ronda {p['coche_ronda_min']} min | autovía {p['coche_autovia_min']} min | {p['area_ha']} ha")
