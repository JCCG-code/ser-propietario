// @ts-check
import withNuxt from './.nuxt/eslint.config.mjs'

export default withNuxt(
  { ignores: ['tools/**', 'server/db/migrations/**'] },
  {
    // Extensión de Chrome: scripts clásicos (service worker, content script y lectores inyectados en la pestaña)
    files: ['extension/**/*.js'],
    languageOptions: {
      sourceType: 'script',
      globals: { chrome: 'readonly', importScripts: 'readonly' }
    }
  }
)
