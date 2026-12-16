# 🎛 Vintage Internet Radio

رادیو اینترنتی موبایلی با ظاهر **رتروی کامل** — بدنه چوب گردوی تیره، دیال شیشه‌ای
کهربایی، لوله چشم‌جادوی سبز، کلیدهای عاجی و ساعت خواب ۷-سگمنتی. چهار ایستگاه
ایرانی و بین‌المللی با زنجیره fallback چندسروره، پخش پس‌زمینه با کنترل قفل‌صفحه
و تنظیمات قابل‌ویرایش استریم‌ها.

A fully skeuomorphic Persian internet radio app built with **Flutter**.

## ✨ Features

- **Skeuomorphic UI** — deep walnut wood cabinet (painted grain), bronze trim,
  amber glowing glass dial (88–108 MHz) with animated red tuning needle,
  green magic-eye tube, ivory station keys with orange LEDs, brass POWER key
  (`روشن / خاموش`) with green LED.
- **4 stations with multi-server fallback chains**:
  | Dial | Station | Fallbacks |
  |------|---------|-----------|
  | 90.0 | Radio Farda | radiojar → akacast (×2) → radio-browser dynamic |
  | 94.5 | Iran International | radiojar → iraninternational.app (×2) → radio-browser dynamic |
  | 99.5 | Chill/Ambient | SomaFM Groove Salad → Drone Zone |
  | 104.5 | Jazz/Classical | WQXR → Q2 → SomaFM Secret Agent |
- **Background playback** — `just_audio` + `audio_service` with lock-screen /
  notification controls.
- **Sleep timer** — amber 7-segment display `MM:SS`, ±5 min buttons,
  15/30/45/60 presets, auto power-off at zero.
- **Volume fader** — brass slider with −/+ step buttons.
- **Settings** (⚙️) — edit, test and reset every stream URL; persisted with
  `shared_preferences`.
- **Mechanical click / tuning sound effects** bundled locally.
- Locally bundled fonts: **Vazirmatn** (Persian) + **Orbitron** (digits).

## 📱 Install

Grab `app-release.apk` from the [Releases](../../releases) page (tag `v1.0.0`)
and install on any Android 7.0+ device (arm64-v8a).

## 🛠 Build from source

Binary assets (fonts, sounds, icon) are fetched/generated at build time.
Run once after cloning, then build:

```bash
pip install pillow
python3 tools/fetch_assets.py
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release
```

Pushes to `main` are built automatically by
[GitHub Actions](.github/workflows/build-apk.yml) and attached to the
`v1.0.0` release.

## 🔧 Tech

Flutter 3.5x · just_audio · audio_service · shared_preferences ·
CustomPaint skeuomorphic painters (wood grain, woven grille, 7-segment digits)
· radio-browser.info dynamic station lookup.

## License

MIT
