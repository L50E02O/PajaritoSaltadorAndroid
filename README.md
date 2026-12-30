# Pajarito Saltador — Godot 4 & QA Automation

[![Godot Engine](https://img.shields.io/badge/Godot-4.8--stable-478CBF?logo=godotengine&logoColor=white)](https://godotengine.org/)
[![Language](https://img.shields.io/badge/GDScript-Typed-478CBF)](https://docs.godotengine.org/)
[![CI](https://github.com/L50E02O/PajaritoSaltadorAndroid/actions/workflows/godot-ci.yml/badge.svg)](https://github.com/L50E02O/PajaritoSaltadorAndroid/actions/workflows/godot-ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A multiplatform 2D arcade game built with **Godot Engine 4.8** and typed **GDScript** (migrated from its original Android/Kotlin implementation), engineered as a portfolio showcase for **QA Automation, deterministic Game Testing, offline persistence testing, and multiplatform CI/CD**.

---

## Screenshots (Verified WebGL2 Build via Playwright)

| Start Screen (`450×800`) | Game Over (`450×800`) | Responsive Desktop (`1280×720`) |
|---|---|---|
| ![Start Screen](docs/screenshots/start_screen.png) | ![Game Over Mobile](docs/screenshots/game_over_mobile.png) | ![Game Over Desktop](docs/screenshots/game_over_desktop.png) |

---

## Key Features

- **Core Arcade Mechanics:** Responsive jump physics, FPS-independent tilt rotation, paired retro pipes, progressive difficulty every 25 points, and single-point scoring.
- **3 Centralized Power-Ups:**
  - **Invincibility** (`5s` active / `25s` cooldown) — bypasses pipe collisions (floor remains lethal).
  - **Speed Mode (`x1.50`)** (`30s` active / `25s` cooldown) — accelerates world scroll and timers.
  - **Break Pipe** (instant / `25s` cooldown) — destroys the nearest pipe pair ahead with tumbling physics.
- **Collectibles:** 35% spawn chance per pipe pair; reduces all active power-up cooldowns by `15%` (`-3.75s`).
- **Draggable Power Bar & Accessibility:** Repositionable power bar persisted as normalized coordinates (`[0.08..0.92]`, `[0.10..0.92]`), plus music/SFX toggles.
- **Multiplatform Input (`InputMap`):** Touch, Mouse, Keyboard (`Space`/`W`/`Up`, `1`/`2`/`3` or `Q`/`E`/`R`, `Esc`/`P`), and Gamepad.

---

## Architecture

The project separates pure deterministic game simulation (`RefCounted`, zero `SceneTree` dependency) from Godot presentation nodes (`Node2D`, `CanvasLayer`, `AudioStreamPlayer`), enabling fast headless testing without sleeps or timers.

```mermaid
flowchart LR
    GM["GameManager (Scene Root)"] --> SIM["GameSimulation (RefCounted)"]
    GM --> SAVE["SaveManager (ConfigFile)"]
    GM --> AUDIO["AudioManager (Music + SFX Pool)"]
    GM --> UI["UIManager / PowerBar / SettingsDialog"]
    GM --> REND["Procedural Renderers (Node2D)"]
    SIM --> PC["PlayerController"]
    SIM --> OM["ObstacleManager (Pooled)"]
    SIM --> CM["CollisionManager"]
    SIM --> PUM["PowerUpManager"]
    SIM --> SM["ScoreManager"]
    SIM --> DM["DifficultyManager"]
```

Detailed architecture and testability analysis: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

---

## Tech Stack

- **Engine:** Godot Engine `4.8.stable` (`GL Compatibility` renderer)
- **Language:** Strictly typed GDScript
- **Testing:** Custom zero-dependency 3-tier GDScript QA framework (`tests/`) with native JUnit XML output (`JUnitReporter`)
- **Browser Validation:** Playwright (WebGL2/HTML5 verification)
- **CI/CD:** GitHub Actions (`.github/workflows/godot-ci.yml`)
- **Persistence:** Multiplatform `ConfigFile` (`user://game_prefs.cfg`)

---

## Repository Structure

```text
.
├── project.godot                # Godot 4.8 project config (360x640, InputMap, GL Compatibility)
├── export_presets.cfg           # Export presets (Android, Windows, Linux, Web, macOS, iOS)
├── default_bus_layout.tres      # Master, Music, and SFX audio buses
├── scenes/                      # Modular Godot scenes (main, game_world, bird, obstacles, ui)
├── scripts/                     # Typed GDScript modules (core, player, obstacles, game, powerups, audio, persistence, ui)
├── resources/                   # SVG vector icons, background MP3, synthesized WAV SFX
├── tests/
│   ├── framework/               # TestSuite base class & JUnitReporter (XML)
│   ├── unit/                    # 8 deterministic unit test suites
│   ├── integration/             # 3 cross-subsystem integration suites
│   ├── functional/              # 3 full-scene (main.tscn) functional suites
│   └── run_tests.gd             # Headless CLI runner (--suite, --junit-xml)
├── docs/
│   ├── ARCHITECTURE.md          # Component map & testability diagnosis
│   ├── SPEC_QA.md               # QA specification & determinism rules
│   ├── TEST_PLAN.md             # Test pyramid & requirements traceability matrix
│   ├── AI_TEST_AUDIT.md         # Test suite audit (before/after findings)
│   ├── QUALITY_REPORT.md        # Real measured test & build metrics
│   └── screenshots/             # Real Playwright screenshots from WebGL2 build
├── .github/workflows/
│   └── godot-ci.yml             # Headless QA + JUnit reporting + multiplatform builds
├── LICENSE
└── README.md
```

---

## QA Automation Strategy

- **Deterministic by design:** Zero `await create_timer()` or `Thread.sleep` calls. All physics, spawning, cooldowns, and difficulty scaling are stepped with explicit `delta_time` and injectable seeded `RandomNumberGenerator` instances.
- **3-Tier Test Pyramid:**
  - **Unit (`tests/unit/`, 64 cases):** Physics, collisions, player bounds & cross-refresh-rate rotation, single-point scoring, 25-point difficulty progression, power-up lifecycles, bar geometry clamping, and offline persistence.
  - **Integration (`tests/integration/`, 8 cases):** Player + obstacles + collisions + collectibles + power-ups, full restart hygiene, and `GameSimulation` + `SaveManager` session persistence.
  - **Functional (`tests/functional/`, 3 end-to-end scene flows):** Boots `scenes/main/main.tscn` to validate UI signals, pause/resume, settings auto-pause, Game Over, and restart.
- **Offline Persistence Resilience:** Tests run against isolated temporary `user://test_qa_*.cfg` files to verify missing files, corrupt INI syntax, negative scores, out-of-bounds coordinates, incomplete files, and legacy key migration without touching real user data.

---

## CI/CD Pipeline

[`.github/workflows/godot-ci.yml`](.github/workflows/godot-ci.yml) automates:
1. **Headless Resource Import & Validation** on Ubuntu using Godot `4.8-stable`.
2. **Double Test Execution:** Pass 1 generates `test-results/junit.xml` (published via `dorny/test-reporter` and uploaded as an artifact); Pass 2 verifies deterministic repeatability.
3. **Multiplatform Export Jobs:** Independent release builds for **Linux**, **Windows Desktop**, and **Web (HTML5/WASM)**, plus an **Android Debug APK** job using JDK 17, Android SDK, and an ephemeral CI debug keystore (no keystores or signing credentials are ever committed to the repository).

---

## Local Setup & Running the Game

1. Install **Godot Engine 4.8-stable** (Standard / GDScript) from [godotengine.org](https://godotengine.org/download/).
2. Open Godot → **Import** → select `project.godot` at the repository root.
3. Press **F5** (or run `godot --path .` from CLI).

---

## Running Automated Tests

```bash
# Run full QA suite (unit + integration + functional)
godot --headless --path . -s res://tests/run_tests.gd

# Run full suite and generate JUnit XML report
godot --headless --path . -s res://tests/run_tests.gd -- --junit-xml=test-results/junit.xml

# Run a single tier
godot --headless --path . -s res://tests/run_tests.gd -- --suite=unit
godot --headless --path . -s res://tests/run_tests.gd -- --suite=integration
godot --headless --path . -s res://tests/run_tests.gd -- --suite=functional
```

---

## Generating Exports & APK

Install Godot `4.8.stable` Export Templates (`Editor → Manage Export Templates → Download and Install`), then run:

```bash
# Windows (x86_64)
godot --headless --path . --export-release "Windows Desktop" builds/windows/PajaritoSaltador.exe

# Linux (x86_64)
godot --headless --path . --export-release "Linux" builds/linux/PajaritoSaltador.x86_64

# Web (HTML5/WASM)
godot --headless --path . --export-release "Web" builds/web/index.html

# Android Debug APK (requires JDK 17, Android SDK cmdline-tools/latest, and Debug Keystore configured in Editor Settings)
godot --headless --path . --export-debug "Android" builds/android/pajarito-saltador-debug.apk
```

---

## Supported Platforms & Validation Status

| Platform | Export Preset | Current Status |
|---|---|---|
| **Web (HTML5/WASM)** | Configured | Exported & validated visually/functionally in Chromium WebGL2 via Playwright (`0` console errors) |
| **Windows (x86_64)** | Configured | Exported & smoke-tested locally (`exit 0`) |
| **Linux (x86_64)** | Configured | Exported locally; automated in GitHub Actions |
| **Android (APK)** | Configured | Automated in GitHub Actions (`export-android-debug`); local export requires Android SDK `cmdline-tools/latest` + JDK 17 |
| **macOS** | Configured | Not compiled (requires macOS runner & Apple signing for distribution) |
| **iOS** | Configured | Not compiled (requires macOS + Xcode + Apple Developer certificates) |

---

## Measured Quality Metrics

- **Automated Test Suite:** `75` test cases across `14` suites (`75 passed`, `0 failed`, `0 skipped`).
- **Execution Speed:** `~0.40s` full headless run (verified deterministic across consecutive runs).
- **Requirement Coverage:** `11 / 11` documented QA requirements mapped to automated suites (GDScript has no native line-coverage tool; no synthetic percentage is claimed).
- **WebGL2 Runtime Console:** `0` errors, `0` warnings during Playwright validation.

Full report: [`docs/QUALITY_REPORT.md`](docs/QUALITY_REPORT.md).

---

## Additional Documentation

- [QA Specification (`docs/SPEC_QA.md`)](docs/SPEC_QA.md)
- [Test Plan & Traceability Matrix (`docs/TEST_PLAN.md`)](docs/TEST_PLAN.md)
- [Architecture & Testability Diagnosis (`docs/ARCHITECTURE.md`)](docs/ARCHITECTURE.md)
- [AI Test Audit (`docs/AI_TEST_AUDIT.md`)](docs/AI_TEST_AUDIT.md)
- [Software Quality Report (`docs/QUALITY_REPORT.md`)](docs/QUALITY_REPORT.md)

---

## License

This project is licensed under the **MIT License** — see [`LICENSE`](LICENSE).
