"""The two numbers that decide whether the model is good enough (IC-04, TID14).

Rejection rate: how many out-of-scope photos are refused. The target is at least 90%.
Acceptance rate: how many real leaves pass. Without it, a model that refuses everything
would look perfect.
"""

import numpy as np

from input_validation.prepare_data import LABELS

OTHER = LABELS.index("other")
TARGET_REJECTION = 0.90


def accepted(scores: np.ndarray, threshold: float) -> np.ndarray:
    """Same rule as InputValidator in the app."""
    return (scores.argmax(axis=1) != OTHER) & (scores.max(axis=1) >= threshold)


def rates(scores: np.ndarray, labels: np.ndarray, threshold: float) -> dict[str, float]:
    passed = accepted(scores, threshold)
    is_leaf = labels != OTHER
    right_crop = passed & (scores.argmax(axis=1) == labels)
    return {
        "rejection_rate": float((~passed[~is_leaf]).mean()),
        "acceptance_rate": float(passed[is_leaf].mean()),
        "accepted_with_right_crop": float(right_crop[is_leaf].mean()),
    }


def choose_threshold(scores: np.ndarray, labels: np.ndarray) -> float:
    """Chooses the threshold on the validation set.

    It must reject 95% of the other photos: 95% and not 90%, to leave room for a lower result on
    the test set. From those thresholds we take the strictest one that still accepts 97% of the
    leaves, because photos from a new place are harder to reject. If there is none, we take the
    lowest one.
    """
    options = [p / 100 for p in range(50, 100)]
    results = {t: rates(scores, labels, t) for t in options}
    enough = [t for t in options if results[t]["rejection_rate"] >= 0.95]
    if not enough:
        return options[-1]
    return max((t for t in enough if results[t]["acceptance_rate"] >= 0.97), default=enough[0])


def by_dataset(scores: np.ndarray, rows: list[dict], threshold: float) -> dict[str, dict]:
    """The result of every dataset. One good average can hide one bad dataset.

    `correct` is the right crop for a leaf, and a refusal for an "other" photo.
    """
    passed = accepted(scores, threshold)
    result = {}
    for name in sorted({row["dataset"] for row in rows}):
        index = [i for i, row in enumerate(rows) if row["dataset"] == name]
        label = LABELS.index(rows[index[0]]["label"])
        if label == OTHER:
            correct = ~passed[index]
        else:
            correct = passed[index] & (scores[index].argmax(axis=1) == label)
        result[name] = {
            "label": LABELS[label],
            "photos": len(index),
            "accepted": round(float(passed[index].mean()), 4),
            "correct": round(float(correct.mean()), 4),
        }
    return result
