// Títulos y tipos legibles en español. fotocasa da el tipo en inglés («Flat», «House_Chalet») y el título como
// «<tipo> en <zona del portal>»; aquí se traducen al mostrarlos (lo guardado no se toca).
const TIPOS: Record<string, string> = {
  Flat: 'Piso',
  Apartment: 'Apartamento',
  Penthouse: 'Ático',
  Duplex: 'Dúplex',
  Loft: 'Loft',
  Studio: 'Estudio',
  GroundFloor: 'Bajo',
  GroundFloorWithGarden: 'Bajo con jardín',
  House_Chalet: 'Casa o chalet',
  House: 'Casa',
  Chalet: 'Chalet',
  SemidetachedHouse: 'Chalet pareado',
  TerracedHouse: 'Chalet adosado',
  DetachedHouse: 'Chalet independiente',
  CountryHouse: 'Casa de campo',
  RusticHouse: 'Casa rústica',
  Bungalow: 'Bungaló'
}

export const tipoLegible = (tipo: string | null | undefined) => (tipo ? TIPOS[tipo] ?? tipo.replace(/_/g, ' ') : null)

export function tituloLegible(a: { titulo: string | null, tipo: string | null, barrio: string | null }) {
  const t = a.titulo?.trim()
  if (!t) return [tipoLegible(a.tipo) ?? 'Vivienda', a.barrio].filter(Boolean).join(' en ')
  const m = t.match(/^([A-Za-z_]+) en (.+)$/)
  if (m && TIPOS[m[1]!]) return `${TIPOS[m[1]!]} en ${a.barrio ?? m[2]}`
  return t
}
