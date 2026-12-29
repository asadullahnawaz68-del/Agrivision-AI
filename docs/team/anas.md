# Muhammad Anas Abbas Khan: Sprint 1 code

**Stories:** IC-03, IC-04 (tasks S1-10 se S1-15)

## Aap ki files

| Kaam | Files |
| --- | --- |
| Datasets ki list aur licence | `ml/data/data_register.csv` |
| Datasets ki photos chhoti kar ke `data/raw` mein daalna | `ml/input_validation/import_photos.py` |
| Photos ko train, validation aur test mein baantna | `ml/input_validation/prepare_data.py` |
| Model ki training | `ml/input_validation/train.py`, `ml/train_on_colab.ipynb` |
| Export aur 90% rejection ka test | `ml/input_validation/export_model.py`, `ml/input_validation/metrics.py` |
| Blur aur light ki limits | `ml/input_validation/quality.py` |
| Phone par checks | `mobile/packages/leaf_checks/` |

## Chalane ka tareeqa

`ml/README.md` mein har step likha hai. Tests ke liye `ml` mein `pytest` aur
`mobile/packages/leaf_checks` mein `flutter test` chalayein. Aap ka code akela bhi chalta hai.

## GitHub par

Aap ka code Shahzaib ke baad aur **Salman se pehle** jata hai, kyun ke app `leaf_checks` package
use karti hai. Branch ka naam `feature/leaf-checks` rakh sakte hain.

## Kya ho chuka hai

Model train ho chuka hai aur `mobile/packages/leaf_checks/assets/` mein hai. Datasets ke licence
register mein likhe hain. Saare numbers `ml/README.md` ke "Results" mein hain.

## Abhi aap ko karna hai

1. **Sab se zaroori:** Punjab ke kheton mein apne phones se cotton, rice aur wheat ki photos lein,
   aur dekhein ke app kitni sahi pehchanti hai. Ye test abhi nahi hua.
2. Report mein test aur external, dono tables likhein. Sirf 99.6% likhna sahi nahi hoga.
3. Asli phones se blurry, dark aur bright photos le kar limits confirm karein. Blur ki limit dataset
   ki photos se nikli hai, light ki limits abhi bhi chand sample pictures se hain.
4. Code parhein aur samjhein. Viva mein threshold validation set par kyun choose hota hai, aur
   test set par kyun nahi, ye sawal aa sakta hai.
