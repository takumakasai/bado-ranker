<script setup lang="ts">
definePageMeta({ middleware: 'admin' })

const sections = [
  { to: '/admin/players', label: 'プレイヤー管理', icon: '👤' },
  { to: '/admin/pairs', label: 'ペア管理', icon: '👥' },
  { to: '/admin/quests', label: 'クエスト管理', icon: '⚔️' },
  { to: '/admin/badges', label: 'バッジ管理', icon: '🎖️' },
  { to: '/admin/matches', label: '試合履歴管理', icon: '📜' },
  { to: '/admin/rankings', label: 'ランキング強制変更', icon: '🏆' },
]
</script>

<template>
  <div>
    <h1 class="page-title">🛠 管理者メニュー</h1>
    <div class="grid grid-cols-2 gap-3">
      <NuxtLink
        v-for="s in sections"
        :key="s.to"
        :to="s.to"
        class="card flex animate-fade-in flex-col items-center justify-center gap-2 p-6 text-center transition-transform hover:-translate-y-1 hover:shadow-lg"
      >
        <span class="text-3xl">{{ s.icon }}</span>
        <span class="font-semibold text-forest-900">{{ s.label }}</span>
      </NuxtLink>
    </div>
  </div>
</template>
