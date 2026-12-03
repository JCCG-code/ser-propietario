<script setup lang="ts">
// Un comando para pegar en Claude Code (p. ej. «/vivienda analiza idealista:123»), con botón de copiar.
const props = defineProps<{ comando: string }>()
const toast = useToast()
const copiado = ref(false)
async function copia() {
  await navigator.clipboard.writeText(props.comando)
  copiado.value = true
  toast.add({ title: 'Copiado', description: 'Pégalo en Claude Code.', icon: 'i-lucide-clipboard-check' })
  setTimeout(() => (copiado.value = false), 2000)
}
</script>

<template>
  <button
    type="button"
    class="group inline-flex max-w-full items-center gap-2 rounded-md border border-default bg-elevated px-2 py-1 font-mono text-sm text-highlighted hover:border-primary"
    :title="`Copiar «${comando}»`"
    @click.stop.prevent="copia"
  >
    <span class="truncate">{{ comando }}</span>
    <UIcon
      :name="copiado ? 'i-lucide-check' : 'i-lucide-copy'"
      class="size-4 shrink-0 text-muted group-hover:text-primary"
    />
  </button>
</template>
