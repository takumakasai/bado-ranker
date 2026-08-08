/**
 * トークンはlocalStorageで永続化しているためSSRでは判定できない。
 * そのためこのミドルウェアはクライアント遷移時のみ動作させる。
 * - 未ログインで保護ページへアクセス -> /login へ
 * - ログイン済みで /login, /register へアクセス -> / へ
 */
export default defineNuxtRouteMiddleware(async (to) => {
  if (import.meta.server) return

  const authStore = useAuthStore()

  if (!authStore.token) {
    authStore.initFromStorage()
  }

  const publicPages = ['/login', '/register']
  const isPublic = publicPages.includes(to.path)

  if (authStore.token && !authStore.user) {
    try {
      await authStore.fetchMe()
    } catch {
      authStore.clearSession()
    }
  }

  if (!authStore.token && !isPublic) {
    return navigateTo('/login')
  }

  if (authStore.token && isPublic) {
    return navigateTo('/')
  }
})
