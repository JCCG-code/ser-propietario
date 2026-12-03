import os
import json, sys
D=sys.argv[1]  # data/processed/barrios
acc=json.load(open(f'{D}/access.json',encoding='utf-8'))['lugares']
am=json.load(open(f'{D}/amen_stats.json',encoding='utf-8'))
ca=json.load(open(f'{D}/catastro_stats.json',encoding='utf-8'))
_ZI=json.load(open(f'{D}/zonas_idealista.json',encoding='utf-8'))
Z=_ZI['precio_eur_m2']  # idealista subzona nov-2026
M=_ZI['barrio_a_subzona']  # barrio del ranking -> subzona idealista
ERACIS={'Palmeras','Moreras','Sector Sur','Polígono Guadalquivir','Fray Albino'}
cl=lambda x:max(0,min(100,x))
def lin(v,best,worst): return cl(100*(worst-v)/(worst-best))
def compra(P,m2=75):
    precio=P*m2; itp=0.035 if precio<=150000 else 0.07
    return round(precio*(1+itp)+2000)
# Pesos configurables (la app puede cambiarlos y recalcular con los subíndices guardados)
W=json.load(open(f'{D}/pesos.json',encoding='utf-8'))
WP,WV,BON=W['principal'],W['vida_resto'],W['bonus_casa_max']
_S=sum(WP.values()) or 1
WP={k:v/_S for k,v in WP.items()}  # normalizados, como shared/utils/ranking.ts
PEN=W.get('penalizaciones',{})
RS=json.load(open(f'{D}/riesgo_stats.json',encoding='utf-8')) if os.path.exists(f'{D}/riesgo_stats.json') else {}
rows=[]
for n,c in ca.items():
    if not c.get('viviendas'): continue
    a=acc[n]; m=am[n]
    z=M.get(n); P=Z.get(z) if z else None
    if P is None: continue   # sin precio idealista (pedanías/parcelaciones) -> fuera del ranking
    constr=c['post2006']*1+c['p1980_2005']*.75+c['p1960_79']*.45+c['p1940_59']*.40+c['pre1940']*.5
    precio=lin(P,1100,2600)
    ruido=cl(100-min(50,2.5*m['bares_300'])-(40 if m['d_via_principal']<75 else 25 if m['d_via_principal']<150 else 10 if m['d_via_principal']<300 else 0))
    verde=min(70,70*m['parques_500']/60)+min(30,30*m['arboles_400']/200)
    serv=min(40,5*m['super_800'])+min(30,5*m['farm_800'])+lin(m['d_salud'],500,1500)*.3
    seg=30 if n in ERACIS else 100
    vida=WV['ruido']*ruido+WV['servicios']*serv+WV['verde']*verde
    acceso=W['acceso']['andar_tendillas']*lin(a['andar_tendillas_min'],15,45)+W['acceso']['coche_via_rapida']*lin(a['coche_via_rapida_min'],5,15)
    sub=dict(construccion=constr,precio=precio,seguridad=seg,acceso=acceso,vida=vida)
    rs=RS.get(n,{})
    q10,q100,q500=(rs.get('inund_q10') or 0),(rs.get('inund_q100') or 0),(rs.get('inund_q500') or 0)
    r_inund=cl(2*q10+(q100-q10)+0.5*(q500-q100)); r_legal=cl(3*(rs.get('suelo_rustico') or 0))
    pen=PEN.get('inundable_max',0)*r_inund/100+PEN.get('suelo_rustico_max',0)*r_legal/100
    piso=sum(WP[k]*sub[k] for k in WP)-pen
    casa=piso+BON*c['unifamiliar']/100 if c['unifamiliar']>=10 else None
    rows.append(dict(nombre=n,tipo=a['tipo'],distrito=a['distrito'].replace('Distrito ',''),zona_idealista=z,eur_m2=P,coste_75m2=compra(P),
        nota_piso=round(piso,1),nota_casa=round(casa,1) if casa else None,
        **{k:round(v,1) for k,v in sub.items()},riesgo_inundable=round(r_inund,1),riesgo_suelo_rustico=round(r_legal,1),penalizacion=round(pen,1),inund_t100=q100,inund_t500=q500,suelo_rustico=rs.get('suelo_rustico'),ruido=round(ruido,1),servicios=round(serv,1),verde=round(verde,1),
        andar_min=a['andar_tendillas_min'],via_min=a['coche_via_rapida_min'],via='Ronda Oeste' if a['coche_ronda_min'] is not None and a['coche_ronda_min']<=(a['coche_autovia_min'] if a['coche_autovia_min'] is not None else 999) else 'autovía',**{k:c[k] for k in ['anio_mediano','pre1940','p1940_59','p1960_79','p1980_2005','post2006','unifamiliar','viviendas']}))
rows.sort(key=lambda r:-r['nota_piso'])
for i,r in enumerate(rows,1): r['puesto_piso']=i
for i,r in enumerate(sorted([r for r in rows if r['nota_casa'] is not None],key=lambda r:-r['nota_casa']),1): r['puesto_casa']=i
json.dump(rows,open(f'{D}/ranking.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
import csv
keys=sorted({k for r in rows for k in r},key=lambda k:list(rows[0]).index(k) if k in rows[0] else 99)
with open(f'{D}/ranking.csv','w',newline='',encoding='utf-8-sig') as f:
    w=csv.DictWriter(f,fieldnames=keys,delimiter=';'); w.writeheader(); w.writerows(rows)
print(len(rows),'barrios en ranking')
