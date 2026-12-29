# Muhammad Anas Abbas Khan: Sprint 1 aur Sprint 2 code

**Sprint 1:** IC-03, IC-04
**Sprint 2:** DD-01, DD-02, NFR-01

## Sprint 1 ki files

| Kaam | Files |
| --- | --- |
| Datasets ki list aur licence | `ml/data/data_register.csv` |
| Leaf check ki training aur test | `ml/input_validation/` |
| Phone par blur, light aur leaf check | `mobile/packages/leaf_checks/` |

## Sprint 2 ki files

| Kaam | Files |
| --- | --- |
| Disease datasets ki list | `ml/data/disease_register.csv` |
| Photos baantna, training, muqabla, export | `ml/disease_detection/`, `ml/train_on_colab.ipynb` |
| Phone par detection, internet ke baghair | `mobile/packages/disease_detection/` |
| Server par detection | `backend/app/ai/` |
| Phone par time naapna (NFR-01) | `mobile/integration_test/detection_benchmark_test.dart` |
| Tests | `ml/tests/test_disease_detection.py`, `backend/tests/test_detector.py`, `mobile/packages/disease_detection/test/` |

## Chalane ka tareeqa

`ml/README.md` mein har step likha hai. Tests ke liye `ml` mein `pytest` aur dono packages mein
`flutter test` chalayein. `backend/app/ai/` Shahzaib ke backend ke andar chalta hai.

## Abhi aap ko karna hai

1. **Sab se zaroori: disease ka model abhi train nahi hua.** Code tayyar hai, magar Mendeley ki
   datasets sirf browser se download hoti hain. `ml/README.md` ka Part B follow karein aur Colab par
   train karein. Is ke baghair app kisi disease ka naam nahi batati.
2. Phone aur server ke liye do alag models choose karein, aur files un ke folders mein rakhein.
3. Do asli phones par time naapein (TID36, `docs/TESTING.md`).
4. Punjab ke kheton se apni photos lein. Leaf check aur disease model dono ka asli test yehi hai.
5. Report mein test aur external, dono tables likhein.
6. Code parhein aur samjhein. Viva ke sawal: threshold validation photos par kyun choose hota hai,
   temperature scaling kya hai, aur accuracy ki jagah macro F1 kyun.
