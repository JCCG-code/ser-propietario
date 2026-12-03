<script setup lang="ts">
useSeoMeta({ title: 'Motor' })
const { version, fecha } = useBarrios()
</script>

<template>
  <UContainer class="py-8">
    <UPageHeader
      title="Motor"
      description="Nota de cada zona. Al cambiar los pesos se recalculan todas las viviendas."
    >
      <template #links>
        <UBadge
          :label="`Datos v${version} · ${fecha}`"
          color="neutral"
          variant="outline"
        />
      </template>
    </UPageHeader>

    <div class="grid gap-8 py-8 lg:grid-cols-[20rem_1fr]">
      <aside class="lg:sticky lg:top-[calc(var(--ui-header-height)+var(--barra-escaneo,0px))] lg:self-start lg:max-h-[calc(100vh-var(--ui-header-height)-var(--barra-escaneo,0px))] lg:overflow-y-auto lg:py-2 lg:pe-2">
        <BarriosPanelPesos />
      </aside>
      <BarriosTablaRanking class="min-w-0" />
    </div>
  </UContainer>
</template>
