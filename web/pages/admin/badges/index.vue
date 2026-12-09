<script setup lang="ts">
import type { Badge } from '~/types'

definePageMeta({ middleware: 'admin' })

const { items: badges, loading, fetchAll, create, update, remove } = useAdminResource<Badge>('badges')
onMounted(fetchAll)

const showModal = ref(false)
const editing = ref<Badge | null>(null)
const form = reactive({ name: '', icon: '', description: '' })

function openCreate() {
  editing.value = null
  Object.assign(form, { name: '', icon: '', description: '' })
  showModal.value = true
}

function openEdit(b: Badge) {
  editing.value = b
  Object.assign(form, { name: b.name, icon: b.icon, description: b.description })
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

async function onDelete(b: Badge) {
  if (confirm(`${b.name} を削除しますか？`)) await remove(b.id)
}
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <h1 class="page-title mb-0">🎖️ バッジ管理</h1>
      <button class="btn-primary" @click="openCreate">＋ 新規作成</button>
    </div>

    <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
    <div v-else class="grid grid-cols-2 gap-3 sm:grid-cols-3">
      <div v-for="b in badges" :key="b.id" class="card flex flex-col items-center gap-2 p-4 text-center">
        <span class="text-3xl">{{ b.icon }}</span>
        <p class="font-semibold text-forest-900">{{ b.name }}</p>
        <p class="text-xs text-forest-500">{{ b.description }}</p>
        <div class="flex gap-2 text-xs">
          <button class="text-forest-600 hover:underline" @click="openEdit(b)">編集</button>
          <button class="text-red-600 hover:underline" @click="onDelete(b)">削除</button>
        </div>
      </div>
    </div>

    <div v-if="showModal" class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
      <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="showModal = false">
      <div class="card w-full max-w-sm animate-pop p-6">
        <h3 class="mb-4 text-lg font-bold text-forest-900">{{ editing ? 'バッジ編集' : 'バッジ新規作成' }}</h3>
        <form class="space-y-3" @submit.prevent="onSubmit">
          <div>
            <label class="label">名前</label>
            <input v-model="form.name" class="input" required />
          </div>
          <div>
            <label class="label">アイコン（絵文字）</label>
            <input v-model="form.icon" class="input" required />
          </div>
          <div>
            <label class="label">説明</label>
            <textarea v-model="form.description" rows="3" class="input" />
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
