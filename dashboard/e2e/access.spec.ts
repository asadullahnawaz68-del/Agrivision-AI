import { expect, test } from "@playwright/test";

import { signIn } from "./helpers";

// TID5: every rule of the "Access to the Web Dashboard" decision table.

test("R1: without a session the sign-in page is shown", async ({ page }) => {
  await page.goto("/knowledge-base/sources");
  await expect(page.getByRole("heading", { name: "Sign in" })).toBeVisible();
});

test("a wrong password shows an error", async ({ page }) => {
  await signIn(page, "admin", "wrong123");
  await expect(page.getByText("Incorrect email or password.")).toBeVisible();
});

test("R1: a token that the API refuses signs the user out", async ({ page }) => {
  await page.route("**/dashboard/session", (route) =>
    route.fulfill({
      status: 401,
      headers: { "Access-Control-Allow-Origin": "*" },
      json: { error: { code: "invalid_token", message: "Please sign in again" } },
    }),
  );
  await signIn(page, "admin");
  await expect(page.getByRole("heading", { name: "Sign in" })).toBeVisible();
  await expect(page.getByRole("navigation")).toHaveCount(0);
});

test("R2: a deactivated account is told so", async ({ page }) => {
  await signIn(page, "deactivated");
  await expect(page.getByRole("heading", { name: "Account deactivated" })).toBeVisible();
});

test("R3: a farmer gets access denied", async ({ page }) => {
  await signIn(page, "farmer");
  await expect(page.getByText("Your account is ready")).toBeVisible();
  await page.goto("/overview");
  await expect(page.getByRole("heading", { name: "Access denied" })).toBeVisible();
  await expect(page.getByRole("navigation", { name: "Main menu" })).toHaveCount(0);
});

test("R4: an administrator sees the knowledge base and can sign out", async ({ page }) => {
  await signIn(page, "admin");
  await expect(page.getByRole("link", { name: "Sources" }).first()).toBeVisible();
  await page.getByRole("button", { name: "Sign out" }).click();
  await expect(page.getByRole("heading", { name: "Sign in" })).toBeVisible();
});

test("R4: an analyst sees only analytics and cannot open another page", async ({ page }) => {
  await signIn(page, "analyst");
  const menu = page.getByRole("navigation", { name: "Main menu" });
  await expect(menu).toContainText("Analytics");
  await expect(menu).not.toContainText("Sources");
  await page.goto("/knowledge-base/sources");
  await expect(page.getByRole("heading", { name: "Page not available" })).toBeVisible();
});
