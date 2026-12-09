<script setup lang="ts">
// Paseo a pantalla completa por un modelo 3D (lo exporta Claude con «/generate-blender-model»).
const route = useRoute()
const slug = computed(() => String(route.params.slug))
// Se llega desde la ficha de una vivienda (?vivienda=<id>): «Volver» lleva a ella
const volver = computed(() => (route.query.vivienda ? `/viviendas/${route.query.vivienda}` : '/'))
useSeoMeta({ title: () => `Pasear · ${slug.value}` })
</script>

<template>
  <div class="flex h-[calc(100dvh-var(--ui-header-height))] flex-col">
    <div class="flex items-center gap-3 border-b border-default px-4 py-2">
      <UButton
        :to="volver"
        icon="i-lucide-arrow-left"
        label="Volver a la vivienda"
        color="neutral"
        variant="ghost"
        size="sm"
      />
      <span class="truncate font-mono text-sm text-highlighted">{{ slug }}</span>
    </div>
    <ClientOnly>
      <VisorPaseo
        :key="slug"
        :slug="slug"
        class="min-h-0 flex-1"
      />
    </ClientOnly>
  </div>
</template>
