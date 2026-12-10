// Datos de Finanzas del usuario actual (privados: tabla perfil). Sin datos aún, los de partida.
export default defineEventHandler(async () => {
  const p = await perfilDe((await usuarioActual()).id)
  const datos = limpiaFinanzas(p?.finanzas ?? null)
  datos.titulares[0]!.nacimiento = p?.nacimiento ?? null // el del primer titular es el del perfil (Ajustes → Sobre ti)
  return datos
})
