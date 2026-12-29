"""The candidate models and the export model with two outputs (S2-09, S2-10).

Every candidate ends the same way: feature maps -> average -> one dense layer. For that shape
Grad-CAM has an exact formula. The gradient of a class score with respect to a feature map is
the weight of that map in the dense layer, divided by the number of cells. So

    heat-map of class c = ReLU( sum over k of weight[k, c] * feature_map[k] )

and it needs no gradients on the phone. `for_export` adds this sum as a second output, one map
for each class. The test `test_maps_are_grad_cam` compares it with real gradients.
"""

from collections.abc import Callable
from typing import NamedTuple

import keras

from disease_detection.classes import CLASS_IDS


class Candidate(NamedTuple):
    build: Callable[..., keras.Model]
    size: int  # input width and height
    needs_scaling: bool  # the others scale 0-255 inside the network
    tuned_layers: int  # how many layers at the top are fine-tuned


CANDIDATES = {
    # For the phone.
    "mobilenet_v3_small": Candidate(keras.applications.MobileNetV3Small, 224, False, 60),
    "mobilenet_v3_large": Candidate(keras.applications.MobileNetV3Large, 224, False, 80),
    "efficientnet_b0": Candidate(keras.applications.EfficientNetB0, 224, False, 100),
    # The larger baseline, for the cross-check on the server (DD-05).
    "resnet50_v2": Candidate(keras.applications.ResNet50V2, 224, True, 60),
}


def build_model(name: str, weights: str | None = "imagenet") -> tuple[keras.Model, keras.Model]:
    """Returns the model to train and its base network. Input 0 to 255, output class scores."""
    candidate = CANDIDATES[name]
    shape = (candidate.size, candidate.size, 3)
    base = candidate.build(input_shape=shape, include_top=False, weights=weights)
    base.trainable = False
    photo = keras.Input(shape, name="photo")
    x = keras.layers.RandomFlip("horizontal_and_vertical")(photo)
    x = keras.layers.RandomRotation(0.15)(x)
    x = keras.layers.RandomZoom((-0.4, 0.1))(x)
    x = keras.layers.RandomBrightness(0.2)(x)
    x = keras.layers.RandomContrast(0.2)(x)
    # Colour separates the rusts from each other, so it is changed only a little.
    x = keras.layers.RandomSaturation((0.4, 0.6))(x)
    if candidate.needs_scaling:
        x = keras.layers.Rescaling(1 / 127.5, offset=-1)(x)
    x = base(x, training=False)  # keeps batch normalisation fixed
    x = keras.layers.GlobalAveragePooling2D()(x)
    x = keras.layers.Dropout(0.3)(x)
    scores = keras.layers.Dense(len(CLASS_IDS), activation="softmax", name="scores")(x)
    return keras.Model(photo, scores, name=name), base


def for_export(model: keras.Model, temperature: float = 1.0) -> keras.Model:
    """photo -> [scores, maps], without the training-only layers.

    `temperature` comes from `choose_temperature`. It is built in, so the app shows calibrated scores.
    """
    size = model.input_shape[1]
    base = next(layer for layer in model.layers if isinstance(layer, keras.Model))
    weights, bias = model.get_layer("scores").get_weights()

    photo = keras.Input((size, size, 3), batch_size=1, name="photo")
    x = photo
    for layer in model.layers:
        if isinstance(layer, keras.layers.Rescaling):
            x = layer(x)
    features = base(x, training=False)
    maps = keras.layers.Conv2D(len(CLASS_IDS), 1, use_bias=False, name="maps")(features)
    pooled = keras.layers.GlobalAveragePooling2D()(features)
    logits = keras.layers.Dense(len(CLASS_IDS), name="logits")(pooled)
    scores = keras.layers.Softmax(name="scores")(
        keras.layers.Rescaling(1 / temperature, name="calibration")(logits)
    )
    export = keras.Model(photo, [scores, maps], name="disease_detector")
    export.get_layer("maps").set_weights([weights[None, None]])
    export.get_layer("logits").set_weights([weights, bias])
    return export
