"""Prepares the hand-drawn masks for training and testing (S2-15).

    python -m severity.import_masks <unzipped CVAT export> <folder with the photos>

Draw the masks as described in ANNOTATION_GUIDE.md and export them from CVAT as
"Segmentation mask 1.1". Writes data/severity/{photos,masks}/<name>.png with one number per pixel:
0 background, 1 healthy leaf, 2 lesion.
"""

import argparse
import zlib
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageOps

NUMBERS = {"background": 0, "leaf": 1, "lesion": 2}
OUT = Path("data/severity")
LONG_SIDE = 1024


def read_colours(labelmap: Path) -> dict[tuple[int, ...], int]:
    """labelmap.txt has lines such as `leaf:52,209,83::`."""
    colours = {}
    for line in labelmap.read_text(encoding="utf-8").splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        name, colour, *_ = line.split(":")
        if name.lower() not in NUMBERS:
            raise SystemExit(f"Unknown label '{name}'. Use only: {', '.join(NUMBERS)}")
        colours[tuple(int(v) for v in colour.split(","))] = NUMBERS[name.lower()]
    if missing := set(NUMBERS.values()) - set(colours.values()):
        raise SystemExit(f"labelmap.txt has no colour for label number {sorted(missing)}")
    return colours


def to_numbers(picture: np.ndarray, colours: dict[tuple[int, ...], int]) -> np.ndarray:
    mask = np.full(picture.shape[:2], 255, np.uint8)
    for colour, number in colours.items():
        mask[(picture == colour).all(axis=-1)] = number
    if (mask == 255).any():
        raise ValueError("it has colours that are not in labelmap.txt")
    if not mask.any():
        raise ValueError("no leaf is marked")
    return mask


def split_of(name: str) -> str:
    """The same photo is always in the same split, also after more photos are added."""
    part = zlib.crc32(name.encode()) % 100
    return "test" if part < 25 else "val" if part < 40 else "train"


def import_masks(export: Path, photos: Path, out: Path = OUT) -> int:
    colours = read_colours(export / "labelmap.txt")
    types = {".jpg", ".jpeg", ".png"}
    by_name = {p.stem: p for p in photos.rglob("*") if p.suffix.lower() in types}
    for folder in ("photos", "masks"):
        (out / folder).mkdir(parents=True, exist_ok=True)
    done = 0
    for path in sorted((export / "SegmentationClass").rglob("*.png")):
        try:
            photo = Image.open(by_name[path.stem]).convert("RGB")
            mask = to_numbers(np.asarray(Image.open(path).convert("RGB")), colours)
            if photo.size != mask.shape[::-1]:
                # CVAT may show the photo turned as the EXIF data says.
                photo = ImageOps.exif_transpose(Image.open(by_name[path.stem])).convert("RGB")
            if photo.size != mask.shape[::-1]:
                raise ValueError("photo and mask have different sizes")
        except KeyError:
            print(f"Skipped {path.name}: the photo is missing")
            continue
        except ValueError as problem:
            print(f"Skipped {path.name}: {problem}")
            continue
        photo.thumbnail((LONG_SIDE, LONG_SIDE), Image.Resampling.BOX)
        mask = cv2.resize(mask, photo.size, interpolation=cv2.INTER_NEAREST)
        photo.save(out / "photos" / f"{path.stem}.png")
        Image.fromarray(mask).save(out / "masks" / f"{path.stem}.png")
        done += 1
    return done


def read_split(split: str, data: Path = OUT) -> list[tuple[Path, Path]]:
    pairs = [
        (data / "photos" / mask.name, mask)
        for mask in sorted((data / "masks").glob("*.png"))
        if split_of(mask.stem) == split
    ]
    if not pairs:
        raise SystemExit(f"The {split} split has no photos. Annotate more photos first")
    return pairs


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("export", type=Path)
    parser.add_argument("photos", type=Path)
    args = parser.parse_args()
    print(f"Imported {import_masks(args.export, args.photos)} masks to {OUT}")
