# Software Quality Report — Pajarito Saltador (Godot 4.8)

## 1. Automated Test Metrics (Measured Locally on Godot 4.8.stable)

| Metric | Run 1 (with JUnit XML) | Run 2 (Determinism Check) |
|---|---|---|
| Total Test Suites | 14 (`8` unit, `3` integration, `3` functional) | 14 |
| Total Test Cases Executed | 75 | 75 |
| Passed | 75 | 75 |
| Failed | 0 | 0 |
| Skipped | 0 | 0 |
| Total Execution Time | `0.401s` | `0.447s` |
| JUnit XML Output | `test-results/junit.xml` (valid XML) | N/A |
| Resource Path Audit (`res://`) | 0 missing references | 0 missing references |

### Suite Breakdown

| Tier | Suite | Cases | Status | Time (Run 1) |
|---|---|---|---|---|
| Unit | `TestPhysics` | 12 | PASS | `0.000s` |
| Unit | `TestCollisions` | 13 | PASS | `0.000s` |
| Unit | `TestPlayer` | 6 | PASS | `0.000s` |
| Unit | `TestScoreAndDifficulty` | 5 | PASS | `0.000s` |
| Unit | `TestPowerUps` | 9 | PASS | `0.000s` |
| Unit | `TestGameLogic` | 8 | PASS | `0.020s` |
| Unit | `TestPowerBarGeometry` | 4 | PASS | `0.000s` |
| Unit | `TestPersistence` | 7 | PASS | `0.137s` |
| Integration | `TestGameFlow` | 5 | PASS | `0.001s` |
| Integration | `TestGameReset` | 2 | PASS | `0.001s` |
| Integration | `TestSaveLoad` | 1 | PASS | `0.021s` |
| Functional | `TestStartGame` | 1 | PASS | `0.106s` |
| Functional | `TestPauseResume` | 1 | PASS | `0.055s` |
| Functional | `TestGameOver` | 1 | PASS | `0.054s` |

## 2. Coverage Methodology (Honest Reporting)
Godot 4's GDScript runtime does not provide a native line/branch coverage instrumentation tool out of the box. Rather than fabricating a percentage, coverage is tracked via **Requirement & Scenario Coverage** (see `docs/TEST_PLAN.md`):
- **11 / 11 QA requirements (`QA-01` through `QA-11`)** mapped to automated test suites.
- **All 10 pure simulation & persistence scripts** (`GameConstants`, `PhysicsHelper`, `CollisionUtils`, `PlayerController`, `ObstacleManager`, `CollisionManager`, `PowerUpData`, `PowerUpManager`, `ScoreManager`, `DifficultyManager`, `GameSimulation`, `PowerBarGeometry`, `SaveManager`) are directly exercised by deterministic headless tests.

## 3. Build & Platform Verification Results

| Target | Build Status | Runtime Validation | Notes |
|---|---|---|---|
| **Windows (x86_64)** | Built locally (`105.3 MB`, embedded PCK) | Verified (`--headless --quit-after 10`, exit `0`) | Self-contained `.exe` |
| **Linux (x86_64)** | Built locally (`76.7 MB`, embedded PCK) | Export verified; CI runner tests Linux headless | Self-contained binary |
| **Web (HTML5/WASM)** | Built locally (`index.pck` 925 KB, `index.wasm` 32 MB) | **Verified via Playwright MCP** in Chromium WebGL2 (`0` console errors, `0` warnings; verified start screen, gameplay, Game Over, high-score persistence, `450×800` & `1280×720`) | Single-threaded `GL Compatibility` |
| **Android (APK)** | Configured in `export_presets.cfg` & `.github/workflows/godot-ci.yml` | Pending local Android SDK `cmdline-tools/latest` + JDK 17 (automated in GitHub Actions `export-android-debug` job) | Release signing requires GitHub Secrets |
| **macOS / iOS** | Configured in `export_presets.cfg` | Not built (requires macOS + Xcode + Apple signing) | Documented limitation |

## 4. Code Quality & Maintainability Review
- **Single Responsibility:** Core simulation (`RefCounted`) is strictly separated from Godot rendering (`Node2D`), UI (`CanvasLayer`/`Control`), audio (`AudioManager`), and persistence (`SaveManager`).
- **Typed GDScript:** All production and test scripts use static type annotations (`float`, `int`, `bool`, typed `Array[T]`, explicit return types).
- **Object Pooling:** `ObstacleManager` reuses `PipeData` and `CollectibleData` instances to avoid per-spawn allocations during gameplay.
- **Error Handling:** `SaveManager` safely recovers from missing, corrupt, negative, or incomplete `ConfigFile` data; `PhysicsHelper` and `PowerUpManager` guard against negative `delta_time`; `GameSimulation` clamps `delta_time` to `[0.0, 0.05]`.
- **Legacy Cleanup:** Obsolete Kotlin/Gradle code (`52` files) and outdated Kotlin APK (`releases/pajarito-saltador-1.0.0-release.apk`) were removed while preserving full Git history. Note: any older GitHub Releases published prior to the Godot 4 migration remain on GitHub for historical reference and are marked obsolete relative to the Godot 4 codebase.
