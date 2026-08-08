<script setup lang="ts">
import type { Badge } from '~/types'

definePageMeta({ middleware: 'admin' })

interface AdminQuest {
  id: number
  title: string
  description: string
  badge_id: number
  badge?: Badge
}

const { items: quests, loading, fetchAll, create, update, remove } = useAdminResource<AdminQuest>('quests')
const { items: badges, fetchAll: fetchBadges } = useAdminResource<Badge>('badges')

onMounted(() => {
  fetchAll()
  fetchBadges()
})

const showModal = ref(false)
const editing = ref<AdminQuest | null>(null)
const form = reactive({ title: '', description: '', badge_id: null as number | null })

function openCreate() {
  editing.value = null
  Object.assign(form, { title: '', description: '', badge_id: badges.value[0]?.id ?? null })
  showModal.value = true
}

function openEdit(q: AdminQuest) {
  editing.value = q
  Object.assign(form, { title: q.title, description: q.description, badge_id: q.badge_id })
  showModal.value = true
}

async function onSubmit() {
  if (editing.value) {
    await update(editing.value.id, { ...form })
  } else {
    await create({ ...form })
  }
  showModal.value = false
}

async function onDelete(q: AdminQuest) {
  if (confirm(`${q.title} を削除しますか？`)) await remove(q.id)
}
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <h1 class="page-title mb-0">⚔️ クエスト管理</h1>
      <button class="btn-primary" @click="openCreate">＋ 新規作成</button>
    </div>

    <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
    <div v-else class="space-y-2">
      <div v-for="q in quests" :key="q.id" class="card flex items-center gap-3 p-4">
        <div class="flex-1">
          <p class="font-bold text-forest-900">{{ q.title }}</p>
          <p class="text-sm text-forest-500">{{ q.description }}</p>
          <p class="text-xs text-gold-600">バッジID: {{ q.badge_id }}</p>
        </div>
        <div class="space-x-2 text-sm">
          <button class="text-forest-600 hover:underline" @click="openEdit(q)">編集</button>
          <button class="text-red-600 hover:underline" @click="onDelete(q)">削除</button>
        </div>
      </div>
    </div>

    <div v-if="showModal" class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
      <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="showModal = false">
      <div class="card w-full max-w-sm animate-pop p-6">
        <h3 class="mb-4 text-lg font-bold text-forest-900">{{ editing ? 'クエスト編集' : 'クエスト新規作成' }}</h3>
        <form class="space-y-3" @submit.prevent="onSubmit">
          <div>
            <label class="label">タイトル</label>
            <input v-model="form.title" class="input" required />
          </div>
          <div>
            <label class="label">説明</label>
            <textarea v-model="form.description" rows="3" class="input" />
          </div>
          <div>
            <label class="label">バッジ</label>
            <select v-model.number="form.badge_id" class="input">
              <option v-for="b in badges" :key="b.id" :value="b.id">{{ b.icon }} {{ b.name }}</option>
            </select>
          </div>
          <div class="flex gap-3 pt-2">
            <button type="button" class="btn-ghost flex-1" @click="showModal = false">キャンセル</button>
            <button type="submit" class="btn-primary flex-1">保存</button>
          </div>
        </form>
      </div>
      </div>
    </div>
  </div>
</template>
