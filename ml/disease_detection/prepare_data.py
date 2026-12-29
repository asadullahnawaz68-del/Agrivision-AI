"""Builds data/disease_manifest.csv: which photo has which disease and split (S2-08).

    python -m disease_detection.prepare_data

The photos are in data/raw/<folder>, the same folders as for the leaf check. In
data/disease_register.csv one line says which subfolder shows which disease. Subfolders that no
line names (for example tungro) are left out, and the script prints them.

Neighbouring photos and copies of one photo stay in the same split, as in the leaf check. But the
leaf check gives every group a split by chance, and some diseases have only 100 photos, which is 5
groups. So here the groups are dealt out for each class, and every class gets test photos.
"""

import csv
import hashlib
import re
import sys
from collections import Counter
from pathlib import Path

from disease_detection.classes import CLASS_IDS
from input_validation.prepare_data import (
    DATA,
    PHOTO_TYPES,
    fingerprint,
    group_photos,
    in_order,
    read_register,
)

SPLITS = ("train", "val", "test", "external")
MANIFEST = "disease_manifest.csv"


def plain(name: str) -> str:
    """'Bacterial Leaf-Blight' and 'Bacterialleafblight' are the same folder name."""
    return re.sub(r"[^a-z0-9]", "", name.lower())


def class_for(folder: str, lines: list[dict]) -> str | None:
    """The class of a subfolder. An empty `subfolder` means: the folder name is the class id."""
    name = plain(folder)
    for line in lines:
        if not line["subfolder"]:
            return next((c for c in CLASS_IDS if plain(c) in name), None)
        if plain(line["subfolder"]) in name:
            return line["class"]
    return None


def deal_out(rows: list[dict]) -> None:
    """Sets the split: about 15% validation, 15% test and the rest training, for every class."""
    sizes: dict[str, dict[str, Counter[str]]] = {}
    for row in rows:
        sizes.setdefault(row["class"], {}).setdefault(row["dataset"], Counter())[row["group"]] += 1
    split_of: dict[str, str] = {}
    for datasets in sizes.values():
        for groups in datasets.values():
            goal = 0.15 * sum(groups.values())
            order = sorted(groups, key=lambda g: hashlib.sha256(g.encode()).hexdigest())
            done = Counter(
                {s: sum(n for g, n in groups.items() if split_of.get(g) == s) for s in SPLITS}
            )
            for group in order:
                if group in split_of:  # a copy of a photo of another class
                    continue
                split = next((s for s in ("test", "val") if done[s] < goal), "train")
                split_of[group] = split
                done[split] += groups[group]
    for row in rows:
        row["split"] = split_of[row.pop("group")]


def build(data: Path) -> list[dict]:
    register: dict[str, list[dict]] = {}
    for line in read_register(data / "disease_register.csv"):
        if line["class"] and line["class"] not in CLASS_IDS:
            raise SystemExit(f"Unknown class {line['class']!r} for {line['folder']}")
        register.setdefault(line["folder"], []).append(line)

    rows, external_rows = [], []
    for dataset, lines in register.items():
        root = data / "raw" / dataset
        if not root.is_dir():
            print(f"skipped {dataset}: not downloaded")
            continue
        if any(line["licence"].upper() in ("", "TO CHECK") for line in lines):
            print(f"skipped {dataset}: write its licence in disease_register.csv first")
            continue
        external = lines[0]["use"] == "external"
        unused: Counter[str] = Counter()
        paths, prints, classes = [], [], []
        for path in in_order(root.rglob("*")):
            if path.suffix.lower() not in PHOTO_TYPES:
                continue
            folder = path.parent.relative_to(root).as_posix()
            class_id = class_for(folder, lines)
            print_ = fingerprint(path) if class_id else None
            if class_id is None or print_ is None:
                unused[folder] += 1
                continue
            paths.append(path)
            prints.append(print_)
            classes.append(class_id)
        for folder, count in unused.items():
            print(f"not used: {dataset}/{folder}, {count} photos")
        for path, class_id, group in zip(paths, classes, group_photos(paths, prints), strict=True):
            row = {
                "path": path.relative_to(data).as_posix(),
                "class": class_id,
                "dataset": dataset,
            }
            if external:
                external_rows.append(row | {"split": "external"})
            else:
                rows.append(row | {"group": f"{dataset}/{group}"})
    deal_out(rows)
    return rows + external_rows


def main(data: Path = DATA) -> None:
    rows = build(data)
    counts = Counter((row["class"], row["split"]) for row in rows)
    print(f"{'':28}" + "".join(f"{split:>10}" for split in SPLITS))
    for class_id in CLASS_IDS:
        print(f"{class_id:28}" + "".join(f"{counts[class_id, split]:10}" for split in SPLITS))
    missing = [c for c in CLASS_IDS if not all(counts[c, s] for s in ("train", "val", "test"))]
    if missing:
        sys.exit(f"Not enough photos for: {', '.join(missing)}. See ml/README.md.")
    with (data / MANIFEST).open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    main()
