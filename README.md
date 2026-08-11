# Pawdoku: Cat Sudoku Game

A polished Flutter logic puzzle MVP inspired by cat-themed “exclusive territory” puzzles.

Place exactly one cat in each colored region — one per row and column — and never let cats touch (not even diagonally). Double-tap to place a cat, single-tap to mark an **X**. You have three hearts.

## Features

- Screenshot-faithful UI (cream canvas, rule cards, status pills, cat-ear footer)
- 100 offline levels (5×5 → 9×9) with rising difficulty
- Tutorial coach on Level 1
- Haptics, win/lose flows, progress persistence
- Clean architecture: domain / data / presentation + Provider

## Run

```bash
cd /Users/user/development/myapps/pawdoku
flutter pub get
flutter run
```

## Animation & audio system

Centralized managers live under `lib/core/audio` and `lib/core/animation`:

- **AudioManager** — preload/cache, looping BGM, SFX, mute, volume, lifecycle pause/resume
- **AnimationManager** — Lottie preload/cache, overlays for launch / level start / success / failure / reward / achievement / loading / onboarding
- **AnimationHost** — fade/scale/bounce + confetti particle bursts

Licenses: [`assets/audio/LICENSES.md`](assets/audio/LICENSES.md), [`assets/lottie/LICENSES.md`](assets/lottie/LICENSES.md)


| Action | Result |
|--------|--------|
| Single tap | Toggle **X** mark |
| Double tap | Place / remove cat (wrong guess costs a heart) |

## Project layout

```
lib/
  core/           # theme, constants, haptics
  domain/         # models + puzzle rules/generator
  data/           # level catalog + SharedPreferences
  presentation/   # screens, widgets, GameController
```
