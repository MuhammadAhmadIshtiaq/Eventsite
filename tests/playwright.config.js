// Playwright configuration
// Local Docker Compose:  BASE_URL=http://localhost:8080 npx playwright test
// AWS / Kubernetes:      BASE_URL=http://<EC2-IP>:30080 npx playwright test
const { defineConfig } = require('@playwright/test');

module.exports = defineConfig({
  testDir: './e2e',
  timeout: 30 * 1000,
  retries: 1,
  reporter: [['list'], ['html', { open: 'never' }]],
  use: {
    baseURL: process.env.BASE_URL || 'http://localhost:8080',
    headless: true,
    screenshot: 'only-on-failure',
    trace: 'on-first-retry',
  },
});
