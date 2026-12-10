# Errores

Errores míos: qué pasó, la causa y qué hago ahora para no repetirlo. Entradas nuevas arriba. Sin culpas: el objetivo es que no vuelva a pasar.

| Fecha | Qué pasó | Causa | Ahora |
|---|---|---|---|
| 2026-12-10 | Tests de «¿Te la financian?» que fallaron a la primera (avalista de 55 años salía ámbar; 8.000 € no llegaban) | Escribí los datos del test sin repasar todas las reglas (edad del avalista al acabar, ITP sin fecha de nacimiento) | Calcular a mano el caso límite antes de fijar el dato del test |
| 2026-12-10 | «Usar estas cifras» salía desactivado sin decir por qué | No pensé en el caso «hoy no llega ningún nivel» | Todo botón desactivado dice el motivo al lado |
| 2026-12-10 | «Hoy no llegas» decía «la reforma y el colchón ya suman X», pero X incluía también 2.000 € de notaría y gestoría y los imprevistos | Texto escrito antes que el cálculo final, sin repasarlo | Los textos con cifras enseñan el desglose que de verdad suman |
| 2026-12-10 | Un error de lint por una clase CSS propia (`grafica`) | El lint de Tailwind no admite clases desconocidas | Variables CSS por `:style`, no clases inventadas |
