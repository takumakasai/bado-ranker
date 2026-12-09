/** /admin/* 用ガード: admin以外は / へリダイレクト */
export default defineNuxtRouteMiddleware(() => {
  if (import.meta.server) return

  const authStore = useAuthStore()
  if (!authStore.isAdmin) {
    return navigateTo('/')
  }
})
