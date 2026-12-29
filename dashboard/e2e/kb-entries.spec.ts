import { expect, test } from "@playwright/test";

import { signIn } from "./helpers";

// TID34 and TID35 through the browser.
test("a chemical entry needs dose and safety, and every change is logged", async ({ page }) => {
  const text = `Spray only when the rust spreads (${Date.now()})`;
  await signIn(page, "admin");
  const menu = page.getByRole("navigation", { name: "Main menu" });
  await menu.getByRole("link", { name: "Advice entries" }).click();
  await page.getByRole("button", { name: "Add entry" }).click();
  const form = page.getByRole("dialog");
  // The label text of a list also contains its options, so the lists are found by name.
  const list = (name: string) => form.locator(`select[name="${name}"]`);
  await list("crop_id").selectOption("Wheat");
  await list("disease_id").selectOption({ index: 1 });
  await list("severity_level").selectOption("High");
  await list("control_type").selectOption("Chemical");
  await form.getByLabel("Recommendation in English").fill(text);
  await form.getByLabel("Recommendation in Urdu").fill("زنگ پھیلنے پر ہی سپرے کریں۔");
  await list("source_id").selectOption({ index: 1 });
  await form.getByRole("button", { name: "Save" }).click();
  await expect(form.getByText("Dose and safety precautions required")).toBeVisible();

  await form.getByLabel("Dose").fill("As on the label (test)");
  await form.getByLabel("Safety precautions").fill("Wear gloves and a mask");
  await form.getByRole("button", { name: "Save" }).click();
  const row = page.getByRole("row", { name: text });
  await expect(row).toContainText("Draft");

  await row.getByRole("button", { name: "Edit" }).click();
  await expect(form.getByLabel("Dose")).toHaveValue("As on the label (test)");
  await list("severity_level").selectOption("Moderate");
  await form.getByRole("button", { name: "Save" }).click();
  await expect(row).toContainText("Moderate");

  await row.getByRole("button", { name: "History" }).click();
  const history = page.getByRole("dialog", { name: "History" });
  await expect(history).toContainText("Admin Test changed: severity level");
  await expect(history).toContainText("Added by Admin Test");
});
