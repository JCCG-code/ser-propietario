// Ajustes del usuario actual: presupuesto, tope de reforma, webs, filtros de escaneo y pesos del motor.
export default defineEventHandler(async () => {
  const aj = await ajustesDeUsuario(await usuarioActual())
  return { ...aj, pesos: aj.pesos ?? pesosDeSerie(), pesosPersonalizados: aj.pesos != null, pesosDeSerie: pesosDeSerie() }
})
