<script setup lang="ts">
// Teléfono del anunciante: en el móvil llama; en el ordenador copia el número.
// Si la web no lo da sin registrar un contacto (idealista, fotocasa), abre el anuncio para verlo allí.
const props = defineProps<{ a: Pick<AnuncioApp, 'telefono' | 'url' | 'fuente'>, compacto?: boolean }>()
const toast = useToast()
const legible = computed(() => (props.a.telefono ?? '').replace(/^(\+34)?(\d{3})(\d{2})(\d{2})(\d{2})$/, (_, p, a, b, c, d) => `${p ? '+34 ' : ''}${a} ${b} ${c} ${d}`))
const web = computed(() => NOMBRE_WEB[props.a.fuente] ?? props.a.fuente)

async function pulsa(e: MouseEvent) {
  if (!props.a.telefono || window.matchMedia('(pointer: coarse)').matches) return // móvil: el enlace tel: llama
  e.preventDefault()
  await navigator.clipboard.writeText(props.a.telefono)
  toast.add({ title: `Copiado ${legible.value}`, description: 'Llama desde tu móvil.', icon: 'i-lucide-phone' })
}
</script>

<template>
  <UTooltip
    v-if="a.telefono"
    :text="`Llamar o copiar ${legible}`"
  >
    <UButton
      :href="`tel:${a.telefono}`"
      icon="i-lucide-phone"
      :label="compacto ? undefined : legible"
      size="sm"
      color="primary"
      :variant="compacto ? 'ghost' : 'soft'"
      :aria-label="`Llamar al ${legible}`"
      @click="pulsa"
    />
  </UTooltip>
  <UTooltip
    v-else-if="a.url"
    :text="`${web} solo enseña el teléfono en su anuncio`"
  >
    <UButton
      :to="a.url"
      target="_blank"
      icon="i-lucide-phone"
      :label="compacto ? undefined : `Ver teléfono en ${web}`"
      size="sm"
      color="neutral"
      :variant="compacto ? 'ghost' : 'outline'"
      :aria-label="`Ver teléfono en ${web}`"
    />
  </UTooltip>
</template>
