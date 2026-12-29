"""Finds the leaf and its diseased regions with colour rules (SE-01, S2-16).

This is the classical method. It needs no training, so it works from the first day. A U-Net can
replace it: `ml/severity/compare.py` compares both on photos with hand-drawn masks.

Colours are measured in CIE Lab: `a` goes from green (-) to red (+), `b` from blue (-) to
yellow (+). Light and shadow mostly change `L`, so the rules for disease use `a` and `b`.
"""

import cv2
import numpy as np

WORKING_SIZE = 512  # the long side, so that the result does not depend on the camera
MIN_LEAF_SHARE = 0.05  # a smaller leaf cannot be measured


def shrink(rgb: np.ndarray) -> np.ndarray:
    scale = WORKING_SIZE / max(rgb.shape[:2])
    if scale >= 1:
        return rgb
    size = (max(1, round(rgb.shape[1] * scale)), max(1, round(rgb.shape[0] * scale)))
    return cv2.resize(rgb, size, interpolation=cv2.INTER_AREA)


def _lab(rgb: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    lab = cv2.cvtColor(rgb.astype(np.float32) / 255, cv2.COLOR_RGB2LAB)
    return lab[..., 0], lab[..., 1], lab[..., 2]


def _kernel(size: int) -> np.ndarray:
    return cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (size, size))


def _largest_part(mask: np.ndarray) -> np.ndarray:
    count, labels, stats, _ = cv2.connectedComponentsWithStats(mask.astype(np.uint8))
    if count < 2:
        return np.zeros_like(mask, bool)
    return labels == 1 + stats[1:, cv2.CC_STAT_AREA].argmax()


def _fill_holes(mask: np.ndarray) -> np.ndarray:
    """A brown or white spot in the middle of the leaf belongs to the leaf."""
    contours, _ = cv2.findContours(mask.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    filled = np.zeros(mask.shape, np.uint8)
    cv2.drawContours(filled, contours, -1, 1, cv2.FILLED)
    return filled.astype(bool)


def _focus(light: np.ndarray) -> np.ndarray:
    """0 to 1: how sharp the photo is around each pixel. The background is often out of focus."""
    edges = np.abs(cv2.Laplacian(cv2.GaussianBlur(light, (0, 0), 1), cv2.CV_32F))
    level = np.log1p(cv2.GaussianBlur(edges, (0, 0), 7))
    low, high = np.percentile(level, (5, 95))
    return np.clip((level - low) / max(high - low, 0.15), 0, 1)


def segment_leaf(rgb: np.ndarray) -> np.ndarray | None:
    """The mask of the main leaf, or None when there is none that can be measured.

    GrabCut separates the leaf from the background by colour and by sharpness. The first guess
    is the green and sharp area near the middle, where the camera frame asks for the leaf.
    """
    light, a, b = _lab(rgb)
    height, width = light.shape
    focus = _focus(light)
    plant = (b > 8) & (a < 25) & (b > a * 0.8)  # green, yellow and brown plant colours
    green = plant & (a < -6)

    y, x = np.mgrid[-1 : 1 : height * 1j, -1 : 1 : width * 1j]
    middle = np.exp(-(x**2 + y**2) / 0.8)
    likely = (0.5 * focus + 0.5 * middle) * np.where(green, 1, np.where(plant, 0.55, 0.1))
    if (green & (likely > 0.45)).mean() < MIN_LEAF_SHARE / 2:
        return None

    guess = np.where(likely > 0.45, cv2.GC_PR_FGD, cv2.GC_PR_BGD).astype(np.uint8)
    guess[likely > 0.75] = cv2.GC_FGD
    guess[(likely < 0.15) | (~green & (focus < 0.1) & (middle < 0.5))] = cv2.GC_BGD
    if len(np.unique(guess)) > 1:
        features = np.dstack([a * 2.5 + 128, b * 2 + 100, focus * 160])
        cv2.setRNGSeed(1)  # the same photo always gives the same result
        models = np.zeros((1, 65)), np.zeros((1, 65))
        features = np.clip(features, 0, 255).astype(np.uint8)
        cv2.grabCut(features, guess, None, *models, 4, cv2.GC_INIT_WITH_MASK)
    leaf = np.isin(guess, (cv2.GC_FGD, cv2.GC_PR_FGD)).astype(np.uint8)
    leaf = cv2.morphologyEx(leaf, cv2.MORPH_CLOSE, _kernel(9))
    leaf = cv2.morphologyEx(leaf, cv2.MORPH_OPEN, _kernel(15))
    leaf = _largest_part(leaf)
    # Lesions near the edge can open a gap in the outline. The gap is closed in proportion to
    # the size of the leaf, so that a diseased edge still counts as leaf.
    gap = max(3, round(0.2 * float(leaf.sum()) ** 0.5)) | 1
    leaf = cv2.copyMakeBorder(leaf.astype(np.uint8), gap, gap, gap, gap, cv2.BORDER_CONSTANT)
    leaf = cv2.morphologyEx(leaf, cv2.MORPH_CLOSE, _kernel(gap))[gap:-gap, gap:-gap]
    leaf = _fill_holes(leaf)
    return leaf if leaf.mean() >= MIN_LEAF_SHARE else None


def segment_disease(rgb: np.ndarray, leaf: np.ndarray) -> np.ndarray:
    """The mask of the leaf pixels that are not healthy green."""
    light, a, b = _lab(rgb)
    # Compare with the greenest part of this leaf, because every variety and every phone shows
    # green differently. The limits stop a fully diseased leaf from counting as healthy.
    greenest = leaf & (a <= np.percentile(a[leaf], 30))
    healthy_a = min(float(np.median(a[greenest])), -10.0)
    healthy_b = float(np.median(b[greenest]))
    turned = a - healthy_a > 9  # yellow, orange, brown, red
    pale = (healthy_b - b > 16) & (a > -8)  # white, grey and black spots
    glare = (light > 92) & (np.hypot(a, b) < 6)
    # The veins are lighter than the leaf, but still green.
    vein = (light > np.median(light[greenest]) + 8) & (a < -8) & (b < healthy_b + 5)

    diseased = (turned | pale) & ~glare & ~vein & leaf
    # The edge of the leaf mixes with the background, and small dots are noise.
    diseased &= cv2.erode(leaf.astype(np.uint8), _kernel(5)).astype(bool)
    return cv2.morphologyEx(diseased.astype(np.uint8), cv2.MORPH_OPEN, _kernel(3)).astype(bool)


def segment(rgb: np.ndarray) -> tuple[np.ndarray, np.ndarray] | None:
    """Returns the masks (leaf, disease) for a photo of any size, at the working size."""
    small = shrink(rgb)
    leaf = segment_leaf(small)
    return None if leaf is None else (leaf, segment_disease(small, leaf))
