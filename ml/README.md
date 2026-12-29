# Leaf check model (IC-03, IC-04)

A small image model that answers one question before the disease detection: is this a cotton,
rice or wheat leaf, or something else? It runs on the phone, without internet.

- Model: MobileNetV3-Small, pre-trained on ImageNet, input 224 x 224
- Labels: `cotton`, `rice`, `wheat`, `other`
- Target: at least 90% of the "other" photos are refused

The trained model is in `mobile/packages/leaf_checks/assets/`. Its numbers are in "Results" below.
Follow these steps only to train it again, for example with your own photos.

## 1. Collect the photos (S1-10, S1-11)

Every dataset has a line in `data/data_register.csv`, with its link, licence and what we took from
it. A dataset with the licence `TO CHECK` is skipped. The column `use` says:

- `train`: split 70/15/15 into training, validation and test photos
- `external`: never used for training. It shows how the model does with other places and cameras

1. Download and unzip the dataset.
2. Copy its photos to `data/raw/<folder>`, with the folder name from the register:
   `python -m input_validation.import_photos <unzipped dataset> <folder>`.
   Use `--limit` when the notes in the register give a number of photos for each folder.
3. `non_leaf` is for your own photos: soil, tools, hands, walls, animals, sky and whole fields.
   Ask people before you photograph them. The present model was trained without them.

Maize and sugarcane are `other` for now, so the app refuses them. In phase 2 they get their own
label and the model is trained again.

The photos are not in Git. Keep them on a shared drive.

## 2. Train (S1-12, S1-13)

With Python 3.13, or on Colab with `train_on_colab.ipynb`. Without a GPU it takes about 40 minutes:

```
cd ml
pip install -r requirements-dev.txt
python -m input_validation.prepare_data
python -m input_validation.train
python -m input_validation.export_model --version 1.0.0
```

`prepare_data` keeps copies of one photo, and photos taken one after the other, in the same split.
`export_model` chooses the threshold on the validation photos, tests the exported file and prints:

| Number | Meaning |
| --- | --- |
| `rejection_rate` | "Other" photos that are refused. This is the 90% target |
| `acceptance_rate` | Real leaves that are accepted. It must also be high |
| `accepted_with_right_crop` | Real leaves that are accepted as the right crop |
| `datasets` | The same for every dataset. Look at `external` too |

When the target is reached, the model is copied to `mobile/packages/leaf_checks/assets/`, and the
app uses it after the next build. Write these numbers in the report, not the training accuracy.

## Results of version 1.0.0 (28 December 2026)

Trained on 18,420 photos. Threshold 0.78, file size 1.1 MB. These numbers come from the exported
file, at that threshold.

**Test photos** (same datasets as the training, but photos the model never saw):

| | Result | Photos |
| --- | --- | --- |
| Other photos refused (target 90%) | 99.6% | 1,775 |
| Real leaves accepted | 93.7% | 2,441 |
| Real leaves accepted as the right crop | 93.2% | 2,441 |

**External datasets** (no photo of these datasets was used for training or for the threshold):

| Dataset | Result | Photos |
| --- | --- | --- |
| Potato, tomato and pepper, Sikkim | 94.2% refused | 362 |
| Maize, Bangladesh | 89.3% refused | 994 |
| Sugarcane, second dataset | **53.2% refused** | 840 |
| Rice in the field, Bangladesh | 84.2% accepted, 72.4% as rice | 1,560 |

The external results are closer to what a farmer will see. Report both tables. Known limits:

- About half of the sugarcane photos from a new place are accepted, mostly as rice.
- Rice in the field is sometimes called wheat, because the leaves look alike.
- There is no external test for cotton and wheat. Pakistani cotton is part of the training; before
  that, two models without it accepted 89% and 59% of those photos. So expect a drop in new places.
- The external results of two earlier trainings helped to choose the datasets of this one, so the
  external numbers are slightly too good.
- Photos from our own phones in Punjab were not tested yet. That is the most important next step.
## 3. Tune the blur and light limits (S1-14, S1-15)

Take at least 50 photos for each group with two or three different phones, in the field:

```
data/quality/good   data/quality/blurry   data/quality/dark   data/quality/bright
python -m input_validation.quality data/quality
```

Copy the three printed limits to
`mobile/packages/leaf_checks/lib/src/image_quality_checker.dart`. The present blur limit
comes from 700 dataset photos and copies of them that were blurred on the computer. The light limits
still come from a few sample pictures. Photos on white paper are often "too bright".

## Tests

`pytest` here, and `flutter test` in `mobile/packages/leaf_checks`. One Dart test compares its
blur and light numbers with those of the Python script. Another one runs the trained model as
soon as it is in the assets folder.
