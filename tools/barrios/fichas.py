# Genera data/processed/barrios/fichas/<slug>.md (una ficha por barrio, datos generados) desde data/processed/barrios/ranking.json
import json, sys, re, unicodedata, os
D, OUT = sys.argv[1], sys.argv[2]
rows=json.load(open(f'{D}/ranking.json',encoding='utf-8'))
PW=json.load(open(f'{D}/pesos.json',encoding='utf-8'))
_S=sum(PW['principal'].values()) or 1
PC={k:f"{round(100*v/_S)} %" for k,v in PW['principal'].items()}  # peso efectivo (normalizado)
os.makedirs(OUT,exist_ok=True)
def slug(s): return re.sub(r'[^a-z0-9]+','-',unicodedata.normalize('NFKD',s).encode('ascii','ignore').decode().lower()).strip('-')
ERA=[('pre1940','< 1940',.5),('p1940_59','1940–1959',.4),('p1960_79','1960–1979',.45),('p1980_2005','1980–2005',.75),('post2006','≥ 2006',1)]
for r in rows:
    itp = '—' if not r['coste_75m2'] else ('3,5 % (≤150k)' if r['eur_m2']*75<=150000 else '7 % (>150k)')
    s=f"""---
title: {r['nombre']}
tipo: {r['tipo']}
distrito: {r['distrito'] or '—'}
puesto_piso: {r['puesto_piso']}
puesto_casa: {r.get('puesto_casa','null')}
nota_piso: {r['nota_piso']}
nota_casa: {r['nota_casa'] if r['nota_casa'] is not None else 'null'}
generado: {PW['fecha']}
pesos: v{PW['version']}
---

# {r['nombre']}

| Nota | Valor |
|---|---|
| **Piso** (0–100) | **{r['nota_piso']}** (puesto {r['puesto_piso']} de {len(rows)}) |
| **Casa** (0–115) | **{r['nota_casa'] if r['nota_casa'] is not None else 'n/a (< 10 % unifamiliar)'}** |

## Componentes

| Criterio | Peso | Nota | Datos |
|---|---|---|---|
| Construcción | {PC['construccion']} | {r['construccion']} | Año mediano {r['anio_mediano']} · {r['viviendas']} viviendas en muestra · {r['unifamiliar']} % unifamiliar |
| Precio | {PC['precio']} | {r['precio']} | {r['eur_m2']} €/m² · zona idealista: {r['zona_idealista']} |
| Seguridad | {PC['seguridad']} | {r['seguridad']} | {'Zona desfavorecida (mapa ERACIS)' if r['seguridad']<100 else 'No figura en el mapa de zonas desfavorecidas'} |
| Acceso | {PC['acceso']} | {r['acceso']} | {r['andar_min']} min andando a Tendillas · {r['via_min']} min en coche a la vía rápida más cercana ({r['via']}) |
| Resto de vida | {PC['vida']} | {r['vida']} | ruido {r['ruido']} · servicios {r['servicios']} · verde {r['verde']} |
| **Riesgo (resta)** | hasta −40 | **−{r['penalizacion']}** | Inundable (SNCZI): {r['inund_t100']} % viviendas en T100 · {r['inund_t500']} % en T500 → riesgo {r['riesgo_inundable']}/100 · Suelo rústico (Catastro): {r['suelo_rustico']} % → riesgo {r['riesgo_suelo_rustico']}/100 |

## Épocas de construcción (% de viviendas)

| Tramo | % | Factor |
|---|---|---|
""" + ''.join(f"| {lab} | {r[k]} | {f} |\n" for k,lab,f in ERA) + f"""
## Presupuesto (piso tipo 75 m²)

| Concepto | Valor |
|---|---|
| Precio estimado 75 m² | {f"{round(r['eur_m2']*75):,} €".replace(',','.') if r['eur_m2'] else '—'} |
| ITP aplicable | {itp} |
| Total con ITP + 2.000 € gastos | {f"{r['coste_75m2']:,} €".replace(',','.') if r['coste_75m2'] else '—'} |
| Margen para reforma hasta 220.000 € | {f"{220000-r['coste_75m2']:,} € (≈ {round((220000-r['coste_75m2'])/75)} €/m²)".replace(',','.') if r['coste_75m2'] else '—'} |

## Notas cualitativas

_(pendiente: validación del usuario, visita, Street View)_
"""
    open(f'{OUT}/{slug(r["nombre"])}.md','w',encoding='utf-8').write(s)
print(len(rows),'fichas')
