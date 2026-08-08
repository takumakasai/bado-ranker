<script setup lang="ts">
const authStore = useAuthStore()
</script>

<template>
  <div>
    <h1 class="page-title">👤 マイプロフィール</h1>
    <PlayerProfileDetail v-if="authStore.player" :player-id="authStore.player.id" />
  </div>
</template>
