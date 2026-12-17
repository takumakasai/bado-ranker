<script setup lang="ts">
// 外部ライブラリ不使用のSVG手書き6角形レーダーチャート
const props = withDefaults(
  defineProps<{
    stats: {
      attack: number
      defense: number
      technique: number
      speed: number
      stamina: number
      mental: number
    }
    showRadar?: boolean
  }>(),
  { showRadar: true }
)

const labels = ['攻撃', 'レシーブ', 'スピード', '安定性', 'スタミナ', 'テクニック']
// ランキング画面のプレイヤーカードと同じアイコン(攻撃/レシーブ/スピード/安定性)。カードに無いスタミナ・テクニックは追加。
const icons = ['mdi-sword', 'mdi-shield', 'mdi-shoe-sneaker', 'mdi-scale-balance', 'mdi-heart-pulse', 'mdi-target']

const size = 200
const center = size / 2
const maxRadius = 78

function pointFor(index: number, ratio: number): [number, number] {
  const angle = (Math.PI * 2 * index) / 6 - Math.PI / 2
  const r = maxRadius * ratio
  return [center + r * Math.cos(angle), center + r * Math.sin(angle)]
}

const values = computed(() => [
  props.stats.attack,
  props.stats.defense,
  props.stats.speed,
  props.stats.mental,
  props.stats.stamina,
  props.stats.technique,
])

const ranks = computed(() => values.value.map((v) => statRank(v)))

// ランキング画面のプレイヤーカード(statColorClass)に合わせた色
function statRankColor(rank: string) {
  if (rank === 'A') return '#dc2626'
  if (rank === 'B') return '#16a34a'
  if (rank === 'C') return '#2563eb'
  return '#38915c'
}

function statColorClass(rank: string) {
  if (rank === 'A') return 'text-red-600'
  if (rank === 'B') return 'text-green-600'
  if (rank === 'C') return 'text-blue-600'
  return 'text-forest-500'
}

function blockColorClass(rank: string) {
  if (rank === 'A') return 'bg-red-600'
  if (rank === 'B') return 'bg-green-600'
  if (rank === 'C') return 'bg-blue-600'
  return 'bg-forest-500'
}

const dataPoints = computed(() =>
  values.value.map((v, i) => pointFor(i, Math.max(0, Math.min(5, v)) / 5).join(',')).join(' ')
)

const gridLevels = [0.25, 0.5, 0.75, 1]
const gridPolygons = computed(() =>
  gridLevels.map((level) => Array.from({ length: 6 }, (_, i) => pointFor(i, level).join(',')).join(' '))
)

const axisLines = computed(() => Array.from({ length: 6 }, (_, i) => pointFor(i, 1)))

const labelPoints = computed(() => Array.from({ length: 6 }, (_, i) => pointFor(i, 1.22)))
</script>

<template>
  <div>
  <div class="w-full max-w-xs space-y-2 rounded-lg border border-black/10 bg-white/70 p-3 shadow-sm">
    <div v-for="(label, i) in labels" :key="label" class="flex items-center gap-2">
      <span class="flex w-20 shrink-0 items-center gap-1 text-xs font-semibold text-forest-700">
        <i class="mdi text-sm" :class="icons[i]" />
        {{ label }}
      </span>
      <div class="flex flex-1 gap-1">
        <div
          v-for="block in 5"
          :key="block"
          class="h-3 flex-1 rounded-sm border border-black/10"
          :class="block <= values[i] ? blockColorClass(ranks[i]) : 'bg-forest-100'"
        />
      </div>
      <span class="text-outline w-4 shrink-0 text-right text-sm font-extrabold" :class="statColorClass(ranks[i])">
        {{ ranks[i] }}
      </span>
    </div>
  </div>

  <svg v-if="showRadar" :viewBox="`-8 -14 ${size + 16} ${size + 28}`" class="mt-4 w-full max-w-xs">
    <polygon
      v-for="(poly, i) in gridPolygons"
      :key="'grid-' + i"
      :points="poly"
      fill="none"
      stroke="rgba(212,175,55,0.25)"
      stroke-width="1"
    />
    <line
      v-for="(pt, i) in axisLines"
      :key="'axis-' + i"
      :x1="center"
      :y1="center"
      :x2="pt[0]"
      :y2="pt[1]"
      stroke="rgba(212,175,55,0.25)"
      stroke-width="1"
    />
    <polygon :points="dataPoints" fill="rgba(212,175,55,0.35)" stroke="#d4af37" stroke-width="2" class="animate-fade-in" />
    <text
      v-for="(pt, i) in labelPoints"
      :key="'label-' + i"
      :x="pt[0]"
      :y="pt[1]"
      text-anchor="middle"
      dominant-baseline="middle"
      class="fill-forest-800 text-[9px] font-semibold"
    >
      <tspan :x="pt[0]" dy="-4">{{ labels[i] }}</tspan>
      <tspan
        :x="pt[0]"
        dy="11"
        :fill="statRankColor(ranks[i])"
        stroke="#ffffff"
        stroke-width="3"
        paint-order="stroke"
        class="font-extrabold"
      >
        {{ ranks[i] }}
      </tspan>
    </text>
  </svg>
  </div>
</template>
