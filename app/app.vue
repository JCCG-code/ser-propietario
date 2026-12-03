<script setup lang="ts">
useHead({
  meta: [{ name: 'viewport', content: 'width=device-width, initial-scale=1' }],
  link: [{ rel: 'icon', href: '/favicon.ico' }],
  htmlAttrs: { lang: 'es' }
})

useSeoMeta({
  titleTemplate: t => (t ? `${t} · Ser propietario` : 'Ser propietario'),
  description: 'Búsqueda de vivienda en Córdoba: viviendas analizadas con su veredicto.'
})

// Restos del sistema anterior (marcas y pesos en este navegador): ahora todo vive en la base de datos.
const { envia } = useExtension()
onMounted(() => {
  for (const k of ['ser-propietario:mis-viviendas', 'ser-propietario:pesos']) localStorage.removeItem(k)
  // Solo en desarrollo: guardar una página real de una web como prueba de su lector (extension/README.md)
  if (import.meta.dev) {
    Object.assign(window, { fixture: (web: string, nombre: string, url: string) => envia('fixture', { web, nombre, url }, 120000) })
  }
})

// Ctrl+Z / Ctrl+Y (⌘ en Mac): deshacer y rehacer, salvo mientras se escribe en un campo
const { deshaz, rehaz } = useDeshacer()
function teclas(e: KeyboardEvent) {
  const t = e.target as HTMLElement | null
  if (t && (t.isContentEditable || ['INPUT', 'TEXTAREA', 'SELECT'].includes(t.tagName))) return
  if (!(e.ctrlKey || e.metaKey) || e.altKey) return
  const k = e.key.toLowerCase()
  if (k === 'z' && !e.shiftKey) {
    e.preventDefault()
    void deshaz()
  } else if (k === 'y' || (k === 'z' && e.shiftKey)) {
    e.preventDefault()
    void rehaz()
  }
}
onMounted(() => window.addEventListener('keydown', teclas))
onBeforeUnmount(() => window.removeEventListener('keydown', teclas))

const route = useRoute()
const enlaces = computed(() => [
  { label: 'Viviendas', to: '/', icon: 'i-lucide-house', active: route.path === '/' || route.path.startsWith('/viviendas') },
  { label: 'Guía de calidad', to: '/calidad', icon: 'i-lucide-hammer' },
  { label: 'Ajustes', to: '/ajustes', icon: 'i-lucide-sliders-horizontal' }
])
</script>

<template>
  <UApp>
    <UHeader title="Ser propietario">
      <template #title>
        <AppLogo />
      </template>

      <UNavigationMenu :items="enlaces" />

      <template #right>
        <UTooltip text="Motor: cómo se puntúan los barrios">
          <UButton
            to="/motor"
            icon="i-lucide-settings-2"
            label="Motor"
            color="neutral"
            :variant="route.path.startsWith('/motor') ? 'soft' : 'ghost'"
            class="hidden sm:inline-flex"
          />
        </UTooltip>
        <UColorModeButton />
      </template>

      <template #body>
        <UNavigationMenu
          :items="[...enlaces, { label: 'Motor (barrios)', to: '/motor', icon: 'i-lucide-settings-2' }]"
          orientation="vertical"
          class="-mx-2.5"
        />
      </template>
    </UHeader>

    <UMain>
      <NuxtPage />
    </UMain>

    <UFooter>
      <template #left>
        <p class="text-sm text-muted">
          Córdoba capital · datos: Catastro, idealista, OpenStreetMap, SNCZI, Junta de Andalucía
        </p>
      </template>
    </UFooter>
  </UApp>
</template>
