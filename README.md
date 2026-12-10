# 🎣 HookCast

**Know when they bite.** A surf & shore fishing forecast for the **Subic Bay Freeport Zone** and the wider west-facing **Zambales / Bataan** coast.

HookCast fuses tide, swell, weather and **solunar feeding times** into a simple hourly *bite window*, so you know the best hours to fish before you head out.

Built with Flutter — runs on **Android and iOS** from one codebase.

---

## Features (v0.1 MVP)

- **Today's bite window** — an hourly 0–100 bite score across the day.
- **Feeding periods** — solunar Major (moon overhead / underfoot) and Minor (moonrise / moonset) windows, computed on-device.
- **Live conditions** — air temp, wind, pressure, surf height, sea temp.
- **Spot picker** — Malawaan Park, Subic Bay Freeport, Camayan/Triboa, Morong (Bataan), Pundaquit, Botolan, Iba.
- **HookCast read** — a plain-language summary of the day (rule-based preview; AI narrative coming).
- **What's Biting** — target species for your coast (talakitok, apahap, lapu-lapu, maya-maya, tangigue and more), each scored for today's conditions, with the lures, bait and technique that work.

## Data sources

| Data | Source | Key? |
|------|--------|------|
| Waves / swell / sea temp | [Open-Meteo Marine](https://open-meteo.com/en/docs/marine-weather-api) | No |
| Weather / wind / pressure | [Open-Meteo](https://open-meteo.com/) | No |
| Solunar (sun/moon) | Computed on-device | No |
| Tides *(planned)* | WorldTides / Stormglass | Yes* |

\* Tide heights need an API key — it goes in `lib/secrets.dart` (git-ignored), never committed.

## Run it

> Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
# one-time: generate the android/ios platform folders for this project
flutter create .

flutter pub get
flutter run        # on a connected device or emulator
```

To build a release APK:

```bash
flutter build apk --release
```

## Roadmap

- [ ] Tide heights + tide-movement factor in the bite score (WorldTides)
- [ ] AI narrative read via the Claude API
- [ ] Catch log (species, size, photo, conditions-at-catch)
- [ ] GPS "my location" spot + saved custom spots
- [ ] 7-day outlook

## Credits

Made by **aning**. Fishing grounds: Olongapo / Subic Bay Freeport → Iba, Zambales.

Licensed under the [MIT License](LICENSE).
