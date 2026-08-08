<script setup lang="ts">
import type { Badge } from '~/types'

defineProps<{ badge: Badge }>()
const emit = defineEmits<{ close: [] }>()
</script>

<template>
  <div class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/70">
    <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="emit('close')">
    <div
      class="relative w-full max-w-xs animate-pop rounded-3xl border-2 border-gold-400 bg-gradient-to-br from-forest-900 to-forest-950 p-8 text-center shadow-2xl"
    >
      <div class="absolute inset-0 overflow-hidden rounded-3xl">
        <div class="absolute inset-0 -translate-x-full animate-shine bg-gradient-to-r from-transparent via-white/30 to-transparent" />
      </div>
      <p class="relative mb-2 text-sm font-semibold tracking-widest text-gold-300">BADGE GET !!</p>
      <div
        class="relative mx-auto mb-4 flex h-24 w-24 animate-pop items-center justify-center rounded-full border-4 border-gold-400 bg-gradient-to-br from-gold-200 to-gold-400 text-5xl shadow-lg shadow-gold-500/50"
      >
        {{ badge.icon }}
      </div>
      <h3 class="relative text-lg font-bold text-white">{{ badge.name }}</h3>
      <p class="relative mt-1 text-sm text-white/70">{{ badge.description }}</p>
      <button class="btn-gold relative mt-6 w-full" @click="emit('close')">閉じる</button>
    </div>
    </div>
  </div>
</template>
