import { defineConfig } from 'vitest/config'

// Pruebas sin Nuxt: funciones puras (normaliza, valora) y lectores de la extensión con páginas guardadas.
export default defineConfig({
  test: {
    include: ['tests/**/*.test.ts'],
    environment: 'node'
  }
})
