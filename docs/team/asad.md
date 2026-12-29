# Asad Ullah Nawaz: Sprint 1 aur Sprint 2 code

**Sprint 1:** KB-02, KB-05, NFR-11
**Sprint 2:** DD-03, SE-01, aur diseases ki descriptions (S2-20)

## Sprint 1 ki files

| Kaam | Files |
| --- | --- |
| Crops, diseases aur sources ki API | `backend/app/modules/knowledge_base/`, `backend/scripts/seed_knowledge_base.py` |
| Dashboard ke pages | `dashboard/app/(dashboard)/knowledge-base/`, `dashboard/components/knowledge-base/`, `dashboard/lib/knowledge-base.ts` |
| CI | `.github/workflows/ci.yml` |
| Tests | `backend/tests/test_knowledge_base.py`, `dashboard/e2e/`, `docs/TESTING.md` |

`knowledge-base/entries/` aur `EntryHistory.tsx` Shahzaib ke hain.

## Sprint 2 ki files

| Kaam | Files |
| --- | --- |
| Patte ka kitna hissa kharab hai | `backend/app/modules/severity/` |
| Heat-map server par | `backend/app/modules/heatmap/` |
| Heat-map phone par | `mobile/packages/heat_map/` |
| Masks, U-Net aur muqabla | `ml/severity/` |
| Descriptions, dono zabanon mein | `backend/app/modules/knowledge_base/seed_data/diseases.json`, `mobile/assets/content.json` |
| Tests | `backend/tests/test_severity.py`, `test_heatmap.py`, `ml/tests/test_severity.py`, `mobile/packages/heat_map/test/` |

## Chalane ka tareeqa

Aap ka code Shahzaib ke `backend` aur `dashboard` ke andar chalta hai, aur heat-map ko Anas ka
`backend/app/ai/` chahiye. Sab ka code ek folder mein rakh kar `docs/SETUP.md` follow karein.
Description badalne ke baad `backend` mein `python -m scripts.export_app_content` chalayein, warna app
mein purana text rahega.

## Abhi aap ko karna hai

1. **Sab se zaroori:** CVAT mein taqreeban 100 photos ke masks banayein
   (`ml/severity/ANNOTATION_GUIDE.md`), phir `python -m severity.compare` chalayein. Abhi severity sirf
   banayi hui tasveeron par test hui hai, asli patton par nahi.
2. Jab model train ho jaye, dekhein ke heat-map ka laal hissa waqai beemari par hai (TID29).
3. Diseases ki descriptions aur Urdu kisi agriculture expert ko dikhayein.
4. Har disease ke sources khud khol kar parhein aur dekhein ke wo description se milte hain.
5. CI ko GitHub par chala kar TID19 karein.
6. Code parhein aur samjhein. Viva ke sawal: `segmentation.py` patte ko background se kaise alag
   karta hai, aur heat-map kaise banta hai.
