<script setup lang="ts">
const authStore = useAuthStore()
const route = useRoute()

const tabs = [
  { to: '/', label: 'ホーム', icon: '🏸' },
  { to: '/pairs', label: 'ペア', icon: '👥' },
  { to: '/quests', label: 'クエスト', icon: '⚔️' },
  { to: '/profile', label: 'プレイヤー', icon: '👤' },
  { to: '/settings', label: '設定', icon: '⚙️' },
]

function isActive(to: string) {
  return to === '/' ? route.path === '/' : route.path.startsWith(to)
}
</script>

<template>
  <div class="flex min-h-screen flex-col bg-gradient-to-b from-forest-950 via-forest-900 to-forest-950 text-white">
    <header class="sticky top-0 z-30 flex items-center justify-between border-b border-gold-500/30 bg-forest-950/90 px-4 py-3 backdrop-blur">
      <NuxtLink to="/" class="flex items-center gap-2 text-lg font-bold tracking-wide">
        <span class="text-2xl">🏸</span>
        <span class="bg-gradient-to-r from-gold-300 to-gold-500 bg-clip-text text-transparent">BadoRanker</span>
      </NuxtLink>
      <div class="flex items-center gap-3">
        <span v-if="authStore.player" class="text-sm text-white/80">👤 {{ authStore.player.name }}</span>
        <NuxtLink
          v-if="authStore.isAdmin"
          to="/admin"
          class="flex animate-fade-in items-center gap-1 rounded-full border border-gold-500 px-3 py-1 text-sm text-gold-300 transition-colors hover:bg-gold-500 hover:text-forest-950"
        >
          🛠 管理者メニュー
        </NuxtLink>
      </div>
    </header>

    <main class="mx-auto w-full max-w-3xl flex-1 px-4 py-4 pb-24">
      <ChallengeNotifications v-if="authStore.isLoggedIn" />
      <slot />
    </main>

    <nav class="fixed inset-x-0 bottom-0 z-30 border-t border-gold-500/30 bg-forest-950/95 backdrop-blur">
      <ul class="mx-auto flex max-w-3xl">
        <li v-for="tab in tabs" :key="tab.to" class="flex-1">
          <NuxtLink
            :to="tab.to"
            class="relative flex flex-col items-center gap-0.5 py-2 text-xs transition-all duration-300"
            :class="isActive(tab.to) ? '-translate-y-1 text-gold-400' : 'text-white/60 hover:text-white'"
          >
            <span class="text-xl transition-transform duration-300" :class="isActive(tab.to) && 'scale-125'">{{ tab.icon }}</span>
            <span>{{ tab.label }}</span>
            <span v-if="isActive(tab.to)" class="absolute -top-0.5 h-1 w-1 animate-pop rounded-full bg-gold-400" />
          </NuxtLink>
        </li>
      </ul>
    </nav>
  </div>
</template>
