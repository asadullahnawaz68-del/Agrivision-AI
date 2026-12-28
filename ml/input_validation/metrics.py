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
    """The lowest threshold that rejects 95% of the other photos in the validation set.

    95% and not 90%, to leave room for a lower result on the test set.
    """
    for percent in range(50, 100):
        if rates(scores, labels, percent / 100)["rejection_rate"] >= 0.95:
            return percent / 100
    return 0.99
