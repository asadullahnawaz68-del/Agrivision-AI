"""Photo quality numbers and threshold tuning (IC-03, S1-14 and S1-15).

    python -m input_validation.quality data/quality

`data/quality` needs the folders good, blurry, dark and bright. Use real phone photos.
The script prints thresholds and how many photos each one gets wrong. Copy the thresholds to
mobile/packages/leaf_checks/lib/src/image_quality_checker.dart, which has the same formula.
"""

import sys
from pathlib import Path

import cv2
import numpy as np

WORKING_SIZE = 512
PHOTO_TYPES = {".jpg", ".jpeg", ".png"}


def measure(path: Path) -> tuple[float, float]:
    """Returns (sharpness, brightness)."""
    photo = cv2.imread(str(path), cv2.IMREAD_COLOR)
    if photo is None:
        raise ValueError(f"Cannot read {path}")
    height, width = photo.shape[:2]
    scale = WORKING_SIZE / max(height, width)
    if scale < 1:
        size = (max(1, round(width * scale)), max(1, round(height * scale)))
        photo = cv2.resize(photo, size, interpolation=cv2.INTER_AREA)
    grey = photo.astype(np.float64) @ [0.114, 0.587, 0.299]  # OpenCV stores BGR
    contrast = grey.var()
    if contrast < 1:
        return 0.0, float(grey.mean())
    edges = cv2.Laplacian(grey, cv2.CV_64F)[1:-1, 1:-1].var()
    return float(1000 * edges / contrast), float(grey.mean())


def best_split(low: list[float], high: list[float]) -> tuple[float, int]:
    """The threshold between two groups with the fewest photos on the wrong side."""
    values = sorted({*low, *high})
    options = [(a + b) / 2 for a, b in zip(values, values[1:], strict=False)]
    if not options:
        raise SystemExit("Not enough different photos to choose a threshold")

    def score(threshold: float) -> tuple[int, float]:
        wrong = sum(v >= threshold for v in low) + sum(v < threshold for v in high)
        # With equal mistakes, prefer the widest gap to the nearest photo.
        return wrong, -min(abs(v - threshold) for v in values)

    best = min(options, key=score)
    return best, score(best)[0]


def main(root: Path) -> None:
    groups = {}
    for name in ("good", "blurry", "dark", "bright"):
        folder = root / name
        files = sorted(folder.glob("*")) if folder.is_dir() else []
        groups[name] = [measure(p) for p in files if p.suffix.lower() in PHOTO_TYPES]
        if not groups[name]:
            raise SystemExit(f"Add photos to {folder}")
        print(f"{name:7} {len(groups[name])} photos")

    def column(name: str, index: int) -> list[float]:
        return [numbers[index] for numbers in groups[name]]

    for label, low, high in (
        ("blurThreshold", column("blurry", 0), column("good", 0)),
        ("minBrightness", column("dark", 1), column("good", 1)),
        ("maxBrightness", column("good", 1), column("bright", 1)),
    ):
        threshold, wrong = best_split(low, high)
        print(f"{label:14} {threshold:7.1f}   wrong: {wrong} of {len(low) + len(high)}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    main(Path(sys.argv[1]))
