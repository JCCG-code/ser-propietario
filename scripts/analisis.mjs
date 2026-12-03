// Guarda un análisis a fondo (/vivienda analiza) en la base de datos, para el usuario actual.
// Uso: node scripts/analisis.mjs <fichero.json>   (formato en .claude/skills/vivienda/SKILL.md §1)
import { readFileSync } from 'node:fs'
import postgres from 'postgres'

const URL = process.env.DATABASE_URL ?? 'postgres://ser:ser@127.0.0.1:5433/ser_propietario'
const f = process.argv[2]
if (!f) {
  console.error('Uso: node scripts/analisis.mjs <fichero.json>')
  process.exit(1)
}
const datos = JSON.parse(readFileSync(f, 'utf-8'))
if (!datos.clave || !datos.veredicto) {
  console.error('Al análisis le falta «clave» o «veredicto»')
  process.exit(1)
}
const sql = postgres(URL, { max: 1, onnotice: () => {} })
try {
  const [u] = await sql`select id from usuario order by id limit 1`
  const [a] = await sql`select clave from anuncio where clave = ${datos.clave}`
  if (!a) throw new Error(`No existe el anuncio ${datos.clave}`)
  await sql`insert into analisis (usuario_id, anuncio_clave, fecha, datos) values (${u.id}, ${datos.clave}, now(), ${sql.json(datos)})
    on conflict (usuario_id, anuncio_clave) do update set fecha = now(), datos = excluded.datos`
  console.log(`✔ Análisis de ${datos.clave} guardado`)
} catch (e) {
  console.error(`✖ ${e.message}`)
  process.exitCode = 1
} finally {
  await sql.end()
}
