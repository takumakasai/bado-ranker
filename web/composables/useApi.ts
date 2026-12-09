import axios, { type AxiosInstance } from 'axios'

/**
 * axiosインスタンスを生成する。
 * - リクエスト時にPiniaのauthストアからJWTを取得しBearerトークンとして自動付与
 * - レスポンスが401の場合はセッションをクリアしログイン画面へリダイレクト
 */
export function useApi(): AxiosInstance {
  const config = useRuntimeConfig()
  const authStore = useAuthStore()

  const api = axios.create({
    baseURL: config.public.apiBase,
    headers: { 'Content-Type': 'application/json' },
  })

  api.interceptors.request.use((requestConfig) => {
    if (authStore.token) {
      requestConfig.headers = requestConfig.headers ?? {}
      requestConfig.headers.Authorization = `Bearer ${authStore.token}`
    }
    return requestConfig
  })

  api.interceptors.response.use(
    (response) => response,
    (error) => {
      if (error.response?.status === 401) {
        authStore.clearSession()
        if (import.meta.client) {
          navigateTo('/login')
        }
      }
      return Promise.reject(error)
    }
  )

  return api
}
