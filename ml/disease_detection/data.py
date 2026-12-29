"""Loads the photos of one split for the detection model."""

import csv
from pathlib import Path

import numpy as np
import tensorflow as tf

from disease_detection.classes import CLASS_IDS
from disease_detection.prepare_data import MANIFEST


def read_split(data: Path, split: str) -> list[dict]:
    with (data / MANIFEST).open(encoding="utf-8", newline="") as file:
        return [row for row in csv.DictReader(file) if row["split"] == split]


def load_split(
    data: Path, split: str, size: int, batch: int = 32
) -> tuple[tf.data.Dataset, np.ndarray]:
    """Returns the batches and the class number of every photo, in the same order."""
    rows = read_split(data, split)
    if not rows:
        raise SystemExit(f"The {split} split has no photos")
    paths = [str(data / row["path"]) for row in rows]
    labels = np.array([CLASS_IDS.index(row["class"]) for row in rows])

    def load(path, label):
        photo = tf.io.decode_image(tf.io.read_file(path), channels=3, expand_animations=False)
        # Same as the app: shrink to a square by averaging, values stay 0 to 255.
        photo = tf.image.resize(photo, (size, size), method="area")
        return tf.ensure_shape(photo, (size, size, 3)), label

    dataset = tf.data.Dataset.from_tensor_slices((paths, labels))
    if split == "train":
        dataset = dataset.shuffle(len(paths), seed=7)
    dataset = dataset.map(load, num_parallel_calls=tf.data.AUTOTUNE)
    return dataset.batch(batch).prefetch(tf.data.AUTOTUNE), labels
