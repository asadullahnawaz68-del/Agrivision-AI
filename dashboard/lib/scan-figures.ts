/** The answer of GET /scan-figures: the saved scans of the last 30 days. */
export type ScanFigures = {
  total: number;
  days: { day: string; scans: number }[];
  results: { disease_id: string | null; crop_id: string; scans: number }[];
};

export function dayText(day: string): string {
  return new Date(`${day}T00:00:00Z`).toLocaleDateString("en-GB", {
    day: "numeric", month: "short", timeZone: "UTC",
  });
}

export function count(number: number, one: string, many = `${one}s`): string {
  return `${number.toLocaleString("en")} ${number === 1 ? one : many}`;
}
