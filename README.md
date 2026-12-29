# 🎣 HookCast

**Know when they bite.** A surf & shore fishing forecast for the **Subic Bay Freeport Zone** and the wider west-facing **Zambales / Bataan** coast.

HookCast fuses tide, swell, weather and **solunar feeding times** into a simple hourly *bite window*, so you know the best hours to fish before you head out.

🚫 **100% ad-free** — no annoying ads, no pop-ups, no tracking. Free, no account needed.

Built with Flutter — one codebase, runs on **Android, iOS, Windows, macOS, Linux and the web**.

---

## Download

<p align="center">
  <a href="https://github.com/aningako/hookcast/releases/latest/download/hookcast-android.apk"><img src="https://img.shields.io/badge/Download-Android%20APK-FF7A4D?style=for-the-badge&logo=android&logoColor=white" alt="Download for Android" height="44"></a>
  <a href="https://github.com/aningako/hookcast/releases/latest/download/HookCast-windows-setup.exe"><img src="https://img.shields.io/badge/Download-Windows-12A3B5?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows" height="44"></a>
  <a href="https://github.com/aningako/hookcast/releases/latest/download/hookcast-macos.dmg"><img src="https://img.shields.io/badge/Download-macOS-6B7C85?style=for-the-badge&logo=apple&logoColor=white" alt="Download for Mac" height="44"></a>
  <a href="https://github.com/aningako/hookcast/releases/latest/download/hookcast-linux-amd64.deb"><img src="https://img.shields.io/badge/Download-Linux%20.deb-0E4252?style=for-the-badge&logo=linux&logoColor=white" alt="Download for Linux" height="44"></a>
</p>

<p align="center">
  <img src="docs/qr-android.png" width="160" alt="Scan to download the Android app"><br>
  <sub>On a computer? <b>Scan with your phone</b> to download the Android app.<br>
  First time installing an APK? Allow <i>Install unknown apps</i> for your browser when asked. iPhone version coming soon.</sub>
</p>

**Mac, first time only:** Apple has not checked this app, so macOS blocks it once. Try to open HookCast, then go to **System Settings → Privacy & Security → Open Anyway** (on older macOS: right-click the app → **Open**).

<p align="center"><a href="https://github.com/aningako/hookcast/releases/latest">All downloads &amp; release notes →</a></p>

## Screenshots

<p align="center">
  <img src="docs/screenshots/today.png" width="180" alt="Today: conditions and bite window">
  <img src="docs/screenshots/hookcast-read.png" width="180" alt="AI HookCast read">
  <img src="docs/screenshots/fish.png" width="180" alt="What's biting">
</p>
<p align="center">
  <img src="docs/screenshots/7-day.png" width="180" alt="7-day outlook">
  <img src="docs/screenshots/knots.png" width="180" alt="Knot guide">
  <img src="docs/screenshots/feedback.png" width="180" alt="Send feedback">
</p>
<p align="center">
  <img src="docs/screenshots/spots.png" width="180" alt="My location and saved spots">
  <img src="docs/screenshots/catch-log.png" width="180" alt="Catch log and stats">
  <img src="docs/screenshots/catch-details.png" width="180" alt="Conditions saved per catch">
</p>

## Features

- **Today's bite window** — an hourly 0–100 bite score across the day.
- **Feeding periods** — solunar Major (moon overhead / underfoot) and Minor (moonrise / moonset) windows, computed on-device.
- **Live conditions** — air temp, wind, pressure, surf height, sea temp.
- **Spot picker** — Malawaan Park, Subic Bay Freeport, Camayan/Triboa, Morong (Bataan), Pundaquit, Botolan, Iba.
- **HookCast read** — a plain-language summary of the day (rule-based preview; AI narrative coming).
- **What's Biting** — target species for your coast (talakitok, apahap, lapu-lapu, maya-maya, tangigue and more), each with its own painted portrait and scored for today's conditions, with the lures, bait and technique that work.
- **7-day outlook** — a daily bite rating, best window, moon phase and the top fish for each of the next 7 days at the selected spot.
- **Rig guide per fish** — suggested hook size and sinker weight (grams) alongside the lures and bait.
- **Catch log** — log each catch with a photo; tide, moon, solunar, weather and bite score are saved automatically. See your stats (best bait, spot, time, tide) and personal bests. Stays on your device, with backup / restore.
- **My location & your spots** — GPS forecast where you stand, and save your own secret spots (on your device only).
- **Knot guide** — FG, Uni, Non-Slip Loop, Palomar and Improved Clinch, each with step-by-step instructions and a picture for every step, plus a "which knot when" for snaps and minnows.
- **Live tides** — high/low times, current height and tidal-movement state (running / slack), feeding into the bite window and fish scoring (estimated from Open-Meteo Marine sea levels).
- **Spot-aware** — each spot's water type (reef, river mouth, structure, surf, sandy) reshapes the fish ranking and tips.
- **About & support** — how-to, credits, and a Ko-fi link.
- **Date & time header** — today's day, date and clock, plus when the forecast last refreshed.

## Data sources

| Data | Source | Key? |
|------|--------|------|
| Waves / swell / sea temp | [Open-Meteo Marine](https://open-meteo.com/en/docs/marine-weather-api) | No |
| Weather / wind / pressure | [Open-Meteo](https://open-meteo.com/) | No |
| Solunar (sun/moon) | Computed on-device | No |
| Tides (high/low, movement) | [Open-Meteo Marine](https://open-meteo.com/en/docs/marine-weather-api) sea level* | No |

\* The released apps get tides from a small server that turns Open-Meteo's hourly sea level into high and low times. They are model estimates: times and heights can differ from official tide tables, so do not use them for navigation or safety. Open-Meteo data is licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

Building it yourself? Set your own tide server or a [WorldTides](https://www.worldtides.info) key in `lib/secrets.dart` (git-ignored, never committed). Without either, the app still runs and estimates tides from the moon phase.

## Run it

> Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
# one-time: (re)generate the platform runners for this checkout
flutter create .

# one-time: set up local settings (git-ignored)
cp lib/secrets.dart.example lib/secrets.dart
#   optional: add a tide server or WorldTides key there.
#   Leave them '' to use the moon-phase estimate.

flutter pub get
flutter run        # pick a device, or:
flutter run -d windows
flutter run -d macos
flutter run -d linux
flutter run -d chrome
```

Build a release for your platform:

```bash
flutter build apk --release      # Android
flutter build ios --release      # iOS (on macOS)
flutter build windows --release  # Windows
flutter build macos --release    # macOS
flutter build linux --release    # Linux
flutter build web --release      # Web
```

> Desktop builds compile on their own OS: build Windows on Windows, macOS on macOS, Linux on Linux.

## Roadmap

- [x] Tide heights + tide-movement factor in the bite score
- [x] Real species photos (open-licensed) alongside the painted portraits
- [x] Windows installer and Linux packages (.deb + portable) alongside the Android APK
- [x] macOS app (Intel and Apple Silicon)
- [x] In-app update checker — asks to update now or later when a new release is out
- [x] Smart-TV friendly: outside links show a QR code to scan with your phone
- [x] Feedback box — send feedback from the app; approved comments shown on the website
- [ ] iOS app (iPhone / iPad)
- [x] AI "HookCast read" (Gemini) written from the day's live data
- [x] Catch log — species, size, photo, conditions at catch, stats & personal bests, backup / restore (kept on your device)
- [x] GPS "my location" spot + saved custom spots (kept on your device)

## Credits

Made by **aning**. Fishing grounds: Olongapo / Subic Bay Freeport → Iba, Zambales.

- Marine & weather data: [Open-Meteo](https://open-meteo.com) (free, no key).
- Species photos: [Wikimedia Commons](https://commons.wikimedia.org) contributors, loaded on demand from the species' Wikipedia page (tap "Photo & species info"). Painted fish portraits render offline when a photo isn't available.
- iOS version made possible by **SKYDEV.SOLUTIONS INC** — thank you!

Licensed under the [MIT License](LICENSE).
