<script setup lang="ts">
import type { PlayerListItem } from '~/types'

const api = useApi()
const authStore = useAuthStore()

const players = ref<PlayerListItem[]>([])
const loading = ref(true)
const showChallenge = ref(false)
const challengeTarget = ref<PlayerListItem | null>(null)

async function load() {
  loading.value = true
  try {
    const { data } = await api.get<PlayerListItem[]>('/rankings/singles')
    players.value = data
  } finally {
    loading.value = false
  }
}

onMounted(load)

function openChallenge(target: PlayerListItem) {
  challengeTarget.value = target
  showChallenge.value = true
}

function onChallengeSubmitted() {
  showChallenge.value = false
}

function medalClass(rank: number) {
  if (rank === 1) return 'from-gold-300 to-gold-500 border-gold-400'
  if (rank === 2) return 'from-slate-200 to-slate-400 border-slate-300'
  if (rank === 3) return 'from-amber-500 to-amber-700 border-amber-500'
  return ''
}

function isMe(p: PlayerListItem) {
  return authStore.player?.id === p.id
}
</script>

<template>
  <div>
    <h1 class="page-title">🏆 個人ランキング</h1>

    <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
    <ul v-else class="space-y-2">
      <li
        v-for="p in players"
        :key="p.id"
        class="card flex animate-fade-in cursor-pointer items-center gap-3 px-4 py-3 transition-transform hover:-translate-y-0.5 hover:shadow-lg"
        :class="[
          p.rank_position <= 3 && 'border-2 bg-gradient-to-r ' + medalClass(p.rank_position),
          isMe(p) && 'ring-4 ring-sky-400 ring-offset-2 ring-offset-forest-950',
        ]"
        @click="navigateTo(`/players/${p.id}`)"
      >
        <RankIcon :rank-position="p.rank_position" size="lg" />
        <div class="flex-1">
          <p class="font-bold" :class="p.rank_position <= 3 ? 'text-forest-950' : 'text-forest-900'">
            {{ p.rank_position }}位　{{ p.name }}
            <span v-if="isMe(p)" class="ml-1 rounded-full bg-sky-500 px-2 py-0.5 text-[10px] font-bold text-white align-middle">あなた</span>
          </p>
          <p class="text-xs" :class="p.rank_position <= 3 ? 'text-forest-800' : 'text-forest-500'">
            {{ playerTypeIcon(p.player_type) }} {{ playerTypeLabel(p.player_type) }}
          </p>
          <p class="mt-0.5 flex gap-2 text-xs" :class="p.rank_position <= 3 ? 'text-forest-700' : 'text-forest-500'">
            <span>⚔️{{ statRank(p.stat_attack) }}</span>
            <span>🛡️{{ statRank(p.stat_defense) }}</span>
            <span>⚖️{{ statRank(p.stat_technique) }}</span>
          </p>
        </div>
        <div class="flex gap-1">
          <BadgeIcon v-for="b in p.featured_badges" :key="b.id" :badge="b" size="sm" />
        </div>
        <button
          v-if="authStore.player && p.rank_position < authStore.player.rank_position"
          class="btn-gold px-2 py-1 text-xs"
          @click.stop="openChallenge(p)"
        >
          ⚔️ 挑戦
        </button>
      </li>
      <p v-if="!players.length" class="py-8 text-center text-white/60">プレイヤーがいません</p>
    </ul>

    <ChallengeModal
      v-if="showChallenge && challengeTarget && authStore.player"
      match-type="singles"
      :challenger-id="authStore.player.id"
      :opponent="{ id: challengeTarget.id, name: challengeTarget.name }"
      @close="showChallenge = false"
      @submitted="onChallengeSubmitted"
    />
  </div>
</template>
