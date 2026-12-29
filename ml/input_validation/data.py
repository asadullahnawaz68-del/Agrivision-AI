"""Loads the photos of one split."""

import csv
from pathlib import Path

import tensorflow as tf

from input_validation.prepare_data import LABELS

INPUT_SIZE = 224


def load_photo(path: tf.Tensor) -> tf.Tensor:
    photo = tf.io.decode_image(tf.io.read_file(path), channels=3, expand_animations=False)
    # Same as the app: shrink to a square by averaging, values stay 0 to 255.
    photo = tf.image.resize(photo, (INPUT_SIZE, INPUT_SIZE), method="area")
    return tf.ensure_shape(photo, (INPUT_SIZE, INPUT_SIZE, 3))


def read_split(data: Path, split: str) -> list[dict]:
    with (data / "manifest.csv").open(encoding="utf-8", newline="") as file:
        return [row for row in csv.DictReader(file) if row["split"] == split]


def load_split(data: Path, split: str, batch: int = 32) -> tuple[tf.data.Dataset, list[int]]:
    """Returns the batches and the true label of every photo, in the same order."""
    rows = read_split(data, split)
    if not rows:
        raise SystemExit(f"The {split} split has no photos")
    paths = [str(data / row["path"]) for row in rows]
    labels = [LABELS.index(row["label"]) for row in rows]
    dataset = tf.data.Dataset.from_tensor_slices((paths, labels))
    if split == "train":
        dataset = dataset.shuffle(len(paths), seed=7)
    dataset = dataset.map(lambda p, y: (load_photo(p), y), num_parallel_calls=tf.data.AUTOTUNE)
    return dataset.batch(batch).prefetch(tf.data.AUTOTUNE), labels
