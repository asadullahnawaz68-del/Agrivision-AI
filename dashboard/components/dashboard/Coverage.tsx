import Link from "next/link";

import { Icon } from "@/components/Icon";
import { LEVELS, type Entry } from "@/lib/kb-entries";
import type { Crop, Disease } from "@/lib/knowledge-base";
import { count } from "@/lib/scan-figures";

import styles from "./dashboard.module.css";

export type Level = keyof typeof LEVELS;
export const LEVEL_IDS = Object.keys(LEVELS) as Level[];

/** How many of the places in the table have at least one entry. */
export function covered(diseases: Disease[], entries: Entry[]): number {
  return diseases.reduce((sum, { disease_id }) => sum + LEVEL_IDS.filter((level) =>
    entries.some((e) => e.disease_id === disease_id && e.severity_level === level)).length, 0);
}

/** Which disease has advice for which severity. An empty place opens the form for it. */
export function Coverage(props: { crops: Crop[]; diseases: Disease[]; entries: Entry[] }) {
  return (
    <div className={styles.coverage}>
      <table>
        <thead>
          <tr>
            <th>Disease</th>
            {LEVEL_IDS.map((level) => <th key={level}>{LEVELS[level]}</th>)}
          </tr>
        </thead>
        <tbody>
          {props.diseases.map((disease, row) => (
            <tr key={disease.disease_id}>
              <th scope="row">
                {disease.name_en}
                <small>{props.crops.find((c) => c.crop_id === disease.crop_id)?.name_en}</small>
              </th>
              {LEVEL_IDS.map((level, column) => {
                const found = props.entries.filter((e) =>
                  e.disease_id === disease.disease_id && e.severity_level === level).length;
                const query = new URLSearchParams({
                  crop: disease.crop_id, disease: disease.disease_id, level,
                });
                const place = `${disease.name_en}, ${LEVELS[level].toLowerCase()}`;
                return (
                  <td key={level}>
                    <Link
                      href={`/knowledge-base/entries${found ? "" : `?${query}`}`} prefetch={false}
                      data-full={found > 0 || undefined}
                      aria-label={found
                        ? `${place}: ${count(found, "entry", "entries")}`
                        : `${place}: add the first entry`}
                      style={{ transitionDelay: `${row * 45 + column * 45}ms` }}
                    >
                      {found ? <><Icon name="check" size={16} />{found}</> : <Icon name="add" size={16} />}
                    </Link>
                  </td>
                );
              })}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
