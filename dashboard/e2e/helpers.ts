import type { Page } from "@playwright/test";

/** Accounts from backend/scripts/seed_dev_users.py. They exist only in the emulator. */
export const PASSWORD = "Agri#2026";

export async function signIn(page: Page, name: string, password = PASSWORD) {
  await page.goto("/login");
  await page.getByLabel("Email").fill(`${name}@agrivision.pk`);
  await page.getByLabel("Password", { exact: true }).fill(password);
  await page.getByRole("button", { name: "Sign in" }).click();
}
