"""Is the photo a leaf of a supported crop? (IC-04)

The same model file, threshold and rule as in the app (`mobile/packages/leaf_checks`).
"""

import json
from functools import lru_cache
from pathlib import Path
from threading import Lock

import cv2
import numpy as np
from ai_edge_litert.interpreter import Interpreter

MODELS = Path(__file__).parent / "models"
OTHER = "other"  # the label for everything that is not a supported leaf


class LeafValidator:
    def __init__(self, folder: Path):
        info = json.loads((folder / "leaf_validator.json").read_text(encoding="utf-8"))
        self.version: str = info["version"]
        self._labels: list[str] = info["labels"]
        self._size: int = info["input_size"]
        self._threshold: float = info["threshold"]
        self._interpreter = Interpreter(model_path=str(folder / "leaf_validator.tflite"))
        self._interpreter.allocate_tensors()
        self._input = self._interpreter.get_input_details()[0]["index"]
        output = self._interpreter.get_output_details()[0]
        if output["shape"][-1] != len(self._labels) or OTHER not in self._labels:
            raise ValueError("The model and its label file do not match")
        self._output = output["index"]
        self._lock = Lock()  # requests run in threads, and an interpreter is not thread-safe

    def crop_of(self, rgb: np.ndarray) -> str | None:
        """The crop id, or None when it is no supported leaf or the model is not sure enough."""
        # Averages the area under each new pixel, without rounding, like the app and the training.
        size = (self._size, self._size)
        small = cv2.resize(rgb.astype(np.float32), size, interpolation=cv2.INTER_AREA)
        with self._lock:
            self._interpreter.set_tensor(self._input, small[None])
            self._interpreter.invoke()
            scores = self._interpreter.get_tensor(self._output)[0].copy()
        best = int(scores.argmax())
        if self._labels[best] == OTHER or scores[best] < self._threshold:
            return None
        return self._labels[best]


@lru_cache
def get_leaf_validator() -> LeafValidator:
    """FastAPI dependency."""
    return LeafValidator(MODELS)
