import { expect, test, type Page } from "@playwright/test";

import { PASSWORD } from "./helpers";

// TID1 on the website: an ordinary account, and never a dashboard account.

const EMULATOR = process.env.NEXT_PUBLIC_FIREBASE_AUTH_EMULATOR ?? "http://localhost:9099";
const PROJECT = process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID ?? "demo-agrivision";

async function fill(page: Page, email: string, again = PASSWORD) {
  await page.getByLabel("Full name").fill("Sana Malik");
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password", { exact: true }).fill(PASSWORD);
  await page.getByLabel("Confirm password").fill(again);
  await page.getByRole("checkbox").check();
  await page.getByRole("button", { name: "Create account" }).click();
}

/** Opens the link that the emulator would have sent by email. */
async function openEmailLink(email: string) {
  const answer = await fetch(`${EMULATOR}/emulator/v1/projects/${PROJECT}/oobCodes`);
  const { oobCodes } = (await answer.json()) as { oobCodes: { email: string; oobLink: string }[] };
  await fetch(oobCodes.filter((code) => code.email === email).at(-1)!.oobLink);
}

test("a visitor creates an account, and it has no dashboard", async ({ page }) => {
  const email = `new-${Date.now()}@agrivision.pk`;
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto("/");
  await page.getByRole("link", { name: "Create account" }).click();
  await expect(page).toHaveURL(/sign-up/);

  await fill(page, email, "Other#2026");
  await expect(page.getByText("The passwords are not the same.")).toBeVisible();
  await page.getByLabel("Confirm password").fill(PASSWORD);
  await page.getByRole("button", { name: "Create account" }).click();

  await expect(page.getByRole("heading", { name: "Check your inbox" })).toBeVisible();
  await page.getByRole("button", { name: "I opened the link" }).click();
  await expect(page.getByText("has not been opened yet")).toBeVisible();

  const consent = page.waitForResponse((response) => response.url().endsWith("/consents"));
  await openEmailLink(email);
  await page.getByRole("button", { name: "I opened the link" }).click();
  await expect(page.getByRole("heading", { name: "Welcome, Sana Malik" })).toBeVisible();
  expect((await consent).status()).toBe(204);

  await page.goto("/users");
  await expect(page.getByRole("heading", { name: "Access denied" })).toBeVisible();
  await page.getByRole("link", { name: "My account" }).click();
  await page.getByRole("button", { name: "Sign out" }).click();
  await expect(page.getByRole("heading", { name: "Sign in" })).toBeVisible();
});

test("an email that has an account is told to sign in", async ({ page }) => {
  await page.goto("/login");
  await page.getByRole("link", { name: "Create account" }).click();
  await fill(page, "farmer@agrivision.pk");
  await expect(page.getByText("already has an account")).toBeVisible();
});
