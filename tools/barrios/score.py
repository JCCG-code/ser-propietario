import os
import json, sys
D=sys.argv[1]  # data/processed/barrios
acc=json.load(open(f'{D}/access.json',encoding='utf-8'))['lugares']
am=json.load(open(f'{D}/amen_stats.json',encoding='utf-8'))
ca=json.load(open(f'{D}/catastro_stats.json',encoding='utf-8'))
Z={ # idealista subzona nov-2026
'Centro':2604,'Judería - San Basilio':2296,'Cercadilla - Medina Azahara':2649,'El Vial - Ronda de Tejares':2439,'San Cayetano':1939,
'Casco Histórico - Ollerías - Marrubial':2039,'Casco Histórico - Corredera - Ribera':1795,'Ciudad Jardín':1960,
'Vistalegre - Parque Cruz - Universidades':2186,'Zoco - Poniente':2528,'Huerta de la Reina':1991,'Noreña - Figueroa (distrito)':2295,
'Carretera Trassierra - Colonia de la Paz':1921,'Miralbaida - Parque Azahara':1501,'Tablero':2576,'Santa Rosa - San José':2145,
'Valdeolleros - Zumbacón - Camping':1954,'Santa Rosa - Valdeolleros (distrito)':2016,'Naranjo - Mirabueno':1611,'Brillante':1897,
'Paraíso Arenal - La Colina':1600,'Levante':1875,'Fátima - Campiñuela':1878,'La Viñuela':1953,'Levante - Lepanto - Fátima (distrito)':1792,
'Fuensanta - Arcángel - Santuario':1736,'Fuensanta - Zona Arcángel (distrito)':1725,'Sector sur - Santa Cruz':1238,'Campo de la Verdad':1283,
'Alcolea':1188,'Villarrubia':1134,'El Higuerón':1165}
M={'San Miguel-Capuchinos':'Centro','Centro Comercial':'Centro','El Salvador y la Compañía':'Centro','La Trinidad, San Juan y Todos los Santos':'Judería - San Basilio',
'Catedral':'Judería - San Basilio','San Basilio':'Judería - San Basilio','Huerta del Rey de Vallellano':'Judería - San Basilio','Cercadilla-Medina Azahara':'Cercadilla - Medina Azahara',
'Molinos Altas':'El Vial - Ronda de Tejares','San Cayetano':'San Cayetano','Santa Marina':'Casco Histórico - Ollerías - Marrubial','San Lorenzo':'Casco Histórico - Ollerías - Marrubial',
'Ollerías':'Casco Histórico - Ollerías - Marrubial','Cerro de la Golondrina':'Casco Histórico - Ollerías - Marrubial','La Magdalena':'Casco Histórico - Corredera - Ribera',
'San Pedro':'Casco Histórico - Corredera - Ribera','San Andrés-San Pablo':'Casco Histórico - Corredera - Ribera','San Francisco-Ribera':'Casco Histórico - Corredera - Ribera','Ribera':'Casco Histórico - Corredera - Ribera',
'Ciudad Jardín':'Ciudad Jardín','Vista Alegre':'Vistalegre - Parque Cruz - Universidades','Parque Cruz Conde':'Vistalegre - Parque Cruz - Universidades',
'Huerta de la Marquesa':'Zoco - Poniente','Olivos Borrachos':'Zoco - Poniente','Polígono Poniente':'Zoco - Poniente',
'Huerta de la Reina':'Huerta de la Reina','Las Margaritas':'Huerta de la Reina','Parque Figueroa':'Noreña - Figueroa (distrito)','Huerta de Santa Isabel':'Noreña - Figueroa (distrito)',
'Arroyo del Moro':'Noreña - Figueroa (distrito)','Arruzafilla':'Noreña - Figueroa (distrito)','Huerta de Santa Isabel Oeste':'Noreña - Figueroa (distrito)',
'San Rafael de la Albaida':'Carretera Trassierra - Colonia de la Paz','Moreras':'Miralbaida - Parque Azahara','Miralbaida':'Miralbaida - Parque Azahara','Parque Azahara':'Miralbaida - Parque Azahara',
'Palmeras':'Miralbaida - Parque Azahara','Electromecánicas':'Miralbaida - Parque Azahara','Camino de Turruñuelos':'Miralbaida - Parque Azahara',
'El Tablero':'Tablero','Santa Rosa':'Santa Rosa - San José','Huerta de San Rafael':'Santa Rosa - San José','Valdeolleros':'Valdeolleros - Zumbacón - Camping','Camping':'Valdeolleros - Zumbacón - Camping',
'Zumbacón-Gavilán':'Valdeolleros - Zumbacón - Camping','Asomadilla':'Santa Rosa - Valdeolleros (distrito)','El Naranjo':'Naranjo - Mirabueno','El Brillante':'Brillante','El Patriarca':'Brillante',
'Los Morales':'Paraíso Arenal - La Colina','Levante':'Levante','Fátima':'Fátima - Campiñuela','Viñuela-Rescatado':'La Viñuela','Sagunto':'Levante - Lepanto - Fátima (distrito)',
'Fuensantilla-Edisol':'Levante - Lepanto - Fátima (distrito)','Arcángel':'Fuensanta - Arcángel - Santuario','Santuario':'Fuensanta - Arcángel - Santuario',
'Polígono de la Fuensanta':'Fuensanta - Arcángel - Santuario','Cañero':'Fuensanta - Zona Arcángel (distrito)','Parque Fidiana':'Fuensanta - Zona Arcángel (distrito)',
'Sector Sur':'Sector sur - Santa Cruz','Polígono Guadalquivir':'Sector sur - Santa Cruz','Fray Albino':'Sector sur - Santa Cruz','Campo de la Verdad-Miraflores':'Campo de la Verdad',
'Alcolea':'Alcolea','Villarubia':'Villarrubia','El Higuerón':'El Higuerón'}
ERACIS={'Palmeras','Moreras','Sector Sur','Polígono Guadalquivir','Fray Albino'}
cl=lambda x:max(0,min(100,x))
def lin(v,best,worst): return cl(100*(worst-v)/(worst-best))
def compra(P,m2=75):
    precio=P*m2; itp=0.035 if precio<=150000 else 0.07
    return round(precio*(1+itp)+2000)
# Pesos configurables (la app puede cambiarlos y recalcular con los subíndices guardados)
W=json.load(open(f'{D}/pesos.json',encoding='utf-8'))
WP,WV,BON=W['principal'],W['vida_resto'],W['bonus_casa_max']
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
    apar=cl(30+0.4*(c['p1980_2005']+c['post2006'])+0.4*c['unifamiliar'])*(0.5 if a['distrito']=='Distrito Centro' else 1)
    vida=WV['ruido']*ruido+WV['servicios']*serv+WV['verde']*verde
    acceso=W['acceso']['andar_tendillas']*lin(a['andar_tendillas_min'],15,45)+W['acceso']['coche_ronda']*lin(a['coche_ronda_min'],5,15)
    sub=dict(construccion=constr,precio=precio,seguridad=seg,aparcamiento=apar,acceso=acceso,vida=vida)
    rs=RS.get(n,{})
    q10,q100,q500=(rs.get('inund_q10') or 0),(rs.get('inund_q100') or 0),(rs.get('inund_q500') or 0)
    r_inund=cl(2*q10+(q100-q10)+0.5*(q500-q100)); r_legal=cl(3*(rs.get('suelo_rustico') or 0))
    pen=PEN.get('inundable_max',0)*r_inund/100+PEN.get('suelo_rustico_max',0)*r_legal/100
    piso=sum(WP[k]*sub[k] for k in WP)-pen
    casa=piso+BON*c['unifamiliar']/100 if c['unifamiliar']>=10 else None
    rows.append(dict(nombre=n,tipo=a['tipo'],distrito=a['distrito'].replace('Distrito ',''),zona_idealista=z,eur_m2=P,coste_75m2=compra(P),
        nota_piso=round(piso,1),nota_casa=round(casa,1) if casa else None,
        **{k:round(v) for k,v in sub.items()},riesgo_inundable=round(r_inund),riesgo_suelo_rustico=round(r_legal),penalizacion=round(pen,1),inund_t100=q100,inund_t500=q500,suelo_rustico=rs.get('suelo_rustico'),ruido=round(ruido),servicios=round(serv),verde=round(verde),
        andar_min=a['andar_tendillas_min'],ronda_min=a['coche_ronda_min'],**{k:c[k] for k in ['anio_mediano','pre1940','p1940_59','p1960_79','p1980_2005','post2006','unifamiliar','viviendas']}))
rows.sort(key=lambda r:-r['nota_piso'])
for i,r in enumerate(rows,1): r['puesto_piso']=i
for i,r in enumerate(sorted([r for r in rows if r['nota_casa'] is not None],key=lambda r:-r['nota_casa']),1): r['puesto_casa']=i
json.dump(rows,open(f'{D}/ranking.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
import csv
keys=sorted({k for r in rows for k in r},key=lambda k:list(rows[0]).index(k) if k in rows[0] else 99)
with open(f'{D}/ranking.csv','w',newline='',encoding='utf-8-sig') as f:
    w=csv.DictWriter(f,fieldnames=keys,delimiter=';'); w.writeheader(); w.writerows(rows)
print(len(rows),'barrios en ranking')
