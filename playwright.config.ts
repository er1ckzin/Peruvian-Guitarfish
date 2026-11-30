import { defineConfig, devices } from '@playwright/test'

export default defineConfig({
  use: {
    baseURL: 'http://localhost:4173',
    channel: process.env.PW_CHANNEL || undefined,
  },
  projects: [
    { name: 'escritorio', use: { viewport: { width: 1366, height: 900 } } },
    { name: 'móvil', use: { ...devices['Pixel 7'] } },
  ],
  webServer: {
    command: 'node node_modules/vite/bin/vite.js preview --host localhost --port 4173 --strictPort',
    url: 'http://localhost:4173',
    reuseExistingServer: process.env.PW_REUSE_SERVER === "1",
  },
})

