"""The U-Net that marks leaf and lesions (S2-16).

    python -m severity.unet

Saves runs/severity/severity_unet.tflite. `python -m severity.compare` decides if it is better than
the colour rules. Use a GPU: ml/train_on_colab.ipynb.
"""

import argparse
from pathlib import Path

import keras
import numpy as np
import tensorflow as tf
from PIL import Image

from severity.import_masks import OUT, read_split

SIZE = 256
OUTPUT = Path("runs/severity/severity_unet.tflite")
layers = keras.layers


def build(weights: str | None = "imagenet", size: int = SIZE) -> tuple[keras.Model, keras.Model]:
    """U-Net with MobileNetV2 as the encoder. Few masks are enough, because it is pre-trained."""
    base = keras.applications.MobileNetV2(
        input_shape=(size, size, 3), include_top=False, weights=weights
    )
    skips = ["block_1_expand_relu", "block_3_expand_relu", "block_6_expand_relu",
             "block_13_expand_relu", "block_16_project"]  # fmt: skip
    encoder = keras.Model(base.input, [base.get_layer(n).output for n in skips], name="encoder")
    encoder.trainable = False

    photo = keras.Input((size, size, 3), name="photo")  # 0 to 255
    *small, x = encoder(layers.Rescaling(1 / 127.5, offset=-1)(photo), training=False)
    for skip, filters in zip(reversed(small), (256, 128, 64, 32), strict=True):
        x = layers.UpSampling2D(interpolation="bilinear")(x)
        x = layers.Concatenate()([x, skip])
        x = layers.Conv2D(filters, 3, padding="same", use_bias=False)(x)
        x = layers.BatchNormalization()(x)
        x = layers.ReLU()(x)
    x = layers.UpSampling2D(interpolation="bilinear")(x)
    scores = layers.Conv2D(3, 3, padding="same", activation="softmax", name="scores")(x)
    return keras.Model(photo, scores, name="severity_unet"), encoder


def loss(truth, scores):
    """Cross-entropy plus Dice. Dice stops the small lesions from being ignored."""
    truth = tf.one_hot(tf.cast(truth[..., 0], tf.int32), 3)
    entropy = tf.reduce_mean(keras.losses.categorical_crossentropy(truth, scores))
    both = tf.reduce_sum(truth * scores, axis=(0, 1, 2))
    each = tf.reduce_sum(truth + scores, axis=(0, 1, 2))
    return entropy + 1 - tf.reduce_mean((2 * both + 1) / (each + 1))


def load(split: str, data: Path, size: int = SIZE) -> tuple[np.ndarray, np.ndarray]:
    photos, masks = [], []
    for photo, mask in read_split(split, data):
        photos.append(np.asarray(Image.open(photo).resize((size, size), Image.Resampling.BOX)))
        masks.append(np.asarray(Image.open(mask).resize((size, size), Image.Resampling.NEAREST)))
    return np.stack(photos).astype(np.float32), np.stack(masks)[..., None]


def _augment(photo, mask):
    turns = tf.random.uniform((), 0, 4, tf.int32)
    photo, mask = tf.image.rot90(photo, turns), tf.image.rot90(mask, turns)
    if tf.random.uniform(()) < 0.5:
        photo, mask = tf.image.flip_left_right(photo), tf.image.flip_left_right(mask)
    photo = tf.image.random_brightness(photo, 30)
    photo = tf.image.random_contrast(photo, 0.8, 1.2)
    return tf.clip_by_value(photo, 0, 255), mask


def train(data: Path, output: Path, epochs=(15, 40), weights="imagenet", size=SIZE) -> Path:
    keras.utils.set_random_seed(7)
    photos, masks = load("train", data, size)
    train_set = (
        tf.data.Dataset.from_tensor_slices((photos, masks))
        .shuffle(len(photos), seed=7)
        .map(_augment)
        .batch(8)
    )
    model, encoder = build(weights, size)
    val = load("val", data, size)
    for rate, count, tune in ((1e-3, epochs[0], False), (1e-5, epochs[1], True)):
        encoder.trainable = tune
        model.compile(optimizer=keras.optimizers.Adam(rate), loss=loss)
        stop = keras.callbacks.EarlyStopping("val_loss", patience=8, restore_best_weights=True)
        model.fit(train_set, validation_data=val, epochs=count, callbacks=[stop], verbose=2)
    output.parent.mkdir(parents=True, exist_ok=True)
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    output.write_bytes(converter.convert())
    return output


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--data", type=Path, default=OUT)
    args = parser.parse_args()
    print("Saved", train(args.data, OUTPUT))
