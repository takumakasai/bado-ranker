<script setup lang="ts">
const route = useRoute()
const playerId = computed(() => Number(route.params.id))
</script>

<template>
  <div>
    <h1 class="page-title">🏸 プレイヤー情報</h1>
    <PlayerProfileDetail :player-id="playerId" />
  </div>
</template>
