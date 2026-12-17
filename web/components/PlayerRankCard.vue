<script setup lang="ts">
import type { PlayerListItem } from '~/types'

const props = withDefaults(
  defineProps<{
    player: PlayerListItem
    isMe?: boolean
    clickable?: boolean
    overlayLabel?: string
    overlayColor?: 'red' | 'green'
    borderClass?: string
    highlightRing?: boolean
    showMedalStyle?: boolean
    showStats?: boolean
    showFeaturedBadges?: boolean
    showCardFrame?: boolean
    compactRank?: boolean
  }>(),
  { highlightRing: true, showMedalStyle: true, showStats: true, showFeaturedBadges: true, showCardFrame: true, compactRank: false }
)

const emit = defineEmits<{ click: [] }>()

const CROWN_ICONS: Record<number, string> = {
  1: '/images/ranks/crown_first.png',
  2: '/images/ranks/crown_second.png',
  3: '/images/ranks/crown_third.png',
}

function medalClass(rank: number) {
  if (rank === 1) return 'card-rank-1 !border-gold-400'
  if (rank === 2) return 'card-rank-2 !border-slate-300'
  if (rank === 3) return 'card-rank-3 !border-amber-500'
  return ''
}

function rankBadgeClass(rank: number) {
  if (rank === 1) return 'border-gold-400 bg-gradient-to-br from-gold-100 to-gold-200'
  if (rank === 2) return 'border-slate-300 bg-gradient-to-br from-slate-100 to-slate-200'
  if (rank === 3) return 'border-amber-500 bg-gradient-to-br from-amber-100 to-amber-200'
  if (rank <= 10) return 'border-gold-300 bg-gold-50 text-gold-700'
  if (rank <= 30) return 'border-slate-300 bg-slate-50 text-slate-600'
  return 'border-amber-300 bg-amber-50 text-amber-700'
}

function statColorClass(rank: string) {
  if (rank === 'A') return 'text-red-600'
  if (rank === 'B') return 'text-green-600'
  if (rank === 'C') return 'text-blue-600'
  return 'text-forest-500'
}

const overlayBadgeClass = computed(() =>
  props.overlayColor === 'green' ? 'border-green-800 bg-green-600' : 'border-red-800 bg-red-600'
)
</script>

<template>
  <div
    class="relative flex flex-wrap animate-fade-in gap-3 transition-transform"
    :class="[
      showCardFrame && 'card border-2 border-transparent px-4 py-3 shadow-lg shadow-black/15',
      player.rank_position <= 3 && showMedalStyle && medalClass(player.rank_position),
      isMe && highlightRing && 'ring-4 ring-sky-400 ring-offset-2 ring-offset-cyan-100',
      clickable && 'cursor-pointer hover:-translate-y-0.5 hover:shadow-xl',
      borderClass,
    ]"
    @click="clickable && emit('click')"
  >
    <span
      v-if="overlayLabel"
      class="absolute -left-2 -top-2 z-10 rounded-full border-2 px-3 py-0.5 text-xs font-extrabold text-white shadow-md"
      :class="overlayBadgeClass"
    >
      {{ overlayLabel }}
    </span>

    <div
      class="flex shrink-0 items-center justify-center rounded-xl border-2 shadow-sm"
      :class="[rankBadgeClass(player.rank_position), compactRank ? 'h-[48px] w-[48px]' : 'h-[86px] w-[86px]']"
    >
      <img
        v-if="CROWN_ICONS[player.rank_position]"
        :src="CROWN_ICONS[player.rank_position]"
        :alt="`${player.rank_position}位`"
        :class="compactRank ? 'h-[40px] w-[40px]' : 'h-[72px] w-[72px]'"
        class="object-contain"
      />
      <span v-else class="font-extrabold" :class="compactRank ? 'text-sm' : 'text-xl'">{{ player.rank_position }}</span>
    </div>
    <div class="hidden h-[86px] w-[86px] shrink-0 items-center justify-center overflow-hidden rounded-xl border-2 border-forest-200 bg-white/70 shadow-sm">
      <img v-if="player.photo_url" :src="player.photo_url" :alt="player.name" class="h-[44px] w-[44px] object-contain" />
      <i v-else class="mdi mdi-account text-4xl text-forest-300" />
    </div>
    <div class="flex min-w-0 flex-1 items-center gap-3">
      <div class="flex min-w-0 flex-1 flex-col gap-2">
        <p class="flex min-w-0 items-center justify-between gap-2 rounded-lg border border-black/5 bg-white/70 px-2 py-1 shadow-sm">
          <span class="min-w-0 truncate font-bold" :class="player.rank_position <= 3 ? 'text-forest-950' : 'text-forest-900'">
            {{ player.name }}
            <span v-if="isMe" class="rounded-full bg-sky-500 px-2 py-0.5 text-[10px] font-bold text-white align-middle">あなた</span>
          </span>
          <span class="flex shrink-0 items-center gap-1 text-xs" :class="player.rank_position <= 3 ? 'text-forest-800' : 'text-forest-500'">
            <img v-if="playerTypeIcon(player.player_type)" :src="playerTypeIcon(player.player_type)" class="h-4 w-4 object-contain" />
            {{ playerTypeLabel(player.player_type) }}
          </span>
        </p>
        <div v-if="showStats || showFeaturedBadges" class="flex items-center justify-between gap-2">
          <p
            v-if="showStats"
            class="flex shrink-0 items-center gap-3 rounded-lg border border-black/5 bg-white/70 px-2 py-1 text-xl font-semibold shadow-sm"
          >
            <span class="flex items-center gap-0.5"><i class="mdi mdi-sword text-black" /><span class="text-outline" :class="statColorClass(statRank(player.stat_attack))">{{ statRank(player.stat_attack) }}</span></span>
            <span class="flex items-center gap-0.5"><i class="mdi mdi-shield text-black" /><span class="text-outline" :class="statColorClass(statRank(player.stat_defense))">{{ statRank(player.stat_defense) }}</span></span>
            <span class="flex items-center gap-0.5"><i class="mdi mdi-shoe-sneaker text-black" /><span class="text-outline" :class="statColorClass(statRank(player.stat_speed))">{{ statRank(player.stat_speed) }}</span></span>
            <span class="flex items-center gap-0.5"><i class="mdi mdi-scale-balance text-black" /><span class="text-outline" :class="statColorClass(statRank(player.stat_mental))">{{ statRank(player.stat_mental) }}</span></span>
          </p>
          <div
            v-if="showFeaturedBadges"
            class="flex h-[38px] shrink-0 items-center justify-end gap-1 rounded-lg border border-black/5 bg-white/70 px-2 shadow-sm"
          >
            <template v-for="i in 3" :key="i">
              <BadgeIcon
                v-if="player.featured_badges[i - 1]"
                :badge="player.featured_badges[i - 1]"
                size="sm"
                class="shrink-0 scale-[0.8] hover:!scale-[0.8]"
              />
              <div
                v-else
                class="flex h-10 w-10 shrink-0 scale-[0.8] items-center justify-center rounded-full border-2 border-dashed border-gray-300 bg-gray-100 text-[9px] text-gray-400"
              >
                未設定
              </div>
            </template>
          </div>
        </div>
      </div>
      <slot name="action" />
    </div>

    <div v-if="$slots.details" class="w-full border-t border-black/10 pt-3">
      <slot name="details" />
    </div>
  </div>
</template>
