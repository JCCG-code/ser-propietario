import json, re, sys, time, os, urllib.request, statistics
from shapely.geometry import Point
sys.path.insert(0,os.path.dirname(__file__))
R=sys.argv[1]; C=sys.argv[2]; OUT=sys.argv[3]
acc=json.load(open(f'{OUT}/access.json',encoding='utf-8'))['lugares']
# rebuild polygons
from shapely.ops import unary_union, polygonize
from shapely.geometry import LineString
b=json.load(open(f'{R}/bound.json',encoding='utf-8'))
polys={}
for r in b['elements']:
    if r['tags'].get('admin_level')!='10': continue
    lines=[LineString([(p['lon'],p['lat']) for p in m['geometry']]) for m in r['members'] if m['type']=='way' and m.get('geometry')]
    pp=list(polygonize(unary_union(lines)))
    if pp: polys[r['tags']['name']]=unary_union(pp)
sel={n:p for n,p in acc.items() if p['tipo']=='barrio' or (p['coche_ronda_min'] or 99)<=15.5}
res={}
for n,p in sel.items():
    fn=f'{C}/{re.sub(r"[^A-Za-z0-9]+","_",n)}.xml'
    lat,lon=p['lat'],p['lon']
    if n in polys:
        x0,y0,x1,y1=polys[n].bounds
        y0=max(y0,lat-0.004); y1=min(y1,lat+0.004); x0=max(x0,lon-0.005); x1=min(x1,lon+0.005)
    else:
        y0,y1,x0,x1=lat-0.004,lat+0.004,lon-0.005,lon+0.005
    def get(y0,x0,y1,x1):
        url=f'https://ovc.catastro.meh.es/INSPIRE/wfsBU.aspx?service=wfs&version=2.0.0&request=GetFeature&typeNames=BU:Building&srsName=EPSG::4326&bbox={y0:.5f},{x0:.5f},{y1:.5f},{x1:.5f}'
        for a in range(3):
            try: return urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'ser-propietario-research/0.1'}),timeout=180).read()
            except Exception as e: print('retry',n,e,file=sys.stderr); time.sleep(5)
        return None
    tiles=sorted(f for f in os.listdir(C) if f.startswith(os.path.basename(fn)[:-4]+'_t'))
    if not tiles and (not os.path.exists(fn) or os.path.getsize(fn)<500):
        body=get(y0,x0,y1,x1)
        if body: open(fn,'wb').write(body)
        else:  # el servidor falla con zonas grandes: pedir en 2x2 trozos
            if os.path.exists(fn): os.remove(fn)
            ym,xm=(y0+y1)/2,(x0+x1)/2
            for i,(a,bb,c2,d) in enumerate([(y0,x0,ym,xm),(y0,xm,ym,x1),(ym,x0,y1,xm),(ym,xm,y1,x1)]):
                body=get(a,bb,c2,d)
                if body: open(fn[:-4]+f'_t{i}.xml','wb').write(body)
            tiles=sorted(f for f in os.listdir(C) if f.startswith(os.path.basename(fn)[:-4]+'_t'))
        time.sleep(1)
    files=[os.path.join(C,f) for f in tiles] if tiles else [fn]
    s='\n'.join(open(f,encoding='latin-1').read() for f in files if os.path.exists(f))
    seen=set()
    rows=[]
    for part in s.split('<bu-ext2d:Building ')[1:]:
        gid=part[:120]
        if gid in seen: continue
        seen.add(gid)
        use=re.search(r'currentUse>([^<]*)',part); 
        if not use or 'residential' not in use.group(1): continue
        y=re.search(r'beginning>(\d{4})',part); dw=re.search(r'numberOfDwellings>(\d+)',part); fl=re.search(r'numberOfFloorsAboveGround>(\d+)',part)
        pl=re.search(r'posList[^>]*>([^<]+)',part)
        if not (y and dw and pl): continue
        c=list(map(float,pl.group(1).split()[:2]))
        if n in polys and not polys[n].contains(Point(c[1],c[0])): continue
        rows.append((int(y.group(1)),int(dw.group(1))))
    W=sum(d for _,d in rows)
    if W==0: res[n]=dict(n_edif=0); continue
    def share(f): return round(100*sum(d for yy,d in rows if f(yy))/W)
    ys=sorted(yy for yy,d in rows for _ in range(min(d,500)))
    res[n]=dict(n_edif=len(rows),viviendas=W,anio_mediano=ys[len(ys)//2],
        pre1940=share(lambda y:y<1940),p1940_59=share(lambda y:1940<=y<1960),p1960_79=share(lambda y:1960<=y<1980),p1980_2005=share(lambda y:1980<=y<2006),post2006=share(lambda y:y>=2006),
        riesgo_1950_77=share(lambda y:1950<=y<=1977),
        unifamiliar=round(100*sum(d for yy,d in rows if d==1)/W))
    print(n, res[n], flush=True)
json.dump(res,open(f'{OUT}/catastro_stats.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
