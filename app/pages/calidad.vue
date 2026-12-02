<script setup lang="ts">
useSeoMeta({ title: 'Guía de calidad' })
</script>

<template>
  <UContainer class="py-16">
    <UEmpty
      icon="i-lucide-construction"
      title="Guía de calidad"
      description="Esta sección está en preparación."
      :actions="[{ label: 'Ir a barrios', to: '/barrios', icon: 'i-lucide-map' }]"
    />
  </UContainer>
</template>
