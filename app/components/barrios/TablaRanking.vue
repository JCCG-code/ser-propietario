<script setup lang="ts">
import { h, resolveComponent } from 'vue'
import type { TableColumn } from '@nuxt/ui'
import type { Column } from '@tanstack/vue-table'

const UBadge = resolveComponent('UBadge')
const UButton = resolveComponent('UButton')
const UIcon = resolveComponent('UIcon')
const NuxtLink = resolveComponent('NuxtLink')

const { filas, modo } = useBarrios()
const busqueda = ref('')
const sorting = ref([{ id: 'puesto', desc: false }])

function cabecera(label: string, ayuda?: string) {
  return ({ column }: { column: Column<Fila> }) => {
    const s = column.getIsSorted()
    return h(UButton, {
      color: 'neutral',
      variant: 'ghost',
      label,
      title: ayuda,
      icon: s ? (s === 'asc' ? 'i-lucide-arrow-up-narrow-wide' : 'i-lucide-arrow-down-wide-narrow') : 'i-lucide-arrow-up-down',
      class: '-mx-2.5',
      onClick: () => column.toggleSorting(s === 'asc')
    })
  }
}

const sub = (v: number) => h(UBadge, { label: String(Math.round(v)), color: colorNota(v), variant: 'subtle', class: 'tabular-nums' })

const columns: TableColumn<Fila>[] = [
  {
    accessorKey: 'puesto',
    header: cabecera('#'),
    cell: ({ row }) => {
      const d = row.original.puestoOriginal - row.original.puesto
      return h('div', { class: 'flex items-center gap-1 tabular-nums' }, [
        h('span', { class: 'font-semibold text-highlighted' }, String(row.original.puesto)),
        d !== 0
          ? h('span', { class: `flex items-center text-xs ${d > 0 ? 'text-success' : 'text-error'}`, title: `Puesto con los pesos de serie: ${row.original.puestoOriginal}` }, [
              h(UIcon, { name: d > 0 ? 'i-lucide-arrow-up' : 'i-lucide-arrow-down', class: 'size-3' }), String(Math.abs(d))
            ])
          : null
      ])
    }
  },
  {
    accessorKey: 'nombre',
    header: cabecera('Zona'),
    cell: ({ row }) => h('div', {}, [
      h('div', { class: 'flex items-center gap-1' }, [
        h(NuxtLink, { to: `/motor/${row.original.slug}`, class: 'font-medium text-highlighted hover:text-primary' }, () => row.original.nombre),
        h(UButton, { 'to': enlaceMaps(row.original.nombre), 'target': '_blank', 'icon': 'i-lucide-map', 'size': 'xs', 'color': 'neutral', 'variant': 'link', 'class': 'p-0', 'title': 'Ver en Google Maps', 'aria-label': `Ver ${row.original.nombre} en Google Maps` })
      ]),
      h('p', { class: 'text-xs text-muted' }, row.original.tipo === 'barrio' ? row.original.distrito : 'Pedanía')
    ])
  },
  {
    accessorKey: 'nota',
    header: cabecera('Nota'),
    cell: ({ row }) => h('span', { class: 'text-base font-bold tabular-nums text-highlighted' }, num(row.original.nota, 1))
  },
  { accessorKey: 'construccion', header: cabecera('Constr.', 'Construcción'), cell: ({ row }) => sub(row.original.construccion) },
  {
    accessorKey: 'precio',
    header: cabecera('Precio'),
    cell: ({ row }) => h('div', { class: 'flex items-center gap-2' }, [sub(row.original.precio), h('span', { class: 'text-xs text-muted tabular-nums' }, `${num(row.original.eur_m2)} €/m²`)])
  },
  { accessorKey: 'seguridad', header: cabecera('Seg.', 'Seguridad'), cell: ({ row }) => sub(row.original.seguridad) },
  {
    accessorKey: 'acceso',
    header: cabecera('Acceso'),
    cell: ({ row }) => h('div', { class: 'flex items-center gap-2' }, [
      sub(row.original.acceso),
      h('span', { class: 'text-xs text-muted tabular-nums', title: `Andando a Tendillas · coche a la vía rápida más cercana (${row.original.via})` }, `${row.original.andar_min}′ a pie · ${num(row.original.via_min)}′ coche`)
    ])
  },
  { accessorKey: 'vidaRecalc', header: cabecera('Vida', 'Resto de vida: ruido, servicios, árboles'), cell: ({ row }) => sub(row.original.vidaRecalc) },
  {
    accessorKey: 'resta',
    header: cabecera('Riesgo', 'Puntos restados por zona inundable y suelo rústico'),
    cell: ({ row }) => row.original.resta >= 0.5
      ? h(UBadge, { label: `−${num(row.original.resta, 1)}`, color: row.original.resta >= 5 ? 'error' : 'warning', variant: 'soft', icon: 'i-lucide-triangle-alert', class: 'tabular-nums' })
      : h('span', { class: 'text-dimmed' }, '—')
  }
]
</script>

<template>
  <div class="space-y-4">
    <div class="flex flex-wrap items-center gap-3">
      <UInput
        v-model="busqueda"
        icon="i-lucide-search"
        placeholder="Buscar zona o distrito…"
        class="w-full sm:w-72"
      />
      <span class="text-sm text-muted">
        {{ filas.length }} {{ modo === 'piso' ? 'zonas' : 'zonas con casas' }} · pulsa una zona para ver su ficha
      </span>
    </div>
    <UTable
      v-model:sorting="sorting"
      v-model:global-filter="busqueda"
      :data="filas"
      :columns="columns"
      sticky
      class="max-h-[75vh] rounded-lg border border-default"
    />
  </div>
</template>
