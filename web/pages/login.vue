<script setup lang="ts">
definePageMeta({ layout: 'auth' })

const authStore = useAuthStore()
const email = ref('')
const password = ref('')
const errorMessages = ref<string[]>([])
const loading = ref(false)

async function onSubmit() {
  errorMessages.value = []
  loading.value = true
  try {
    await authStore.login(email.value, password.value)
    await navigateTo('/')
  } catch (e: any) {
    errorMessages.value = e?.response?.data?.errors ?? ['ログインに失敗しました']
  } finally {
    loading.value = false
  }
}

async function onAdminLogin() {
  errorMessages.value = []
  loading.value = true
  try {
    await authStore.login('admin@example.com', 'password')
    await navigateTo('/')
  } catch (e: any) {
    errorMessages.value = e?.response?.data?.errors ?? ['ログインに失敗しました']
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="card p-6">
    <h2 class="mb-4 text-lg font-bold text-forest-900">ログイン</h2>
    <form class="space-y-4" @submit.prevent="onSubmit">
      <div>
        <label class="label">メールアドレス</label>
        <input v-model="email" type="email" required class="input" placeholder="you@example.com" />
      </div>
      <div>
        <label class="label">パスワード</label>
        <input v-model="password" type="password" required class="input" placeholder="••••••••" />
      </div>
      <ul v-if="errorMessages.length" class="space-y-0.5 text-sm text-red-600">
        <li v-for="msg in errorMessages" :key="msg">・{{ msg }}</li>
      </ul>
      <button type="submit" class="btn-primary w-full" :disabled="loading">
        {{ loading ? 'ログイン中...' : 'ログイン' }}
      </button>
    </form>
    <button
      type="button"
      class="mt-3 w-full rounded-lg border border-dashed border-amber-500 py-2 text-sm font-semibold text-amber-700 hover:bg-amber-50"
      :disabled="loading"
      @click="onAdminLogin"
    >
      🔧 管理者ログイン (開発用)
    </button>
    <p class="mt-4 text-center text-sm text-forest-700">
      アカウントをお持ちでない方は
      <NuxtLink to="/register" class="font-semibold text-gold-600 hover:underline">新規登録</NuxtLink>
    </p>
  </div>
</template>
