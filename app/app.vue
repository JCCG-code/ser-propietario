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

const route = useRoute()
const enlaces = computed(() => [
  { label: 'Viviendas', to: '/', icon: 'i-lucide-house', active: route.path === '/' || route.path.startsWith('/viviendas') },
  { label: 'Guía de calidad', to: '/calidad', icon: 'i-lucide-hammer' }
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
