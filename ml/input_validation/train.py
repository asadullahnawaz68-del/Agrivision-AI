"""Trains the input-validation model (IC-04, S1-12).

    python -m input_validation.train

MobileNetV3-Small with ImageNet weights: first only the new last layer is trained, then the
top of the network is fine-tuned. The best model is saved as runs/leaf_validator.keras.
"""

import argparse
from collections import Counter
from pathlib import Path

import keras
import tensorflow as tf

from input_validation.data import INPUT_SIZE, load_split
from input_validation.prepare_data import LABELS


def build_model(weights: str | None = "imagenet") -> tuple[keras.Model, keras.Model]:
    base = keras.applications.MobileNetV3Small(
        input_shape=(INPUT_SIZE, INPUT_SIZE, 3),
        include_top=False,
        weights=weights,
        pooling="avg",
        include_preprocessing=True,  # the model takes 0 to 255, so the app needs no scaling
    )
    base.trainable = False
    photo = keras.Input((INPUT_SIZE, INPUT_SIZE, 3), name="photo")
    x = keras.layers.RandomFlip("horizontal_and_vertical")(photo)
    x = keras.layers.RandomRotation(0.15)(x)
    x = keras.layers.RandomZoom((-0.5, 0.1))(x)  # mostly closer: farmers also take close-ups
    x = keras.layers.RandomBrightness(0.2)(x)
    x = keras.layers.RandomContrast(0.2)(x)
    # Every phone shows green a little differently. For saturation, 0.5 means no change.
    x = keras.layers.RandomSaturation((0.35, 0.65))(x)
    x = keras.layers.RandomHue(0.04)(x)
    x = base(x, training=False)  # keeps batch normalisation fixed
    x = keras.layers.Dropout(0.2)(x)
    scores = keras.layers.Dense(len(LABELS), activation="softmax", name="scores")(x)
    return keras.Model(photo, scores), base


def _fit(model, train, val, weights, rate, epochs, out: Path) -> None:
    model.compile(
        optimizer=keras.optimizers.Adam(rate),
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"],
    )
    model.fit(
        train,
        validation_data=val,
        epochs=epochs,
        class_weight=weights,
        callbacks=[
            keras.callbacks.EarlyStopping("val_loss", patience=4, restore_best_weights=True),
            keras.callbacks.CSVLogger(out / "history.csv", append=True),
        ],
    )


def train(
    data: Path, out: Path, head_epochs: int = 5, tune_epochs: int = 15, weights="imagenet"
) -> Path:
    out.mkdir(parents=True, exist_ok=True)
    keras.utils.set_random_seed(7)
    train_set, labels = load_split(data, "train")
    val_set, _ = load_split(data, "val")
    counts = Counter(labels)
    class_weight = {i: len(labels) / (len(counts) * n) for i, n in counts.items()}

    model, base = build_model(weights)
    _fit(model, train_set, val_set, class_weight, 1e-3, head_epochs, out)
    base.trainable = True
    for layer in base.layers[:-40]:
        layer.trainable = False
    _fit(model, train_set, val_set, class_weight, 1e-4, tune_epochs, out)

    path = out / "leaf_validator.keras"
    model.save(path)
    return path


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--data", type=Path, default=Path("data"))
    parser.add_argument("--out", type=Path, default=Path("runs"))
    args = parser.parse_args()
    print("GPU:", tf.config.list_physical_devices("GPU") or "none, this will be slow")
    print("Saved", train(args.data, args.out))
