// Correo del escaneo diario: al acabar una tanda lanzada sola (escaneo.auto), resumen de lo nuevo para el usuario.
// Solo se manda si hay algo (viviendas nuevas que pasan sus filtros, bajadas, retiradas de las que le interesan o un
// problema al escanear) y una sola vez por tanda (escaneo.avisado).
// Envío por SMTP (Gmail con «contraseña de aplicación»): SMTP_USER y SMTP_PASS en .env (nunca en el código).
import nodemailer from 'nodemailer'
import { and, eq, inArray, isNull } from 'drizzle-orm'

export const correoConfigurado = () => !!(process.env.SMTP_USER && process.env.SMTP_PASS)
const urlApp = () => (process.env.SER_APP_URL ?? 'http://localhost:3001').replace(/\/$/, '')

export async function enviaCorreo(para: string, asunto: string, html: string, texto: string) {
  if (!correoConfigurado()) throw new Error('Falta SMTP_USER / SMTP_PASS en .env')
  const t = nodemailer.createTransport({
    host: process.env.SMTP_HOST ?? 'smtp.gmail.com',
    port: Number(process.env.SMTP_PORT ?? 465),
    secure: Number(process.env.SMTP_PORT ?? 465) === 465,
    auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS }
  })
  await t.sendMail({ from: `Ser propietario <${process.env.SMTP_USER}>`, to: para, subject: asunto, html, text: texto })
}

const esc = (s: unknown) => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]!)
const eur = (n: number | null | undefined) => (n == null ? '—' : `${Math.round(n).toLocaleString('es-ES')} €`)

interface Viv { id: number, principal: Valorada, anuncios: Valorada[], fuera: boolean, marca: string | null }

// Viviendas del usuario valoradas como en la app (mismo criterio de «principal» y de «fuera»)
async function viviendasValoradas(u: typeof tablas.usuario.$inferSelect) {
  const aj = ajustesDe(u)
  const motor = motorDe(aj)
  const datos = await listaViviendas(u.id)
  const porClave = new Map<string, Viv>()
  const lista = datos.viviendas.map((v) => {
    const anuncios = v.anuncios.map(a => valora(a, aj, motor, v.exterior))
    const activos = anuncios.filter(a => a.estado_anuncio === 'activo')
    const orden = (xs: Valorada[]) => [...xs].sort((a, b) => (a.precio ?? Infinity) - (b.precio ?? Infinity))
    const principal = (v.principal ? anuncios.find(a => a.clave === v.principal) : undefined) ?? orden(activos)[0] ?? orden(anuncios)[0]!
    const x: Viv = { id: v.id, principal, anuncios, marca: v.marca, fuera: principal.triaje === 'descartada' || !activos.length || v.marca === 'descartada' }
    for (const a of anuncios) porClave.set(a.clave, x)
    return x
  })
  return { lista, porClave }
}

export interface ResumenCorreo { asunto: string, html: string, texto: string, hayAlgo: boolean }

export async function resumenTanda(tanda: string): Promise<ResumenCorreo | null> {
  const db = useDb()
  const escaneos = await db.select().from(tablas.escaneo).where(eq(tablas.escaneo.tanda, tanda))
  if (!escaneos.length) return null
  const [u] = await db.select().from(tablas.usuario).where(eq(tablas.usuario.id, escaneos[0]!.usuarioId))
  if (!u) return null
  const cambios = await db.select().from(tablas.cambio).where(inArray(tablas.cambio.escaneoId, escaneos.map(e => e.id)))
  const { porClave } = await viviendasValoradas(u)

  // Nuevas: viviendas que entran enteras en esta tanda (todos sus anuncios son nuevos) y no están fuera
  const nuevosPorViv = new Map<number, Set<string>>()
  for (const c of cambios.filter(c => c.tipo === 'nuevo')) {
    const v = porClave.get(c.anuncioClave)
    if (v) nuevosPorViv.set(v.id, (nuevosPorViv.get(v.id) ?? new Set()).add(c.anuncioClave))
  }
  const unicas = (xs: (Viv | undefined)[]) => [...new Map(xs.filter((v): v is Viv => !!v).map(v => [v.id, v])).values()]
  const nuevas = unicas([...nuevosPorViv.entries()].map(([id, cl]) => {
    const v = [...porClave.values()].find(x => x.id === id)!
    return !v.fuera && v.anuncios.every(a => cl.has(a.clave)) ? v : undefined
  })).sort((a, b) => b.principal.nota - a.principal.nota)
  // Bajadas de precio de las que siguen en juego
  const bajadas = cambios.filter(c => c.tipo === 'precio').map((c) => {
    const antes = (c.antes as { precio?: number } | null)?.precio
    const despues = (c.despues as { precio?: number } | null)?.precio
    const v = porClave.get(c.anuncioClave)
    return v && !v.fuera && antes && despues && despues < antes ? { v, antes, despues } : null
  }).filter(x => !!x)
  // Retiradas que te interesaban (me interesa / visitada)
  const retiradas = unicas(cambios.filter(c => c.tipo === 'retirado').map(c => porClave.get(c.anuncioClave)))
    .filter(v => v.marca === 'favorita' || v.marca === 'visitada')
  const problemas = escaneos.filter(e => e.estado !== 'ok' && e.estado !== 'en_curso').map(e => ({ web: NOMBRE_WEB[e.fuente] ?? e.fuente, estado: e.estado, error: e.errores[0] ?? null }))

  const hayAlgo = !!(nuevas.length || bajadas.length || retiradas.length || problemas.length)
  const partes = [
    nuevas.length && `${nuevas.length} ${nuevas.length === 1 ? 'nueva' : 'nuevas'}`,
    bajadas.length && `${bajadas.length} ${bajadas.length === 1 ? 'bajada' : 'bajadas'}`,
    retiradas.length && `${retiradas.length} ${retiradas.length === 1 ? 'retirada' : 'retiradas'}`,
    problemas.length && `problema en ${problemas.map(p => p.web).join(', ')}`
  ].filter(Boolean)
  const asunto = `Ser propietario: ${partes.join(', ') || 'sin novedades'}`

  const titulo = (p: Valorada) => `${p.obra_nueva ? 'Obra nueva' : tipoLegible(p.tipo) ?? (p.categoria === 'casa' ? 'Casa' : 'Piso')} en ${p.barrio ?? p.zona_portal ?? 'zona sin identificar'}`
  const datos = (p: Valorada) => [p.m2 && `${Math.round(p.m2)} m²`, p.hab && `${p.hab} dorm.`, p.banos && `${p.banos} baños`].filter(Boolean).join(' · ')
  const enlaces = (v: Viv) => `<a href="${esc(`${urlApp()}/viviendas/${v.id}`)}">Ver en la app</a>${v.principal.url ? ` · <a href="${esc(v.principal.url)}">Anuncio en ${esc(NOMBRE_WEB[v.principal.fuente] ?? v.principal.fuente)}</a>` : ''}`
  const tarjeta = (v: Viv, extra = '') => {
    const p = v.principal
    return `<tr><td style="padding:8px 0;border-bottom:1px solid #e5e7eb">
<table role="presentation" cellpadding="0" cellspacing="0"><tr>
${p.img ? `<td style="padding-right:12px;vertical-align:top"><img src="${esc(p.img)}" width="140" style="border-radius:6px;display:block" alt=""></td>` : ''}
<td style="vertical-align:top;font-size:14px;line-height:1.45">
<b style="font-size:16px">${eur(p.precio)}</b> <span style="color:#6b7280">· puntuación ${Math.round(p.nota)}</span>${extra}<br>
${esc(titulo(p))}${p.calle ? ` <span style="color:#6b7280">· ${esc(p.calle)}</span>` : ''}<br>
<span style="color:#6b7280">${esc(datos(p))}${p.coste.total ? ` · con todo ${eur(p.coste.total)}` : ''}</span><br>
${enlaces(v)}
</td></tr></table></td></tr>`
  }
  const seccion = (t: string, filas: string) => `<h2 style="font-size:16px;margin:20px 0 4px">${t}</h2><table role="presentation" width="100%" cellpadding="0" cellspacing="0">${filas}</table>`
  const html = `<div style="font-family:system-ui,-apple-system,Segoe UI,sans-serif;max-width:640px;color:#111827">
<p style="margin:0 0 8px">Escaneo diario · ${esc(new Date(escaneos[0]!.inicio).toLocaleString('es-ES', { dateStyle: 'full', timeStyle: 'short' }))}</p>
${problemas.length ? `<p style="background:#fef3c7;padding:8px 12px;border-radius:6px">${problemas.map(p => `<b>${esc(p.web)}</b>: ${p.estado === 'captcha' ? 'pidió captcha; ábrelo y pulsa «Escanear» a mano' : esc(p.estado)}${p.error && p.estado !== 'captcha' ? ` (${esc(p.error.slice(0, 160))})` : ''}`).join('<br>')}</p>` : ''}
${nuevas.length ? seccion(`Nuevas (${nuevas.length})`, nuevas.slice(0, 30).map(v => tarjeta(v)).join('')) : ''}
${bajadas.length ? seccion(`Bajadas de precio (${bajadas.length})`, bajadas.map(b => tarjeta(b.v, ` <span style="color:#059669">↓ ${eur(b.antes - b.despues)} (antes ${eur(b.antes)})</span>`)).join('')) : ''}
${retiradas.length ? seccion(`Retiradas que te interesaban (${retiradas.length})`, retiradas.map(v => tarjeta(v)).join('')) : ''}
<p style="color:#6b7280;font-size:12px;margin-top:24px"><a href="${esc(urlApp())}">Abrir la app</a> · Este correo solo llega cuando hay algo. Se cambia en Ajustes → Escaneo diario.</p>
</div>`
  const texto = [
    asunto, '',
    ...problemas.map(p => `${p.web}: ${p.estado}`),
    ...nuevas.slice(0, 30).map(v => `NUEVA ${eur(v.principal.precio)} · ${titulo(v.principal)} · ${urlApp()}/viviendas/${v.id}`),
    ...bajadas.map(b => `BAJADA ${eur(b.antes)} → ${eur(b.despues)} · ${titulo(b.v.principal)} · ${urlApp()}/viviendas/${b.v.id}`),
    ...retiradas.map(v => `RETIRADA ${titulo(v.principal)} · ${urlApp()}/viviendas/${v.id}`)
  ].join('\n')
  return { asunto, html, texto, hayAlgo }
}

// Al cerrarse una tanda: si fue la del escaneo diario, manda el correo (una vez y solo si hay algo)
export async function avisaTanda(tanda: string) {
  try {
    const db = useDb()
    const marcados = await db.update(tablas.escaneo).set({ avisado: new Date() })
      .where(and(eq(tablas.escaneo.tanda, tanda), eq(tablas.escaneo.auto, true), isNull(tablas.escaneo.avisado)))
      .returning({ usuarioId: tablas.escaneo.usuarioId })
    if (!marcados.length) return
    const [u] = await db.select().from(tablas.usuario).where(eq(tablas.usuario.id, marcados[0]!.usuarioId))
    if (!u?.correo) return
    const r = await resumenTanda(tanda)
    if (!r?.hayAlgo) return
    await enviaCorreo(u.correo, r.asunto, r.html, r.texto)
  } catch (err) {
    console.error('[correo] No se pudo mandar el resumen del escaneo diario:', err)
  }
}
