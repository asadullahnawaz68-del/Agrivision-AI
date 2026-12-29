"""Runs the exported detection model on the server (DD-05 and the heat-map fallback of DD-03).

It is the same kind of file as in the app: LiteRT, two outputs, and a JSON file with the classes.
`ml/disease_detection/export_model.py --for server` writes both files to `app/ai/models`.
"""

import json
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
from threading import Lock

import numpy as np
from ai_edge_litert.interpreter import Interpreter
from PIL import Image

MODELS = Path(__file__).parent / "models"


@dataclass(frozen=True)
class ClassScore:
    class_id: str
    crop_id: str
    disease_id: str | None  # None means healthy
    confidence: float


class Detector:
    def __init__(self, folder: Path):
        info = json.loads((folder / "disease_detector.json").read_text(encoding="utf-8"))
        self.version: str = info["version"]
        self.classes: list[dict] = info["classes"]
        self._size: int = info["input_size"]
        self._interpreter = Interpreter(model_path=str(folder / "disease_detector.tflite"))
        self._interpreter.allocate_tensors()
        self._input = self._interpreter.get_input_details()[0]["index"]
        # The converter may swap the two outputs, so they are found by their shape.
        outputs = {len(o["shape"]): o for o in self._interpreter.get_output_details()}
        if set(outputs) != {2, 4} or outputs[2]["shape"][-1] != len(self.classes):
            raise ValueError("The model and its label file do not match")
        self._scores, self._maps = outputs[2]["index"], outputs[4]["index"]
        self._lock = Lock()  # requests run in threads, and an interpreter is not thread-safe

    def run(self, photo: Image.Image) -> tuple[np.ndarray, np.ndarray]:
        """Returns one score for each class, and the maps as height x width x classes."""
        # BOX averages the area under each new pixel, like the app and the training.
        small = photo.convert("RGB").resize((self._size, self._size), Image.Resampling.BOX)
        with self._lock:
            self._interpreter.set_tensor(self._input, np.asarray(small, np.float32)[None])
            self._interpreter.invoke()
            return (
                self._interpreter.get_tensor(self._scores)[0].copy(),
                self._interpreter.get_tensor(self._maps)[0].copy(),
            )

    def classify(self, photo: Image.Image, crop_id: str | None = None) -> ClassScore:
        """The best class. With a crop, only the classes of that crop count, as in the app."""
        scores, _ = self.run(photo)
        numbers = [i for i, c in enumerate(self.classes) if crop_id in (None, c["crop_id"])]
        if not numbers:
            raise ValueError(f"The model does not know the crop {crop_id!r}")
        best = max(numbers, key=lambda i: scores[i])
        found = self.classes[best]
        share = max(float(scores[numbers].sum()), 1e-9)
        return ClassScore(
            found["id"], found["crop_id"], found["disease_id"], float(scores[best]) / share
        )


@lru_cache
def get_detector() -> Detector | None:
    """FastAPI dependency. None while there is no trained server model."""
    return Detector(MODELS) if (MODELS / "disease_detector.tflite").exists() else None
