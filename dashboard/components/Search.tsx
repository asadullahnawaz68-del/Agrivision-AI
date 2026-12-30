"use client";

import Link from "next/link";
import { useState } from "react";

import { useList, type Crop, type Disease } from "@/lib/knowledge-base";

import { Icon } from "./Icon";

type Page = { name: string; path: string };
type Result = Page & { kind: string };

const CROPS = "/knowledge-base/crops";
const DISEASES = "/knowledge-base/diseases";

/** Finds the pages of the role, and the crops and diseases if the role may open them. */
export function Search({ pages }: { pages: Page[] }) {
  const [text, setText] = useState("");
  const crops = useList<Crop>("/crops").items ?? [];
  const diseases = useList<Disease>("/diseases").items ?? [];

  const wanted = text.trim().toLowerCase();
  const all: Result[] = [
    ...pages.map((page) => ({ ...page, kind: "Page" })),
    ...crops.map((crop) => ({ name: crop.name_en, path: CROPS, kind: "Crop" })),
    ...diseases.map((disease) => ({ name: disease.name_en, path: DISEASES, kind: "Disease" })),
  ];
  const found = all
    .filter(({ name, path }) =>
      name.toLowerCase().includes(wanted) && pages.some((page) => page.path === path))
    .slice(0, 6);

  return (
    <div className="find" role="search" onKeyDown={(e) => e.key === "Escape" && setText("")}>
      <Icon name="search" />
      <input
        type="search" aria-label="Quick find" autoComplete="off"
        placeholder="Find a page, crop or disease"
        value={text} onChange={(e) => setText(e.target.value)}
      />
      {wanted && (
        <ul>
          {found.map(({ name, path, kind }) => (
            <li key={kind + name}>
              <Link href={path} onClick={() => setText("")}>
                {name}<small className="muted">{kind}</small>
              </Link>
            </li>
          ))}
          {!found.length && <li><span className="muted">Nothing was found.</span></li>}
        </ul>
      )}
    </div>
  );
}
