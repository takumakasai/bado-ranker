<script setup lang="ts">
import type { BackgroundTheme } from '~/types'

const authStore = useAuthStore()
const api = useApi()

const selectedTheme = ref<BackgroundTheme>(authStore.player?.background_theme ?? 'default')
const saving = ref(false)
const saved = ref(false)

async function saveTheme() {
  if (!authStore.player) return
  saving.value = true
  saved.value = false
  try {
    const { data } = await api.patch(`/players/${authStore.player.id}`, {
      background_theme: selectedTheme.value,
    })
    authStore.player = { ...authStore.player, ...data }
    saved.value = true
  } finally {
    saving.value = false
  }
}

function onLogout() {
  authStore.logout()
}
</script>

<template>
  <div class="space-y-6">
    <h1 class="page-title">⚙️ 設定</h1>

    <AppCard>
      <h3 class="section-title">背景テーマ</h3>
      <div class="grid grid-cols-2 gap-3">
        <button
          v-for="t in BACKGROUND_THEME_OPTIONS"
          :key="t.value"
          class="rounded-xl border-2 bg-gradient-to-br p-4 text-sm font-semibold text-white transition-transform hover:-translate-y-0.5"
          :class="[t.gradient, selectedTheme === t.value ? 'scale-105 border-gold-400' : 'border-transparent opacity-70']"
          @click="selectedTheme = t.value"
        >
          {{ t.label }}
        </button>
      </div>
      <button class="btn-gold mt-4" :disabled="saving" @click="saveTheme">
        {{ saving ? '保存中...' : 'テーマを保存' }}
      </button>
      <p v-if="saved" class="mt-2 text-sm text-forest-600">保存しました ✅</p>
    </AppCard>

    <AppCard>
      <h3 class="section-title">アカウント</h3>
      <p class="mb-3 text-sm text-forest-600">{{ authStore.user?.email }}</p>
      <button class="btn-danger w-full" @click="onLogout">ログアウト</button>
    </AppCard>
  </div>
</template>
