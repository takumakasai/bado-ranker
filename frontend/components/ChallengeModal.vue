<script setup lang="ts">
import type { MatchType } from '~/types'

const props = defineProps<{
  matchType: MatchType
  myEntityId: number
  myRank: number
  candidates: { id: number; name: string; rank_position: number }[]
  defaultDefenderId?: number
}>()

const emit = defineEmits<{ close: []; submitted: [] }>()

const api = useApi()
const defenderId = ref<number | null>(props.defaultDefenderId ?? null)
const submitting = ref(false)
const errorMessages = ref<string[]>([])

// 下位 -> 上位のみチャレンジ可能 (rank_positionが小さいほど上位)
const eligibleCandidates = computed(() => props.candidates.filter((c) => c.rank_position < props.myRank))

async function submitResult(won: boolean) {
  if (!defenderId.value) {
    errorMessages.value = ['対戦相手を選択してください']
    return
  }
  submitting.value = true
  errorMessages.value = []
  try {
    await api.post('/challenges', {
      match_type: props.matchType,
      challenger_id: props.myEntityId,
      defender_id: defenderId.value,
      challenger_won: won,
    })
    emit('submitted')
  } catch (e: any) {
    errorMessages.value = e?.response?.data?.errors ?? ['登録に失敗しました']
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <div class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
    <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="emit('close')">
    <div class="card w-full max-w-sm animate-pop p-6">
      <h3 class="mb-4 text-lg font-bold text-forest-900">⚔️ チャレンジ結果登録</h3>

      <label class="label">対戦相手（自分より上位のみ）</label>
      <select v-model.number="defenderId" class="input mb-4">
        <option :value="null" disabled>選択してください</option>
        <option v-for="c in eligibleCandidates" :key="c.id" :value="c.id">{{ c.rank_position }}位 {{ c.name }}</option>
      </select>

      <ul v-if="errorMessages.length" class="mb-3 space-y-0.5 text-sm text-red-600">
        <li v-for="msg in errorMessages" :key="msg">・{{ msg }}</li>
      </ul>

      <div class="grid grid-cols-2 gap-3">
        <button class="btn-primary" :disabled="submitting" @click="submitResult(true)">🏆 勝った</button>
        <button class="btn-ghost" :disabled="submitting" @click="submitResult(false)">😢 負けた</button>
      </div>

      <button class="mt-4 w-full text-center text-sm text-forest-600 hover:underline" @click="emit('close')">
        閉じる
      </button>
    </div>
    </div>
  </div>
</template>
