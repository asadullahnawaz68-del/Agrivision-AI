"""Numbers that say how good a detection model is, and the calibration (S2-11)."""

import numpy as np

from disease_detection.classes import CLASS_IDS

TARGET_F1 = 0.92  # report, section 1.3: macro F1 on the public test photos
TARGET_LOCAL_F1 = 0.75  # the same on our own field photos
TARGET_CONFIDENT = 0.95  # share of correct answers among the ones shown as certain


def f1_scores(predicted: np.ndarray, labels: np.ndarray) -> dict[str, float]:
    """F1 of every class that has photos in `labels`."""
    result = {}
    for i, name in enumerate(CLASS_IDS):
        if not (labels == i).any():
            continue
        hits = ((predicted == i) & (labels == i)).sum()
        result[name] = float(2 * hits / ((predicted == i).sum() + (labels == i).sum()))
    return result


def soften(scores: np.ndarray, temperature: float) -> np.ndarray:
    """Softmax with a temperature, calculated from probabilities instead of logits."""
    logits = np.log(np.clip(scores, 1e-12, 1)) / temperature
    powers = np.exp(logits - logits.max(axis=1, keepdims=True))
    return powers / powers.sum(axis=1, keepdims=True)


def choose_temperature(scores: np.ndarray, labels: np.ndarray) -> float:
    """Temperature scaling (Guo et al., 2017): the value with the lowest log loss.

    A network is usually too sure of itself. With a temperature above 1, "80% sure" comes closer
    to being right 80% of the time. The order of the classes does not change.
    """
    rows = np.arange(len(labels))

    def loss(temperature: float) -> float:
        return -np.log(np.clip(soften(scores, temperature)[rows, labels], 1e-12, 1)).mean()

    return float(min(np.arange(0.5, 5.01, 0.05), key=loss).round(2))


def calibration_error(scores: np.ndarray, labels: np.ndarray, bins: int = 10) -> float:
    """Expected calibration error: the average gap between confidence and accuracy."""
    confidence, right = scores.max(axis=1), scores.argmax(axis=1) == labels
    bin_of = np.minimum((confidence * bins).astype(int), bins - 1)
    return float(
        sum(
            abs(confidence[bin_of == b].mean() - right[bin_of == b].mean()) * (bin_of == b).mean()
            for b in range(bins)
            if (bin_of == b).any()
        )
    )


def choose_threshold(scores: np.ndarray, labels: np.ndarray) -> float:
    """The lowest threshold whose certain answers are right 95% of the time (DD-02).

    Lower would mislead farmers, higher would say "uncertain" too often. 0.5 is the minimum.
    """
    confidence, right = scores.max(axis=1), scores.argmax(axis=1) == labels
    for threshold in (p / 100 for p in range(50, 100)):
        certain = confidence >= threshold
        if certain.any() and right[certain].mean() >= TARGET_CONFIDENT:
            return threshold
    return 0.99


def report(scores: np.ndarray, labels: np.ndarray, threshold: float) -> dict:
    predicted = scores.argmax(axis=1)
    certain = scores.max(axis=1) >= threshold
    f1 = f1_scores(predicted, labels)
    return {
        "photos": len(labels),
        "macro_f1": round(float(np.mean(list(f1.values()))), 4),
        "accuracy": round(float((predicted == labels).mean()), 4),
        "shown_as_certain": round(float(certain.mean()), 4),
        "certain_and_right": round(float((predicted == labels)[certain].mean()), 4)
        if certain.any()
        else None,
        "calibration_error": round(calibration_error(scores, labels), 4),
        "f1": {name: round(value, 4) for name, value in f1.items()},
    }
