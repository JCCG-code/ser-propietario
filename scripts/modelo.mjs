// Modelo 3D de un anuncio (skill /generate-blender-model, subagente modelador-3d).
// Hay un solo Blender: los modelos se hacen de uno en uno, por orden de llegada.
//   node scripts/modelo.mjs info <clave>                   → JSON con lo que hace falta (plano, fotos, m²…)
//   node scripts/modelo.mjs cola <clave>                   → entra en la cola (lo primero, antes de tocar Blender)
//   node scripts/modelo.mjs turno <clave>                  → espera su turno hasta 9 min; sale con «TURNO» (código 0)
//                                                             o «ESPERA …» (código 2: volver a llamarlo)
//   node scripts/modelo.mjs paso <clave> <1-8> "<texto>"   → en qué paso va (lo enseña la ficha y la barra de estado)
//   node scripts/modelo.mjs generado <clave> <slug> [--aproximado "<cómo>"]
//                                                          → enlaza modelos/<slug>/ con el anuncio y suelta el turno;
//                                                            con --aproximado (croquis sin medidas) la ficha avisa ±10 %
//   node scripts/modelo.mjs no-se-puede <clave> "<motivo>" → la ficha enseña el motivo; suelta el turno
//   node scripts/modelo.mjs suelta <clave> "<motivo>"      → bloqueado (Blender no responde, captcha…); suelta el turno
import { existsSync, mkdirSync, rmSync, writeFileSync } from 'node:fs'
import postgres from 'postgres'

const URL = process.env.DATABASE_URL ?? 'postgres://ser:ser@127.0.0.1:5433/ser_propietario'
const PASOS = 8 // los de la skill: plano, ¿se puede?, acabados, planta.py, construir, revisar, enlazar, mobiliario
const VIVO_COLA = '2 minutes' // quien espera da señales cada 5 s
const VIVO_GENERANDO = '20 minutes' // quien genera da señales en cada paso
const [accion, clave, extra, extra2, extra3] = process.argv.slice(2)
const CON_EXTRA = { 'generado': 1, 'no-se-puede': 1, 'suelta': 1, 'paso': 2 }
const uso = 'Uso: node scripts/modelo.mjs info|cola|turno|paso|generado|no-se-puede|suelta <clave> [slug|motivo|n "texto"]'
if (!['info', 'cola', 'turno', ...Object.keys(CON_EXTRA)].includes(accion) || !clave
  || (CON_EXTRA[accion] >= 1 && !extra) || (CON_EXTRA[accion] === 2 && !extra2)) {
  console.error(uso)
  process.exit(1)
}

// Barra de estado de Claude Code (.claude/progreso/<nombre>.json), una tarea por anuncio
const PROGRESO = `.claude/progreso/modelo-${clave.replace(/[^a-z0-9]+/gi, '-')}.json`
const progreso = (done, note) => {
  mkdirSync('.claude/progreso', { recursive: true })
  writeFileSync(PROGRESO, JSON.stringify({ label: 'Modelo 3D', done, total: PASOS, note }))
}
const sinProgreso = () => rmSync(PROGRESO, { force: true })

const sql = postgres(URL, { max: 1, onnotice: () => {} })
const espera = ms => new Promise(r => setTimeout(r, ms))

// Una sola decisión a la vez (cerrojo de la transacción), para que dos subagentes no cojan el turno juntos
async function intentaTurno() {
  return sql.begin(async (tx) => {
    await tx`select pg_advisory_xact_lock(hashtext('modelo-3d'))`
    const [yo] = await tx`select modelo_estado from anuncio where clave = ${clave}`
    if (yo.modelo_estado === 'generando') return { turno: true }
    if (yo.modelo_estado !== 'en_cola') throw new Error(`${clave} no está en la cola: llama antes a «cola»`)
    const [ocupado] = await tx`select clave from anuncio where modelo_estado = 'generando' and clave <> ${clave}
      and modelo_latido > now() - ${VIVO_GENERANDO}::interval`
    const delante = await tx`select clave from anuncio where modelo_estado = 'en_cola' and clave <> ${clave}
      and modelo_latido > now() - ${VIVO_COLA}::interval
      and modelo_fecha < (select modelo_fecha from anuncio where clave = ${clave})`
    if (!ocupado && !delante.length) {
      await tx`update anuncio set modelo_estado = 'generando', modelo_paso = 0, modelo_motivo = 'Empezando',
        modelo_fecha = now(), modelo_latido = now() where clave = ${clave}`
      return { turno: true }
    }
    await tx`update anuncio set modelo_latido = now() where clave = ${clave}`
    return { turno: false, posicion: delante.length + (ocupado ? 1 : 0), ocupado: ocupado?.clave }
  })
}

const termina = async (estado, motivo, slug) => {
  await sql`update anuncio set modelo = coalesce(${slug ?? null}, modelo), modelo_estado = ${estado}, modelo_motivo = ${motivo},
    modelo_paso = null, modelo_latido = null, modelo_fecha = now() where clave = ${clave}`
  sinProgreso()
}

try {
  const [a] = await sql`select clave, fuente, id_portal, url, titulo, tipo, categoria, obra_nueva, calle, barrio, m2, hab, banos,
    planta, exterior, promocion, unidad, plano, img, imgs, modelo, modelo_estado, modelo_motivo, modelo_fecha
    from anuncio where clave = ${clave}`
  if (!a) throw new Error(`No existe el anuncio ${clave}`)

  if (accion === 'info') {
    console.log(JSON.stringify(a, null, 2))
  } else if (accion === 'cola') {
    await sql`update anuncio set modelo_estado = 'en_cola', modelo_motivo = null, modelo_paso = null,
      modelo_fecha = now(), modelo_latido = now() where clave = ${clave}`
    progreso(0, 'en cola')
    console.log(`✔ ${clave} en la cola. Ahora: node scripts/modelo.mjs turno ${clave}`)
  } else if (accion === 'turno') {
    const hasta = Date.now() + 9 * 60_000 // el Bash de Claude corta a los 10 min
    let r = await intentaTurno()
    while (!r.turno && Date.now() < hasta) {
      progreso(0, `en cola: ${r.posicion} delante`)
      await espera(5000)
      r = await intentaTurno()
    }
    if (r.turno) {
      progreso(0, 'empezando')
      console.log('TURNO: Blender es tuyo. Marca cada paso con «paso» y suéltalo con generado / no-se-puede / suelta.')
    } else {
      console.log(`ESPERA: ${r.posicion} delante${r.ocupado ? ` (generando ${r.ocupado})` : ''}. Vuelve a llamar a «turno».`)
      process.exitCode = 2
    }
  } else if (accion === 'paso') {
    const n = Number(extra)
    if (!Number.isInteger(n) || n < 1 || n > PASOS) throw new Error(`El paso va de 1 a ${PASOS}`)
    if (a.modelo_estado === 'generado') {
      // Pasos después de enlazar (mobiliario.md): ya no usan Blender y la ficha ya enseña el modelo
      console.log(`✔ Paso ${n}/${PASOS} (ya enlazado, no se anota): ${extra2}`)
      process.exit(0)
    }
    if (a.modelo_estado !== 'generando') throw new Error(`${clave} no tiene el turno (estado: ${a.modelo_estado ?? 'ninguno'})`)
    await sql`update anuncio set modelo_paso = ${n}, modelo_motivo = ${extra2}, modelo_latido = now() where clave = ${clave}`
    progreso(n, extra2)
    console.log(`✔ Paso ${n}/${PASOS}: ${extra2}`)
  } else if (accion === 'generado') {
    if (!/^[a-z0-9]+(-[a-z0-9]+)*$/.test(extra)) throw new Error(`Nombre de carpeta no válido: ${extra}`)
    if (!existsSync(`modelos/${extra}/web/visor.json`)) throw new Error(`Falta modelos/${extra}/web/visor.json: exporta antes el modelo`)
    if (extra2 && (extra2 !== '--aproximado' || !extra3)) throw new Error('Uso: generado <clave> <slug> --aproximado "<cómo se sacó la escala>"')
    // En «generado», modelo_motivo solo se usa para avisar de que las medidas son aproximadas
    await termina('generado', extra3 ? `Aproximado: ${extra3}` : null, extra)
    console.log(`✔ Modelo modelos/${extra}/ enlazado con ${clave}; Blender queda libre para el siguiente`)
  } else if (accion === 'no-se-puede') {
    await sql`update anuncio set modelo = null where clave = ${clave}`
    await termina('no_se_puede', extra)
    console.log(`✔ Anotado en ${clave}: no se puede generar (${extra})`)
  } else {
    await termina('bloqueado', extra)
    console.log(`✔ ${clave} bloqueado (${extra}); Blender queda libre`)
  }
} catch (e) {
  console.error(`✖ ${e.message}`)
  process.exitCode = 1
} finally {
  await sql.end()
}
