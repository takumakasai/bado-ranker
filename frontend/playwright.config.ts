import { defineConfig, devices } from '@playwright/test'

export default defineConfig({
  testDir: './tests/e2e',
  timeout: 30_000,
  fullyParallel: true,
  retries: 0,
  reporter: 'list',
  use: {
    baseURL: 'http://localhost:3001',
    trace: 'on-first-retry',
  },
  webServer: {
    command: 'npm run preview',
    port: 3001,
    reuseExistingServer: !process.env.CI,
    timeout: 120_000,
    env: {
      NITRO_PORT: '3001',
      PORT: '3001',
      NUXT_PUBLIC_API_BASE: 'http://localhost:3000/api/v1',
    },
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
})
