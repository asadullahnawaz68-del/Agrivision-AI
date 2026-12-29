# Asad Ullah Nawaz: Sprint 1 code

**Stories:** KB-02, KB-05, NFR-11 (tasks S1-16 se S1-22)

## Aap ki files

| Kaam | Files |
| --- | --- |
| Crops, diseases aur sources ki API | `backend/app/modules/knowledge_base/` |
| Shuru ka data | `backend/app/modules/knowledge_base/seed_data/`, `backend/scripts/seed_knowledge_base.py` |
| Dashboard ke pages | `dashboard/app/(dashboard)/knowledge-base/`, `dashboard/components/knowledge-base/`, `dashboard/lib/knowledge-base.ts` |
| CI | `.github/workflows/ci.yml` |
| Tests | `backend/tests/test_knowledge_base.py`, `dashboard/e2e/`, `docs/TESTING.md` |

## Chalane ka tareeqa

Aap ka code Shahzaib ke `backend` aur `dashboard` ke andar chalta hai. Pehle us ka code usi folder
mein rakhein, phir apna. Us ke baad `docs/SETUP.md` follow karein. API aap ke pages ko khud dhoond
leti hai, `main.py` mein kuch badalna nahi parta.

## GitHub par

Aap ka code **sab se aakhir mein** jata hai, kyun ke CI har hissa test karti hai. Branch ka naam
`feature/knowledge-base` rakh sakte hain.

## Abhi aap ko karna hai

1. Teenon sources khud parhein aur dekhein ke wo sahi hain.
2. Paanch diseases ka abhi koi source nahi: wheat ki teenon, rice bacterial leaf blight aur cotton
   bacterial blight. Punjab Agriculture Department ya PARC ki publication dashboard se add karein.
3. Urdu naam kisi agriculture expert ko dikhayein.
4. CI ko GitHub par pehli dafa chala kar dekhein. Abhi wo GitHub par nahi chali. Phir TID19 karein.
5. Code parhein aur samjhein. Viva mein `content_version` ka maqsad pucha ja sakta hai.
