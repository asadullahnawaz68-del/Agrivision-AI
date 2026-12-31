import { expect, test } from "@playwright/test";

import { signIn } from "./helpers";

// TID22 through the browser.
test("an administrator gives a farmer a role and takes it back", async ({ page }) => {
  page.on("dialog", (dialog) => dialog.accept());
  const menu = page.getByRole("navigation", { name: "Main menu" });

  async function setRole(role: string) {
    await signIn(page, "admin");
    await menu.getByRole("link", { name: "Users" }).click();
    await expect(page.getByLabel("Role of Admin Test")).toBeDisabled();
    await page.getByLabel("Search").fill("ali raza");
    await expect(page.getByLabel("Role of Admin Test")).toHaveCount(0);
    await page.getByLabel("Role of Ali Raza").selectOption(role);
    await expect(page.getByRole("status")).toContainText(`Ali Raza is now ${role.toLowerCase()}`);
    await page.getByRole("button", { name: "Sign out" }).click();
    await expect(page.getByRole("heading", { name: "Sign in" })).toBeVisible();
  }

  await setRole("Agriculture officer");
  await signIn(page, "test");
  await expect(menu).toContainText("Cases");
  await expect(menu).not.toContainText("Users");
  await page.getByRole("button", { name: "Sign out" }).click();
  await expect(page.getByRole("heading", { name: "Sign in" })).toBeVisible();

  await setRole("Farmer");
  await signIn(page, "test");
  await expect(page.getByText("Your account is ready")).toBeVisible();
  await page.goto("/overview");
  await expect(page.getByRole("heading", { name: "Access denied" })).toBeVisible();
});
