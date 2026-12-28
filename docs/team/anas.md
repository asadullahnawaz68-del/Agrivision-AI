# Muhammad Anas Abbas Khan: Sprint 1 code

**Stories:** IC-03, IC-04 (tasks S1-10 se S1-15)

## Aap ki files

| Kaam | Files |
| --- | --- |
| Datasets ki list aur licence | `ml/data/data_register.csv` |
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

## Abhi aap ko karna hai

1. **Sab se zaroori:** asli datasets download karein, licence likhein aur model train karein.
   Is ke baghair app koi photo accept nahi karti aur "The leaf check is not ready" dikhati hai.
2. Export jo `rejection_rate` aur `acceptance_rate` dikhaye, wahi report mein likhein. Abhi koi
   asli number mojood nahi hai.
3. Asli phones se photos le kar blur aur light ki limits dobara tune karein. Abhi ki limits sirf
   chand sample pictures se nikli hain.
4. Code parhein aur samjhein. Viva mein threshold validation set par kyun choose hota hai, aur
   test set par kyun nahi, ye sawal aa sakta hai.
