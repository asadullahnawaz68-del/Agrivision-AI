# Salman Tayyab: Sprint 1 aur Sprint 2 code

**Sprint 1:** AM-03, OH-01, OH-02, IC-01, IC-02, LV-01
**Sprint 2:** AM-05, OH-03, IC-05, IC-06, IC-07, DD-04, aur Sprint 2 ki sab app screens

## Sprint 1 ki files

| Kaam | Files |
| --- | --- |
| App ka structure, theme, routing | `mobile/lib/main.dart`, `mobile/lib/app.dart`, `mobile/lib/core/` |
| Language, onboarding, terms | `mobile/lib/features/start/` |
| Register, login, recovery | `mobile/lib/features/account/` |
| Camera, gallery, result | `mobile/lib/features/capture/` |
| Home, my scans, settings | `mobile/lib/features/home/` |
| Phone ka database aur API client | `mobile/lib/data/` |
| Urdu aur English texts | `mobile/lib/l10n/app_ur.arb`, `mobile/lib/l10n/app_en.arb` |

## Sprint 2 ki files

| Kaam | Files |
| --- | --- |
| Photo guide | `mobile/lib/features/capture/photo_guide_screen.dart`, `mobile/assets/guide/` |
| Photo crop aur rotate | `mobile/lib/features/capture/edit_photo.dart`, `edit_photo_screen.dart` |
| Crop choose karna, progress, result, disease ka page | `mobile/lib/features/analysis/` |
| Profile aur account delete | `mobile/lib/features/home/profile_screen.dart`, `delete_account_screen.dart` |
| Tests | `mobile/test/analysis_test.dart`, `profile_test.dart` |

## Chalane ka tareeqa

App ko teen packages chahiye: Anas ke `leaf_checks` aur `disease_detection`, aur Asad ka `heat_map`. Diseases ka
data `mobile/assets/content.json` bhi Asad ka hai. Pehle un ka code usi folder mein rakhein, phir apna.

```
cd mobile
flutter pub get
flutter run
```

Firebase ke baghair app guest mode mein chalti hai. Accounts ke liye `docs/SETUP.md` ka hissa 4.

## Abhi aap ko karna hai

1. App ko asli phone par chalayein: camera, ungliyon se crop, aur flight mode mein photo guide.
2. `mobile/assets/guide/` ki tasveerein drawings hain. Un ki jagah usi naam se asli photos rakhein.
3. Jab Anas ka model aa jaye, poora flow phone par chalayein. Us se pehle app kehti hai ke detection
   tayyar nahi hai.
4. Shahzaib se `google-services.json` le kar login, profile aur account delete asli server par check karein.
5. Har screen ka Urdu text parhein. `.arb` file badalne ke baad `flutter gen-l10n` chalayein.
6. Code parhein aur samjhein. Viva ke sawal: `leaf_analysis.dart` mein R1 se R4 tak faisla kaise hota
   hai, aur internet na ho to kya hota hai.
