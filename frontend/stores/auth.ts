import { defineStore } from 'pinia'
import type { AuthResponse, Player, User } from '~/types'

interface AuthState {
  token: string | null
  user: User | null
  player: Player | null
}

const TOKEN_KEY = 'badoranker_token'

export const useAuthStore = defineStore('auth', {
  state: (): AuthState => ({
    token: null,
    user: null,
    player: null,
  }),

  getters: {
    isLoggedIn: (state) => !!state.token,
    isAdmin: (state) => state.user?.role === 'admin',
  },

  actions: {
    /** localStorageに保存されたトークンを復元する（クライアントのみ） */
    initFromStorage() {
      if (import.meta.client) {
        const stored = localStorage.getItem(TOKEN_KEY)
        if (stored) this.token = stored
      }
    },

    setSession(data: AuthResponse) {
      this.token = data.token
      this.user = data.user
      this.player = data.player
      if (import.meta.client) {
        localStorage.setItem(TOKEN_KEY, data.token)
      }
    },

    clearSession() {
      this.token = null
      this.user = null
      this.player = null
      if (import.meta.client) {
        localStorage.removeItem(TOKEN_KEY)
      }
    },

    async login(email: string, password: string) {
      const api = useApi()
      const { data } = await api.post<AuthResponse>('/auth/login', { email, password })
      this.setSession(data)
    },

    async register(payload: { email: string; password: string; name: string; player_type: string }) {
      const api = useApi()
      const { data } = await api.post<AuthResponse>('/auth/register', payload)
      this.setSession(data)
    },

    async fetchMe() {
      const api = useApi()
      const { data } = await api.get<{ user: User; player: Player }>('/auth/me')
      this.user = data.user
      this.player = data.player
    },

    logout() {
      this.clearSession()
      navigateTo('/login')
    },
  },
})
