<script setup lang="ts">
useSeoMeta({ title: 'Motor' })
const { version, fecha } = useBarrios()
</script>

<template>
  <UContainer class="py-8">
    <UPageHeader
      title="Motor: nota de cada barrio"
      description="Esta es la nota que usa la app para valorar la zona de cada vivienda. Ajusta lo que te importa y todas las valoraciones cambian. Los números de colores son la nota de cada criterio: verde bien, ámbar regular, rojo mal."
    >
      <template #headline>
        <UBadge
          label="Motor"
          icon="i-lucide-settings-2"
          variant="subtle"
        />
      </template>
      <template #links>
        <UBadge
          :label="`Datos v${version} · ${fecha}`"
          color="neutral"
          variant="outline"
        />
      </template>
    </UPageHeader>

    <div class="grid gap-8 py-8 lg:grid-cols-[20rem_1fr]">
      <aside class="lg:sticky lg:top-(--ui-header-height) lg:self-start lg:max-h-[calc(100vh-var(--ui-header-height))] lg:overflow-y-auto lg:py-2 lg:pe-2">
        <BarriosPanelPesos />
      </aside>
      <BarriosTablaRanking class="min-w-0" />
    </div>
  </UContainer>
</template>
