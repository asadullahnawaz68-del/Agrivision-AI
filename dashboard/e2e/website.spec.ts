import { expect, test } from "@playwright/test";

import { PASSWORD, signIn } from "./helpers";

test("the intro can be skipped and does not come back in the same visit", async ({ page }) => {
  await page.goto("/");
  const skip = page.getByRole("button", { name: "Skip intro" });
  await skip.click();
  await expect(page.getByRole("heading", { name: "Photograph a leaf." })).toBeVisible();
  await page.reload();
  await expect(page.getByRole("button", { name: "Replay intro" })).toBeVisible();
  await expect(skip).toHaveCount(0);
});

test("without animations the website opens at once and leads to the sign-in page", async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto("/");
  await page.getByRole("link", { name: "Open the dashboard" }).click();
  await expect(page.getByRole("heading", { name: "Sign in" })).toBeVisible();
});

test("the map shows the week that is chosen", async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto("/");
  const cases = page.getByText("cases per 1,000 scans");
  const last = await cases.textContent();
  await page.getByRole("button", { name: "Week 1" }).click();
  await expect(cases).not.toHaveText(last ?? "");
});

test("the password can be shown and hidden", async ({ page }) => {
  await page.goto("/login");
  const password = page.getByLabel("Password", { exact: true });
  await password.fill(PASSWORD);
  await expect(password).toHaveAttribute("type", "password");
  await page.getByRole("button", { name: "Show password" }).click();
  await expect(password).toHaveAttribute("type", "text");
  await page.getByRole("button", { name: "Hide password" }).click();
  await expect(password).toHaveAttribute("type", "password");
});

test("the overview shows figures from the knowledge base and the search opens a page", async ({ page }) => {
  await signIn(page, "admin");
  await expect(page.getByRole("heading", { name: "Diseases by crop" })).toBeVisible();
  await expect(page.getByRole("heading", { name: "Accounts by role" })).toBeVisible();
  await expect(page.getByRole("heading", { name: "Leaf scans" })).toBeVisible();
  await page.getByRole("searchbox").fill("users");
  await page.getByRole("search").getByRole("link", { name: "Users" }).click();
  await expect(page.getByRole("heading", { name: "Users" })).toBeVisible();
});

test("a severity without advice opens the form for it", async ({ page }) => {
  await signIn(page, "admin");
  await page.getByRole("link", { name: "Stripe rust, low: add the first entry" }).click();
  const form = page.getByRole("dialog", { name: "Add entry" });
  await expect(form.locator('select[name="crop_id"]')).toHaveValue("wheat");
  await expect(form.locator('select[name="disease_id"]')).toHaveValue("wheat_stripe_rust");
  await expect(form.locator('select[name="severity_level"]')).toHaveValue("low");
});

test("an analyst sees the figures but no links to the pages of an administrator", async ({ page }) => {
  await signIn(page, "analyst");
  await expect(page.getByRole("heading", { name: "Leaf scans" })).toBeVisible();
  await expect(page.getByRole("heading", { name: "Accounts by role" })).toHaveCount(0);
  await expect(page.getByRole("link", { name: "All diseases" })).toHaveCount(0);
  await expect(page.locator("main .error")).toHaveCount(0);
});
