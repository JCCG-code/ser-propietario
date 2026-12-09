// Base de datos local (Docker + PostgreSQL). Uso: node scripts/db.mjs <up|stop|migrate|dump|restore>
//   up       comprueba Docker Engine, arranca el contenedor, espera a que acepte conexiones, aplica migraciones y crea el usuario inicial
//   stop     para el contenedor (los datos se quedan en el volumen)
//   migrate  aplica las migraciones de server/db/migrations
//   dump     vuelca la base de datos a data/viviendas/db.sql (texto, va a git) sin los datos de las tablas privadas,
//            que van a data/privado/privado.sql (fuera de git)
//   restore  carga data/viviendas/db.sql en una base de datos vacía (y la copia privada, si existe)
import { execFileSync, spawnSync } from 'node:child_process'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import postgres from 'postgres'
import { drizzle } from 'drizzle-orm/postgres-js'
import { migrate } from 'drizzle-orm/postgres-js/migrator'

const URL = process.env.DATABASE_URL ?? 'postgres://ser:ser@127.0.0.1:5433/ser_propietario'
const DUMP = 'data/viviendas/db.sql'
// Tablas con datos personales (ver server/db/schema.ts): su contenido NO va al volcado de Git, sino a una copia privada
const TABLAS_PRIVADAS = ['perfil']
const DUMP_PRIVADO = 'data/privado/privado.sql'

function falla(msg) {
  console.error(`\n✖ ${msg}\n`)
  process.exit(1)
}

function docker(args, opciones = {}) {
  return spawnSync('docker', args, { encoding: 'utf-8', ...opciones })
}

function compruebaDocker() {
  const r = docker(['info', '--format', '{{.ServerVersion}}'])
  if (r.error || r.status !== 0) {
    falla('Docker Engine no está en marcha: abre Docker Desktop y vuelve a lanzar `pnpm dev`.')
  }
}

async function migra() {
  const sql = postgres(URL, { max: 1, onnotice: () => {} })
  try {
    await migrate(drizzle(sql), { migrationsFolder: 'server/db/migrations' })
    // Usuario inicial (aún no hay inicio de sesión). Sus valores son SU configuración, editable en Ajustes.
    const [{ n }] = await sql`select count(*)::int as n from usuario`
    if (n === 0) {
      const filtros = {
        precio_max_portal: 225000, hab_min: 2, tipo: 'ambos', m2_min: 0, banos_min: 1,
        exterior: false, ascensor_o_bajo: false, garaje: false, excluir_reformar: false
      }
      await sql`insert into usuario (nombre, presupuesto_ideal, presupuesto_objetivo, presupuesto_maximo, reforma_tope_m2, webs, filtros)
        values ('Yo', 200000, 220000, 240000, 1200, ${['idealista', 'fotocasa', 'obranuevaencordoba']}, ${JSON.stringify(filtros)}::jsonb)` // drizzle() desactiva el serializador JSON de postgres.js
      console.log('✔ Usuario inicial creado')
    }
  } finally {
    await sql.end()
  }
}

const orden = process.argv[2]
if (orden === 'up') {
  compruebaDocker()
  const r = docker(['compose', 'up', '-d', '--wait'], { stdio: 'inherit' })
  if (r.status !== 0) falla('No se pudo arrancar PostgreSQL (docker compose up). Mira el mensaje de arriba.')
  await migra()
  console.log('✔ PostgreSQL listo en 127.0.0.1:5433')
} else if (orden === 'stop') {
  compruebaDocker()
  docker(['compose', 'stop'], { stdio: 'inherit' })
} else if (orden === 'migrate') {
  await migra()
  console.log('✔ Migraciones aplicadas')
} else if (orden === 'dump') {
  compruebaDocker()
  const pgDump = args => execFileSync('docker', ['compose', 'exec', '-T', 'db', 'pg_dump', '-U', 'ser', '--no-owner', '--no-privileges', ...args, 'ser_propietario'], { encoding: 'utf-8', maxBuffer: 512 * 1024 * 1024 })
  const limpia = out => out.replace(/^\\restrict .*$|^\\unrestrict .*$/gm, '')
  // Las tablas privadas van con su estructura pero sin datos: el volcado se sube a Git
  const out = pgDump(TABLAS_PRIVADAS.map(t => `--exclude-table-data=${t}`))
  mkdirSync('data/viviendas', { recursive: true })
  writeFileSync(DUMP, limpia(out), 'utf-8')
  console.log(`✔ Volcado en ${DUMP} (sin los datos de: ${TABLAS_PRIVADAS.join(', ')})`)
  // Sus datos, en una copia privada fuera de Git
  mkdirSync('data/privado', { recursive: true })
  writeFileSync(DUMP_PRIVADO, limpia(pgDump(['--data-only', ...TABLAS_PRIVADAS.map(t => `--table=${t}`)])), 'utf-8')
  console.log(`✔ Copia privada en ${DUMP_PRIVADO} (fuera de Git)`)
} else if (orden === 'restore') {
  compruebaDocker()
  if (!existsSync(DUMP)) falla(`No existe ${DUMP}`)
  const psql = sqlTexto => docker(['compose', 'exec', '-T', 'db', 'psql', '-U', 'ser', '-d', 'ser_propietario', '-v', 'ON_ERROR_STOP=1'], { input: sqlTexto, stdio: ['pipe', 'inherit', 'inherit'] })
  if (psql(readFileSync(DUMP, 'utf-8')).status !== 0) falla('No se pudo restaurar (¿la base de datos no estaba vacía?)')
  if (existsSync(DUMP_PRIVADO) && psql(readFileSync(DUMP_PRIVADO, 'utf-8')).status !== 0) falla(`No se pudo cargar la copia privada ${DUMP_PRIVADO}`)
} else {
  falla('Uso: node scripts/db.mjs <up|stop|migrate|dump|restore>')
}
