<script setup lang="ts">
import type { MatchType } from '~/types'

const props = defineProps<{
  matchType: MatchType
  challengerId: number
  opponent: { id: number; name: string }
}>()

const emit = defineEmits<{ close: []; submitted: [] }>()

const api = useApi()
const { refresh } = useChallengeNotifications()
const submitting = ref(false)
const errorMessages = ref<string[]>([])

async function sendChallenge() {
  submitting.value = true
  errorMessages.value = []
  try {
    await api.post('/challenges', {
      match_type: props.matchType,
      challenger_id: props.challengerId,
      defender_id: props.opponent.id,
    })
    await refresh()
    emit('submitted')
  } catch (e: any) {
    errorMessages.value = e?.response?.data?.errors ?? ['挑戦の送信に失敗しました']
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <div class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
    <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="emit('close')">
    <div class="card w-full max-w-sm animate-pop p-6">
      <h3 class="mb-2 text-lg font-bold text-forest-900">⚔️ チャレンジ確認</h3>
      <p class="mb-4 text-sm text-forest-600">{{ opponent.name }} さんに挑戦を申し込みます。よろしいですか？</p>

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
