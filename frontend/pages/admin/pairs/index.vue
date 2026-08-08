<script setup lang="ts">
import type { Player } from '~/types'

definePageMeta({ middleware: 'admin' })

interface AdminPair {
  id: number
  rank_position: number
  compatibility_score: number
  wins: number
  losses: number
  members?: { id: number; name: string }[]
}

const { items: pairs, loading, fetchAll, create, update, remove } = useAdminResource<AdminPair>('pairs')
const { items: players, fetchAll: fetchPlayers } = useAdminResource<Player>('players')

onMounted(() => {
  fetchAll()
  fetchPlayers()
})

const showModal = ref(false)
const editing = ref<AdminPair | null>(null)
const form = reactive({
  compatibility_score: 50,
  wins: 0,
  losses: 0,
  player_ids: [] as number[],
})

function openCreate() {
  editing.value = null
  Object.assign(form, { compatibility_score: 50, wins: 0, losses: 0, player_ids: [] })
  showModal.value = true
}

function openEdit(p: AdminPair) {
  editing.value = p
  Object.assign(form, {
    compatibility_score: p.compatibility_score,
    wins: p.wins,
    losses: p.losses,
    player_ids: p.members?.map((m) => m.id) ?? [],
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

async function onDelete(p: AdminPair) {
  if (confirm('このペアを削除しますか？')) {
    await remove(p.id)
  }
}
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <h1 class="page-title mb-0">👥 ペア管理</h1>
      <button class="btn-primary" @click="openCreate">＋ 新規作成</button>
    </div>

    <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
    <div v-else class="overflow-x-auto">
      <table class="admin-table">
        <thead>
          <tr>
            <th>順位</th>
            <th>メンバー</th>
            <th>相性</th>
            <th>戦績</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="p in pairs" :key="p.id">
            <td>{{ p.rank_position }}</td>
            <td>{{ p.members?.map((m) => m.name).join(' & ') }}</td>
            <td>{{ p.compatibility_score }}</td>
            <td>{{ p.wins }}勝{{ p.losses }}敗</td>
            <td class="space-x-2 text-right">
              <button class="text-forest-600 hover:underline" @click="openEdit(p)">編集</button>
              <button class="text-red-600 hover:underline" @click="onDelete(p)">削除</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <div v-if="showModal" class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
      <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="showModal = false">
      <div class="card w-full max-w-md animate-slide-up p-6">
        <h3 class="mb-4 text-lg font-bold text-forest-900">{{ editing ? 'ペア編集' : 'ペア新規作成' }}</h3>
        <form class="space-y-3" @submit.prevent="onSubmit">
          <div>
            <label class="label">メンバー（2名選択）</label>
            <select v-model="form.player_ids" multiple class="input h-32">
              <option v-for="pl in players" :key="pl.id" :value="pl.id">{{ pl.name }}</option>
            </select>
          </div>
          <div class="grid grid-cols-3 gap-3">
            <div>
              <label class="label">相性スコア</label>
              <input v-model.number="form.compatibility_score" type="number" min="0" max="100" class="input" />
            </div>
            <div>
              <label class="label">勝数</label>
              <input v-model.number="form.wins" type="number" min="0" class="input" />
            </div>
            <div>
              <label class="label">敗数</label>
              <input v-model.number="form.losses" type="number" min="0" class="input" />
            </div>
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
