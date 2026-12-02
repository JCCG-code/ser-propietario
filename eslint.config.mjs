// @ts-check
import withNuxt from './.nuxt/eslint.config.mjs'

// tools/viviendas/extractores: JS que se inyecta en el navegador, compacto a propósito.
export default withNuxt({ ignores: ['tools/**'] })
