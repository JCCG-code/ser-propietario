# Caso de referencia — casa actual del usuario

> Source: brain/calidad/caso-referencia-casa-actual.md (base de conocimiento anterior, investigación de Claude con sus fuentes citadas dentro; último commit fe666d3 más cambios sin commit del 2026-12-10)
> Collected: 2026-12-10
> Published: 2026-12-02

---
title: Caso de referencia — casa actual del usuario
description: Patrón de calibración. "Algo parecido a esto no está mal."
privado: true
orden: 10
actualizado: 2026-12-02
---

# Caso de referencia — casa actual

> **Privado**: contiene la dirección del usuario. No publicar en la web.

## 1. Identificación (datos Catastro [F])

| Campo | Valor |
|---|---|
| Dirección | Plaza Vizconde de Miranda 2, 14002 Córdoba (Catastro: "CL VIZCONDE MIRANDA") |
| Ref. catastral parcela | 4444344UG4944S (falta la ref. de 20 caracteres de la vivienda concreta, en el recibo del IBI) |
| Año de construcción | **1987** |
| Tipología | Conjunto de **18 viviendas unifamiliares adosadas** de 2–3 plantas, con **sótano común de aparcamiento** (18 plazas) y trasteros; acceso por pasaje interior |
| Superficies | Parcela 1.500 m²; construido total 2.001 m²; viviendas 72–100 m² cada una |
| Cubiertas | Mayoritariamente **azoteas planas**, algún faldón de teja (ortofoto PNOA) |
| Protección | Dentro del Conjunto Histórico (PEPCH). No consta catalogación individual del nº 2; el Palacio de los Vizcondes de Miranda (s. XVIII, solo fachada) parece corresponder al nº 3 [inferencia] |
| Vecinos | nº1: 1965; nº3: 1975 (81 viviendas); nº4: 1980 |

## 2. Lo que dice el usuario (reforma)

- Reformada **entera** (según el usuario), aunque no sabe el detalle.
- **Cerramientos (ventanas, balcones) nuevos — aíslan bastante bien.**
- **Puertas nuevas, suelo nuevo.**
- **Patio**: paredes revestidas de **piedra** "para el frescor".
- **Paredes/muros: no se han tocado** (solo ventanas, balcones y similares).
- Desconocido: instalaciones, cubierta/azotea, aislamiento de fachada.

## 3. Evaluación por elemento

| Grupo | Elemento | Nota | Base |
|---|---|---|---|
| A | Cimentación | 🟢 | Sótano de hormigón armado (losa/zapatas + muros de contención), típico de 1987 [E] |
| A | Estructura vertical | 🟢 | Hormigón armado o muros de ladrillo, 1987, sin señales reportadas [E] |
| A | Forjados | 🟢 | Viguetas pretensadas de cemento Portland (post-EP-77, sin riesgo de aluminosis) [E] |
| B | Fachada / muros | 🟡 | Ladrillo con cámara, aislamiento escaso de la NBE-CT-79; no tocados en la reforma [E] |
| B | Aislamiento | 🟡 | Probablemente mínimo en muros; compensado en parte por ventanas nuevas |
| B | Cubierta | ❓ | Azotea de 1987: si no se ha reimpermeabilizado/aislado, 🟡 |
| B | Humedades | ❓ | No reportadas |
| C | Ventanas y vidrios | 🟢 | Nuevas, "aíslan bastante bien" (usuario) |
| C | Protección solar | ❓ | Desconocido |
| D | Electricidad | ❓→🟢 probable | "Reforma entera" suele incluirla; 1987 ya tenía toma de tierra y diferencial [E] |
| D | Fontanería | ❓→🟢 probable | 1987: cobre probable [E] |
| D | Saneamiento / bajantes | ❓ | 1987: PVC o **fibrocemento** posible [E] |
| E | Suelos, puertas | 🟢 | Nuevos (usuario) |
| E | Patio con piedra | 🟢 | Masa térmica + frescor; buena solución para Córdoba |

## 4. Veredicto de calibración

**🟢/🟡 "Bien construida, con envolvente mejorable"**: estructura sana y moderna (post-1977), carpinterías y acabados renovados, sótano y aparcamiento. Puntos débiles probables: aislamiento de muros y azotea (de origen, NBE-CT-79).

**Qué significa "algo parecido a esto no está mal"** — el listón mínimo para recomendar:

1. Estructura de hormigón armado o ladrillo de **después de 1977** (o anterior con estudio que la avale) → 🟢 en grupo A.
2. **Carpinterías nuevas** (RPT/PVC, doble vidrio) o presupuesto para cambiarlas.
3. Acabados en buen estado o reforma ≤ ~600 €/m².
4. Exterior propio (patio/terraza) y algo de sombra/frescor.
5. Envolvente de origen aceptable (🟡) si el resto es bueno.

Mejor que la referencia: envolvente con aislamiento (CTE 2006+), cubierta aislada, vivienda pasante bien orientada.

## 5. Pendiente de verificar (si el usuario quiere afinar)

- Ref. catastral de la vivienda (IBI) → m² exactos.
- Material de bajantes del conjunto (PVC vs fibrocemento).
- Fecha de última impermeabilización de las azoteas.
- Certificado energético, si existe.
