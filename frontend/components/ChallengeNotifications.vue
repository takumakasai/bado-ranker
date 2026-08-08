<script setup lang="ts">
const { asChallenger, asDefender, refresh } = useChallengeNotifications()
const api = useApi()
const acting = ref<number | null>(null)

let timer: ReturnType<typeof setInterval> | undefined

onMounted(() => {
  refresh()
  timer = setInterval(refresh, 6000)
})

onUnmounted(() => {
  if (timer) clearInterval(timer)
})

async function act(id: number, action: string, body?: Record<string, unknown>) {
  acting.value = id
  try {
    await api.patch(`/challenges/${id}/${action}`, body)
    await refresh()
  } finally {
    acting.value = null
  }
}

const defenderInvited = computed(() => asDefender.value.filter((c) => c.status === 'invited'))
const defenderReported = computed(() => asDefender.value.filter((c) => c.status === 'result_reported'))
const challengerInvited = computed(() => asChallenger.value.filter((c) => c.status === 'invited'))
const challengerAccepted = computed(() => asChallenger.value.filter((c) => c.status === 'accepted'))
const challengerDenied = computed(() => asChallenger.value.filter((c) => c.status === 'result_denied'))
const challengerReported = computed(() => asChallenger.value.filter((c) => c.status === 'result_reported'))
const challengerRejected = computed(() => asChallenger.value.filter((c) => c.status === 'rejected'))

const hasAny = computed(
  () =>
    defenderInvited.value.length ||
    defenderReported.value.length ||
    challengerInvited.value.length ||
    challengerAccepted.value.length ||
    challengerDenied.value.length ||
    challengerReported.value.length ||
    challengerRejected.value.length
)
</script>

<template>
  <div v-if="hasAny" class="mb-4 space-y-2">
    <div
      v-for="c in defenderInvited"
      :key="'di' + c.id"
      class="card animate-slide-up border-2 border-gold-400 p-3"
    >
      <p class="text-sm font-semibold text-forest-900">⚔️ {{ c.challenger_name }} さんから挑戦が届いています</p>
      <div class="mt-2 flex gap-2">
        <button class="btn-primary flex-1 text-sm" :disabled="acting === c.id" @click="act(c.id, 'accept')">承諾</button>
        <button class="btn-ghost flex-1 text-sm" :disabled="acting === c.id" @click="act(c.id, 'reject')">拒否</button>
      </div>
    </div>

    <div
      v-for="c in defenderReported"
      :key="'dr' + c.id"
      class="card animate-slide-up border-2 border-gold-400 p-3"
    >
      <p class="text-sm font-semibold text-forest-900">
        📋 {{ c.challenger_name }} さんが「{{ c.challenger_won ? '勝利' : '敗北' }}」を報告しました
      </p>
      <div class="mt-2 flex gap-2">
        <button class="btn-primary flex-1 text-sm" :disabled="acting === c.id" @click="act(c.id, 'confirm_result')">承認</button>
        <button class="btn-ghost flex-1 text-sm" :disabled="acting === c.id" @click="act(c.id, 'deny_result')">否認</button>
      </div>
    </div>

    <div v-for="c in challengerInvited" :key="'ci' + c.id" class="card animate-fade-in p-3 text-sm text-forest-600">
      ⏳ {{ c.defender_name }} さんへの挑戦、承認待ちです
    </div>

    <div
      v-for="c in challengerAccepted"
      :key="'ca' + c.id"
      class="card animate-slide-up border-2 border-gold-400 p-3"
    >
      <p class="text-sm font-semibold text-forest-900">🏸 {{ c.defender_name }} さんが承諾しました！結果を選択してください</p>
      <div class="mt-2 grid grid-cols-2 gap-2">
        <button
          class="btn-primary text-sm"
          :disabled="acting === c.id"
          @click="act(c.id, 'report_result', { challenger_won: true })"
        >
          🏆 勝った
        </button>
        <button
          class="btn-ghost text-sm"
          :disabled="acting === c.id"
          @click="act(c.id, 'report_result', { challenger_won: false })"
        >
          😢 負けた
        </button>
      </div>
    </div>

    <div
      v-for="c in challengerDenied"
      :key="'cd' + c.id"
      class="card animate-slide-up border-2 border-red-400 p-3"
    >
      <p class="text-sm font-semibold text-forest-900">⚠️ {{ c.defender_name }} さんに結果を否認されました。再度選択してください</p>
      <div class="mt-2 grid grid-cols-2 gap-2">
        <button
          class="btn-primary text-sm"
          :disabled="acting === c.id"
          @click="act(c.id, 'report_result', { challenger_won: true })"
        >
          🏆 勝った
        </button>
        <button
          class="btn-ghost text-sm"
          :disabled="acting === c.id"
          @click="act(c.id, 'report_result', { challenger_won: false })"
        >
          😢 負けた
        </button>
      </div>
    </div>

    <div v-for="c in challengerReported" :key="'crr' + c.id" class="card animate-fade-in p-3 text-sm text-forest-600">
      ⏳ 結果を送信しました。{{ c.defender_name }} さんの確認待ちです
    </div>

    <div
      v-for="c in challengerRejected"
      :key="'cj' + c.id"
      class="card animate-slide-up border-2 border-red-400 p-3"
    >
      <p class="text-sm font-semibold text-forest-900">❌ {{ c.defender_name }} さんに挑戦を拒否されました</p>
      <button class="btn-ghost mt-2 w-full text-sm" :disabled="acting === c.id" @click="act(c.id, 'acknowledge')">閉じる</button>
    </div>
  </div>
</template>
