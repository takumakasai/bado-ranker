<script setup lang="ts">
import type { MatchType, PlayerListItem } from '~/types'

type SimpleParticipant = { id: number; name: string }

const props = defineProps<{
  matchType: MatchType
  challenger: PlayerListItem | SimpleParticipant
  opponent: PlayerListItem | SimpleParticipant
}>()

// ダブルス(ペア)の挑戦はランキングカードの情報を持たないため、シングルスのみリッチカードで表示する
function isPlayerListItem(p: PlayerListItem | SimpleParticipant): p is PlayerListItem {
  return 'player_type' in p
}

const emit = defineEmits<{ close: []; submitted: [] }>()

const api = useApi()
const { refresh } = useChallengeNotifications()
const submitting = ref(false)
const submitted = ref(false)
const errorMessages = ref<string[]>([])

async function sendChallenge() {
  submitting.value = true
  errorMessages.value = []
  try {
    await api.post('/challenges', {
      match_type: props.matchType,
      challenger_id: props.challenger.id,
      defender_id: props.opponent.id,
    })
    await refresh()
    submitted.value = true
  } catch (e: any) {
    errorMessages.value = e?.response?.data?.errors ?? ['挑戦の送信に失敗しました']
  } finally {
    submitting.value = false
  }
}

function closeAfterSubmit() {
  emit('submitted')
}
</script>

<template>
  <div class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
    <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="emit('close')">
    <div v-if="submitted" class="card w-full max-w-xl animate-pop p-6">
      <h3 class="text-outline mb-2 text-lg font-bold text-forest-900">⚔️ 挑戦を申し込みました</h3>
      <p class="mb-4 text-sm text-forest-600">{{ opponent.name }} さんの承認をお待ちください。</p>
      <button class="btn-primary w-full" @click="closeAfterSubmit">閉じる</button>
    </div>
    <div v-else class="card w-full max-w-xl animate-pop p-6">
      <h3 class="text-outline mb-4 text-center text-lg font-bold text-forest-900">⚔️ チャレンジ確認</h3>

      <div class="space-y-1">
        <PlayerRankCard v-if="isPlayerListItem(opponent)" :player="opponent" border-class="!border-gold-400" />
        <div v-else class="card flex items-center border-2 border-gold-400 px-4 py-3 shadow-sm">
          <span class="font-bold text-forest-900">{{ opponent.name }}</span>
        </div>

        <div class="relative flex items-center justify-center py-1">
          <div class="h-px flex-1 bg-forest-200" />
          <span
            class="mx-3 shrink-0 rounded-full border-2 border-red-800 bg-red-600 px-4 py-1 text-sm font-extrabold text-white shadow-md"
          >
            VS
          </span>
          <div class="h-px flex-1 bg-forest-200" />
        </div>

        <PlayerRankCard
          v-if="isPlayerListItem(challenger)"
          :player="challenger"
          is-me
          :highlight-ring="false"
          border-class="!border-sky-400"
        />
        <div v-else class="card flex items-center border-2 border-sky-400 px-4 py-3 shadow-sm">
          <span class="font-bold text-forest-900">{{ challenger.name }}</span>
        </div>
      </div>

      <p class="my-4 text-center text-sm text-forest-600">{{ opponent.name }} さんに挑戦を申し込みます。よろしいですか？</p>

      <ul v-if="errorMessages.length" class="mb-3 space-y-0.5 text-sm text-red-600">
        <li v-for="msg in errorMessages" :key="msg">・{{ msg }}</li>
      </ul>

      <div class="grid grid-cols-2 gap-3">
        <button class="btn-ghost" :disabled="submitting" @click="emit('close')">キャンセル</button>
        <button class="btn-primary" :disabled="submitting" @click="sendChallenge">
          {{ submitting ? '送信中...' : '⚔️ 挑戦を送る' }}
        </button>
      </div>
    </div>
    </div>
  </div>
</template>
