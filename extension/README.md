# Extensión «Ser propietario — escáner»

Lee anuncios de vivienda desde el Chrome del usuario y se los envía a la app. Gasta **0 tokens**: Claude no interviene.
Solo actúa cuando el usuario pulsa «Escanear» en la app.

## Instalar (una vez)

1. `chrome://extensions` → activar «Modo de desarrollador».
2. «Cargar descomprimida» → elegir esta carpeta (`extension/`).
3. Recargar la app: en Ajustes debe salir «Conectada».

Tras cambiar el código: botón de recargar en la tarjeta de la extensión y recargar la app.

## Piezas

| Fichero | Qué hace |
|---|---|
| `manifest.json` | Permisos: pestañas, scripting y las webs soportadas (más `localhost` para hablar con la app) |
| `puente.js` | Content script en la app: pasa mensajes página ↔ service worker y mantiene vivo el service worker con un latido |
| `sw.js` | **Motor común**: abre la web en una pestaña en segundo plano, ejecuta el lector página a página con pausas de 3–5 s, envía todo a la API y para si hay captcha o la app pide detener |
| `lectores/comun.js` | Utilidades: marcas y alarmas del texto, números, detección de captcha, descarga |
| `lectores/<web>.js` | Lo propio de cada web (formato abajo) |
| `lectores/__fixtures__/` | Páginas reales guardadas para los tests (`tests/lectores.test.ts`) |

## Formato de un lector

```js
globalThis.__lectores.<id> = {
  id, nombre, origen,               // origen = 'https://www.web.com'
  inicio(filtros) → url             // dónde abrir la pestaña
  async pagina(n, filtros, memo)    // → { items, total, totalPaginas, fin, memo, captcha?, error?, aviso? }
  async anuncio({ clave, id, url, precio })  // → { estado: 'vivo'|'retirado'|'desconocido', precio?, motivo?, captcha? }
  parseListado(html), parseAnuncio(html, { status, urlFinal, id })  // puras: se prueban con __fixtures__
}
```

- `pagina` y `anuncio` se ejecutan **dentro de la pestaña de la web** (mismas cookies que si la abriera el usuario).
- `memo` es lo que el lector quiera recordar entre páginas (debe ser JSON).
- Los items siguen `ItemLeido` (`server/utils/normaliza.ts`). El servidor normaliza, filtra y elige con los ajustes del usuario; el lector no filtra nada.
- «No se sabe» (`desconocido`) nunca cambia nada en la base de datos.

## Flujo de un escaneo

`app → puente.js → sw.js` → por cada web activa del usuario:
`POST /api/escaneos` → pestaña → `pagina(1..n)` (con `PATCH /api/escaneos/:id` de progreso; si responde `detenido`, para) →
`POST …/listado` (guarda las nuevas, actualiza las guardadas que salen; responde qué fotos huellar y qué guardados no salieron) → huella dHash de esas fotos → `POST …/huellas` → `anuncio()` de cada guardado sin baños o sin barrio exacto ni coordenadas (idealista no da ni lo uno ni lo otro en el listado: se leen de la ficha, con cochera, extras y la ubicación aproximada del mapa) y, si el listado se leyó entero, de cada guardado que no salió (salvo los ya fuera de los filtros del usuario) → `POST …/revision` → `POST …/fin`.

## Guardar páginas de prueba

Con la app abierta en modo desarrollo y la extensión instalada, en la consola del navegador:

```js
await fixture('idealista', 'listado', 'https://www.idealista.com/venta-viviendas/cordoba-cordoba/')
await fixture('idealista', 'anuncio-vivo', 'https://www.idealista.com/inmueble/<id>/')
await fixture('idealista', 'anuncio-retirado', 'https://www.idealista.com/inmueble/<id-borrado>/')
```

Se guardan en `lectores/__fixtures__/<web>-<nombre>.html` (+ `.json` con la URL y el estado HTTP).

## Escaneo diario (1.6.0)

- Ajustes → «Escaneo diario»: hora y correo (tabla `usuario`: `escaneo_diario`, `correo`).
- La extensión (`chrome.alarms`, cada 15 min) pregunta a `GET /api/escaneo-diario`; si ya pasó la hora y hoy no hay
  escaneo `auto`, lo lanza en una **ventana minimizada** sin enseñar nada (un captcha no se muestra: se salta esa web).
  La dirección de la app la guarda al hablar con ella (`storage.local.app`, por defecto `http://localhost:3001`).
- Al cerrarse la tanda, el servidor (`server/utils/correo.ts`) manda el resumen **solo si hay algo** (nuevas, bajadas,
  retiradas marcadas, problemas), una vez por tanda (`escaneo.avisado`). SMTP en `.env` (ver `.env.example`).
- Vista previa sin enviar: `/api/dev/correo?tanda=<uuid>`.
- Arranque al iniciar sesión: `scripts/registra-arranque.ps1` (tarea de Windows → `scripts/arranque.ps1`: Docker, app
  en 3001 y Chrome sin ventana). Quitar: `scripts/registra-arranque.ps1 -Quitar`.
