"""Runs the whole pipeline on small drawn pictures.

This proves that the scripts work together. It says nothing about accuracy on real leaves.
"""

import csv

import cv2
import numpy as np
import pytest

from input_validation import export_model, prepare_data, quality
from input_validation.import_photos import import_photos
from input_validation.metrics import by_dataset, choose_threshold, rates
from input_validation.prepare_data import LABELS, split_for
from input_validation.train import train

COLOURS = {"cotton": (40, 160, 40), "rice": (40, 200, 200), "wheat": (30, 120, 220)}


def draw(label: str, seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    photo = rng.integers(90, 160, (120, 120, 3), dtype=np.uint8)
    centre = tuple(int(v) for v in rng.integers(40, 80, 2))
    if label == "other":
        cv2.rectangle(photo, (5, 5), centre, (200, 60, 200), -1)
    else:
        cv2.ellipse(photo, centre, (45, 15), int(rng.integers(0, 180)), 0, 360, COLOURS[label], -1)
    return photo


@pytest.fixture(scope="module")
def data(tmp_path_factory):
    root = tmp_path_factory.mktemp("data")
    with (root / "data_register.csv").open("w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(["folder", "label", "licence"])
        for label in LABELS:
            writer.writerow([label, label, "test pictures"])
            (root / "raw" / label).mkdir(parents=True)
            for i in range(200):
                name = str(root / "raw" / label / f"{i}.jpg")
                cv2.imwrite(name, draw(label, 1000 * LABELS.index(label) + i))
        writer.writerow(["unlicensed", "wheat", "TO CHECK"])
    (root / "raw" / "unlicensed").mkdir()
    cv2.imwrite(str(root / "raw/unlicensed/x.jpg"), draw("wheat", 1))
    return root


def test_manifest_skips_datasets_without_a_licence(data, monkeypatch):
    monkeypatch.setattr(prepare_data, "DATA", data)
    prepare_data.main()
    with (data / "manifest.csv").open() as file:
        rows = list(csv.DictReader(file))
    assert len(rows) == 800
    assert {row["split"] for row in rows} == {"train", "val", "test"}
    assert "unlicensed" not in {row["dataset"] for row in rows}


def test_a_resized_copy_goes_to_the_same_split(tmp_path):
    photo = cv2.GaussianBlur(draw("rice", 3), (0, 0), 3)
    cv2.imwrite(str(tmp_path / "a.jpg"), photo)
    cv2.imwrite(str(tmp_path / "b.png"), cv2.resize(photo, (240, 240)))
    a, b = (prepare_data.fingerprint(tmp_path / name) for name in ("a.jpg", "b.png"))
    assert split_for(a) == split_for(b)


def test_neighbouring_photos_go_to_the_same_split(tmp_path):
    paths = [tmp_path / "day1" / f"{i}.jpg" for i in range(60)]
    prints = [str(i) for i in range(60)]
    prints[45] = prints[3]  # a copy of an earlier photo
    groups = prepare_data.group_photos(paths, prints)
    assert len(set(groups[:20])) == 1
    assert groups[20] != groups[0]
    assert groups[40] == groups[0]


def test_photos_are_sorted_by_number(tmp_path):
    names = ["p10.jpg", "p2.jpg", "p1.jpg"]
    assert [p.name for p in prepare_data.in_order(tmp_path / n for n in names)] == [
        "p1.jpg",
        "p2.jpg",
        "p10.jpg",
    ]


def test_external_datasets_are_not_used_for_training(tmp_path):
    (tmp_path / "raw" / "far").mkdir(parents=True)
    cv2.imwrite(str(tmp_path / "raw/far/x.jpg"), draw("wheat", 1))
    (tmp_path / "data_register.csv").write_text("folder,label,use,licence\nfar,wheat,external,ok\n")
    assert [row["split"] for row in prepare_data.build(tmp_path)] == ["external"]


def test_import_shrinks_and_limits_the_photos(tmp_path):
    (tmp_path / "zip" / "Leaf Blight").mkdir(parents=True)
    for i in range(10):
        big = cv2.resize(draw("wheat", i), (1200, 600))
        cv2.imwrite(str(tmp_path / f"zip/Leaf Blight/{i}.JPG"), big)
    assert import_photos(tmp_path / "zip", tmp_path / "raw", limit=4) == 4
    photos = sorted((tmp_path / "raw" / "Leaf_Blight").iterdir())
    assert len(photos) == 4
    assert cv2.imread(str(photos[0])).shape[:2] == (256, 512)


def test_threshold_is_strict_when_no_leaf_is_lost():
    scores = np.array([[0.8, 0.1, 0.05, 0.05], [0.1, 0.1, 0.1, 0.7]])
    assert choose_threshold(scores, np.array([0, 3])) == 0.8


def test_by_dataset_counts_a_wrong_crop_as_a_mistake():
    scores = np.array([[0.9, 0.1, 0, 0], [0.1, 0.9, 0, 0], [0, 0, 0.1, 0.9]])
    rows = [
        {"dataset": "a", "label": "cotton"},
        {"dataset": "a", "label": "cotton"},
        {"dataset": "b", "label": "other"},
    ]
    result = by_dataset(scores, rows, 0.5)
    assert (result["a"]["accepted"], result["a"]["correct"]) == (1.0, 0.5)
    assert (result["b"]["accepted"], result["b"]["correct"]) == (0.0, 1.0)


def test_train_and_export_give_a_working_model(data, tmp_path):
    train(data, tmp_path, head_epochs=1, tune_epochs=1, weights=None)
    model, info = export_model.export(data, tmp_path, "test")
    assert info["labels"] == LABELS
    assert 0.5 <= info["threshold"] <= 0.99
    assert len(model) < 5_000_000  # the target for the whole app is 20 MB


def test_threshold_and_rates():
    labels = np.array([0, 1, 2, 3, 3])
    scores = np.array(
        [
            [0.90, 0.04, 0.03, 0.03],
            [0.05, 0.85, 0.05, 0.05],
            [0.30, 0.10, 0.40, 0.20],  # a leaf the model is unsure about
            [0.02, 0.02, 0.02, 0.94],
            [0.60, 0.10, 0.10, 0.20],  # not a leaf, but it looks like cotton
        ]
    )
    threshold = choose_threshold(scores, labels)
    assert threshold == 0.61
    result = rates(scores, labels, threshold)
    assert result["rejection_rate"] == 1.0
    assert result["acceptance_rate"] == pytest.approx(2 / 3)


def test_blur_lowers_sharpness_but_light_does_not(tmp_path):
    photo = draw("wheat", 5)
    versions = {
        "sharp": photo,
        "blurred": cv2.GaussianBlur(photo, (0, 0), 3),
        "dark": (photo * 0.3).astype(np.uint8),
    }
    numbers = {}
    for name, version in versions.items():
        cv2.imwrite(str(tmp_path / f"{name}.png"), version)
        numbers[name] = quality.measure(tmp_path / f"{name}.png")
    assert numbers["blurred"][0] < numbers["sharp"][0] / 5
    assert numbers["dark"][0] == pytest.approx(numbers["sharp"][0], rel=0.1)
    assert numbers["dark"][1] < numbers["sharp"][1] / 2


def test_best_split_counts_mistakes():
    assert quality.best_split([10, 20], [100, 120]) == (60, 0)
    assert quality.best_split([10, 110], [100, 120])[1] == 1
