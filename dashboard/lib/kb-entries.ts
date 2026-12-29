export const LEVELS = { low: "Low", moderate: "Moderate", high: "High" } as const;
export const CONTROL_TYPES = {
  cultural: "Cultural",
  biological: "Biological",
  chemical: "Chemical",
} as const;

export type Entry = {
  entry_id: string;
  crop_id: string;
  disease_id: string;
  severity_level: keyof typeof LEVELS;
  control_type: keyof typeof CONTROL_TYPES;
  recommendation_en: string;
  recommendation_ur: string;
  source_id: string;
  dose: string;
  safety_precautions: string;
  status: "draft";
  updated_at: string;
  updated_by_name: string;
};

export type Change = {
  action: "created" | "edited";
  fields: string[];
  editor_name: string;
  changed_at: string;
};

export function dateText(value: string): string {
  return new Date(value).toLocaleString("en-GB", { dateStyle: "medium", timeStyle: "short" });
}
