"""Trains one candidate, or all of them (S2-09).

    python -m disease_detection.train --model all

First only the new last layer is trained, then the top of the network is fine-tuned. The best
model is saved as runs/disease/<name>.keras. Use a GPU: ml/train_on_colab.ipynb.
"""

import argparse
from collections import Counter
from pathlib import Path

import keras
import tensorflow as tf

from disease_detection.data import load_split
from disease_detection.models import CANDIDATES, build_model


def _fit(model, train, val, weights, rate, epochs, log: Path) -> None:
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
            keras.callbacks.CSVLogger(log, append=True),
        ],
    )


def train(
    name: str, data: Path, out: Path, head_epochs=6, tune_epochs=20, weights="imagenet"
) -> Path:
    out.mkdir(parents=True, exist_ok=True)
    keras.utils.set_random_seed(7)
    candidate = CANDIDATES[name]
    train_set, labels = load_split(data, "train", candidate.size)
    val_set, _ = load_split(data, "val", candidate.size)
    counts = Counter(labels.tolist())
    # Wheat has far fewer photos than rice. Without weights the model would ignore it.
    class_weight = {i: len(labels) / (len(counts) * n) for i, n in counts.items()}

    model, base = build_model(name, weights)
    log = out / f"{name}.csv"
    _fit(model, train_set, val_set, class_weight, 1e-3, head_epochs, log)
    base.trainable = True
    for layer in base.layers[: -candidate.tuned_layers]:
        layer.trainable = False
    _fit(model, train_set, val_set, class_weight, 1e-4, tune_epochs, log)
    path = out / f"{name}.keras"
    model.save(path)
    return path


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", choices=[*CANDIDATES, "all"], required=True)
    parser.add_argument("--data", type=Path, default=Path("data"))
    parser.add_argument("--out", type=Path, default=Path("runs/disease"))
    args = parser.parse_args()
    print("GPU:", tf.config.list_physical_devices("GPU") or "none, this will be very slow")
    for model_name in CANDIDATES if args.model == "all" else [args.model]:
        print("Saved", train(model_name, args.data, args.out))
