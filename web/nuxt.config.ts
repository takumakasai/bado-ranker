export default defineNuxtConfig({
  compatibilityDate: '2024-11-01',
  devtools: { enabled: false },

  modules: ['@pinia/nuxt', '@nuxtjs/tailwindcss'],

  css: ['@mdi/font/css/materialdesignicons.min.css', '~/assets/css/main.css'],

  runtimeConfig: {
    public: {
      apiBase: process.env.NUXT_PUBLIC_API_BASE || 'http://localhost:3000/api/v1',
    },
  },

  app: {
    head: {
      title: 'BadoRanker',
      meta: [
        { name: 'viewport', content: 'width=device-width, initial-scale=1' },
        { name: 'description', content: 'バドミントン個人・ペアランキング管理アプリ' },
      ],
    },
  },

  typescript: {
    strict: true,
  },

  vite: {
    server: {
      watch: {
        usePolling: true,
      },
    },
  },
})
