/** The answer of POST /photo-checks. */
export type PhotoCheck = {
  result: "blurry" | "too_dark" | "too_bright" | "not_supported_leaf" | "accepted";
  crop_id: string | null;
};

const MAX_LONG_SIDE = 1600;
const QUALITY = 0.92;

/**
 * Makes a photo ready to send, like the app does: upright, at most 1600 pixels and a new JPEG,
 * so no location or other hidden detail leaves this device. Throws when it is not a photo.
 */
export async function preparePhoto(source: Blob | HTMLVideoElement): Promise<Blob> {
  const picture = await createImageBitmap(source);
  const scale = Math.min(1, MAX_LONG_SIDE / Math.max(picture.width, picture.height));
  const canvas = document.createElement("canvas");
  canvas.width = Math.round(picture.width * scale);
  canvas.height = Math.round(picture.height * scale);
  const pen = canvas.getContext("2d")!;
  pen.fillStyle = "#fff"; // behind the clear parts of a PNG
  pen.fillRect(0, 0, canvas.width, canvas.height);
  pen.imageSmoothingQuality = "high";
  pen.drawImage(picture, 0, 0, canvas.width, canvas.height);
  picture.close();
  return new Promise((done, fail) => canvas.toBlob(
    (photo) => (photo ? done(photo) : fail(new Error("The photo could not be read"))),
    "image/jpeg",
    QUALITY,
  ));
}
