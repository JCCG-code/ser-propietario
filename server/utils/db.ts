import { asc, eq } from 'drizzle-orm'
import { drizzle } from 'drizzle-orm/postgres-js'
import postgres from 'postgres'
import * as tablas from '../db/schema'
import ranking from '../../data/processed/barrios/ranking.json'
import pesosJson from '../../data/processed/barrios/pesos.json'

export { tablas }

const URL = process.env.DATABASE_URL ?? 'postgres://ser:ser@127.0.0.1:5433/ser_propietario'
let _db: ReturnType<typeof drizzle<typeof tablas>> | undefined

export function useDb() {
  _db ??= drizzle(postgres(URL, { max: 5, onnotice: () => {} }), { schema: tablas })
  return _db
}

export type FilaUsuario = typeof tablas.usuario.$inferSelect

// Aún no hay inicio de sesión: el usuario actual es el primero. Cuando lo haya, saldrá de la sesión.
export async function usuarioActual(): Promise<FilaUsuario> {
  const [u] = await useDb().select().from(tablas.usuario).orderBy(asc(tablas.usuario.id)).limit(1)
  if (!u) throw createError({ statusCode: 500, statusMessage: 'No hay ningún usuario: ejecuta `pnpm db:up`' })
  return u
}

export async function usuarios() {
  return useDb().select({ id: tablas.usuario.id }).from(tablas.usuario)
}

export function pesosDeSerie(): Pesos {
  const p = pesosJson as unknown as Pesos
  return {
    principal: { ...p.principal },
    vida_resto: { ...p.vida_resto },
    bonus_casa_max: p.bonus_casa_max,
    penalizaciones: { inundable_max: p.penalizaciones.inundable_max, suelo_rustico_max: p.penalizaciones.suelo_rustico_max },
    vivienda: {
      zona: p.vivienda.zona,
      dinero: p.vivienda.dinero,
      extras: p.vivienda.extras,
      extras_detalle: { ...p.vivienda.extras_detalle },
      dinero_tramos: { ...p.vivienda.dinero_tramos }
    }
  }
}

// Perfil privado de un usuario (fecha de nacimiento y datos de Finanzas); undefined si aún no tiene
export async function perfilDe(usuarioId: number) {
  const [p] = await useDb().select().from(tablas.perfil).where(eq(tablas.perfil.usuarioId, usuarioId))
  return p
}

// Ajustes de un usuario con su perfil privado (fecha de nacimiento)
export async function ajustesDeUsuario(u: FilaUsuario): Promise<Ajustes> {
  return ajustesDe(u, (await perfilDe(u.id))?.nacimiento ?? null)
}

export function ajustesDe(u: FilaUsuario, nacimiento: string | null = null): Ajustes {
  return {
    nacimiento,
    nombre: u.nombre,
    presupuesto: { ideal: u.presupuestoIdeal, objetivo: u.presupuestoObjetivo, maximo: u.presupuestoMaximo, conAval: u.presupuestoConAval },
    reforma_tope_m2: u.reformaTopeM2,
    webs: u.webs,
    filtros: u.filtros,
    pesos: (u.pesos as Pesos | null) ?? null
  }
}

export function motorDe(aj: Ajustes): Motor {
  return creaMotor(ranking as unknown as Barrio[], aj.pesos ?? pesosDeSerie(), aj.presupuesto, aj.filtros)
}

export async function guardaPerfil(usuarioId: number, cambios: { nacimiento?: string | null, finanzas?: DatosFinanzas | null }) {
  await useDb().insert(tablas.perfil).values({ usuarioId, ...cambios })
    .onConflictDoUpdate({ target: tablas.perfil.usuarioId, set: cambios })
}

export async function actualizaUsuario(id: number, cambios: Partial<typeof tablas.usuario.$inferInsert>) {
  await useDb().update(tablas.usuario).set(cambios).where(eq(tablas.usuario.id, id))
}
