<script setup lang="ts">
import type { PlayerDetail } from '~/types'

const props = defineProps<{ player: PlayerDetail }>()
const emit = defineEmits<{ close: []; updated: [player: PlayerDetail] }>()

const api = useApi()

const form = reactive({
  name: props.player.name,
  photo_url: props.player.photo_url ?? '',
  club: props.player.club ?? '',
  handedness: props.player.handedness,
  gender: props.player.gender,
  favorite_shot: props.player.favorite_shot ?? '',
  bio: props.player.bio ?? '',
  background_theme: props.player.background_theme,
  smash_speed: props.player.smash_speed,
  stat_attack: props.player.stat_attack,
  stat_defense: props.player.stat_defense,
  stat_technique: props.player.stat_technique,
  stat_speed: props.player.stat_speed,
  stat_stamina: props.player.stat_stamina,
  stat_mental: props.player.stat_mental,
})

const statFields = [
  { key: 'stat_attack', label: '攻撃' },
  { key: 'stat_defense', label: '守備' },
  { key: 'stat_technique', label: '技巧' },
  { key: 'stat_speed', label: '俊敏' },
  { key: 'stat_stamina', label: 'スタミナ' },
  { key: 'stat_mental', label: 'メンタル' },
] as const

const ownedBadges = computed(() => props.player.badges.filter((b) => b.acquired))
const featuredIds = ref<number[]>(props.player.badges.filter((b) => b.featured_position).map((b) => b.id))

function toggleFeatured(id: number) {
  const idx = featuredIds.value.indexOf(id)
  if (idx >= 0) {
    featuredIds.value.splice(idx, 1)
  } else if (featuredIds.value.length < 3) {
    featuredIds.value.push(id)
  }
}

const submitting = ref(false)
const errorMessages = ref<string[]>([])

async function onSubmit() {
  submitting.value = true
  errorMessages.value = []
  try {
    const { data } = await api.patch<PlayerDetail>(`/players/${props.player.id}`, {
      ...form,
      featured_badge_ids: featuredIds.value,
    })
    emit('updated', data)
  } catch (e: any) {
    errorMessages.value = e?.response?.data?.errors ?? ['更新に失敗しました']
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <div class="fixed inset-0 z-50 animate-fade-in overflow-y-auto bg-black/60">
    <div class="flex min-h-full items-center justify-center px-4 py-8" @click.self="emit('close')">
      <div class="card w-full max-w-lg animate-slide-up p-6">
        <h3 class="mb-4 text-lg font-bold text-forest-900">プロフィール編集</h3>
      <form class="space-y-4" @submit.prevent="onSubmit">
        <div class="grid grid-cols-2 gap-3">
          <div class="col-span-2">
            <label class="label">名前</label>
            <input v-model="form.name" class="input" required />
          </div>
          <div class="col-span-2">
            <label class="label">写真URL</label>
            <input v-model="form.photo_url" class="input" placeholder="https://..." />
          </div>
          <div>
            <label class="label">所属クラブ</label>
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
            <label class="label">プレイの特徴</label>
            <textarea v-model="form.bio" rows="3" class="input" />
          </div>
          <div class="col-span-2">
            <label class="label">背景テーマ</label>
            <select v-model="form.background_theme" class="input">
              <option v-for="t in BACKGROUND_THEME_OPTIONS" :key="t.value" :value="t.value">{{ t.label }}</option>
            </select>
          </div>
        </div>

        <div>
          <p class="label mb-2">能力値</p>
          <div class="grid grid-cols-2 gap-3">
            <div v-for="stat in statFields" :key="stat.key">
              <label class="label">{{ stat.label }} ({{ form[stat.key] }})</label>
              <input v-model.number="form[stat.key]" type="range" min="1" max="5" class="w-full accent-gold-500" />
            </div>
          </div>
        </div>

        <div>
          <p class="label mb-2">代表バッジ（最大3つ）</p>
          <div class="flex flex-wrap gap-2">
            <button
              v-for="b in ownedBadges"
              :key="b.id"
              type="button"
              class="rounded-full border px-3 py-1 text-xs transition-colors"
              :class="
                featuredIds.includes(b.id)
                  ? 'border-gold-500 bg-gold-500/20 text-gold-700'
                  : 'border-forest-300 text-forest-600'
              "
              @click="toggleFeatured(b.id)"
            >
              {{ b.icon }} {{ b.name }}
            </button>
            <p v-if="!ownedBadges.length" class="text-xs text-forest-500">まだバッジがありません</p>
          </div>
        </div>

        <ul v-if="errorMessages.length" class="space-y-0.5 text-sm text-red-600">
          <li v-for="msg in errorMessages" :key="msg">・{{ msg }}</li>
        </ul>

        <div class="flex gap-3 pt-2">
          <button type="button" class="btn-ghost flex-1" @click="emit('close')">キャンセル</button>
          <button type="submit" class="btn-primary flex-1" :disabled="submitting">
            {{ submitting ? '保存中...' : '保存する' }}
          </button>
        </div>
      </form>
      </div>
    </div>
  </div>
</template>
