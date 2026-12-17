<script setup lang="ts">
// profile.vue（自分自身）と players/[id].vue（他プレイヤー閲覧）で共有するプロフィール表示コンポーネント
import type { PlayerBadge, PlayerDetail, PlayerListItem } from '~/types'

const props = defineProps<{ playerId: number }>()

const api = useApi()
const authStore = useAuthStore()

const player = ref<PlayerDetail | null>(null)
const loading = ref(true)
const loadError = ref<string | null>(null)
const showEditModal = ref(false)

const isOwnProfile = computed(() => authStore.player?.id === props.playerId)

const SHOW_PAIR_COMPATIBILITY = false
const SHOW_MATCH_HISTORY = false
const SHOW_RADAR_CHART = false
const SHOW_HANDEDNESS = false

function hasFeaturedPosition(b: PlayerBadge): b is PlayerBadge & { featured_position: number } {
  return b.featured_position !== null
}

// ランキング画面のカード(PlayerRankCard)をそのまま使うための PlayerListItem 変換
const rankCardPlayer = computed<PlayerListItem | null>(() => {
  if (!player.value) return null
  return {
    id: player.value.id,
    name: player.value.name,
    rank_position: player.value.rank_position,
    player_type: player.value.player_type,
    photo_url: player.value.photo_url,
    stat_attack: player.value.stat_attack,
    stat_defense: player.value.stat_defense,
    stat_speed: player.value.stat_speed,
    stat_mental: player.value.stat_mental,
    featured_badges: [...player.value.badges]
      .filter(hasFeaturedPosition)
      .sort((a, b) => a.featured_position - b.featured_position),
  }
})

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
    <AppCard>
      <h3 class="section-title">基本情報</h3>
      <div class="mb-3 flex items-center gap-1">
        <PlayerRankCard
          v-if="rankCardPlayer"
          :player="rankCardPlayer"
          :is-me="isOwnProfile"
          :highlight-ring="false"
          :show-medal-style="false"
          :show-stats="false"
          :show-featured-badges="false"
          :show-card-frame="false"
          compact-rank
          class="min-w-0 flex-1"
        />
        <div class="flex h-[34px] w-[34px] shrink-0 items-center justify-center rounded-full border border-black/10 bg-white/70 shadow-sm">
          <span class="text-xs font-bold" :class="player.gender === 1 ? 'text-pink-500' : 'text-sky-500'">
            {{ player.gender === 1 ? '♀' : '♂' }}
          </span>
        </div>
      </div>
      <div v-if="SHOW_HANDEDNESS" class="flex items-center gap-1">
        <div class="w-[60px] shrink-0"></div>
        <div class="flex min-w-0 flex-1 items-center gap-1 rounded-lg border border-black/10 bg-white/70 px-2 py-1 text-sm text-forest-900 shadow-sm">
          <i class="mdi mdi-badminton text-base text-forest-500" />
          {{ player.handedness === 1 ? '左利き' : '右利き' }}
        </div>
        <div class="w-[34px] shrink-0"></div>
      </div>
    </AppCard>

    <AppCard>
      <h3 class="section-title">能力値</h3>
      <div
        class="mb-3 flex w-fit items-stretch divide-x divide-black/10 rounded-lg border border-black/10 bg-white/70 text-sm shadow-sm"
      >
        <span class="px-2 py-1 text-forest-500">得意ショット</span>
        <span class="px-2 py-1 text-forest-900">{{ player.favorite_shot || '未設定' }}</span>
      </div>
      <div class="mb-3 flex items-center gap-2 rounded-lg border border-black/10 bg-white/70 p-3 text-sm shadow-sm">
        <span class="flex w-20 shrink-0 items-center gap-1 text-xs font-semibold text-forest-700">
          <i class="mdi mdi-flash text-sm" />
          スマッシュ
        </span>
        <div class="flex flex-1 gap-1">
          <div
            v-for="block in 10"
            :key="block"
            class="h-3 flex-1 rounded-sm border border-black/10"
            :class="block <= player.smash_speed ? 'bg-gold-500' : 'bg-forest-100'"
          />
        </div>
        <span class="text-outline w-4 shrink-0 text-right text-sm font-extrabold text-gold-600">
          {{ player.smash_speed }}
        </span>
      </div>
      <RadarChart
        :stats="{
          attack: player.stat_attack,
          defense: player.stat_defense,
          technique: player.stat_technique,
          speed: player.stat_speed,
          stamina: player.stat_stamina,
          mental: player.stat_mental,
        }"
        :show-radar="SHOW_RADAR_CHART"
        class="mb-3"
      />
      <div class="divide-y divide-black/10 rounded-lg border border-black/10 bg-white/70 text-sm shadow-sm">
        <div class="px-2 py-1 text-forest-500">プレイの特徴</div>
        <div class="whitespace-pre-wrap px-2 py-1 text-forest-900">{{ player.bio || '未設定' }}</div>
      </div>
    </AppCard>

    <div v-if="isOwnProfile" class="flex justify-end">
      <button class="btn-gold" @click="showEditModal = true">✏️ プロフィール編集</button>
    </div>

    <AppCard v-if="SHOW_PAIR_COMPATIBILITY && player.pair_compatibilities?.length">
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

    <AppCard v-if="SHOW_MATCH_HISTORY">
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
      <h3 class="section-title">バッジ</h3>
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
