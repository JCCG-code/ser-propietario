// Ajustes → «Enviar correo de prueba»: comprueba que el envío (SMTP en .env) y la dirección funcionan.
export default defineEventHandler(async () => {
  const u = await usuarioActual()
  if (!u.correo) throw createError({ statusCode: 400, statusMessage: 'Pon primero tu correo' })
  if (!correoConfigurado()) throw createError({ statusCode: 400, statusMessage: 'Falta configurar el envío: SMTP_USER y SMTP_PASS en el fichero .env' })
  try {
    await enviaCorreo(u.correo, 'Ser propietario: correo de prueba', '<p>Funciona. Aquí llegará el resumen del escaneo diario cuando haya novedades.</p>', 'Funciona. Aquí llegará el resumen del escaneo diario cuando haya novedades.')
  } catch (e) {
    throw createError({ statusCode: 502, statusMessage: `No se pudo enviar: ${(e as Error).message}` })
  }
  return { ok: true }
})
