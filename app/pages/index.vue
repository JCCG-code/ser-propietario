<script setup lang="ts">
useSeoMeta({ title: 'Viviendas' })
</script>

<template>
  <UContainer class="py-8">
    <UPageHeader
      title="Viviendas"
      description="Las opciones que estoy mirando, cada una con su veredicto: si está bien construida, si la zona merece la pena y si entra en el presupuesto (220.000 € con todo; hasta 240.000 € solo si lo merece)."
    />
    <UEmpty
      class="py-16"
      icon="i-lucide-house-plus"
      title="Aún no hay viviendas"
      description="En preparación: aquí aparecerán los anuncios analizados."
      :actions="[{ label: 'Ver el motor', to: '/motor', icon: 'i-lucide-settings-2', color: 'neutral', variant: 'subtle' }]"
    />
  </UContainer>
</template>
