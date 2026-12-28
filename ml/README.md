# Leaf check model (IC-03, IC-04)

A small image model that answers one question before the disease detection: is this a cotton,
rice or wheat leaf, or something else? It runs on the phone, without internet.

- Model: MobileNetV3-Small, pre-trained on ImageNet, input 224 x 224
- Labels: `cotton`, `rice`, `wheat`, `other`
- Target: at least 90% of the "other" photos are refused

No trained model is in the repository yet. Follow these steps.

## 1. Collect the photos (S1-10, S1-11)

Every dataset has a line in `data/data_register.csv`, with its link.

1. Open the link, read the licence, and write it with the date in the register. A dataset with
   `TO CHECK` is skipped.
2. Download it to `data/raw/<folder>`, with the folder name from the register.
3. `non_leaf` has your own photos: soil, tools, hands, walls, animals, sky and whole fields.
   Ask people before you photograph them.
4. `plantvillage_other_crops` has leaves of crops that the app does not support. Leave out
   maize until it is decided for phase 2.

The photos are not in Git. Keep them on a shared drive.

## 2. Train (S1-12, S1-13)

With Python 3.13, or on Colab with `train_on_colab.ipynb`, which is much faster:

```
cd ml
pip install -r requirements-dev.txt
python -m input_validation.prepare_data
python -m input_validation.train
python -m input_validation.export_model --version 1.0.0
```

`prepare_data` splits the photos 70/15/15 and keeps copies of one photo in the same split.
`export_model` chooses the threshold on the validation photos, tests the exported file on the
test photos and prints:

| Number | Meaning |
| --- | --- |
| `rejection_rate` | "Other" photos that are refused. This is the 90% target |
| `acceptance_rate` | Real leaves that are accepted. It must also be high |
| `accepted_with_right_crop` | Real leaves that are accepted as the right crop |

When the target is reached, the model is copied to `mobile/packages/leaf_checks/assets/`, and the
app uses it after the next build. Write these numbers in the report, not the training accuracy.

## 3. Tune the blur and light limits (S1-14, S1-15)

Take at least 50 photos for each group with two or three different phones, in the field:

```
data/quality/good   data/quality/blurry   data/quality/dark   data/quality/bright
python -m input_validation.quality data/quality
```

Copy the three printed limits to
`mobile/packages/leaf_checks/lib/src/image_quality_checker.dart`. The present limits come from a
few sample pictures only.

## Tests

`pytest` here, and `flutter test` in `mobile/packages/leaf_checks`. One Dart test compares its
blur and light numbers with those of the Python script. Another one runs the trained model as
soon as it is in the assets folder.
