<script setup lang="ts">
import type { PairListItem, PlayerListItem } from '~/types'

definePageMeta({ middleware: 'admin' })

const api = useApi()
const type = ref<'singles' | 'doubles'>('singles')
const singlesList = ref<PlayerListItem[]>([])
const doublesList = ref<PairListItem[]>([])
const loading = ref(true)
const saving = ref(false)
const saved = ref(false)

async function load() {
  loading.value = true
  saved.value = false
  try {
    if (type.value === 'singles') {
      const { data } = await api.get<PlayerListItem[]>('/rankings/singles')
      singlesList.value = data
    } else {
      const { data } = await api.get<PairListItem[]>('/rankings/doubles')
      doublesList.value = data
    }
  } finally {
    loading.value = false
  }
}

watch(type, load)
onMounted(load)

function currentList() {
  return type.value === 'singles' ? singlesList.value : doublesList.value
}

function move(index: number, dir: -1 | 1) {
  const list = currentList()
  const target = index + dir
  if (target < 0 || target >= list.length) return
  const tmp = list[index]
  list[index] = list[target]
  list[target] = tmp
}

async function save() {
  saving.value = true
  saved.value = false
  try {
    const ids = currentList().map((item) => item.id)
    await api.patch('/admin/rankings', { type: type.value, ordered_ids: ids })
    saved.value = true
    await load()
  } finally {
    saving.value = false
  }
}

function displayName(item: PlayerListItem | PairListItem) {
  return 'members' in item ? item.members.map((m) => m.name).join(' & ') : item.name
}
</script>

<template>
  <div>
    <h1 class="page-title">🏆 ランキング強制変更</h1>

    <div class="mb-4 flex gap-2">
      <button class="tab-btn" :class="type === 'singles' && 'tab-btn-active'" @click="type = 'singles'">個人</button>
      <button class="tab-btn" :class="type === 'doubles' && 'tab-btn-active'" @click="type = 'doubles'">ペア</button>
    </div>

    <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
    <ul v-else class="space-y-2">
      <li v-for="(item, i) in currentList()" :key="item.id" class="card flex items-center justify-between px-4 py-2">
        <span class="font-medium text-forest-900">{{ i + 1 }}. {{ displayName(item) }}</span>
        <div class="flex gap-1">
          <button class="btn-ghost px-2 py-1 text-xs" :disabled="i === 0" @click="move(i, -1)">▲</button>
          <button class="btn-ghost px-2 py-1 text-xs" :disabled="i === currentList().length - 1" @click="move(i, 1)">▼</button>
        </div>
      </li>
    </ul>

    <button class="btn-gold mt-4" :disabled="saving" @click="save">
      {{ saving ? '保存中...' : 'この順位で確定する' }}
    </button>
    <p v-if="saved" class="mt-2 text-sm text-forest-600">保存しました ✅</p>
  </div>
</template>
