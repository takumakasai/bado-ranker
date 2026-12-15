<script setup lang="ts">
import type { PlayerListItem } from '~/types'

const api = useApi()
const authStore = useAuthStore()
const { asChallenger, refresh: refreshChallenges } = useChallengeNotifications()

const players = ref<PlayerListItem[]>([])
const loading = ref(true)
const showChallenge = ref(false)
const challengeTarget = ref<PlayerListItem | null>(null)
const cancelingId = ref<number | null>(null)
const showCancelled = ref(false)

const pendingChallenge = computed(() =>
  asChallenger.value.find((c) => c.status === 'invited' && c.match_type === 'singles')
)

function isPendingDefender(p: PlayerListItem) {
  return pendingChallenge.value?.defender_id === p.id
}

function isChallenging(p: PlayerListItem) {
  return !!pendingChallenge.value && isMe(p)
}

function canChallengeByRank(p: PlayerListItem) {
  return !!(authStore.player && p.rank_position < authStore.player.rank_position)
}

async function cancelChallenge() {
  if (!pendingChallenge.value) return
  cancelingId.value = pendingChallenge.value.id
  try {
    await api.patch(`/challenges/${pendingChallenge.value.id}/cancel`)
    await refreshChallenges()
    showCancelled.value = true
  } finally {
    cancelingId.value = null
  }
}

async function load() {
  loading.value = true
  try {
    const { data } = await api.get<PlayerListItem[]>('/rankings/singles')
    players.value = data
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  load()
  refreshChallenges()
})

function openChallenge(target: PlayerListItem) {
  challengeTarget.value = target
  showChallenge.value = true
}

const myListItem = computed(() => players.value.find((p) => isMe(p)) ?? null)

function onChallengeSubmitted() {
  showChallenge.value = false
}

function isMe(p: PlayerListItem) {
  return authStore.player?.id === p.id
}
</script>

<template>
  <div>
    <h1 class="page-title">🏆 個人ランキング</h1>

    <div
      class="rounded-2xl border border-black/10 bg-white bg-center bg-no-repeat p-4 shadow-lg"
      style="background-image: url('/images/background_white.jpg'); background-size: 100% 100%"
    >
      <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
      <ul v-else class="space-y-2">
        <li v-for="p in players" :key="p.id">
          <PlayerRankCard
            :player="p"
            :is-me="isMe(p)"
            clickable
            :overlay-label="isPendingDefender(p) ? 'VS' : isChallenging(p) ? '挑戦中' : undefined"
            :overlay-color="isPendingDefender(p) ? 'red' : 'green'"
            @click="navigateTo(`/players/${p.id}`)"
          >
            <template #action>
              <button
                v-if="isPendingDefender(p)"
                class="btn-danger shrink-0"
                :disabled="cancelingId === pendingChallenge?.id"
                @click.stop="cancelChallenge"
              >
                挑戦取消
              </button>
              <button
                v-else
                class="btn-vs shrink-0"
                :class="[
                  !canChallengeByRank(p) && 'invisible',
                  canChallengeByRank(p) && !!pendingChallenge && '!border-gray-400 !bg-gray-400 !text-gray-100 shadow-none hover:!bg-gray-400',
                ]"
                :disabled="!canChallengeByRank(p) || !!pendingChallenge"
                @click.stop="openChallenge(p)"
              >
                挑戦する
              </button>
            </template>
          </PlayerRankCard>
        </li>
        <p v-if="!players.length" class="py-8 text-center text-forest-400">プレイヤーがいません</p>
      </ul>
    </div>

    <ChallengeModal
      v-if="showChallenge && challengeTarget && myListItem"
      match-type="singles"
      :challenger="myListItem"
      :opponent="challengeTarget"
      @close="showChallenge = false"
      @submitted="onChallengeSubmitted"
    />

    <div v-if="showCancelled" class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
      <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="showCancelled = false">
        <div class="card w-full max-w-sm animate-pop p-6">
          <h3 class="mb-2 text-lg font-bold text-forest-900">🚫 挑戦を取り消しました</h3>
          <p class="mb-4 text-sm text-forest-600">挑戦を取り消しました。また改めて挑戦できます。</p>
          <button class="btn-primary w-full" @click="showCancelled = false">閉じる</button>
        </div>
      </div>
    </div>
  </div>
</template>
