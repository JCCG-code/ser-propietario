<script setup lang="ts">
useSeoMeta({ title: 'Mis viviendas' })
</script>

<template>
  <UContainer class="py-16">
    <UEmpty
      icon="i-lucide-construction"
      title="Mis viviendas"
      description="Esta sección está en preparación."
      :actions="[{ label: 'Ir a barrios', to: '/barrios', icon: 'i-lucide-map' }]"
    />
  </UContainer>
</template>
