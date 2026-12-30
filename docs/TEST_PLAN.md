# Test Plan — Pajarito Saltador (Godot 4.8)

## 1. Test Pyramid & Organization

```text
tests/
├── framework/
│   ├── test_suite.gd              # Base assertions, timing, failure tracking
│   └── junit_reporter.gd          # Standard JUnit XML serializer for CI
├── unit/
│   ├── test_physics.gd            # Gravity, jump, velocity clamp, negative dt
│   ├── test_collisions.gd         # AABB, circle-rect, hitbox margins, pipe rect
│   ├── test_player.gd             # Bird kinematics, ceiling/floor bounds, death state, FPS-independent rotation
│   ├── test_score_and_difficulty.gd # Single-point scoring, 25-pt scaling, interval floor, full reset
│   ├── test_powerups.gd           # PowerUpData fractions, PowerUpManager lifecycle & CDR
│   ├── test_game_logic.gd         # State machine, spawning, pooling, determinism with seeded RNG
│   ├── test_power_bar_geometry.gd # Normalized clamping and legacy migration
│   └── test_persistence.gd        # Save/load, corruption recovery, negative values, incomplete files
├── integration/
│   ├── test_game_flow.gd          # Player + Obstacles + Collisions + Score + PowerUps working together
│   ├── test_game_reset.gd         # Multi-run reset hygiene (score, difficulty, pools, power-ups)
│   └── test_save_load.gd          # GameSimulation + SaveManager high-score and preferences lifecycle
├── functional/
│   ├── test_start_game.gd         # main.tscn startup, START -> PLAYING UI signal flow
│   ├── test_pause_resume.gd       # Pause/Resume, Settings dialog auto-pause, Quit to Menu
│   └── test_game_over.gd          # Full end-to-end flow: Start -> Play -> PowerUps -> Game Over -> Restart
└── run_tests.gd                   # Headless SceneTree runner (--junit-xml=..., --suite=unit|integration|functional|all)
```

## 2. Execution Commands

```bash
# Run full suite (unit + integration + functional)
godot --headless --path . -s res://tests/run_tests.gd

# Run full suite and export JUnit XML report
godot --headless --path . -s res://tests/run_tests.gd -- --junit-xml=test-results/junit.xml

# Run a specific tier
godot --headless --path . -s res://tests/run_tests.gd -- --suite=unit
godot --headless --path . -s res://tests/run_tests.gd -- --suite=integration
godot --headless --path . -s res://tests/run_tests.gd -- --suite=functional
```

## 3. Requirements Traceability Matrix

| Req ID | Requirement | Test Suites Covering Requirement |
|---|---|---|
| QA-01 | Gravity, jump impulse, velocity clamp, negative `dt` guard | `test_physics.gd`, `test_player.gd` |
| QA-02 | Ceiling non-lethal clamp & floor lethal boundary (even with invincibility) | `test_player.gd`, `test_game_flow.gd` |
| QA-03 | AABB strict collision, circle-rect collision, 4u hitbox margins | `test_collisions.gd` |
| QA-04 | Paired pipe spawning, gap invariants, pooling reuse, left movement | `test_game_logic.gd`, `test_game_reset.gd` |
| QA-05 | Single-point scoring per pipe pair (no double counting) | `test_score_and_difficulty.gd`, `test_game_flow.gd` |
| QA-06 | Progressive difficulty every 25 points & full reset on restart | `test_score_and_difficulty.gd`, `test_game_reset.gd` |
| QA-07 | All 3 power-ups (durations, 25s cooldowns, guards, CDR -15%, tumble) | `test_powerups.gd`, `test_game_flow.gd` |
| QA-08 | State machine transitions (`START`, `PLAYING`, `PAUSED`, `GAME_OVER`) | `test_game_logic.gd`, `test_pause_resume.gd`, `test_game_over.gd` |
| QA-09 | Deterministic seeded RNG reproducibility | `test_game_logic.gd` |
| QA-10 | Offline persistence, corruption/negative recovery, legacy migration | `test_persistence.gd`, `test_save_load.gd` |
| QA-11 | Full scene UI & Audio lifecycle (`main.tscn`) | `test_start_game.gd`, `test_pause_resume.gd`, `test_game_over.gd` |

## 4. Non-Automated / Visual Verification
Automated headless tests do not replace visual/browser verification. Web builds (`builds/web/index.html`) are additionally validated visually via Playwright (start overlay, responsive portrait `450×800` and desktop `1280×720`, WebGL2 console error check, input and Game Over flow).
