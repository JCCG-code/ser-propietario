// Esquema de la base de datos (Drizzle). Es la ÚNICA definición de las tablas:
// `pnpm db:generate` crea la migración SQL en server/db/migrations y `pnpm db:migrate` (o `pnpm dev`) la aplica.
//
// Comunes a todos los usuarios: anuncio, cambio, escaneo.
// De cada usuario: usuario (ajustes), vivienda + vivienda_anuncio (agrupación y marcas), duplicado, analisis.
// PRIVADAS (datos personales): perfil (fecha de nacimiento y datos de Finanzas). `pnpm db:dump` guarda su estructura pero no sus datos (van a data/privado/,
// fuera de Git): ver TABLAS_PRIVADAS en scripts/db.mjs.
import { sql } from 'drizzle-orm'
import { boolean, date, doublePrecision, index, integer, jsonb, pgTable, primaryKey, real, serial, text, timestamp, unique, uuid } from 'drizzle-orm/pg-core'

import type { DatosFinanzas } from '../../shared/utils/finanzas'
import type { FiltrosEscaneo } from '../../shared/utils/valora'

const ts = (n: string) => timestamp(n, { withTimezone: true, mode: 'date' })

export const usuario = pgTable('usuario', {
  id: serial('id').primaryKey(),
  nombre: text('nombre').notNull(),
  creado: ts('creado').notNull().defaultNow(),
  // Presupuesto con todo (compra + impuestos + gastos + reforma). Son ajustes de cada usuario, no reglas de la app.
  presupuestoIdeal: integer('presupuesto_ideal').notNull(),
  presupuestoObjetivo: integer('presupuesto_objetivo').notNull(),
  presupuestoMaximo: integer('presupuesto_maximo').notNull(),
  // Máximo con aval (Finanzas): entre el máximo y él, la vivienda no se descarta (nivel «Con aval»). null = sin aval
  presupuestoConAval: integer('presupuesto_con_aval'),
  reformaTopeM2: integer('reforma_tope_m2').notNull(),
  // Webs que escanea su extensión (ids de extension/lectores)
  webs: text('webs').array().notNull().default(sql`'{}'::text[]`),
  filtros: jsonb('filtros').$type<FiltrosEscaneo>().notNull(),
  // Pesos del motor; null = los de data/processed/barrios/pesos.json
  pesos: jsonb('pesos').$type<Record<string, unknown>>()
})

// PRIVADA. Datos personales del usuario que cambian sus cálculos (no son preferencias): la edad decide el tipo reducido
// del ITP/AJD (menores de 35) y el plazo de la hipoteca; Finanzas, cuánto se puede permitir.
export const perfil = pgTable('perfil', {
  usuarioId: integer('usuario_id').primaryKey().references(() => usuario.id, { onDelete: 'cascade' }),
  nacimiento: date('nacimiento', { mode: 'string' }), // AAAA-MM-DD
  // Sección Finanzas: compradores, ingresos, gastos, ahorros, ayudas e hipoteca (ver shared/utils/finanzas.ts). El
  // nacimiento del primer titular es la columna de arriba. null = aún no ha empezado.
  finanzas: jsonb('finanzas').$type<DatosFinanzas>()
})

export const anuncio = pgTable('anuncio', {
  clave: text('clave').primaryKey(), // «fuente:id del portal»
  fuente: text('fuente').notNull(),
  idPortal: text('id_portal').notNull(),
  url: text('url'),
  img: text('img'),
  titulo: text('titulo'),
  tipo: text('tipo'),
  categoria: text('categoria').notNull(), // piso | casa | otro
  obraNueva: boolean('obra_nueva').notNull().default(false),
  regimen: text('regimen'),
  zonaPortal: text('zona_portal'),
  calle: text('calle'),
  lat: doublePrecision('lat'),
  lon: doublePrecision('lon'),
  barrio: text('barrio'),
  barriosPosibles: text('barrios_posibles').array().notNull().default(sql`'{}'::text[]`),
  barrioMetodo: text('barrio_metodo'),
  precio: integer('precio'),
  precioMasIva: boolean('precio_mas_iva'),
  m2: real('m2'),
  hab: integer('hab'),
  habOpciones: integer('hab_opciones').array(),
  banos: integer('banos'),
  planta: text('planta'),
  exterior: integer('exterior'),
  ascensor: integer('ascensor'),
  garaje: text('garaje'),
  conservacion: text('conservacion').notNull(), // reformar | actualizar | buena | reformado | nueva | desconocido
  marcas: text('marcas').array().notNull().default(sql`'{}'::text[]`),
  alarmas: text('alarmas').array().notNull().default(sql`'{}'::text[]`),
  // Coste según las reglas de Córdoba (app, no usuario): compra + impuestos + gastos, y reforma orientativa
  compra: integer('compra'),
  impuestos: text('impuestos'),
  reformaEstimada: integer('reforma_estimada'),
  // Obra nueva: promoción a la que pertenece el piso (título), su nombre en la tabla de la promoción y su plano
  promocion: text('promocion'),
  unidad: text('unidad'),
  plano: text('plano'),
  // Modelo 3D (/generate-blender-model <clave>, ver scripts/modelo.mjs): carpeta modelos/<slug>/ si se generó
  // alguna vez (se sigue enseñando mientras se regenera). Los modelos se hacen de uno en uno en el mismo Blender:
  // en_cola → generando (paso 1–8) → generado | no_se_puede (motivo) | bloqueado (motivo: qué falta).
  modelo: text('modelo'),
  modeloEstado: text('modelo_estado'),
  modeloMotivo: text('modelo_motivo'), // no_se_puede/bloqueado: por qué; generando: lo que está haciendo
  modeloPaso: integer('modelo_paso'), // generando: paso de la skill (1–8)
  modeloFecha: ts('modelo_fecha'), // en_cola: cuándo entró (orden de la cola); generando: cuándo empezó; si no, cuándo acabó
  modeloLatido: ts('modelo_latido'), // última señal de vida del subagente (en_cola/generando)
  telefono: text('telefono'), // del anunciante, solo si la web lo da sin registrar un contacto (obranuevaencordoba sí; idealista y fotocasa no)
  anunciante: text('anunciante'), // agencia o particular, si la web lo dice
  imgs: text('imgs').array().notNull().default(sql`'{}'::text[]`), // hasta 5 fotos del listado
  huellas: text('huellas').array(), // huella (dHash) de cada foto de imgs; null = aún sin calcular
  estado: text('estado').notNull().default('activo'), // activo | retirado
  primeraVez: ts('primera_vez').notNull().defaultNow(),
  ultimaVez: ts('ultima_vez').notNull().defaultNow(),
  retiradoDesde: ts('retirado_desde'),
  ultimaRevision: ts('ultima_revision'),
  dudas: integer('dudas').notNull().default(0) // revisiones seguidas con resultado «no se sabe»
}, t => [index('anuncio_fuente_idx').on(t.fuente)])

export const escaneo = pgTable('escaneo', {
  id: serial('id').primaryKey(),
  tanda: uuid('tanda').notNull(), // un clic en «Escanear» = una tanda (un escaneo por web)
  usuarioId: integer('usuario_id').notNull().references(() => usuario.id),
  tipo: text('tipo').notNull(), // escaneo (antes: nuevas | revision)
  fuente: text('fuente').notNull(),
  estado: text('estado').notNull().default('en_curso'), // en_curso | ok | error | captcha | detenido | interrumpido
  inicio: ts('inicio').notNull().defaultNow(),
  fin: ts('fin'),
  latido: ts('latido').notNull().defaultNow(),
  progreso: jsonb('progreso').$type<{ hecho: number, total?: number | null, nota?: string }>(),
  totalPortal: integer('total_portal'),
  paginas: integer('paginas'),
  leidos: integer('leidos'),
  completo: boolean('completo'),
  errores: text('errores').array().notNull().default(sql`'{}'::text[]`),
  resumen: jsonb('resumen').$type<Record<string, number>>()
}, t => [index('escaneo_tanda_idx').on(t.tanda)])

export const cambio = pgTable('cambio', {
  id: serial('id').primaryKey(),
  anuncioClave: text('anuncio_clave').notNull().references(() => anuncio.clave, { onDelete: 'cascade' }),
  escaneoId: integer('escaneo_id').references(() => escaneo.id, { onDelete: 'set null' }),
  fecha: ts('fecha').notNull().defaultNow(),
  tipo: text('tipo').notNull(), // nuevo | precio | retirado | reaparecido | datos
  antes: jsonb('antes'),
  despues: jsonb('despues')
}, t => [index('cambio_anuncio_idx').on(t.anuncioClave), index('cambio_fecha_idx').on(t.fecha)])

// Agrupación de anuncios en viviendas, propia de cada usuario (sus duplicados confirmados) y sus marcas.
export const vivienda = pgTable('vivienda', {
  id: serial('id').primaryKey(),
  usuarioId: integer('usuario_id').notNull().references(() => usuario.id, { onDelete: 'cascade' }),
  creada: ts('creada').notNull().defaultNow(),
  marca: text('marca'), // favorita | visitada | descartada
  nota: text('nota'),
  principal: text('principal'), // anuncio que da la cara (elegido por el usuario); null = el activo más barato
  exterior: boolean('exterior'), // terraza/azotea/patio/jardín según el usuario (mirando fotos); null = no lo ha mirado
  garaje: boolean('garaje'), // cochera según el usuario; null = la que diga el anuncio
  garajePrecio: integer('garaje_precio') // € de la cochera si se paga aparte (se suma al coste); null = incluida en el precio
})

// Anuncios que el usuario ha eliminado: no los ve, no se revisan ni se sugieren. Se sacan desde Ajustes.
export const listaNegra = pgTable('lista_negra', {
  usuarioId: integer('usuario_id').notNull().references(() => usuario.id, { onDelete: 'cascade' }),
  anuncioClave: text('anuncio_clave').notNull().references(() => anuncio.clave, { onDelete: 'cascade' }),
  fecha: ts('fecha').notNull().defaultNow()
}, t => [primaryKey({ columns: [t.usuarioId, t.anuncioClave] })])

export const viviendaAnuncio = pgTable('vivienda_anuncio', {
  usuarioId: integer('usuario_id').notNull().references(() => usuario.id, { onDelete: 'cascade' }),
  anuncioClave: text('anuncio_clave').notNull().references(() => anuncio.clave, { onDelete: 'cascade' }),
  viviendaId: integer('vivienda_id').notNull().references(() => vivienda.id, { onDelete: 'cascade' })
}, t => [primaryKey({ columns: [t.usuarioId, t.anuncioClave] }), index('vivienda_anuncio_viv_idx').on(t.viviendaId)])

export const duplicado = pgTable('duplicado', {
  id: serial('id').primaryKey(),
  usuarioId: integer('usuario_id').notNull().references(() => usuario.id, { onDelete: 'cascade' }),
  a: text('a').notNull().references(() => anuncio.clave, { onDelete: 'cascade' }),
  b: text('b').notNull().references(() => anuncio.clave, { onDelete: 'cascade' }),
  motivo: text('motivo').notNull(),
  tipo: text('tipo').notNull().default('misma'), // misma (misma casa) | fotos (juntadas solas por fotos iguales)
  estado: text('estado').notNull().default('pendiente'), // pendiente | confirmado | rechazado
  creado: ts('creado').notNull().defaultNow()
}, t => [unique('duplicado_par').on(t.usuarioId, t.a, t.b)])

export const analisis = pgTable('analisis', {
  id: serial('id').primaryKey(),
  usuarioId: integer('usuario_id').notNull().references(() => usuario.id, { onDelete: 'cascade' }),
  anuncioClave: text('anuncio_clave').notNull().references(() => anuncio.clave, { onDelete: 'cascade' }),
  fecha: ts('fecha').notNull().defaultNow(),
  datos: jsonb('datos').notNull()
}, t => [unique('analisis_usuario_anuncio').on(t.usuarioId, t.anuncioClave)])
