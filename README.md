# Mimi Calculator & Converter

A calculator with 41 converters, written in Flutter for Android. By AP App Studio.

* Package name: `ap.appstudio.mimicalculator`
* The Android project files are created by the GitHub workflow (`.github/workflows/build_android.yml`) on every build.
* Put your app icon in the main folder of the repository as `icon.png` (1024 x 1024 PNG, keep the important part in the middle 60 percent).
* Ads: the app uses Google's TEST ad ids. Replace them before publishing:
  * AdMob app id: `patch_android.py` (`ADMOB_APP_ID`)
  * Banner ad unit id: `lib/core/ads.dart` (`kBannerAdUnitId`)
* Privacy Policy and Data Safety pages are in the `docs` folder. Turn on GitHub Pages (Settings, Pages, Deploy from a branch, `main`, `/docs`) so the links inside the app work.
