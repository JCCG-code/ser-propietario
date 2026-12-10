# Criterio de evaluación

> Source: brain/calidad/criterio-evaluacion.md (base de conocimiento anterior, investigación de Claude con sus fuentes citadas dentro; último commit fe666d3 más cambios sin commit del 2026-12-10)
> Collected: 2026-12-10
> Published: 2026-12-09

---
title: Criterio de evaluación
description: Regla para emitir el veredicto sobre una vivienda existente, una reforma o una obra nueva.
orden: 1
actualizado: 2026-12-09
---

# Criterio de evaluación

## 1. Sistema de notas por elemento

| Nota | Significado | Consecuencia |
|---|---|---|
| 🟢 | Material/solución buena, durable, adecuada al clima de Córdoba | Suma a favor |
| 🟡 | Aceptable o reformable dentro de presupuesto | Se suma su coste de reforma |
| 🔴 | Alarma: riesgo estructural, sanitario o coste desproporcionado | Ver descartes |
| ❓ | Desconocido / no visible | Preguntar o tratar como 🟡 con coste de peor caso |

## 2. Elementos evaluados (y su peso)

| Grupo | Elementos | Peso | Por qué |
|---|---|---|---|
| **A. Estructura** | Cimentación, estructura vertical, forjados | Crítico | No se reforma razonablemente; un 🔴 aquí es descarte |
| **B. Envolvente** | Fachada/muros, aislamiento, cubierta, humedades | Alto | Confort en verano de Córdoba; caro de corregir (afecta a comunidad en pisos) |
| **C. Carpinterías** | Ventanas, vidrios, persianas, protección solar | Medio | Reformable por vivienda, coste acotado |
| **D. Instalaciones** | Electricidad, fontanería, saneamiento, clima | Medio | Reformable; ojo a las comunes (bajantes, montantes) |
| **E. Acabados** | Suelos, tabiques, puertas, revestimientos | Bajo | Estéticos / reemplazables |

## 3. Descartes automáticos (cualquiera → 🔴 vivienda)

1. **🔴 en grupo A** sin diagnóstico técnico favorable (aluminosis activa, corrosión de armaduras con desprendimientos, flechas/grietas estructurales activas, vigas de madera atacadas, asientos de cimentación).
2. **Coste de reforma necesaria > 1.200 €/m² útiles** (suma de partidas 🟡/❓ de `07-costes-reforma.md`), **o coste total (compra + impuestos + gastos + reforma) > 240.000 €**.
3. **Humedad estructural no resuelta**: capilaridad severa en muros de tierra/tapial con revestimientos de cemento, o filtraciones de cubierta comunitaria sin acuerdo de reparación.
4. **Derramas comunitarias grandes previstas** (fachada, cubierta, estructura) que el comprador no pueda o quiera asumir — en pisos, el estado del edificio cuenta tanto como el de la vivienda.
5. **Elementos con amianto** de gran superficie no retirados (cubiertas de fibrocemento, depósitos), salvo que se presupueste la retirada dentro del tope.
6. **No hipotecable**: ampliaciones/plantas no legalizadas (realidad ≠ Catastro/Registro), sin licencia de ocupación/primera ocupación, cargas registrales anómalas, o vivienda en suelo rústico no regularizada (sin declaración AFO ni suelo urbano). Requisito del usuario: toda vivienda debe poder financiarse con hipoteca.

## 4. Veredicto final

Tras pasar los descartes:

| Veredicto | Condición |
|---|---|
| **🟢 Bien construida** | Grupos A y B en 🟢; como mucho 2 elementos 🟡 en C/D/E |
| **🟡 Reformable — reformar sobre esta estructura es lo correcto** | Grupo A 🟢; B en 🟢/🟡; suma de reformas ≤ 1.200 €/m² (ideal ≤ 600 €/m² para mantener margen) |
| **🔴 A evitar** | Algún descarte, o grupo B mayoritariamente 🔴, o >4 elementos ❓ sin forma de aclararlos |

Matiz de margen: el tope de 1.200 €/m² es el **techo absoluto** ("reforma top"). Una vivienda que solo cuadra rozando el tope tiene poco margen ante imprevistos (habituales en reforma: 10–20 % [E]). Preferir viviendas cuya reforma necesaria quede por debajo de ~800 €/m² [E].

## 5. Procedimiento (para analizar un anuncio / visita)

1. **Datos de partida**: año de construcción (Catastro), tipología, m², planta, orientación, si está en el Conjunto Histórico.
2. **Pistas por época** (tabla abajo) → qué buscar con prioridad.
3. **Evaluar cada elemento** con las fichas 01–05 → nota 🟢🟡🔴❓.
4. **Sumar costes** de 🟡/❓ con `07-costes-reforma.md`. Si no hay nada 🟡/❓ (calidades aseguradas), no hay reforma y este paso no aplica.
4b. **Margen de reforma por presupuesto** (solo si hace falta reforma): `margen = 220.000 − (precio + impuestos + gastos)`. Impuestos: ITP 6 % si ≤ 150k (3,5 % si el comprador tiene < 35 años, caso del usuario), si no 7 %; obra nueva IVA 10 % + AJD (`06-obra-nueva.md` §4; detalle en `brain/finanzas/02-impuestos-compra.md`). Gastos ≈ 2.000 € [E]. El tope efectivo de reforma es el **menor** entre 1.200 €/m² y `margen / m²`. Estirar hasta **240.000 €** solo si la vivienda es excepcional (~5 % de los casos); > 240k → descartar.
5. **Aplicar descartes** y emitir veredicto con justificación por elemento.
6. **Comparar con `caso-referencia-casa-actual.md`**: ¿mejor, igual o peor que la referencia?

## 6. Pistas por época (solo orientativas)

La época no puntúa; sirve para saber dónde mirar primero.

| Periodo | Qué es probable encontrar | Qué vigilar primero |
|---|---|---|
| < 1940 | Muros de carga de tapial, mampostería o ladrillo macizo con cal; forjados de madera (rollizos/vigas + cañizo o tablazón); cubierta de teja árabe | Humedad por capilaridad, madera (pudrición, termita, carcoma), revocos de cemento sobre muros de tierra, plomo en fontanería |
| 1940–1960 | Ladrillo macizo, primeras viguetas de hormigón, forjados mixtos; calidad muy variable (autarquía) | Escasez de cemento → hormigones pobres; plomo; sin aislamiento |
| 1950–1977 | Viguetas pretensadas prefabricadas, algunas con **cemento aluminoso** (prohibido en viguetas en 1977, EP-77) [F]; hormigón armado con recubrimientos escasos | **Aluminosis**, carbonatación y corrosión de armaduras; fibrocemento; plomo/galvanizado; electricidad sin toma de tierra |
| 1979–2006 | NBE-CT-79: algo de aislamiento (escaso), ladrillo con cámara; hormigón armado; viguetas pretensadas | Aislamiento insuficiente, carpinterías de aluminio sin RPT, vidrio simple; fibrocemento en bajantes hasta 2002 (prohibición del amianto) [F] |
| 2006–2019 | CTE: aislamiento obligatorio, mejores carpinterías | Ejecución (puentes térmicos, aislamientos mal colocados), boom 2003–2008 con calidades justas |
| 2020+ | CTE DB-HE 2019 (edificios de consumo casi nulo) | Cumplimiento real vs memoria de calidades; "o similar" |

## 7. Lecciones de la prueba con anuncios reales (2026-12-02)

| Lección | Consecuencia |
|---|---|
| El propio anuncio puede declarar «no hipotecable» (rústica, proindiviso, pendiente de inscripción) | Leer el texto completo antes de evaluar materiales: el descarte 6 se aplica primero |
| Edificios 1950–77 casi siempre quedan con grupo A en ❓ (aluminosis) | Pedir ITE/IEE del edificio antes de visitar; sin ella, el veredicto es «condicionado» |
| «Estructura y cubierta bien conservadas» lo dice el vendedor | Tratarlo como ❓ hasta que lo vea un técnico propio |
| El ITP salta en 150.000 € (de 3,5 % a 7 % para menores de 35; de 6 % a 7 % para el resto): a menores de 35 una casa a 149.900 € les ahorra ~5.000 € frente a una a 151.000 € | Fijarse en precios justo por encima de 150k: puede compensar negociar por debajo |
| La cochera ofrecida aparte en el centro histórico cuesta ~35.000 € + ITP | En el casco, sumarla al coste total si se quiere cochera |
| Memorias de obra nueva con «o similar», «Climalit o similar», solo preinstalación de A/A | Pedir U y factor solar de ventanas y contar 2–5k de climatización |
| Los m² de la ficha de idealista no siempre cuadran con el texto (idealista:113009333: ficha 100 m², texto «dos plantas de 97 m²») | Confirmar los m² en el Catastro; para el tope por m² usar los útiles de la vivienda, sin contar la cochera |
| «No están incluidos los honorarios de la Agencia» en el texto (2026-12-03) | Preguntar si los paga el comprador; en ese caso sumar ~3 % + IVA al coste total |
| Anuncio «para derribar» / «oportunidad de inversión» (idealista:108028426, 2026-12-03) | Grupo A 🔴 por declaración del vendedor. Comparar reformar (800–1.200 €/m²) con derribar y construir (1.300–1.800 €/m², `07-costes-reforma.md`): con el precio de un solar en ciudad, casi nunca cabe en 240k |
| Las coordenadas de idealista son aproximadas (en la consulta al Catastro salen parcelas de varias calles a < 25 m) | No dar por buena una ref. catastral sacada solo de las coordenadas: pedir la dirección |
| fotocasa solo da la antigüedad en tramos («50 a 70 años») y la ubicación aproximada (fotocasa:176616053, Cañero) | Consultar en el Catastro (Consulta_DNPRC) las parcelas de alrededor: en barriadas homogéneas dan el año y los m² típicos (Cañero: 1953, ~150 m² construidos) [F, Catastro]. Si no cuadran con los m² del anuncio, preguntar |
| «Plaza de garaje y trastero **en alquiler**, con posibilidad de subrogar» (fotocasa:191232734) | No es cochera propia: no cumple un filtro de cochera. Sumar el alquiler mensual o el precio de compra (~35k en el casco) |
| El mismo piso lo anuncian varias agencias (fotocasa:191232734, 11 anuncios) con condiciones distintas | Elegir la agencia que diga por escrito que no cobra al comprador |
| Con calle y número, `Consulta_DNPLOC` del Catastro da todas las unidades del edificio (año, uso, m²) [F, Catastro] | Sirve para el año real y para identificar el piso; fotocasa solo da la antigüedad en tramos |
| Casas de 1990–2005 «para entrar a vivir» con certificado G y sin calefacción | Estructura 🟢, pero contar ventanas + climatización + azotea (~20–40k) como reforma necesaria |
| La letra pequeña del plano de obra nueva dice «precomercialización» y «licencia de obras en fase de tramitación» (Edificio Conecta, 2026-12-04) | Es una **plantilla del estudio** (Castelló Arquitectos): sale igual en Alameda de Azahara, cuya web dice «concedida licencia de obras». No basta como prueba: buscar la licencia en la web o el dossier y pedir número y fecha. En cooperativa sin licencia, lo pagado puede quedar sin aval → jurídico 🔴 hasta tenerla |
| «Casi 90 m² útiles» en el texto y 77–80 m² **construidos** en el Catastro para los pisos de esa planta (fotocasa:190117467, Av. Jesús Rescatado 24, 2026-12-04) [F, Catastro] | Los m² del texto de la agencia pueden estar inflados: mandan los del Catastro. Para el modelo 3D aproximado, escalar con los m² que cuadren con el Catastro |
| Anuncio con calle pero sin número (fotocasa:191504293, Cuesta de la Pólvora, 2026-12-04) | `Consulta_RCCOOR_Distancia` con las coordenadas del anuncio da las parcelas a < 25 m; filtrar las de esa calle y con `Consulta_DNPRC` por parcela sacar año y m² de la planta del anuncio. Si todos los candidatos caen en la misma época, el año ya sirve para el grupo A [F, Catastro] |
| `Consulta_DNPLOC` con planta −1 devuelve las plazas del sótano del edificio (Jesús Rescatado 24: unas 80, uso aparcamiento) [F, Catastro] | Si el anuncio no trae cochera, mirar si el edificio tiene garaje propio y preguntar por plazas en venta antes de descartarlo |
| fotocasa en obra nueva: certificado «G» con 999 kWh/m² y la casilla «Interior» (Alameda de Azahara, 2026-12-04) | Son valores de relleno del portal, no datos: pedir la calificación de proyecto y mirar en el plano hacia dónde da la vivienda |
| En obranuevaencordoba, los m² de la tabla son construidos **con zonas comunes** (Conecta 2º C: 79 m² anunciados = 68,5 construidos de la vivienda = 60 útiles) [F, plano] | Para el tope por m² y para comparar tamaños, usar los útiles del plano |
| La lista «Características» de obranuevaencordoba es una plantilla (marca «playa», «golf», «chimenea» en Córdoba capital) | No usarla como dato: solo cuentan la memoria de calidades y el plano |
| Memorias de una página sin estructura, fachada, cubierta ni ventanas | Buscar antes el **dossier comercial** de la promoción: en Conecta traía estructura, fachada, cubierta, ventanas e instalaciones [F, dossier]. Si tampoco, grupos A–C en ❓ y pedir la memoria del proyecto |
| En una parcela con varias viviendas, `Consulta_DNPRC` con la referencia de 14 caracteres solo da la lista de unidades (sin año ni m²) (Costanillas 34 y Rosalas 5, San Lorenzo, 2026-12-04) [F, Catastro] | Volver a consultar cada unidad con su referencia de 20 caracteres (`pc1`+`pc2`+`car`+`cc1`+`cc2`). Un conjunto con plazas en la planta −1 y viviendas en la planta 00 de 83–114 m² es un conjunto de adosadas con sótano común (como el de la referencia) |
| «Casa dentro de urbanización» en el casco (fotocasa:188994433, San Lorenzo) [F, Catastro] | Suele ser un conjunto cerrado de los años 90 con patio y garaje comunes: estructura 🟢. Preguntar por los gastos de comunidad y si la plaza y el trastero van en la misma escritura |
| «Totalmente exterior y con terraza privada» en el texto, pero ninguna de las 20 fotos ni el tour 3D la enseñan; solo un lavadero cerrado (fotocasa:191493204, 2026-12-04) | El exterior obligatorio queda en ❓: pedir foto y m² de la terraza antes de visitar. Un lavadero o una galería cerrados no cuentan |
| «Plaza de garaje opcional: 25.000 €» (Huerta de la Reina, fotocasa:191493204) | Si el usuario exige cochera, sumar la plaza + su ITP al coste total: puede sacar del presupuesto un piso que sin ella cabe de sobra |
| Edificio de **1978** en el Catastro (Joaquín Sama Naharro 17) [F, Catastro] | La EP-77 prohibió el aluminoso en 1977, pero una obra terminada en 1978–79 pudo tener la licencia y las viguetas de antes: forjados ❓ y pedir estudio de aluminosis o IEE, como en 1950–77 |
| idealista lista como «obra nueva» de 1–2 dormitorios desde 170.000 € «El Portalón del Brillante», que son **35 apartamentos turísticos** (Reymore, 2026-12-04) [F, idealista 107232868] | Leer la descripción antes de contar una promoción: un apartamento turístico no es vivienda (otro uso urbanístico, peor hipoteca) → descarte para vivir en él |
| idealista y las promotoras casi nunca publican la fecha de entrega (solo 2 de 18 promociones en Córdoba, 2026-12-04) | Pedirla siempre por escrito junto con la licencia, y que vaya en el contrato con penalización por retraso |
| Dossier y memoria de la misma promoción se contradicen (Conecta: suelo laminado AC4 frente a gres porcelánico; «bomba de calor» frente a «preinstalación de A/A») | Anotarlo como pregunta y contar el peor caso en costes; lo que vale es lo que diga el contrato |
| En una pedanía, el punto de fotocasa (ubicación aproximada) cae en una parcela **rústica** (polígono 68, parcela 134) a 300–400 m de la barriada de El Ángel (Alcolea), cuyas parcelas son urbanas con casas de 1960–1978 (fotocasa:190020532, 2026-12-09) [F, Catastro] | No dar por hecho que es suelo rústico (descarte 6) solo por el punto del anuncio: buscar con `Consulta_RCCOOR_Distancia` alrededor el núcleo urbano más cercano y pedir la dirección |
| Casa de barriada con un dormitorio grande arriba, de techo inclinado y con escalera exterior desde el patio (fotocasa:190020532) | Probable **ampliación**: antes de visitar, pedir la nota simple o los m² del Catastro (si no está declarada, peligra la hipoteca: descarte 6) y una foto del tejado, que en estas ampliaciones suele ser chapa, panel sándwich o fibrocemento |
| Honorarios de la agencia con un mínimo fijo: 2 % + IVA, con un mínimo de 3.500 € + IVA (Corduba Inmobiliaria, fotocasa:190020532) | En una vivienda barata pesa más: 4.235 € sobre 98.500 € (4,3 %). Sumarlo al coste total |
| fotocasa anuncia en «Villarrubia, Córdoba Capital» una casa de **Cuevas Bajas**, que es del término de **Almodóvar del Río** (fotocasa:189647451, 2026-12-09) [F, Catastro: «DS Cuevas Bajas … Almodóvar del Río»]. Los demás portales la ponen en Almodóvar | En las pedanías del borde (Villarrubia, Alcolea), si el texto nombra un paraje, buscarlo en el Catastro antes de analizar: fuera de Córdoba capital, el motor de barrios no se aplica |
| En la misma parcelación de sierra (Cuevas Bajas), la misma agencia (Parcesur) anuncia unas casas como «HIPOTECABLE» y otras como «NO HIPOTECABLE»; el Catastro mezcla parcelas urbanas y rústicas (polígono 6) [F, Catastro] | Se decide parcela a parcela: pedir la nota simple (obra nueva inscrita, licencia o AFO) y descartar el proindiviso. Contar también el agua comunitaria, la fosa séptica y la cuota de la parcelación |
| La «superficie útil» de la ficha de la agencia (156,99 m² sobre 160 construidos) incluye el garaje de la planta baja (fotocasa:189647451) | Para el mínimo de m² y el tope de reforma por m², contar solo la vivienda |
| Portal de Hipoges (servicer de bancos y fondos; realestate.hipoges.com), Córdoba capital, 2026-12-09: 45 viviendas, todas de banco (REO). 36 sin acceso al interior, 33 alquiladas, 12 sin posesión y 6 ocupadas; 35 dicen «No apta para compradores que requieran financiación hipotecaria» y que la desocupación corre a cargo del comprador. Solo 6 se pueden visitar, todas de 42–67 m² [F, Hipoges] | En portales de bancos y servicers, leer la primera línea del texto antes que nada: «sin posesión», «alquilado» o «no apta para financiación» = descarte 6 (sin hipoteca) y, además, no se puede ver el estado. Lo bueno: dan calle, año de construcción y no cobran comisión al comprador |
| Otras webs de bancos, Córdoba capital, 2026-12-09 [F, cada web]: **Altamira** 8 viviendas (3 «cesión de remate»; 2 «condiciones especiales» = adjudicada en juicio, sin posesión y sin suministros; la casa de Chancillarejo 38 ya sale en fotocasa). **Aliseda** 2 («Sin posesión» y «Alquilado hasta 03/2028»). **Servihabitat** 7, algunas con «Llaves no disponibles»; pone Alcolea aparte («Barriada del Ángel»). **Sareb** no vende en su web: 103 viviendas en Córdoba en su balance, vendidas a través de Aliseda-Anticipa, Hipoges, Servihabitat, Serviland y Aelca, y parte traspasadas en 2025 a la empresa pública CASA47 | Etiquetas que equivalen a «sin hipoteca» o «sin poder visitar»: cesión de remate, condiciones especiales, sin posesión, alquilado hasta…, llaves no disponibles. Tras quitarlas, ninguna de estas webs tenía una vivienda con exterior y cochera |
