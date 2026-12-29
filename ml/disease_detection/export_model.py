"""Exports a trained candidate to LiteRT, calibrates and tests it (S2-10, S2-11, S2-14).

    python -m disease_detection.export_model --compare                      all candidates
    python -m disease_detection.export_model --model mobilenet_v3_large --for app --version 1.0.0
    python -m disease_detection.export_model --model resnet50_v2 --for server --version 1.0.0

The temperature and the threshold are chosen on the validation photos. The final numbers come
from the test photos and from the .tflite file itself. A file that misses a target of the report
stays in runs/disease and is not copied to the app or the server.
"""

import argparse
import json
import time
from datetime import date
from pathlib import Path

import keras
import numpy as np
import tensorflow as tf
from ai_edge_litert.interpreter import Interpreter

from disease_detection.classes import CLASSES
from disease_detection.data import load_split, read_split
from disease_detection.metrics import (
    TARGET_F1,
    choose_temperature,
    choose_threshold,
    report,
    soften,
)
from disease_detection.models import CANDIDATES, for_export

ROOT = Path(__file__).parents[2]
FOLDERS = {
    "app": ROOT / "mobile/packages/disease_detection/assets",
    "server": ROOT / "backend/app/ai/models",
}
MAX_APP_MB = 20  # NFR-01


def to_litert(model: keras.Model) -> bytes:
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]  # 8-bit weights, float input
    return converter.convert()


class Runner:
    """Runs the exported file. The converter may swap the outputs, so they are found by shape."""

    def __init__(self, model: bytes):
        self._interpreter = Interpreter(model_content=model)
        self._interpreter.allocate_tensors()
        self._input = self._interpreter.get_input_details()[0]["index"]
        outputs = self._interpreter.get_output_details()
        self._scores = next(o["index"] for o in outputs if len(o["shape"]) == 2)
        self._maps = next(o["index"] for o in outputs if len(o["shape"]) == 4)

    def __call__(self, photo: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        self._interpreter.set_tensor(self._input, photo[None].astype(np.float32))
        self._interpreter.invoke()
        return (
            self._interpreter.get_tensor(self._scores)[0].copy(),
            self._interpreter.get_tensor(self._maps)[0].copy(),
        )


def predict(model: bytes, photos: tf.data.Dataset) -> tuple[np.ndarray, float]:
    """Scores of every photo and the median time in ms. This computer is not a phone."""
    runner = Runner(model)
    scores, times = [], []
    for photo, _ in photos.unbatch().as_numpy_iterator():
        start = time.perf_counter()
        scores.append(runner(photo)[0])
        times.append(1000 * (time.perf_counter() - start))
    return np.array(scores), float(np.median(times))


def export(name: str, data: Path, run: Path, version: str) -> tuple[bytes, dict]:
    trained = keras.models.load_model(run / f"{name}.keras")
    size = CANDIDATES[name].size
    val_photos, val_labels = load_split(data, "val", size)
    raw_scores, _ = predict(to_litert(for_export(trained)), val_photos)
    temperature = choose_temperature(raw_scores, val_labels)
    threshold = choose_threshold(soften(raw_scores, temperature), val_labels)

    model = to_litert(for_export(trained, temperature))
    test_photos, test_labels = load_split(data, "test", size)
    test_scores, milliseconds = predict(model, test_photos)
    info = {
        "version": version,
        "model": name,
        "classes": [c._asdict() for c in CLASSES],
        "input_size": size,
        "temperature": temperature,
        "threshold": threshold,
        "exported_on": date.today().isoformat(),
        "size_mb": round(len(model) / 1e6, 2),
        "computer_ms": round(milliseconds, 1),
        "test": report(test_scores, test_labels, threshold),
        "external": {},
    }
    if rows := read_split(data, "external"):
        scores, _ = predict(model, load_split(data, "external", size)[0])
        labels = load_split(data, "external", size)[1]
        for dataset in sorted({row["dataset"] for row in rows}):
            index = [i for i, row in enumerate(rows) if row["dataset"] == dataset]
            info["external"][dataset] = report(scores[index], labels[index], threshold)
    return model, info


def save(folder: Path, name: str, model: bytes, info: dict) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    (folder / f"{name}.tflite").write_bytes(model)
    (folder / f"{name}.json").write_text(json.dumps(info, indent=2) + "\n", encoding="utf-8")


def problems(info: dict, target: str) -> list[str]:
    found = []
    if info["test"]["macro_f1"] < TARGET_F1:
        found.append(f"macro F1 {info['test']['macro_f1']} is below {TARGET_F1}")
    if target == "app" and info["size_mb"] > MAX_APP_MB:
        found.append(f"{info['size_mb']} MB is more than {MAX_APP_MB} MB")
    return found


def compare(data: Path, run: Path) -> None:
    print("| Model | Size (MB) | Time here (ms) | Macro F1, test | Macro F1, external |")
    print("| --- | --- | --- | --- | --- |")
    for name in CANDIDATES:
        if not (run / f"{name}.keras").exists():
            continue
        model, info = export(name, data, run, "compare")
        save(run, name, model, info)
        external = ", ".join(f"{k} {v['macro_f1']}" for k, v in info["external"].items())
        print(
            f"| {name} | {info['size_mb']} | {info['computer_ms']} "
            f"| {info['test']['macro_f1']} | {external or '-'} |"
        )


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--compare", action="store_true")
    parser.add_argument("--model", choices=list(CANDIDATES))
    parser.add_argument("--for", dest="target", choices=list(FOLDERS))
    parser.add_argument("--version")
    parser.add_argument("--data", type=Path, default=Path("data"))
    parser.add_argument("--run", type=Path, default=Path("runs/disease"))
    args = parser.parse_args()
    if args.compare:
        return compare(args.data, args.run)
    if not (args.model and args.target and args.version):
        parser.error("--model, --for and --version are needed")

    model, info = export(args.model, args.data, args.run, args.version)
    save(args.run, args.model, model, info)
    print(json.dumps(info, indent=2))
    if found := problems(info, args.target):
        raise SystemExit(f"NOT copied: {'; '.join(found)}")
    save(FOLDERS[args.target], "disease_detector", model, info)
    print("Copied to", FOLDERS[args.target])


if __name__ == "__main__":
    main()
