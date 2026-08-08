<script setup lang="ts">
import type { PairListItem } from '~/types'

const api = useApi()
const authStore = useAuthStore()

const pairs = ref<PairListItem[]>([])
const loading = ref(true)
const showChallenge = ref(false)
const challengeTarget = ref<PairListItem | null>(null)

async function load() {
  loading.value = true
  try {
    const { data } = await api.get<PairListItem[]>('/rankings/doubles')
    pairs.value = data
  } finally {
    loading.value = false
  }
}

onMounted(load)

const myPair = computed(
  () => pairs.value.find((p) => p.members.some((m) => m.id === authStore.player?.id)) ?? null
)

function openChallenge(target: PairListItem) {
  challengeTarget.value = target
  showChallenge.value = true
}

function onChallengeSubmitted() {
  showChallenge.value = false
  load()
}

function winRatePercent(p: PairListItem) {
  const total = p.wins + p.losses
  return total === 0 ? 0 : Math.round((p.wins / total) * 100)
}

function medalClass(rank: number) {
  if (rank === 1) return 'from-gold-300 to-gold-500 border-gold-400'
  if (rank === 2) return 'from-slate-200 to-slate-400 border-slate-300'
  if (rank === 3) return 'from-amber-500 to-amber-700 border-amber-500'
  return ''
}
</script>

<template>
  <div>
    <h1 class="page-title">👥 ペアランキング</h1>

    <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
    <ul v-else class="space-y-2">
      <li
        v-for="p in pairs"
        :key="p.id"
        class="card flex animate-fade-in items-center gap-3 px-4 py-3"
        :class="p.rank_position <= 3 && 'border-2 bg-gradient-to-r ' + medalClass(p.rank_position)"
      >
        <RankIcon :rank-position="p.rank_position" size="lg" />
        <div class="flex-1">
          <p class="font-bold text-forest-950">{{ p.rank_position }}位　{{ p.members.map((m) => m.name).join(' & ') }}</p>
          <p class="text-xs text-forest-600">
            相性 {{ p.compatibility_score }} ・ 勝率 {{ winRatePercent(p) }}% ({{ p.wins }}勝{{ p.losses }}敗)
          </p>
        </div>
        <button v-if="myPair && p.rank_position < myPair.rank_position" class="btn-gold px-2 py-1 text-xs" @click="openChallenge(p)">
          ⚔️ 挑戦
        </button>
      </li>
      <p v-if="!pairs.length" class="py-8 text-center text-white/60">ペアがいません</p>
    </ul>

    <ChallengeModal
      v-if="showChallenge && challengeTarget && myPair"
      match-type="doubles"
      :my-entity-id="myPair.id"
      :my-rank="myPair.rank_position"
      :candidates="pairs.map((p) => ({ id: p.id, name: p.members.map((m) => m.name).join(' & '), rank_position: p.rank_position }))"
      :default-defender-id="challengeTarget.id"
      @close="showChallenge = false"
      @submitted="onChallengeSubmitted"
    />
  </div>
</template>
