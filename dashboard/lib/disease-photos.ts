/** Example photos of the diseases that the first release knows. */
const PHOTOS: Record<string, string> = {
  wheat_leaf_rust: "wheat_rust",
  wheat_stripe_rust: "wheat_stripe",
  wheat_septoria_leaf_blotch: "wheat_septoria",
  rice_blast: "rice_blast",
  rice_brown_spot: "rice_brown",
  rice_bacterial_leaf_blight: "rice_blight",
  cotton_leaf_curl: "cotton_curl",
  cotton_bacterial_blight: "cotton_blight",
};

export function diseasePhoto(diseaseId: string): string | undefined {
  return PHOTOS[diseaseId] && `/site/${PHOTOS[diseaseId]}.jpg`;
}
