<script setup lang="ts">
import type { Player } from '~/types'

definePageMeta({ middleware: 'admin' })

const { items: players, loading, fetchAll, create, update, remove } = useAdminResource<Player>('players')

onMounted(fetchAll)

const showModal = ref(false)
const editing = ref<Player | null>(null)

const statFields = [
  { key: 'stat_attack', label: '攻撃' },
  { key: 'stat_defense', label: '守備' },
  { key: 'stat_technique', label: '技巧' },
  { key: 'stat_speed', label: '俊敏' },
  { key: 'stat_stamina', label: 'スタミナ' },
  { key: 'stat_mental', label: 'メンタル' },
] as const

function emptyForm() {
  return {
    name: '',
    player_type: 'attack' as Player['player_type'],
    club: '',
    handedness: 0 as Player['handedness'],
    gender: 0 as Player['gender'],
    favorite_shot: '',
    bio: '',
    photo_url: '',
    background_theme: 'default' as Player['background_theme'],
    smash_speed: 5,
    stat_attack: 3,
    stat_defense: 3,
    stat_technique: 3,
    stat_speed: 3,
    stat_stamina: 3,
    stat_mental: 3,
  }
}

const form = reactive(emptyForm())

function openCreate() {
  editing.value = null
  Object.assign(form, emptyForm())
  showModal.value = true
}

function openEdit(p: Player) {
  editing.value = p
  Object.assign(form, {
    name: p.name,
    player_type: p.player_type,
    club: p.club ?? '',
    handedness: p.handedness,
    gender: p.gender,
    favorite_shot: p.favorite_shot ?? '',
    bio: p.bio ?? '',
    photo_url: p.photo_url ?? '',
    background_theme: p.background_theme,
    smash_speed: p.smash_speed,
    stat_attack: p.stat_attack,
    stat_defense: p.stat_defense,
    stat_technique: p.stat_technique,
    stat_speed: p.stat_speed,
    stat_stamina: p.stat_stamina,
    stat_mental: p.stat_mental,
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

async function onDelete(p: Player) {
  if (confirm(`${p.name} を削除しますか？`)) {
    await remove(p.id)
  }
}
</script>

<template>
  <div>
    <div class="mb-4 flex items-center justify-between">
      <h1 class="page-title mb-0">👤 プレイヤー管理</h1>
      <button class="btn-primary" @click="openCreate">＋ 新規作成</button>
    </div>

    <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
    <div v-else class="overflow-x-auto">
      <table class="admin-table">
        <thead>
          <tr>
            <th>順位</th>
            <th>名前</th>
            <th>タイプ</th>
            <th>クラブ</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="p in players" :key="p.id">
            <td>{{ p.rank_position }}</td>
            <td>{{ p.name }}</td>
            <td>{{ playerTypeLabel(p.player_type) }}</td>
            <td>{{ p.club }}</td>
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
      <div class="card w-full max-w-lg animate-slide-up p-6">
        <h3 class="mb-4 text-lg font-bold text-forest-900">{{ editing ? 'プレイヤー編集' : 'プレイヤー新規作成' }}</h3>
        <form class="grid grid-cols-2 gap-3" @submit.prevent="onSubmit">
          <div class="col-span-2">
            <label class="label">名前</label>
            <input v-model="form.name" class="input" required />
          </div>
          <div>
            <label class="label">タイプ</label>
            <select v-model="form.player_type" class="input">
              <option v-for="t in PLAYER_TYPE_OPTIONS" :key="t.value" :value="t.value">{{ t.label }}</option>
            </select>
          </div>
          <div>
            <label class="label">背景テーマ</label>
            <select v-model="form.background_theme" class="input">
              <option v-for="t in BACKGROUND_THEME_OPTIONS" :key="t.value" :value="t.value">{{ t.label }}</option>
            </select>
          </div>
          <div>
            <label class="label">クラブ</label>
            <input v-model="form.club" class="input" />
          </div>
          <div>
            <label class="label">利き手</label>
            <select v-model.number="form.handedness" class="input">
              <option :value="0">右利き</option>
              <option :value="1">左利き</option>
            </select>
          </div>
          <div>
            <label class="label">性別</label>
            <select v-model.number="form.gender" class="input">
              <option :value="0">男性</option>
              <option :value="1">女性</option>
            </select>
          </div>
          <div class="col-span-2">
            <label class="label">得意ショット</label>
            <input v-model="form.favorite_shot" class="input" />
          </div>
          <div class="col-span-2">
            <label class="label">スマッシュの速さ ({{ form.smash_speed }})</label>
            <input v-model.number="form.smash_speed" type="range" min="1" max="10" class="w-full accent-gold-500" />
          </div>
          <div class="col-span-2">
            <label class="label">写真URL</label>
            <input v-model="form.photo_url" class="input" />
          </div>
          <div class="col-span-2">
            <label class="label">プレイの特徴</label>
            <textarea v-model="form.bio" rows="2" class="input" />
          </div>
          <div v-for="stat in statFields" :key="stat.key">
            <label class="label">{{ stat.label }}</label>
            <input v-model.number="form[stat.key]" type="number" min="1" max="5" class="input" />
          </div>
          <div class="col-span-2 flex gap-3 pt-2">
            <button type="button" class="btn-ghost flex-1" @click="showModal = false">キャンセル</button>
            <button type="submit" class="btn-primary flex-1">保存</button>
          </div>
        </form>
      </div>
      </div>
    </div>
  </div>
</template>
