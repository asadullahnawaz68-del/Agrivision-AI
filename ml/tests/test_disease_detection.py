"""Runs the detection scripts on small drawn leaves.

This proves that the scripts work together. It says nothing about accuracy on real leaves.
"""

import csv

import cv2
import keras
import numpy as np
import pytest
import tensorflow as tf

from disease_detection import export_model, metrics, models, prepare_data
from disease_detection.classes import CLASS_IDS
from disease_detection.train import train
from input_validation.import_photos import fill_black

N = len(CLASS_IDS)


def draw(number: int, seed: int) -> np.ndarray:
    """A leaf whose spots have a colour of their own for every class."""
    rng = np.random.default_rng(1000 * number + seed)
    photo = rng.integers(120, 150, (96, 96, 3), dtype=np.uint8)
    cv2.ellipse(photo, (48, 48), (44, 22), int(rng.integers(0, 180)), 0, 360, (50, 140, 60), -1)
    colour = tuple(int(v) for v in np.random.default_rng(number).integers(0, 255, 3))
    for _ in range(6):
        cv2.circle(photo, tuple(int(v) for v in rng.integers(35, 61, 2)), 5, colour, -1)
    return photo


@pytest.fixture(scope="module", autouse=True)
def tiny_candidate():
    """A network that trains in seconds, with the same ending as the real ones."""

    def build(input_shape, include_top, weights):
        layers = keras.layers
        photo = keras.Input(input_shape)
        x = layers.Rescaling(1 / 255)(photo)
        x = layers.Conv2D(8, 3, strides=2, activation="relu", padding="same")(x)
        x = layers.Conv2D(16, 3, strides=2, activation="relu", padding="same")(x)
        return keras.Model(photo, x, name="tiny")

    models.CANDIDATES["tiny"] = models.Candidate(build, 32, False, 5)
    yield
    del models.CANDIDATES["tiny"]


@pytest.fixture(scope="module")
def data(tmp_path_factory):
    root = tmp_path_factory.mktemp("disease")
    with (root / "disease_register.csv").open("w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(["folder", "subfolder", "class", "use", "licence"])
        for class_id in CLASS_IDS:
            writer.writerow(["drawn", class_id, class_id, "train", "test pictures"])
        writer.writerow(["far", "", "", "external", "test pictures"])
        writer.writerow(["unlicensed", "", "", "train", "TO CHECK"])
    for number, class_id in enumerate(CLASS_IDS):
        for folder, count in (("drawn", 200), ("far", 3), ("unlicensed", 1)):
            target = root / "raw" / folder / class_id.replace("_", " ").title()
            target.mkdir(parents=True)
            for i in range(count):
                cv2.imwrite(str(target / f"{i}.jpg"), draw(number, i + len(folder) * 1000))
    (root / "raw/drawn/Tungro").mkdir()
    cv2.imwrite(str(root / "raw/drawn/Tungro/1.jpg"), draw(0, 1))
    prepare_data.main(root)
    return root


def test_manifest(data):
    with (data / prepare_data.MANIFEST).open() as file:
        rows = list(csv.DictReader(file))
    assert {row["split"] for row in rows} == set(prepare_data.SPLITS)
    assert {row["dataset"] for row in rows} == {"drawn", "far"}
    assert not any("Tungro" in row["path"] for row in rows)
    for row in rows:
        assert prepare_data.plain(row["class"]) in prepare_data.plain(row["path"])
        assert (row["split"] == "external") == (row["dataset"] == "far")


def test_a_small_class_also_gets_test_photos():
    rows = [
        {"class": c, "dataset": "d", "group": f"{c}{i // 20}"}
        for c, count in (("few", 100), ("many", 2000))
        for i in range(count)
    ]
    prepare_data.deal_out(rows)
    for c, count in (("few", 100), ("many", 2000)):
        for split in ("val", "test"):
            share = sum(r["class"] == c and r["split"] == split for r in rows) / count
            assert 0.15 <= share <= 0.2


def test_folder_names_are_compared_without_spaces():
    lines = [
        {"subfolder": "bacterialleafblight", "class": "a"},
        {"subfolder": "blast", "class": "b"},
    ]
    assert prepare_data.class_for("Original/Bacterial Leaf-Blight", lines) == "a"
    assert prepare_data.class_for("Leaf_Blast", lines) == "b"
    assert prepare_data.class_for("Tungro", lines) is None


def test_the_real_register_is_valid():
    lines = prepare_data.read_register(prepare_data.DATA / "disease_register.csv")
    trained = {line["class"] for line in lines if line["use"] == "train"}
    assert trained == set(CLASS_IDS)
    assert all(line["licence"] for line in lines)


def test_train_export_and_run(data, tmp_path):
    train("tiny", data, tmp_path, head_epochs=1, tune_epochs=1, weights=None)
    model, info = export_model.export("tiny", data, tmp_path, "test")
    assert [c["id"] for c in info["classes"]] == CLASS_IDS
    assert info["test"]["photos"] > 100
    assert set(info["external"]) == {"far"}
    scores, maps = export_model.Runner(model)(cv2.resize(draw(3, 1), (32, 32)))
    assert scores.shape == (N,) and scores.sum() == pytest.approx(1, abs=1e-3)
    assert maps.shape == (8, 8, N)


def test_a_weak_or_large_model_is_not_copied():
    info = {"test": {"macro_f1": 0.95}, "size_mb": 25}
    assert export_model.problems(info, "server") == []
    assert len(export_model.problems(info, "app")) == 1
    assert len(export_model.problems({"test": {"macro_f1": 0.8}, "size_mb": 5}, "app")) == 1


@pytest.mark.parametrize("name", ["tiny", "mobilenet_v3_small"])
def test_maps_are_grad_cam(name):
    model, base = models.build_model(name, weights=None)
    size = models.CANDIDATES[name].size
    photo = np.random.default_rng(1).uniform(0, 255, (1, size, size, 3)).astype(np.float32)
    export = models.for_export(model)
    scores, maps = export(photo)

    class_number = 4
    head = export.get_layer("logits")
    features = base(photo, training=False)
    with tf.GradientTape() as tape:
        tape.watch(features)
        score = head(tf.reduce_mean(features, axis=(1, 2)))[0, class_number]
    alpha = tf.reduce_mean(tape.gradient(score, features), axis=(1, 2))[0]
    grad_cam = tf.reduce_sum(alpha * features[0], axis=-1).numpy()

    ours = maps[0, ..., class_number].numpy() / (maps.shape[1] * maps.shape[2])
    np.testing.assert_allclose(ours, grad_cam, atol=1e-5)
    # The scores are the ones of the trained model, too.
    np.testing.assert_allclose(scores, model(photo, training=False), atol=1e-5)


def test_calibration_lowers_too_high_confidence():
    rng = np.random.default_rng(3)
    labels = rng.integers(0, N, 4000)
    logits = rng.normal(0, 1, (4000, N))
    logits[np.arange(4000), labels] += 1  # with this shift the softmax is exactly calibrated
    honest = np.exp(logits) / np.exp(logits).sum(axis=1, keepdims=True)
    too_sure = metrics.soften(honest, 1 / 3)  # three times too sure
    temperature = metrics.choose_temperature(too_sure, labels)
    assert temperature == pytest.approx(3, abs=0.3)
    calibrated = metrics.soften(too_sure, temperature)
    before, after = (metrics.calibration_error(s, labels) for s in (too_sure, calibrated))
    assert after < before / 2
    assert (calibrated.argmax(axis=1) == too_sure.argmax(axis=1)).all()


def test_threshold_keeps_certain_answers_right():
    confidence = np.array([0.95, 0.9, 0.8, 0.7, 0.6])
    scores = np.zeros((5, N))
    scores[:, 0], scores[:, 1] = confidence, 1 - confidence
    labels = np.array([0, 0, 0, 1, 0])  # the answer with 70% was wrong
    assert metrics.choose_threshold(scores, labels) == 0.71
    result = metrics.report(scores, labels, 0.71)
    assert (result["shown_as_certain"], result["certain_and_right"]) == (0.6, 1.0)


def test_f1():
    predicted, labels = np.array([0, 0, 1, 1]), np.array([0, 1, 1, 1])
    f1 = metrics.f1_scores(predicted, labels)
    assert f1[CLASS_IDS[0]] == pytest.approx(2 / 3)
    assert f1[CLASS_IDS[1]] == pytest.approx(0.8)
    assert len(f1) == 2  # classes without photos do not count


def test_black_background_is_filled_and_the_leaf_is_kept():
    photo = np.zeros((100, 100, 3), np.uint8)
    photo[30:70, 10:90] = (50, 140, 60)
    filled = fill_black(photo, seed=1)
    assert (filled[40:60, 20:80] == photo[40:60, 20:80]).all()
    assert (filled[:20].max(axis=2) > 20).mean() > 0.95
