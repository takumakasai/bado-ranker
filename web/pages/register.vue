<script setup lang="ts">
import type { PlayerType } from '~/types'

definePageMeta({ layout: 'auth' })

const authStore = useAuthStore()

const email = ref('')
const password = ref('')
const name = ref('')
const playerType = ref<PlayerType>('allround')
const errorMessages = ref<string[]>([])
const loading = ref(false)

async function onSubmit() {
  errorMessages.value = []
  loading.value = true
  try {
    await authStore.register({
      email: email.value,
      password: password.value,
      name: name.value,
      player_type: playerType.value,
    })
    await navigateTo('/')
  } catch (e: any) {
    errorMessages.value = e?.response?.data?.errors ?? ['登録に失敗しました']
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="card p-6">
    <h2 class="mb-4 text-lg font-bold text-forest-900">新規登録</h2>
    <form class="space-y-4" @submit.prevent="onSubmit">
      <div>
        <label class="label">名前</label>
        <input v-model="name" class="input" required />
      </div>
      <div>
        <label class="label">メールアドレス</label>
        <input v-model="email" type="email" class="input" required />
      </div>
      <div>
        <label class="label">パスワード</label>
        <input v-model="password" type="password" class="input" required />
      </div>
      <div>
        <label class="label">プレイヤータイプ</label>
        <div class="grid grid-cols-3 gap-2">
          <button
            v-for="t in PLAYER_TYPE_OPTIONS"
            :key="t.value"
            type="button"
            class="rounded-xl border-2 py-2 text-xs transition-colors"
            :class="playerType === t.value ? 'border-gold-500 bg-gold-50 text-gold-700' : 'border-forest-200 text-forest-600'"
            @click="playerType = t.value"
          >
            <img :src="t.icon" class="mx-auto h-8 w-8 object-contain" />
            {{ t.label }}
          </button>
        </div>
      </div>
      <ul v-if="errorMessages.length" class="space-y-0.5 text-sm text-red-600">
        <li v-for="msg in errorMessages" :key="msg">・{{ msg }}</li>
      </ul>
      <button type="submit" class="btn-primary w-full" :disabled="loading">
        {{ loading ? '登録中...' : '登録する' }}
      </button>
    </form>
    <p class="mt-4 text-center text-sm text-forest-700">
      すでにアカウントをお持ちの方は
      <NuxtLink to="/login" class="font-semibold text-gold-600 hover:underline">ログイン</NuxtLink>
    </p>
  </div>
</template>
