<script setup lang="ts">
useSeoMeta({ title: 'Inicio' })
const { filas } = useBarrios()
</script>

<template>
  <UContainer>
    <UPageHero
      title="Busco casa en Córdoba"
      description="Presupuesto de 220.000 € con todo incluido (compra, impuestos, gastos y reforma). Hasta 240.000 € solo si la vivienda lo merece de verdad. Mínimo 2 dormitorios y, mejor, con exterior para los gatos."
      :links="[{ label: 'Ver barrios', to: '/barrios', icon: 'i-lucide-map', size: 'xl' }]"
    />

    <UPageGrid class="pb-16">
      <UPageCard
        title="Barrios"
        :description="`Las ${filas.length} zonas de Córdoba puntuadas. Cambia lo que te importa y mira cómo se reordenan.`"
        icon="i-lucide-map"
        to="/barrios"
        spotlight
      />
      <UPageCard
        title="Guía de calidad"
        description="Cómo saber si una vivienda está bien construida, qué reformar y cuánto cuesta. Explicado sin tecnicismos."
        icon="i-lucide-hammer"
        to="/calidad"
      >
        <template #footer>
          <UBadge
            label="Próximamente"
            color="neutral"
            variant="subtle"
          />
        </template>
      </UPageCard>
      <UPageCard
        title="Mis viviendas"
        description="Los anuncios analizados: veredicto, qué falla y si entra en el presupuesto."
        icon="i-lucide-house"
        to="/viviendas"
      >
        <template #footer>
          <UBadge
            label="Próximamente"
            color="neutral"
            variant="subtle"
          />
        </template>
      </UPageCard>
    </UPageGrid>
  </UContainer>
</template>
