# Muhammad Shahzaib Sarfaraz: Sprint 1 code

**Stories:** AM-01, AM-02, AM-04, AM-08, NFR-05 (tasks S1-01 se S1-09)

## Aap ki files

| Kaam | Files |
| --- | --- |
| API ka structure aur settings | `backend/app/main.py`, `backend/app/core/` |
| Registration, login, roles, consent | `backend/app/modules/accounts/` |
| Token check aur role check | `backend/app/core/security.py`, `backend/app/core/firebase.py` |
| HTTPS, headers, rate limit | `backend/app/core/http_security.py` |
| Dashboard ka sign-in aur layout | `dashboard/app/login/`, `dashboard/app/(dashboard)/layout.tsx`, `dashboard/lib/session.tsx` |
| Cloud Run (API aur dashboard) | `backend/Dockerfile`, `dashboard/Dockerfile`, `.github/workflows/deploy-api.yml`, `.github/workflows/deploy-dashboard.yml`, `docs/DEPLOYMENT.md` |
| Tests | `backend/tests/test_accounts.py`, `backend/tests/test_security.py` |

## Chalane ka tareeqa

`docs/SETUP.md` ke hissa 1, 2 aur 3 follow karein. Aap ka code akela bhi chalta hai. Sirf
`seed_knowledge_base` wali command chhor dein, kyun ke wo Asad ke code mein hai.

## GitHub par

Aap ka code **sab se pehle** jata hai, kyun ke baqi sab is par depend karte hain. Branch ka naam
`feature/accounts-api` rakh sakte hain.

## Abhi aap ko karna hai

1. Firebase project banayein aur `google-services.json` Salman ko dein.
2. MongoDB Atlas aur Cloud Run set karein, API aur dashboard dono ke liye (`docs/DEPLOYMENT.md`). Ye steps abhi asli account par
   test nahi hue.
3. TID6 mein deployed API ka HTTPS haath se check karein.
4. Code parhein aur samjhein. Viva mein `get_current_user`, `require_roles` aur
   `https_only` ke baare mein sawal aa sakta hai.

**Report se farq:** dashboard role check ke liye `GET /dashboard/session` use karta hai. Report ke
sequence diagram mein `/users/me` likha hai, is liye diagram update karein.
