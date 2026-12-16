# Vintage Internet Radio

A fully **skeuomorphic English-language internet radio** app built with
**Flutter** — dark walnut wood cabinet, glowing green magic eye, amber
7-segment sleep timer, woven bronze speaker grille and tactile ivory
station keys, faithfully matching the reference design.

## Features

- **Faithful skeuomorphic UI** — walnut cabinet with brass inner framing and
  wooden feet; top glass screen with magic eye, `LIVE` badge, settings gear,
  four station rows (`RADIO FARDA • 90.0 MHz`, `IRAN INTERNATIONAL • 94.5 MHz`,
  `CHILL • 99.5 MHz`, `JAZZ • 104.5 MHz`) with gold frequency scales, red
  indicator LEDs and a red tuning needle; animated equalizer bars and
  `VOL: 80%` readout.
- **Warm walnut control deck** — `VOLUME` panel (−/+ buttons, slider with tick
  marks) and `SLEEP TIMER` panel (glowing amber 7-segment display, `-5m` /
  `+5m`, presets `OFF 15m 30m 45m 60m`), both with corner screws.
  Playback auto-stops at `00:00`.
- **Woven bronze speaker grille** with the `CLASSIC INTERNET RADIO • 4 BANDS`
  brass badge.
- **4 ivory station keys** (no text labels) — tapping a key selects the band
  and lights its red indicator on the dial. Bottom brass `POWER` bar with a
  green status LED.
- **4 stations with multi-server failover** (each chain is tried in order;
  after every static URL fails, the station is looked up dynamically on
  radio-browser.info):

  | Dial | Station | Fallback chain |
  |------|---------|----------------|
  | 90.0 | Radio Farda | n0e.radiojar → stream.radiojar → akacast → radio-browser dynamic |
  | 94.5 | Iran International | radio.iraninternational.app → stream.radiojar ×2 → radio-browser dynamic |
  | 99.5 | Chill | SomaFM Groove Salad → SomaFM Drone Zone |
  | 104.5 | Jazz | WQXR → SomaFM Sonic Universe |

- **Background playback** — `just_audio` + `audio_service` with lock-screen /
  notification controls and mechanical click / tuning sound effects.
- **Settings** (gear) — edit, test and reset every stream URL; persisted with
  `shared_preferences`.
- **Launcher icon** — the wooden vintage tabletop radio product photo,
  with standard, round and adaptive (Android) plus iOS icons generated via
  `flutter_launcher_icons`.

## Install

Grab `app-release.apk` from the [Releases](../../releases) page (tag `v1.0.0`)
and install on any Android 7.0+ device (arm64-v8a). The release build is
debug-signed so it installs out of the box.

## Build from source

The repository is text-only: binary assets (fonts, sounds, launcher icons)
are fetched/generated at build time by `tools/fetch_assets.py`, and the
Gradle wrapper is generated in CI by `gradle/actions/setup-gradle`.

```bash
pip install pillow
python3 tools/fetch_assets.py   # fonts + sounds + icon.png
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release --no-shrink --target-platform android-arm64
# → build/app/outputs/flutter-apk/app-release.apk
```

CI (`.github/workflows/build-apk.yml`) runs the same steps on every push to
`main` and publishes the APK to the `v1.0.0` GitHub Release automatically.

## Tech

Flutter 3.50 · `just_audio` ^0.10 · `audio_service` ^0.18 ·
`shared_preferences` ^2.3 · Android minSdk 24 · package
`ir.vintageradio.vintage_radio`.
