# Salman Tayyab: Sprint 1 code

**Stories:** AM-03, OH-01, OH-02, IC-01, IC-02, LV-01 (tasks S1-23 se S1-31)

## Aap ki files

| Kaam | Files |
| --- | --- |
| App ka structure, theme, routing | `mobile/lib/main.dart`, `mobile/lib/app.dart`, `mobile/lib/core/` |
| Language, onboarding, terms | `mobile/lib/features/start/` |
| Register, login, recovery | `mobile/lib/features/account/` |
| Camera, gallery, result screens | `mobile/lib/features/capture/` |
| Home, my scans, settings, guest mode | `mobile/lib/features/home/` |
| Phone ka database aur API client | `mobile/lib/data/` |
| Urdu aur English texts | `mobile/lib/l10n/app_ur.arb`, `mobile/lib/l10n/app_en.arb` |
| Tests | `mobile/test/` |

`mobile/packages/leaf_checks/` Anas ka hai.

## Chalane ka tareeqa

App ko Anas ka `leaf_checks` package chahiye. Pehle us ka code usi folder mein rakhein, phir apna.

```
cd mobile
flutter pub get
flutter run
```

Firebase ke baghair app guest mode mein chalti hai. Accounts ke liye `docs/SETUP.md` ka hissa 4
dekhein.

## GitHub par

Aap ka code Anas ke baad jata hai. Branch ka naam `feature/mobile-app` rakh sakte hain.

## Abhi aap ko karna hai

1. App ko asli phone par chalayein. Camera, flash aur frame sirf wahin check ho sakte hain.
2. Shahzaib se `google-services.json` le kar asli SMS aur email se login check karein.
3. Har screen ka Urdu text parh kar theek karein. `.arb` file badalne ke baad `flutter gen-l10n`
   chalayein.
4. Code parhein aur samjhein. Viva mein `redirectFor` (`mobile/lib/core/router.dart`) aur guest
   mode ka data kahan save hota hai, ye sawal aa sakte hain.

Disease detection Sprint 2 mein hai, is liye abhi guest ka flow "photo accepted aur saved" par khatam
hota hai.
