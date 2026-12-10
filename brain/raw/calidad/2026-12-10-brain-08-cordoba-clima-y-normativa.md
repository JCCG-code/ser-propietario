# Córdoba — clima, normativa y riesgos locales

> Source: brain/calidad/08-cordoba-clima-y-normativa.md (base de conocimiento anterior, investigación de Claude con sus fuentes citadas dentro; último commit fe666d3 más cambios sin commit del 2026-12-10)
> Collected: 2026-12-10
> Published: 2026-12-02

---
title: Córdoba — clima, normativa y riesgos locales
description: Factores específicos de Córdoba capital que cambian qué es un buen material.
orden: 9
actualizado: 2026-12-02
---

# Córdoba capital — clima, normativa y riesgos locales

## 1. Clima → qué materiales importan

- Zona climática CTE: **B4** [E: Córdoba capital, altitud ~120 m; zona de invierno B, verano 4 = la más severa]. Verificar en Anejo B del DB-HE.
- Implicaciones de diseño (orden de prioridad):
  1. **Protección solar** exterior (persianas, toldos, celosías, aleros, patios sombreados).
  2. **Cubierta** bien aislada y, si es posible, ventilada: es la superficie más castigada. **Último piso / casa con azotea sin aislar = horno**.
  3. **Inercia térmica**: muros gruesos (tapial, ladrillo macizo, piedra) amortiguan el pico de calor. Por eso la casa patio tradicional funciona.
  4. **Ventilación cruzada nocturna** (fachadas opuestas, patio): la vivienda pasante es muy valiosa.
  5. Aislamiento de fachada (útil, pero menos determinante que 1–4 en este clima).
- Orientación: en verano, el **oeste** es la peor (sol bajo de tarde, difícil de proteger); sur protegible con aleros; norte fresca. Valorar orientación como parte de la "calidad".
- Patios con piedra/agua/vegetación: refrescan por evaporación y sombra → 🟢.

## 2. Casco histórico (PEPCH)

- Gran parte del centro está dentro del **Conjunto Histórico**, regulado por el Plan Especial de Protección (PEPCH). Las obras en fachadas, cubiertas, huecos, unidades exteriores de A/A, etc., están restringidas [E].
- Hay un nuevo **Catálogo de Bienes Protegidos** con aprobación inicial (información pública, BOP Córdoba, 6‑11‑2024) [F].
- Consecuencias para la evaluación: reformas más caras y lentas (licencia, proyecto, materiales tradicionales obligatorios); no siempre se pueden cambiar ventanas por cualquier modelo ni poner SATE. Consultar a la **Gerencia Municipal de Urbanismo (GMU)** la cédula urbanística por referencia catastral.

## 3. Riesgos locales

| Riesgo | Situación conocida | Qué hacer |
|---|---|---|
| **Termitas** | No he encontrado datos públicos específicos de Córdoba capital [F: búsqueda sin resultados]. En general, los ataques en edificios antiguos suelen descubrirse durante obras [F] | En cualquier casa con madera estructural: inspección específica antes de comprar |
| **Radón** | El CSN tiene mapa de potencial de radón por municipio (actualizado 2025) [F]; no verificado el valor para Córdoba capital. Zonas graníticas de la provincia (Sierra Norte) son las que suelen tener potencial alto [E] | Consultar el mapa CSN; relevante solo en planta baja/sótano |
| **Amianto** | Ayuntamientos obligados a censo de elementos con amianto (Ley 7/2022) [F]; nuevo RD 847/2026 prioriza la retirada [F] | Preguntar a comunidad / revisar bajantes, cubiertas, depósitos |
| **Aluminosis** | Problema mayor en zonas costeras o cálidas/húmedas [F]; Córdoba es cálida pero seca [E] | Edificios 1950–1977 con viguetas: pedir estudio |
| **Arcillas expansivas** | Zonas de vega/terrazas del Guadalquivir con arcillas [E, a verificar con mapa geotécnico IGME] | Fijarse en grietas por asiento en casas sin sótano |
| **Inundabilidad** | Riberas del Guadalquivir [E] | Consultar el Sistema Nacional de Cartografía de Zonas Inundables (SNCZI) al acotar barrio |

## 4. Documentos a consultar por vivienda (fuentes públicas)

- **Catastro** (año, superficie, uso, unidades): servicios web públicos OVC/INSPIRE consultables automáticamente [F].
- **ITE/IEE** del edificio (inspección técnica / informe de evaluación) → pedir a la comunidad o al vendedor.
- **Certificado de eficiencia energética** (obligatorio en venta).
- **Actas de la comunidad** de los últimos años: derramas, problemas de estructura, cubierta, bajantes.
- **GMU Córdoba**: protección, licencias, expedientes.

## 5. Accesibilidad en obra nueva

- **CTE DB-SUA 9, apartado 1.1.2**: un edificio de uso residencial vivienda en el que haya que salvar **más de dos plantas** desde una entrada accesible hasta alguna vivienda debe tener **ascensor accesible** [F, CTE DB-SUA, de memoria: contrastar con el texto vigente].
- Consecuencia en la app (`esAccesible`, `shared/utils/valora.ts`): un piso de obra nueva sin dato de ascensor cuenta como accesible; si la web dice «sin ascensor», manda la web. En edificios nuevos de solo bajo + 2 plantas el ascensor no es obligatorio: preguntarlo [E].
