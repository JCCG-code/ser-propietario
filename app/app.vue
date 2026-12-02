<script setup lang="ts">
useHead({
  meta: [{ name: 'viewport', content: 'width=device-width, initial-scale=1' }],
  link: [{ rel: 'icon', href: '/favicon.ico' }],
  htmlAttrs: { lang: 'es' }
})

useSeoMeta({
  titleTemplate: t => (t ? `${t} · Ser propietario` : 'Ser propietario'),
  description: 'Búsqueda de vivienda en Córdoba: barrios, calidad de construcción y viviendas analizadas.'
})

const route = useRoute()
const enlaces = computed(() => [
  { label: 'Barrios', to: '/barrios', icon: 'i-lucide-map', active: route.path.startsWith('/barrios') },
  { label: 'Guía de calidad', to: '/calidad', icon: 'i-lucide-hammer' },
  { label: 'Mis viviendas', to: '/viviendas', icon: 'i-lucide-house' }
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
        <UColorModeButton />
      </template>

      <template #body>
        <UNavigationMenu
          :items="enlaces"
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
