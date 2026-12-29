# Muhammad Shahzaib Sarfaraz: Sprint 1 aur Sprint 2 code

**Sprint 1:** AM-01, AM-02, AM-04, AM-08, NFR-05
**Sprint 2:** AM-05 (API), AM-06, AM-07, DD-05, KB-01

## Sprint 1 ki files

| Kaam | Files |
| --- | --- |
| API ka structure aur settings | `backend/app/main.py`, `backend/app/core/` |
| Registration, login, roles, consent | `backend/app/modules/accounts/` |
| Token aur role check | `backend/app/core/security.py`, `backend/app/core/firebase.py` |
| HTTPS, headers, rate limit | `backend/app/core/http_security.py` |
| Dashboard ka sign-in aur layout | `dashboard/app/login/`, `dashboard/app/(dashboard)/layout.tsx`, `dashboard/lib/session.tsx` |
| Cloud Run | `backend/Dockerfile`, `dashboard/Dockerfile`, `.github/workflows/deploy-*.yml`, `docs/DEPLOYMENT.md` |

## Sprint 2 ki files

| Kaam | Files |
| --- | --- |
| Profile dekhna aur badalna, account delete karna | `backend/app/modules/accounts/`, zile: `districts.json` |
| Role dena (dashboard ka Users page) | `backend/app/modules/accounts/router.py`, `dashboard/app/(dashboard)/users/` |
| Online analysis aur cross-check | `backend/app/modules/analyses/` |
| Photos save karna (sirf ijazat ke saath) | `backend/app/core/storage.py` |
| Advice entries, history ke saath | `backend/app/modules/kb_entries/`, `dashboard/app/(dashboard)/knowledge-base/entries/` |
| Tests | `backend/tests/test_profile_and_roles.py`, `test_analyses.py`, `test_kb_entries.py`, `dashboard/e2e/users.spec.ts`, `kb-entries.spec.ts` |

## Chalane ka tareeqa

`docs/SETUP.md` ke hissa 1, 2 aur 3 follow karein. Sprint 2 mein `analyses` ko Anas ka
`backend/app/ai/` aur Asad ka `backend/app/modules/severity/` chahiye. In ke baghair API start nahi
hogi, is liye pehle un ka code bhi usi folder mein rakhein.

## Abhi aap ko karna hai

1. Firebase project banayein aur `google-services.json` Salman ko dein.
2. MongoDB Atlas, Cloud Run aur photo bucket set karein (`docs/DEPLOYMENT.md`). Ye steps asli account
   par test nahi hue.
3. Deployed API par ek test account delete karein aur dekhein ke Firebase, Atlas aur bucket teenon se
   sab kuch chala gaya (TID21).
4. Jab Anas server ka model de, TID31 aur TID32 asli photos se karein.
5. Code parhein aur samjhein. Viva ke sawal: `analyses/service.py` mein cross-check ka faisla kaise
   hota hai, admin apna role kyun nahi badal sakta, aur chemical entry mein kaunsi fields zaroori hain.

**Report se farq:** dashboard role check ke liye `GET /dashboard/session` use karta hai. Report ke
sequence diagram mein `/users/me` likha hai, is liye diagram update karein.
