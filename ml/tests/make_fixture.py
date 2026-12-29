"""Makes the small model that the app and API tests use. It knows nothing about diseases.

    python -m tests.make_fixture

It has the outputs of the real model, and random weights. expected.json holds what it must answer
for the test photos, so the Dart and API code are compared with this Python code.
"""

import json
from pathlib import Path

import cv2
import keras
import numpy as np

from disease_detection.classes import CLASS_IDS, CLASSES
from disease_detection.export_model import Runner, to_litert
from disease_detection.models import for_export

ROOT = Path(__file__).parents[2]
PHOTOS = ROOT / "mobile/packages/leaf_checks/test/photos"
APP = ROOT / "mobile/packages/disease_detection/test/fixture"
API = ROOT / "backend/tests/fixtures"
SIZE = 32


def main() -> None:
    keras.utils.set_random_seed(5)
    layers = keras.layers
    source = keras.Input((SIZE, SIZE, 3))
    x = layers.Rescaling(1 / 127.5, offset=-1)(source)
    x = layers.Conv2D(12, 3, strides=2, activation="relu", padding="same")(x)
    x = layers.Conv2D(24, 3, strides=2, activation="relu", padding="same")(x)
    base = keras.Model(source, x)
    photo = keras.Input((SIZE, SIZE, 3))
    pooled = layers.GlobalAveragePooling2D()(base(photo))
    model = keras.Model(photo, layers.Dense(len(CLASS_IDS), name="scores")(pooled))
    file = to_litert(for_export(model, temperature=0.2))

    info = {
        "version": "test",
        "model": "random",
        "classes": [c._asdict() for c in CLASSES],
        "input_size": SIZE,
        "temperature": 0.2,
        "threshold": 0.5,
    }
    runner = Runner(file)
    expected = {}
    for name in ("cotton_healthy", "rice_healthy", "wheat_rust"):
        bgr = cv2.imread(str(PHOTOS / f"{name}.jpg"))
        small = cv2.resize(bgr.astype(np.float32), (SIZE, SIZE), interpolation=cv2.INTER_AREA)
        scores, maps = runner(small[..., ::-1])
        expected[name] = {
            "scores": [round(float(v), 4) for v in scores],
            "first_map_row": [round(float(v), 3) for v in maps[0, :, 0]],
        }
        print(name, CLASS_IDS[scores.argmax()], scores.max())
    for folder in (APP, API):
        folder.mkdir(parents=True, exist_ok=True)
        (folder / "disease_detector.tflite").write_bytes(file)
        (folder / "disease_detector.json").write_text(json.dumps(info, indent=2) + "\n")
        (folder / "expected.json").write_text(json.dumps(expected, indent=2) + "\n")
    print(len(file), "bytes")


if __name__ == "__main__":
    main()
