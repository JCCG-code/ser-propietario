import json, math, sys
R=sys.argv[1]; OUT=sys.argv[2]
acc=json.load(open(f'{OUT}/access.json',encoding='utf-8'))['lugares']
def ll(e):
    c=e.get('center') or e; return c['lat'],c['lon']
def dist(a,b): return math.hypot((a[0]-b[0])*111000,(a[1]-b[1])*88000)
am=json.load(open(f'{R}/amen.json',encoding='utf-8'))['elements']
cats={'super':[],'farmacia':[],'salud':[],'vet':[],'bar':[],'parque':[],'colegio':[]}
for e in am:
    t=e['tags']; p=ll(e)
    if t.get('shop') in ('supermarket',): cats['super'].append(p)
    a=t.get('amenity')
    if a=='pharmacy': cats['farmacia'].append(p)
    if a in ('clinic','doctors','hospital'): cats['salud'].append(p)
    if a=='veterinary': cats['vet'].append(p)
    if a in ('bar','pub','nightclub'): cats['bar'].append(p)
    if a=='school': cats['colegio'].append(p)
    if t.get('leisure') in ('park','garden') : cats['parque'].append(p)
trees=[ll(e) for e in json.load(open(f'{R}/trees.json',encoding='utf-8'))['elements']]
roads=[]
for w in json.load(open(f'{R}/roads.json',encoding='utf-8'))['elements']:
    g=w.get('geometry') or []
    for i in range(0,len(g),1): roads.append(((g[i]['lat'],g[i]['lon']),w['tags']['highway']))
out={}
for n,p in acc.items():
    c=(p['lat'],p['lon'])
    def near(k): return round(min((dist(c,x) for x in cats[k]),default=99999))
    def cnt(k,r): return sum(1 for x in cats[k] if dist(c,x)<=r)
    out[n]=dict(super_800=cnt('super',800),farm_800=cnt('farmacia',800),d_salud=near('salud'),d_vet=near('vet'),d_super=near('super'),
        bares_300=cnt('bar',300),parques_500=cnt('parque',500),d_parque=near('parque'),arboles_400=sum(1 for x in trees if dist(c,x)<=400),
        d_via_principal=round(min((dist(c,x) for x,h in roads if h in('motorway','trunk','primary')),default=99999)),
        d_via_secundaria=round(min((dist(c,x) for x,h in roads),default=99999)))
json.dump(out,open(f'{OUT}/amen_stats.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
for n,v in out.items():
    if acc[n]['tipo']=='barrio' or (acc[n]['coche_ronda_min'] or 99)<=15.5: print(n[:30].ljust(30),v)
