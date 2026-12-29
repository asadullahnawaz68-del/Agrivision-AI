"""Compares the colour rules and the U-Net on the hand-drawn test masks (S2-16, TID33).

    python -m severity.compare          prints the table for the report
    python -m severity.compare --use    also copies the U-Net to the server, if it is better

It runs the code of the server itself, so the numbers are those of the real service.
"""

import argparse
import shutil
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parents[2] / "backend"))
from app.modules.severity import segmentation, service  # noqa: E402

from severity.import_masks import OUT, read_split  # noqa: E402
from severity.unet import OUTPUT  # noqa: E402


def percentage(leaf: np.ndarray, lesion: np.ndarray) -> float:
    return 100 * float((lesion & leaf).sum()) / float(leaf.sum())


def _overlap(found: list[np.ndarray], truth: list[np.ndarray]) -> float:
    """IoU over all photos together. A single healthy leaf has no lesion to overlap."""
    both = sum(int((f & t).sum()) for f, t in zip(found, truth, strict=True))
    either = sum(int((f | t).sum()) for f, t in zip(found, truth, strict=True))
    return both / either if either else 1.0


def score(method, pairs: list[tuple[Path, Path]]) -> dict:
    """`method` returns the masks (leaf, lesion), or None when it finds no leaf."""
    leaves, lesions, true_leaves, true_lesions, errors = [], [], [], [], []
    missed = 0
    for photo, mask in pairs:
        rgb = np.asarray(Image.open(photo).convert("RGB"))
        found = method(rgb)
        if found is None:
            missed += 1
            continue
        size = found[0].shape[::-1]
        numbers = np.asarray(Image.open(mask).resize(size, Image.Resampling.NEAREST))
        leaves.append(found[0])
        lesions.append(found[1] & found[0])
        true_leaves.append(numbers > 0)
        true_lesions.append(numbers == 2)
        errors.append(abs(percentage(*found) - percentage(numbers > 0, numbers == 2)))
    return {
        "photos": len(pairs),
        "no_leaf_found": missed,
        "leaf_iou": round(_overlap(leaves, true_leaves), 3),
        "lesion_iou": round(_overlap(lesions, true_lesions), 3),
        # The number that matters for the farmer: how many points the percentage is wrong.
        "severity_error": round(float(np.mean(errors)), 1) if errors else None,
        "worst_error": round(max(errors), 1) if errors else None,
    }


def compare(data: Path, unet: Path) -> dict[str, dict]:
    pairs = read_split("test", data)
    result = {"Colour rules": score(segmentation.segment, pairs)}
    if unet.exists():
        result["U-Net"] = score(service.UNet(unet).segment, pairs)
    return result


def unet_is_better(result: dict[str, dict]) -> bool:
    if "U-Net" not in result:
        return False
    ours, rules = result["U-Net"], result["Colour rules"]
    if ours["severity_error"] is None or ours["no_leaf_found"] > rules["no_leaf_found"]:
        return False
    return rules["severity_error"] is None or ours["severity_error"] < rules["severity_error"]


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--data", type=Path, default=OUT)
    parser.add_argument("--unet", type=Path, default=OUTPUT)
    parser.add_argument("--use", action="store_true")
    args = parser.parse_args()
    result = compare(args.data, args.unet)
    columns = list(next(iter(result.values())))
    print("| Method |", " | ".join(columns), "|")
    print("| --- |", " | ".join("---" for _ in columns), "|")
    for name, numbers in result.items():
        print(f"| {name} |", " | ".join(str(numbers[c]) for c in columns), "|")
    if args.use:
        if not unet_is_better(result):
            raise SystemExit("NOT copied: the U-Net is not better than the colour rules")
        service.UNET.parent.mkdir(exist_ok=True)
        shutil.copy(args.unet, service.UNET)
        print("Copied to", service.UNET)


if __name__ == "__main__":
    main()
