import { expect, test } from "@playwright/test";

import { signIn } from "./helpers";

// TID17 and TID18 through the browser. Names are unique, so the tests can run again.

test("a source can be added, cited, protected while in use, and deleted", async ({ page }) => {
  const id = Date.now();
  const title = `Test source ${id}`;
  const unused = `Unused source ${id}`;
  page.on("dialog", (dialog) => dialog.accept());
  await signIn(page, "admin");

  const menu = page.getByRole("navigation", { name: "Main menu" });
  await menu.getByRole("link", { name: "Sources" }).click();
  for (const name of [title, unused]) {
    await page.getByRole("button", { name: "Add source" }).click();
    await page.getByLabel("Title").fill(name);
    await page.getByLabel("Organisation").fill("PARC");
    await page.getByLabel("Year").fill("2023");
    await page.getByLabel("Link").fill("https://example.org/wheat");
    await page.getByRole("button", { name: "Save" }).click();
    await expect(page.getByRole("row", { name })).toBeVisible();
  }

  const row = page.getByRole("row", { name: title });
  await row.getByRole("button", { name: "Edit" }).click();
  await page.getByLabel("Year").fill("2024");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(row).toContainText("2024");

  await menu.getByRole("link", { name: "Diseases" }).click();
  await page.getByRole("button", { name: "Add disease" }).click();
  await page.getByLabel("Crop").selectOption("wheat");
  await page.getByLabel("Name in English").fill(`Test disease ${id}`);
  await page.getByLabel(title).check();

  // TID18 step 1: the Urdu name is missing.
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.getByRole("alert").filter({ hasText: "name ur" })).toBeVisible();
  await page.getByLabel("Name in Urdu").fill("آزمائشی بیماری");

  // TID18 step 3: low is above moderate.
  await page.getByLabel("Low is below (%)").fill("30");
  await page.getByLabel("Moderate is up to (%)").fill("20");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.getByText("low limit must be smaller")).toBeVisible();

  // DD-04: a description is complete, or it is not there.
  await page.getByLabel("Symptoms in English").fill("Brown spots on the leaf");
  await page.getByLabel("Low is below (%)").fill("10");
  await page.getByLabel("Moderate is up to (%)").fill("25");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.getByText("write symptoms, cause and spread in both languages")).toBeVisible();
  for (const part of ["Symptoms", "Cause", "How it spreads"]) {
    await page.getByLabel(`${part} in English`).fill("Brown spots on the leaf");
    await page.getByLabel(`${part} in Urdu`).fill("پتے پر بھورے دھبے");
  }
  await page.getByRole("button", { name: "Save" }).click();
  const disease = page.getByRole("row", { name: `Test disease ${id}` });
  await expect(disease).toContainText("Active");

  // KB-02: tapping the citation shows the details of the source.
  await disease.getByRole("button", { name: title }).click();
  await expect(page.getByRole("dialog")).toContainText("PARC");
  await page.getByRole("button", { name: "Close" }).click();

  await disease.getByRole("button", { name: "Deactivate" }).click();
  await expect(disease).toContainText("Inactive");

  await menu.getByRole("link", { name: "Sources" }).click();
  await row.getByRole("button", { name: "Delete" }).click();
  await expect(page.getByText("Cannot delete: used by 1 entry")).toBeVisible();
  await expect(row).toBeVisible();

  const unusedRow = page.getByRole("row", { name: unused });
  await unusedRow.getByRole("button", { name: "Delete" }).click();
  await expect(unusedRow).toHaveCount(0);
});

test("a crop can be edited and switched off and on", async ({ page }) => {
  await signIn(page, "admin");
  await page.getByRole("navigation").getByRole("link", { name: "Crops" }).click();
  const row = page.getByRole("row", { name: "Rice" });
  await row.getByRole("button", { name: "Edit" }).click();
  await page.getByLabel("Name in Urdu").fill("دھان");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.getByRole("dialog")).toHaveCount(0);

  await row.getByRole("button", { name: "Deactivate" }).click();
  await expect(row).toContainText("Inactive");
  await row.getByRole("button", { name: "Activate" }).click();
  await expect(row.getByText("Active", { exact: true })).toBeVisible();
});
