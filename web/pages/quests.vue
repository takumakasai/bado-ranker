<script setup lang="ts">
import type { Badge, Quest, QuestSubmission } from '~/types'

const api = useApi()

const activeTab = ref<'quests' | 'review'>('quests')

const quests = ref<Quest[]>([])
const reviewable = ref<QuestSubmission[]>([])
const loading = ref(true)

const showSubmitModal = ref(false)
const submitTarget = ref<Quest | null>(null)
const evidenceUrl = ref('')
const submitting = ref(false)
const submitErrors = ref<string[]>([])

const showBadgeGetModal = ref(false)
const acquiredBadge = ref<Badge | null>(null)

async function loadQuests() {
  const { data } = await api.get<Quest[]>('/quests')
  quests.value = data
}

async function loadReviewable() {
  const { data } = await api.get<QuestSubmission[]>('/quest_submissions/reviewable')
  reviewable.value = data
}

async function loadAll() {
  loading.value = true
  try {
    await Promise.all([loadQuests(), loadReviewable()])
  } finally {
    loading.value = false
  }
}

onMounted(loadAll)

function openSubmit(q: Quest) {
  submitTarget.value = q
  evidenceUrl.value = ''
  submitErrors.value = []
  showSubmitModal.value = true
}

async function submitQuest() {
  if (!submitTarget.value) return
  submitting.value = true
  submitErrors.value = []
  try {
    await api.post(`/quests/${submitTarget.value.id}/submissions`, {
      evidence_url: evidenceUrl.value || undefined,
    })
    showSubmitModal.value = false
    await loadQuests()
  } catch (e: any) {
    submitErrors.value = e?.response?.data?.errors ?? ['提出に失敗しました']
  } finally {
    submitting.value = false
  }
}

async function approve(sub: QuestSubmission) {
  await api.patch(`/quest_submissions/${sub.id}/approve`)
  await loadReviewable()
  if (sub.quest?.badge) {
    acquiredBadge.value = sub.quest.badge
    showBadgeGetModal.value = true
  }
}

async function reject(sub: QuestSubmission) {
  await api.patch(`/quest_submissions/${sub.id}/reject`)
  await loadReviewable()
}

function statusLabel(status: Quest['my_submission_status']) {
  if (status === 'pending') return '審査中'
  if (status === 'approved') return '達成済み'
  if (status === 'rejected') return '却下'
  return null
}
</script>

<template>
  <div>
    <h1 class="page-title">⚔️ クエスト</h1>

    <div class="mb-4 flex gap-2">
      <button class="tab-btn" :class="activeTab === 'quests' && 'tab-btn-active'" @click="activeTab = 'quests'">
        クエスト一覧
      </button>
      <button class="tab-btn" :class="activeTab === 'review' && 'tab-btn-active'" @click="activeTab = 'review'">
        承認待ち ({{ reviewable.length }})
      </button>
    </div>

    <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>

    <div v-else-if="activeTab === 'quests'" class="space-y-3">
      <div v-for="q in quests" :key="q.id" class="card flex animate-fade-in items-center gap-3 p-4">
        <div class="text-3xl">{{ q.badge.icon }}</div>
        <div class="flex-1">
          <p class="font-bold text-forest-900">{{ q.title }}</p>
          <p class="text-sm text-forest-500">{{ q.description }}</p>
          <p class="text-xs text-gold-600">獲得バッジ：{{ q.badge.name }}</p>
        </div>
        <div>
          <span v-if="statusLabel(q.my_submission_status)" class="rounded-full bg-forest-100 px-3 py-1 text-xs text-forest-700">
            {{ statusLabel(q.my_submission_status) }}
          </span>
          <button v-else class="btn-primary text-sm" @click="openSubmit(q)">提出する</button>
        </div>
      </div>
      <p v-if="!quests.length" class="py-8 text-center text-forest-400">クエストがありません</p>
    </div>

    <div v-else class="space-y-3">
      <div v-for="s in reviewable" :key="s.id" class="card flex animate-fade-in items-center gap-3 p-4">
        <div class="flex-1">
          <p class="font-bold text-forest-900">{{ s.quest?.title }}</p>
          <p class="text-sm text-forest-500">提出者：{{ s.player?.name }}</p>
          <a v-if="s.evidence_url" :href="s.evidence_url" target="_blank" class="text-xs text-gold-600 hover:underline">
            証拠を見る
          </a>
        </div>
        <div class="flex gap-2">
          <button class="btn-primary text-sm" @click="approve(s)">承認</button>
          <button class="btn-danger text-sm" @click="reject(s)">却下</button>
        </div>
      </div>
      <p v-if="!reviewable.length" class="py-8 text-center text-forest-400">承認待ちの提出はありません</p>
    </div>

    <div v-if="showSubmitModal && submitTarget" class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
      <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="showSubmitModal = false">
      <div class="card w-full max-w-sm animate-pop p-6">
        <h3 class="mb-3 text-lg font-bold text-forest-900">{{ submitTarget.title }} を提出</h3>
        <label class="label">証拠URL（任意）</label>
        <input v-model="evidenceUrl" class="input mb-3" placeholder="https://..." />
        <ul v-if="submitErrors.length" class="mb-3 space-y-0.5 text-sm text-red-600">
          <li v-for="msg in submitErrors" :key="msg">・{{ msg }}</li>
        </ul>
        <div class="flex gap-3">
          <button class="btn-ghost flex-1" @click="showSubmitModal = false">キャンセル</button>
          <button class="btn-primary flex-1" :disabled="submitting" @click="submitQuest">提出する</button>
        </div>
      </div>
      </div>
    </div>

    <BadgeGetModal v-if="showBadgeGetModal && acquiredBadge" :badge="acquiredBadge" @close="showBadgeGetModal = false" />
  </div>
</template>
