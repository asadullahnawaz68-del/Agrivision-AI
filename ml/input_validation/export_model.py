"""Exports the model to LiteRT, tests it and hands it to the app and the server (S1-13).

    python -m input_validation.export_model --version 1.0.0

The threshold is chosen on the validation set. The final numbers come from the test set and
from the .tflite file itself, because that is what runs on the phone. When the rejection rate
is below 90%, nothing is copied.
"""

import argparse
import json
from datetime import date
from pathlib import Path

import keras
import numpy as np
import tensorflow as tf
from ai_edge_litert.interpreter import Interpreter

from input_validation.data import INPUT_SIZE, load_split, read_split
from input_validation.metrics import TARGET_REJECTION, by_dataset, choose_threshold, rates
from input_validation.prepare_data import LABELS

REPOSITORY = Path(__file__).parents[2]
# The phone runs the model itself. The server runs it for photos from the website.
TARGETS = [
    REPOSITORY / "mobile/packages/leaf_checks/assets",
    REPOSITORY / "backend/app/ai/models",
]


def to_litert(model: keras.Model) -> bytes:
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]  # 8-bit weights, float input
    return converter.convert()


def predict(model: bytes, photos: tf.data.Dataset) -> np.ndarray:
    interpreter = Interpreter(model_content=model)
    interpreter.allocate_tensors()
    source = interpreter.get_input_details()[0]["index"]
    target = interpreter.get_output_details()[0]["index"]
    scores = []
    for photo, _ in photos.unbatch().batch(1):
        interpreter.set_tensor(source, photo.numpy())
        interpreter.invoke()
        scores.append(interpreter.get_tensor(target)[0].copy())
    return np.array(scores)


def export(data: Path, run: Path, version: str) -> tuple[bytes, dict]:
    model = to_litert(keras.models.load_model(run / "leaf_validator.keras"))
    val_photos, val_labels = load_split(data, "val")
    threshold = choose_threshold(predict(model, val_photos), np.array(val_labels))
    test_photos, test_labels = load_split(data, "test")
    test_scores = predict(model, test_photos)
    result = rates(test_scores, np.array(test_labels), threshold)
    datasets = {"test": by_dataset(test_scores, read_split(data, "test"), threshold)}
    if external := read_split(data, "external"):
        scores = predict(model, load_split(data, "external")[0])
        datasets["external"] = by_dataset(scores, external, threshold)
    info = {
        "version": version,
        "labels": LABELS,
        "input_size": INPUT_SIZE,
        "threshold": threshold,
        "exported_on": date.today().isoformat(),
        "test": {
            **{name: round(value, 4) for name, value in result.items()},
            "leaf_photos": sum(LABELS[y] != "other" for y in test_labels),
            "other_photos": sum(LABELS[y] == "other" for y in test_labels),
        },
        "datasets": datasets,
    }
    return model, info


def save(folder: Path, model: bytes, info: dict) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "leaf_validator.tflite").write_bytes(model)
    (folder / "leaf_validator.json").write_text(json.dumps(info, indent=2) + "\n")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--version", required=True)
    parser.add_argument("--data", type=Path, default=Path("data"))
    parser.add_argument("--run", type=Path, default=Path("runs"))
    args = parser.parse_args()

    model, info = export(args.data, args.run, args.version)
    save(args.run, model, info)
    print(json.dumps(info, indent=2))
    print(f"Model size: {len(model) / 1e6:.1f} MB")
    if info["test"]["rejection_rate"] < TARGET_REJECTION:
        raise SystemExit("Rejection rate is below 90%. The model was NOT copied.")
    if info["test"]["other_photos"] < 200:
        print("Note: TID14 asks for at least 200 out-of-scope photos in the test set.")
    for folder in TARGETS:
        save(folder, model, info)
        print("Copied to", folder)


if __name__ == "__main__":
    main()
