<script setup lang="ts">
import type { Badge } from '~/types'

const props = withDefaults(
  defineProps<{
    badge: Badge
    acquired?: boolean
    size?: 'sm' | 'md' | 'lg'
  }>(),
  { acquired: true, size: 'md' }
)

const sizeClass = computed(
  () => ({ sm: 'w-10 h-10 text-xl', md: 'w-14 h-14 text-2xl', lg: 'w-20 h-20 text-4xl' }[props.size])
)
</script>

<template>
  <div
    class="group relative flex items-center justify-center rounded-full border-2 transition-all duration-300"
    :class="[
      sizeClass,
      acquired
        ? 'border-gold-400 bg-gradient-to-br from-gold-200 to-gold-400 shadow-md shadow-gold-500/40 hover:scale-110'
        : 'grayscale border-white/20 bg-white/5 opacity-40 hover:opacity-60',
    ]"
    :title="badge.name"
  >
    <span>{{ badge.icon }}</span>
    <div
      class="pointer-events-none absolute bottom-full left-1/2 z-10 mb-1 -translate-x-1/2 whitespace-nowrap rounded bg-forest-950 px-2 py-1 text-xs text-white opacity-0 shadow transition-opacity group-hover:opacity-100"
    >
      {{ badge.name }}
    </div>
  </div>
</template>
