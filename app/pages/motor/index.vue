<script setup lang="ts">
useSeoMeta({ title: 'Motor' })
const { version, fecha, personalizado, restablecer } = useBarrios()
</script>

<template>
  <UContainer class="py-8">
    <UPageHeader
      title="Motor"
      description="Nota de cada zona. Al cambiar los pesos se recalculan todas las viviendas."
    >
      <template #links>
        <UTooltip :text="personalizado ? 'Vuelve a los pesos de serie (todas las barras)' : 'Ya tienes los valores por defecto'">
          <UButton
            label="Valores por defecto"
            icon="i-lucide-rotate-ccw"
            color="neutral"
            variant="outline"
            :disabled="!personalizado"
            @click="restablecer"
          />
        </UTooltip>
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
