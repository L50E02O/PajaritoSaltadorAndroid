# QA Automation Specification — Pajarito Saltador

## 1. Scope & Quality Objectives
This specification defines the automated verification strategy for **Pajarito Saltador** (Godot 4.8, GDScript). Its objective is to verify gameplay determinism, state-machine integrity, collision accuracy, power-up lifecycles, offline persistence resilience, and multi-component integration without relying on wall-clock sleeps, flaky timers, or platform-specific APIs.

## 2. Test Runner Architecture & Framework Decision
- **Choice:** Custom zero-dependency typed GDScript test framework (`tests/framework/test_suite.gd` + `tests/run_tests.gd`) with native **JUnit XML report generation** (`--junit-xml=<path>`).
- **Rationale over third-party plugins (e.g., GUT):**
  - **Zero external addon coupling** — no version lag against Godot `4.8.stable` breaking plugin APIs.
  - **Deterministic execution** — runs directly via `godot --headless --path . -s res://tests/run_tests.gd` in under 1 second.
  - **Native CI integration** — emits standard JUnit XML (`<testsuites><testsuite><testcase/></testsuite></testsuites>`) consumed directly by GitHub Actions test reporters without simulated output.
  - **Clean separation** across `tests/unit/`, `tests/integration/`, and `tests/functional/`.

## 3. Quality Domains & Acceptance Rules

### Domain A — Game Logic & Physics (`tests/unit/`)
- **Gravity & Velocity:** Single-frame and multi-frame accumulation (`v += g * dt`), negative-delta guard, velocity clamping `[-max_v, +max_v]`.
- **Jump Impulse:** Replaces current velocity with `-jump_force` regardless of prior upward/downward velocity; resets `wing_phase`.
- **Movement Bounds:** Top bound clamps `y = 0.0, velocity = 0.0` (non-lethal); bottom bound `y + height > 640.0` triggers death and `GAME_OVER` even when Invincibility is active.
- **Collisions:** Strict AABB (`<`/`>`) where exact edge contact does not collide; circle-vs-AABB (`<=`) where exact edge/corner contact collides; bird hitbox applies `4u` forgiveness margin (`28×19`).
- **Obstacles & Pooling:** Pipes spawn in top/bottom pairs sharing `pair_id` with exact gap `160.0` (`25%` of `640.0`) inside `[96.0, 384.0]`; recycled into internal pools upon cleanup (`x + width < -50.0`) and reset.
- **Scoring & Single-Point Guarantee:** A point is awarded **strictly once** per pipe pair when both pipes pass `bird.x`; passing only one pipe or repeatedly stepping after passing does not double-count.
- **Difficulty Progression:** Every 25 points (`difficulty_level = score / 25`), gravity scales by `1 + 0.1 * lvl`, pipe speed by `1 + 0.15 * lvl`, spawn interval by `max(0.8, 1.5 / (1 + 0.1 * lvl))`; restarting resets all parameters including `pipe_spawn_interval = 1.5`.
- **Collectibles & Power-Ups:** 35% spawn chance positioned at `viewport_width + 2 * pipe_width`, vertically centered in the gap; pickup reduces all active cooldowns by 15% (`-3.75s`), clamped to `0.0`, without altering active durations or ready powers.
- **Power-Up Lifecycles:**
  - `invincibility`: 5s active → 25s cooldown → ready; skips pipe collisions, not floor collisions.
  - `speed_x2`: 30s active (`speed_multiplier = 1.50`) → 25s cooldown → ready; scales obstacle/collectible/background/powerup `effective_delta`.
  - `break_pipe`: instant (`duration = 0`) → 25s cooldown; requires a pipe ahead of `bird.x` (no cooldown wasted if none exist); removes pair without granting a score point and spawns `PipeTumble.Pair`.

### Domain B — State Machine (`tests/unit/` & `tests/functional/`)
States defined in `GameSimulation.GameState`: `START`, `PLAYING`, `PAUSED`, `GAME_OVER`.
- Valid transitions: `START → PLAYING`, `PLAYING → PAUSED`, `PAUSED → PLAYING`, `PAUSED → START`, `PLAYING → GAME_OVER`, `GAME_OVER → PLAYING`.
- Invalid / guarded transitions: `pause_game()` ignored in `START`/`GAME_OVER`; `resume_game()` ignored in `START`/`PLAYING`/`GAME_OVER`; duplicate `trigger_game_over()` does not re-emit `game_over_triggered`; power-up activation rejected outside `PLAYING`.
- Complete cleanup on `start_game()` and `return_to_start()` (pipes, collectibles, tumble animations, power-ups, difficulty, scroll offset, bird state).

### Domain C — Offline Persistence (`tests/unit/` & `tests/integration/`)
- First launch without save file yields defaults (`high_score=0`, `music_enabled=true`, `sfx_enabled=true`, `power_bar_center=(0.50, 0.90)`).
- High score persists only when strictly greater; lower scores never overwrite record.
- Corrupt INI files, negative `high_score`, out-of-bounds power bar coordinates, and incomplete files recover safely without exceptions or crashes.
- Legacy `power_bar_position` (`LEFT`, `RIGHT`, `BOTTOM`, unknown) migrates cleanly to normalized coordinates.
- All persistence tests write to isolated temporary `user://test_*.cfg` files and clean up after execution.

### Domain D — Determinism Rules
1. Zero `await create_timer()` or real-time sleeps in any test.
2. Seeded `RandomNumberGenerator` injected into `GameSimulation` / `ObstacleManager` whenever testing random spawning; identical seeds must produce identical pipe gap sequences and collectible positions across runs.
3. Repeated full suite runs must produce identical pass/fail counts with zero flakiness.
