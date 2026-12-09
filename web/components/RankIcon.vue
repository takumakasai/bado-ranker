<script setup lang="ts">
const props = withDefaults(
  defineProps<{
    rankPosition: number
    size?: 'sm' | 'md' | 'lg'
  }>(),
  { size: 'md' }
)

const tier = computed(() => getRankTier(props.rankPosition))
const sizeClass = computed(() => ({ sm: 'text-base', md: 'text-2xl', lg: 'text-4xl' }[props.size]))
</script>

<template>
  <span :class="[sizeClass, tier.colorClass]" :title="tier.label" class="inline-block drop-shadow">
    {{ tier.icon }}
  </span>
</template>
