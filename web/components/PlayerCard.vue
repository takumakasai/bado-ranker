<script setup lang="ts">
import type { PlayerDetail } from '~/types'

const props = defineProps<{ player: PlayerDetail }>()

const featuredBadges = computed(() =>
  [...props.player.badges]
    .filter((b) => b.featured_position)
    .sort((a, b) => (a.featured_position ?? 0) - (b.featured_position ?? 0))
)

const gradient = computed(() => backgroundThemeGradient(props.player.background_theme))
</script>

<template>
  <div
    class="relative animate-slide-up overflow-hidden rounded-3xl border border-gold-400/40 bg-gradient-to-br p-6 shadow-xl"
    :class="gradient"
  >
    <div class="absolute inset-0 bg-[radial-gradient(circle_at_top_right,_#d4af37,_transparent_60%)] opacity-20" />

    <div class="relative flex items-center gap-4">
      <div class="relative">
        <img
          v-if="player.photo_url"
          :src="player.photo_url"
          :alt="player.name"
          class="h-20 w-20 rounded-full border-2 border-gold-400 object-cover shadow-lg"
        />
        <div v-else class="flex h-20 w-20 items-center justify-center rounded-full border-2 border-gold-400 bg-forest-800 text-3xl">
          🏸
        </div>
        <RankIcon
          :rank-position="player.rank_position"
          size="md"
          class="absolute -bottom-1 -right-1 rounded-full bg-forest-950 p-1"
        />
      </div>

      <div class="flex-1">
        <h2 class="text-xl font-bold text-white">{{ player.name }}</h2>
        <p class="text-sm text-gold-300">
          {{ playerTypeIcon(player.player_type) }} {{ playerTypeLabel(player.player_type) }}
        </p>
        <p class="text-xs text-white/70">現在 {{ player.rank_position }} 位</p>
      </div>
    </div>

    <div class="relative mt-4 flex justify-center gap-3">
      <div v-for="i in 3" :key="i" class="flex flex-col items-center gap-1">
        <BadgeIcon v-if="featuredBadges[i - 1]" :badge="featuredBadges[i - 1]" :acquired="true" size="md" />
        <div
          v-else
          class="flex h-14 w-14 items-center justify-center rounded-full border-2 border-dashed border-white/20 text-xs text-white/30"
        >
          未設定
        </div>
      </div>
    </div>
  </div>
</template>
