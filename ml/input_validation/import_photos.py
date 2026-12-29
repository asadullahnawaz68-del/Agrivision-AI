"""Copies the photos of an unzipped dataset to data/raw/<folder> and makes them smaller.

    python -m input_validation.import_photos <unzipped dataset> <folder> [--limit 100]

The model sees 224 x 224 pixels, so photos of 6000 x 4000 only make the training slow. Photos are
shrunk to at most 512 pixels, and turned the right way up. `--limit` takes that many photos of
every folder, spread evenly over the folder.

`--fill-black` is for datasets whose background was cut out and painted black. The black is replaced
by blurred soil and plant colours. Otherwise the detection model would learn "black background"
instead of the disease.
"""

import argparse
import re
import zlib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import cv2
import numpy as np

from input_validation.prepare_data import DATA, PHOTO_TYPES, in_order

LONGEST_SIDE = 512


def fill_black(photo: np.ndarray, seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    height, width = photo.shape[:2]
    # From dark soil to dry straw to green plants, as blue, green, red.
    colours = np.array([[40, 60, 85], [95, 140, 170], [50, 110, 70], [140, 150, 155]], np.float32)
    patches = colours[rng.integers(0, len(colours), (4, 4))] + rng.normal(0, 18, (4, 4, 3))
    scene = cv2.resize(patches.astype(np.float32), (width, height), interpolation=cv2.INTER_CUBIC)
    scene += rng.normal(0, 6, (height, width, 1))
    background = (photo.max(axis=2) < 12).astype(np.uint8)
    background = cv2.morphologyEx(background, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    edge = cv2.GaussianBlur(background.astype(np.float32), (0, 0), 1)[..., None]
    return np.clip(photo * (1 - edge) + scene * edge, 0, 255).astype(np.uint8)


def shrink(source: Path, target: Path, fill: bool = False) -> bool:
    photo = cv2.imread(str(source), cv2.IMREAD_COLOR)
    if photo is None:
        print(f"skipped {source}: cannot be read")
        return False
    height, width = photo.shape[:2]
    scale = LONGEST_SIDE / max(height, width)
    if scale < 1:
        size = (max(1, round(width * scale)), max(1, round(height * scale)))
        photo = cv2.resize(photo, size, interpolation=cv2.INTER_AREA)
    if fill:
        photo = fill_black(photo, seed=zlib.crc32(source.name.encode()))
    target.parent.mkdir(parents=True, exist_ok=True)
    return cv2.imwrite(str(target), photo, [cv2.IMWRITE_JPEG_QUALITY, 95])


def choose(files: list[Path], limit: int | None) -> list[Path]:
    if limit is None or len(files) <= limit:
        return files
    return [files[i * len(files) // limit] for i in range(limit)]


def import_photos(
    source: Path, target: Path, limit: int | None = None, fill: bool = False
) -> int:
    folders: dict[Path, list[Path]] = {}
    for path in in_order(source.rglob("*")):
        if path.suffix.lower() in PHOTO_TYPES:
            folders.setdefault(path.parent, []).append(path)
    jobs = []
    for folder, files in folders.items():
        name = re.sub(r"[^A-Za-z0-9]+", "_", str(folder.relative_to(source))).strip("_") or "all"
        # The whole old name stays in the new one: x.jpg and x.png are two photos.
        jobs += [(f, target / name / f"{f.name}.jpg", fill) for f in choose(files, limit)]
    with ThreadPoolExecutor() as pool:
        return sum(pool.map(lambda job: shrink(*job), jobs))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("folder", help="the folder name from data/data_register.csv")
    parser.add_argument("--limit", type=int)
    parser.add_argument("--fill-black", action="store_true")
    args = parser.parse_args()
    count = import_photos(args.source, DATA / "raw" / args.folder, args.limit, args.fill_black)
    print(f"{args.folder}: {count} photos")
