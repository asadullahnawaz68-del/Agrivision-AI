"""Builds data/manifest.csv, the list of photos for training (S1-10 and S1-11).

    python -m input_validation.prepare_data

Put each dataset in data/raw/<folder>, with the folder name from data/data_register.csv.
A dataset is used only when its licence is recorded there.

Photos that were taken one after the other often show the same leaf. So 20 neighbouring photos of
a folder always go to the same split, and so do copies of one photo. Otherwise the test result
would look better than it really is.

Datasets with `external` in the column `use` are never used for training or for the threshold.
They show how the model does on photos from another place and another camera.
"""

import csv
import hashlib
import re
import sys
from collections.abc import Iterable
from pathlib import Path

import cv2
import numpy as np

LABELS = ["cotton", "rice", "wheat", "other"]  # the order of the model outputs
DATA = Path("data")
PHOTO_TYPES = {".jpg", ".jpeg", ".png"}
BLOCK = 20


def fingerprint(path: Path) -> str | None:
    """Difference hash: the same for copies of one photo. None if it cannot be read."""
    grey = cv2.imread(str(path), cv2.IMREAD_GRAYSCALE)
    if grey is None:
        return None
    small = cv2.resize(grey, (9, 8), interpolation=cv2.INTER_AREA).astype(np.int16)
    return np.packbits(small[:, 1:] > small[:, :-1]).tobytes().hex()


def in_order(paths: Iterable[Path]) -> list[Path]:
    """Sorted like a person would do it: photo2 comes before photo10."""
    return sorted(
        paths,
        key=lambda p: [(not t.isdigit(), int(t) if t.isdigit() else 0, t)
                       for t in re.split(r"(\d+)", str(p))],
    )


def group_photos(paths: list[Path], prints: list[str]) -> list[str]:
    """Gives neighbouring photos and copies of one photo the same group name."""
    parent: dict[str, str] = {}

    def root(name: str) -> str:
        while parent.setdefault(name, name) != name:
            name = parent[name]
        return name

    blocks = []
    position: dict[Path, int] = {}
    for path, print_ in zip(paths, prints, strict=True):
        number = position.get(path.parent, 0)
        position[path.parent] = number + 1
        block = f"{path.parent.name}/{number // BLOCK}"
        blocks.append(block)
        a, b = sorted((root(block), root(f"copy {print_}")))
        parent[b] = a
    return [root(block) for block in blocks]


def split_for(group: str) -> str:
    """70% train, 15% validation, 15% test. It depends only on the photo, so it is stable."""
    number = int(hashlib.sha256(group.encode()).hexdigest(), 16) % 100
    return "train" if number < 70 else "val" if number < 85 else "test"


def read_register(path: Path) -> list[dict]:
    with path.open(encoding="utf-8", newline="") as file:
        return list(csv.DictReader(file))


def build(data: Path) -> list[dict]:
    rows = []
    for dataset in read_register(data / "data_register.csv"):
        folder = data / "raw" / dataset["folder"]
        if not folder.is_dir():
            print(f"skipped {dataset['folder']}: not downloaded")
            continue
        if dataset["licence"].upper() in ("", "TO CHECK"):
            print(f"skipped {dataset['folder']}: write its licence in data_register.csv first")
            continue
        if dataset["label"] not in LABELS:
            raise SystemExit(f"Unknown label {dataset['label']!r} for {dataset['folder']}")
        external = dataset.get("use") == "external"
        paths, prints = [], []
        for path in in_order(folder.rglob("*")):
            if path.suffix.lower() not in PHOTO_TYPES:
                continue
            print_ = fingerprint(path)
            if print_ is None:
                print(f"skipped {path}: cannot be read")
                continue
            paths.append(path)
            prints.append(print_)
        for path, group in zip(paths, group_photos(paths, prints), strict=True):
            rows.append(
                {
                    "path": path.relative_to(data).as_posix(),
                    "label": dataset["label"],
                    "dataset": dataset["folder"],
                    "split": "external" if external else split_for(f"{dataset['folder']}/{group}"),
                }
            )
    return rows


def main() -> None:
    rows = build(DATA)
    missing = set(LABELS) - {row["label"] for row in rows if row["split"] != "external"}
    if missing:
        sys.exit(f"No photos for: {', '.join(sorted(missing))}. See ml/README.md.")
    with (DATA / "manifest.csv").open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    for label in LABELS:
        counts = [
            f"{split} {sum(r['label'] == label and r['split'] == split for r in rows)}"
            for split in ("train", "val", "test", "external")
        ]
        print(f"{label:7}", ", ".join(counts))


if __name__ == "__main__":
    main()
