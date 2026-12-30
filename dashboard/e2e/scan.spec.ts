import path from "node:path";

import { expect, test } from "@playwright/test";

const PHOTOS = path.join(__dirname, "../../mobile/packages/leaf_checks/test/photos");

// Chromium shows a moving test picture instead of a real camera.
test.use({
  launchOptions: {
    executablePath: process.env.CHROMIUM_PATH,
    args: ["--use-fake-device-for-media-stream", "--use-fake-ui-for-media-stream"],
  },
});

test.beforeEach(async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
});

test("a visitor takes a photo with the camera and gets an answer", async ({ page }) => {
  await page.goto("/");
  await page.getByRole("link", { name: "Scan a leaf" }).last().click();
  await page.getByRole("button", { name: "Open camera" }).click();
  await page.getByRole("button", { name: "Take photo" }).click();
  await expect(page.getByAltText("Your photo")).toBeVisible();
  await expect(page.getByLabel("Camera", { exact: true })).toBeHidden();
  await page.getByRole("button", { name: "Check this photo" }).click();
  await expect(page.getByRole("heading", { name: "Leaf not recognised" })).toBeVisible();
});

test("a photo from the gallery is checked and no disease is named", async ({ page }) => {
  await page.goto("/scan");
  const gallery = page.getByLabel("Photo from gallery");
  const send = page.getByRole("button", { name: "Check this photo" });

  await gallery.setInputFiles(path.join(PHOTOS, "rice_healthy.jpg"));
  await send.click();
  await expect(page.getByRole("heading", { name: "The photo is good" })).toBeVisible();
  await expect(page.getByText("Looks like: Rice")).toBeVisible();
  await expect(page.getByText("That check is not on the website yet")).toBeVisible();

  await gallery.setInputFiles(path.join(PHOTOS, "dark.jpg"));
  await expect(page.getByRole("heading", { name: "The photo is good" })).toHaveCount(0);
  await send.click();
  await expect(page.getByRole("heading", { name: "Photo is too dark" })).toBeVisible();

  await gallery.setInputFiles(path.join(PHOTOS, "expected.json"));
  await expect(page.getByText("This photo could not be opened")).toBeVisible();
});

test("a blocked camera is explained and the gallery still works", async ({ page }) => {
  await page.addInitScript(() => {
    navigator.mediaDevices.getUserMedia = () =>
      Promise.reject(new DOMException("blocked", "NotAllowedError"));
  });
  await page.goto("/scan");
  await page.getByRole("button", { name: "Open camera" }).click();
  await expect(page.getByText("The camera is blocked.")).toBeVisible();
  await expect(page.getByRole("button", { name: "Choose from gallery" })).toBeEnabled();
});
