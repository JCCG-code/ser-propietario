// Webs que la app sabe leer: cada una tiene su lector probado en extension/lectores/<id>.js.
// Cada usuario elige en Ajustes cuáles escanea su extensión. Añadir una web: /vivienda añade <url>.
export const WEBS = [
  { id: 'idealista', nombre: 'idealista', url: 'https://www.idealista.com' },
  { id: 'fotocasa', nombre: 'fotocasa', url: 'https://www.fotocasa.es' },
  { id: 'obranuevaencordoba', nombre: 'Obra nueva en Córdoba', url: 'https://obranuevaencordoba.es' }
] as const

export const NOMBRE_WEB: Record<string, string> = Object.fromEntries(WEBS.map(w => [w.id, w.nombre]))
