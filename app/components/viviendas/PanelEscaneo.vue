<script setup lang="ts">
// Botón «Escanear» y estado de la extensión. El progreso se ve en la barra fija bajo la cabecera (BarraEscaneo).
const { enCurso, lanzando, lanza } = useEscaneo()
const { version, comprobada } = useExtension()
</script>

<template>
  <div class="flex items-center gap-1">
    <UButton
      :label="enCurso ? 'Escaneando…' : 'Escanear'"
      icon="i-lucide-radar"
      :loading="lanzando || enCurso"
      :disabled="enCurso"
      @click="lanza()"
    />
    <UTooltip :text="version ? `Extensión conectada (v${version})` : 'Extensión no detectada'">
      <UButton
        to="/ajustes#extension"
        icon="i-lucide-puzzle"
        color="neutral"
        variant="ghost"
        :aria-label="version ? 'Extensión conectada' : 'Extensión no detectada'"
      >
        <template #trailing>
          <span
            class="size-2 rounded-full"
            :class="version ? 'bg-success' : comprobada ? 'bg-error' : 'bg-muted'"
          />
        </template>
      </UButton>
    </UTooltip>
  </div>
</template>
