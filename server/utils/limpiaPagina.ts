// Quita datos personales de una página guardada como prueba de un lector (extension/lectores/__fixtures__).
// Se descargan con la sesión del usuario en Chrome, así que pueden llevar su email, nombre o teléfono
// (formularios de contacto, cabecera de usuario). Lo usa /api/dev/fixture al guardar.

// Sin empezar tras una barra invertida (un salto de línea escapado dentro de JSON) ni a mitad de palabra
const EMAIL = /(?<![\\\w.+-])[\w.+-]+@[\w-]+(?:\.[\w-]+)+/g

export function limpiaPagina(html: string) {
  return html
    // value="…" de campos de contacto (nombre, email, teléfono)
    .replace(/(<input\b[^>]*\bname="[^"]*(?:name|nombre|mail|phone|tel|movil)[^"]*"[^>]*\bvalue=")[^"]*(")/gi, '$1$2')
    .replace(/(<input\b[^>]*\bvalue=")[^"]*("[^>]*\bname="[^"]*(?:name|nombre|mail|phone|tel|movil)[^"]*")/gi, '$1$2')
    // atributos con el nombre del usuario (p. ej. <html username="…"> en idealista)
    .replace(/(\s(?:data-)?user-?name=")[^"]*(")/gi, '$1$2')
    // datos del usuario en JSON o JavaScript embebido (clave con o sin comillas)
    .replace(/(\b(?:userName|user_name|firstName|lastName|fullName|email|userEmail|phone|phoneNumber)"?\s*:\s*)(["'])(?:(?!\2)[^\\]|\\.)*\2/gi, '$1$2$2')
    // cualquier dirección de email que quede (las de la propia web no importan para los tests)
    .replace(EMAIL, 'usuario@ejemplo.invalid')
    // claves de API de Google de la propia web (mapas): no son nuestras, pero el escáner de secretos de GitHub avisa
    .replace(/AIza[\w-]{35}/g, 'AIza_CLAVE_TACHADA')
}
