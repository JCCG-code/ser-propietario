// Guarda los datos de Finanzas del usuario actual (privados: tabla perfil, fuera del volcado de Git).
export default defineEventHandler(async (event) => {
  const u = await usuarioActual()
  const datos = limpiaFinanzas(await readBody(event))
  // La fecha de nacimiento del primer titular vive en perfil.nacimiento (la usa también el impuesto de cada vivienda)
  const nacimiento = datos.titulares[0]!.nacimiento
  datos.titulares[0]!.nacimiento = null
  await guardaPerfil(u.id, { finanzas: datos, nacimiento })
  return { ok: true }
})
