import { defineConfig } from "@playwright/test";

/**
 * End-to-end tests of the dashboard (NFR-11). They use the real API, a real MongoDB and the
 * Firebase Auth emulator. Start those three first: see docs/TESTING.md.
 */
export default defineConfig({
  testDir: "./e2e",
  workers: 1, // the tests share one database
  forbidOnly: !!process.env.CI,
  reporter: process.env.CI ? [["github"], ["html", { open: "never" }]] : "list",
  use: {
    baseURL: "http://localhost:3000",
    trace: "retain-on-failure",
    launchOptions: { executablePath: process.env.CHROMIUM_PATH },
  },
  webServer: {
    command: "npm run build && npm run start",
    url: "http://localhost:3000/login",
    reuseExistingServer: !process.env.CI,
    timeout: 180_000,
  },
});
