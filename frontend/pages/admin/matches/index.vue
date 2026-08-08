<script setup lang="ts">
import type { MatchType } from '~/types'

definePageMeta({ middleware: 'admin' })

interface AdminMatch {
  id: number
  match_type: MatchType
  challenger_id: number
  defender_id: number
  challenger_won: boolean
  challenger_rank_before: number
  defender_rank_before: number
  played_at: string
}

const { items: matches, loading, fetchAll, create, update, remove } = useAdminResource<AdminMatch>('matches')
onMounted(fetchAll)

const showModal = ref(false)
const editing = ref<AdminMatch | null>(null)
const form = reactive({
  match_type: 'singles' as MatchType,
  challenger_id: 0,
  defender_id: 0,
  challenger_won: true,
  played_at: '',
})

function openCreate() {
  editing.value = null
  Object.assign(form, { match_type: 'singles', challenger_id: 0, defender_id: 0, challenger_won: true, played_at: '' })
  showModal.value = true
}

function openEdit(m: AdminMatch) {
  editing.value = m
  Object.assign(form, {
    match_type: m.match_type,
    challenger_id: m.challenger_id,
    defender_id: m.defender_id,
    challenger_won: m.challenger_won,
    played_at: m.played_at?.slice(0, 16) ?? '',
  })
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

async function onDelete(m: AdminMatch) {
  if (confirm('この試合履歴を削除しますか？')) await remove(m.id)
}
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <h1 class="page-title mb-0">📜 試合履歴管理</h1>
      <button class="btn-primary" @click="openCreate">＋ 新規作成</button>
    </div>

    <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
    <div v-else class="overflow-x-auto">
      <table class="admin-table">
        <thead>
          <tr>
            <th>種別</th>
            <th>挑戦者ID</th>
            <th>防衛者ID</th>
            <th>結果</th>
            <th>日時</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="m in matches" :key="m.id">
            <td>{{ m.match_type === 'singles' ? 'シングルス' : 'ダブルス' }}</td>
            <td>{{ m.challenger_id }}</td>
            <td>{{ m.defender_id }}</td>
            <td>{{ m.challenger_won ? '挑戦者勝利' : '防衛者勝利' }}</td>
            <td>{{ new Date(m.played_at).toLocaleString('ja-JP') }}</td>
            <td class="space-x-2 text-right">
              <button class="text-forest-600 hover:underline" @click="openEdit(m)">編集</button>
              <button class="text-red-600 hover:underline" @click="onDelete(m)">削除</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <div v-if="showModal" class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
      <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="showModal = false">
      <div class="card w-full max-w-sm animate-pop p-6">
        <h3 class="mb-4 text-lg font-bold text-forest-900">{{ editing ? '試合編集' : '試合新規作成' }}</h3>
        <form class="space-y-3" @submit.prevent="onSubmit">
          <div>
            <label class="label">種別</label>
            <select v-model="form.match_type" class="input">
              <option value="singles">シングルス</option>
              <option value="doubles">ダブルス</option>
            </select>
          </div>
          <div class="grid grid-cols-2 gap-3">
            <div>
              <label class="label">挑戦者ID</label>
              <input v-model.number="form.challenger_id" type="number" class="input" />
            </div>
            <div>
              <label class="label">防衛者ID</label>
              <input v-model.number="form.defender_id" type="number" class="input" />
            </div>
          </div>
          <div>
            <label class="label">結果</label>
            <select v-model="form.challenger_won" class="input">
              <option :value="true">挑戦者勝利</option>
              <option :value="false">防衛者勝利</option>
            </select>
          </div>
          <div>
            <label class="label">日時</label>
            <input v-model="form.played_at" type="datetime-local" class="input" />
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
