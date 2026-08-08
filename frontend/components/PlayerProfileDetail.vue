<script setup lang="ts">
// profile.vue（自分自身）と players/[id].vue（他プレイヤー閲覧）で共有するプロフィール表示コンポーネント
import type { PlayerDetail } from '~/types'

const props = defineProps<{ playerId: number }>()

const api = useApi()
const authStore = useAuthStore()

const player = ref<PlayerDetail | null>(null)
const loading = ref(true)
const loadError = ref<string | null>(null)
const showEditModal = ref(false)

const isOwnProfile = computed(() => authStore.player?.id === props.playerId)

async function load() {
  loading.value = true
  loadError.value = null
  try {
    const { data } = await api.get<PlayerDetail>(`/players/${props.playerId}`)
    player.value = data
  } catch {
    loadError.value = 'プレイヤー情報の取得に失敗しました'
  } finally {
    loading.value = false
  }
}

watch(() => props.playerId, load, { immediate: true })

function onUpdated(updated: PlayerDetail) {
  player.value = updated
  showEditModal.value = false
  if (isOwnProfile.value) {
    authStore.player = updated
  }
}
</script>

<template>
  <div v-if="loading" class="py-12 text-center text-forest-700">読み込み中...</div>
  <div v-else-if="loadError || !player" class="py-12 text-center text-red-600">{{ loadError }}</div>
  <div v-else class="space-y-6">
    <PlayerCard :player="player" />

    <div v-if="isOwnProfile" class="flex justify-end">
      <button class="btn-gold" @click="showEditModal = true">✏️ プロフィール編集</button>
    </div>

    <AppCard>
      <h3 class="section-title">基本情報</h3>
      <dl class="grid grid-cols-2 gap-y-2 text-sm">
        <dt class="text-forest-500">所属クラブ</dt>
        <dd class="text-forest-900">{{ player.club || '未設定' }}</dd>
        <dt class="text-forest-500">利き手</dt>
        <dd class="text-forest-900">{{ player.handedness === 1 ? '左利き' : '右利き' }}</dd>
        <dt class="text-forest-500">得意ショット</dt>
        <dd class="text-forest-900">{{ player.favorite_shot || '未設定' }}</dd>
        <dt class="col-span-2 text-forest-500">自己紹介</dt>
        <dd class="col-span-2 whitespace-pre-wrap text-forest-900">{{ player.bio || '未設定' }}</dd>
      </dl>
    </AppCard>

    <AppCard>
      <h3 class="section-title">能力値</h3>
      <RadarChart
        :stats="{
          attack: player.stat_attack,
          defense: player.stat_defense,
          technique: player.stat_technique,
          speed: player.stat_speed,
          stamina: player.stat_stamina,
          mental: player.stat_mental,
        }"
      />
    </AppCard>

    <AppCard v-if="player.pair_compatibilities?.length">
      <h3 class="section-title">ペア相性 TOP3</h3>
      <ul class="space-y-2">
        <li
          v-for="(c, i) in player.pair_compatibilities.slice(0, 3)"
          :key="c.pair_id"
          class="flex items-center justify-between rounded-xl bg-forest-50 px-3 py-2"
        >
          <span class="font-medium text-forest-800">{{ i + 1 }}. {{ c.partner.name }}</span>
          <span class="text-sm text-gold-600">相性 {{ c.compatibility_score }} / 勝率 {{ Math.round(c.win_rate) }}%</span>
        </li>
      </ul>
    </AppCard>

    <AppCard>
      <h3 class="section-title">試合履歴</h3>
      <ul v-if="player.recent_matches?.length" class="divide-y divide-forest-100">
        <li v-for="m in player.recent_matches" :key="m.id" class="flex items-center justify-between py-2 text-sm">
          <span class="text-forest-700">{{ new Date(m.played_at).toLocaleDateString('ja-JP') }}</span>
          <span :class="m.challenger_won ? 'text-forest-600' : 'text-red-500'" class="font-semibold">
            {{ m.match_type === 'singles' ? 'シングルス' : 'ダブルス' }} ・ {{ m.challenger_won ? '勝利' : '敗北' }}
          </span>
        </li>
      </ul>
      <p v-else class="text-sm text-forest-400">試合履歴はまだありません</p>
    </AppCard>

    <AppCard>
      <h3 class="section-title">バッジコレクション</h3>
      <div class="flex flex-wrap gap-3">
        <BadgeIcon v-for="b in player.badges" :key="b.id" :badge="b" :acquired="b.acquired" />
      </div>
    </AppCard>

    <PlayerEditModal
      v-if="showEditModal && player"
      :player="player"
      @close="showEditModal = false"
      @updated="onUpdated"
    />
  </div>
</template>
