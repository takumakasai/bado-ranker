<script setup lang="ts">
// 外部ライブラリ不使用のSVG手書き6角形レーダーチャート
const props = defineProps<{
  stats: {
    attack: number
    defense: number
    technique: number
    speed: number
    stamina: number
    mental: number
  }
}>()

const labels = ['攻撃', '守備', '技巧', '俊敏', 'スタミナ', 'メンタル']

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
  props.stats.technique,
  props.stats.speed,
  props.stats.stamina,
  props.stats.mental,
])

const dataPoints = computed(() =>
  values.value.map((v, i) => pointFor(i, Math.max(0, Math.min(100, v)) / 100).join(',')).join(' ')
)

const gridLevels = [0.25, 0.5, 0.75, 1]
const gridPolygons = computed(() =>
  gridLevels.map((level) => Array.from({ length: 6 }, (_, i) => pointFor(i, level).join(',')).join(' '))
)

const axisLines = computed(() => Array.from({ length: 6 }, (_, i) => pointFor(i, 1)))

const labelPoints = computed(() => Array.from({ length: 6 }, (_, i) => pointFor(i, 1.22)))
</script>

<template>
  <svg :viewBox="`-8 -14 ${size + 16} ${size + 28}`" class="mx-auto w-full max-w-xs">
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
      <tspan :x="pt[0]" dy="11" class="fill-gold-600">{{ statRank(values[i]) }}</tspan>
    </text>
  </svg>
</template>
