# AI Test Suite Audit — Pajarito Saltador

## 1. Audit Scope & Methodology
This audit evaluates the automated test suite of **Pajarito Saltador** (Godot 4.8, GDScript) before and after transitioning from the initial migration test port to the structured 3-tier QA Automation suite (`tests/unit/`, `tests/integration/`, `tests/functional/`).

Audit dimensions evaluated:
- Assertion strength and behavioral specificity
- Missing boundary and negative-input cases
- Time and RNG determinism
- Test isolation (filesystem & shared state)
- False positives and untested visual/UI defects

---

## 2. Baseline Assessment (Pre-Audit Migration Suite)

| Dimension | Pre-Audit State (`tests/test_*.gd`) | Identified Gaps |
|---|---|---|
| Organization | Flat directory (`7` unit files + `1` ad-hoc integration script) | No separation between unit, integration, and functional tiers; no CLI tier filtering. |
| CI Reporting | Console print only | No JUnit XML output for GitHub Actions test summaries. |
| Determinism | Seeded RNG in `GameLogic` only | No explicit test asserting bit-identical pipe/collectible trajectories across identical seeds. |
| Edge Cases | Ported Android JUnit cases | Missing tests for: negative `high_score` in saved file, incomplete config files, `dt = 0`, 60Hz vs 120Hz rotation equivalence, duplicate `trigger_game_over()`, power-up activation guards in `START`/`PAUSED`, single-point non-double-counting on already-passed pipes. |
| UI / Visual Defects | Headless logic tests only | Headless tests passed while 3 real UI bugs existed in WebGL2 runtime: Android ARGB hex colors parsed as transparent/wrong RGBA in Godot (`SettingsDialog` text invisible, `PowerBar` cyan border/red fill), and `PowerBar` anchored at `y = 0` before layout resolved. |

---

## 3. Defects Found & Resolved During Audit

1. **Weak State-Guard Coverage:** Added explicit assertions verifying `pause_game()`, `resume_game()`, `activate_invincibility()`, `activate_speed_x2()`, and `destroy_nearest_pipe()` are rejected in invalid states (`START`, `PAUSED`, `GAME_OVER`), and that duplicate `trigger_game_over()` emits `game_over_triggered` exactly once.
2. **Scoring Double-Count Risk:** Added `pipe_pair_awards_exactly_one_point_not_two` in `tests/unit/test_score_and_difficulty.gd` verifying subsequent frames after passing a pipe pair emit `0` additional points.
3. **Persistence Boundary Hardening:** Expanded `tests/unit/test_persistence.gd` to test first-launch missing file, equal/lower score non-overwrite, corrupt INI recovery, negative `high_score` sanitization (`-999 -> 0`), out-of-bounds bar coordinates clamping, incomplete files with missing keys, and legacy `power_bar_position` migration — all against isolated temporary `user://test_qa_*.cfg` files.
4. **Cross-Refresh-Rate Physics Equivalence:** Added `rotation_lerp_is_consistent_across_60hz_and_120hz` in `tests/unit/test_player.gd` verifying 10 frames at `1/60s` match 20 frames at `1/120s` within `0.005 rad`.
5. **Visual/Functional Validation Gap (Playwright MCP):** Running the exported Web build in headless Chromium caught 14 ARGB-vs-RGBA hex color bugs and layout anchoring issues that unit tests could not detect. Fixed in `power_bar.gd`, `settings_dialog.gd`, and `ui_manager.gd`, then re-verified with Playwright screenshots in portrait (`450×800`) and desktop (`1280×720`) viewports with `0` console errors.
6. **Zero Wall-Clock Waits:** Verified `0` usages of `create_timer()` or `Thread.sleep` across all 14 test suites. Functional scene tests use only `await tree.process_frame` for Godot `_ready()`/`queue_free()` lifecycle synchronization.

---

## 4. Before vs. After Comparison

| Metric | Pre-Audit Baseline | Post-Audit QA Suite |
|---|---|---|
| Test Tiers | Flat (1 runner + 1 standalone script) | 3-tier pyramid (`unit`, `integration`, `functional`) + unified CLI runner |
| Test Suites | 8 | 14 (`8` unit, `3` integration, `3` functional) |
| Executed Cases | 91 unit + 1 integration script | 75 consolidated high-signal test cases (removing redundant duplicates, adding missing edge cases) |
| JUnit XML Output | None | Native `JUnitReporter` (`test-results/junit.xml`) |
| Determinism Verification | Single run | Verified across back-to-back runs (`75/75` pass in `0.401s` and `0.447s`) |
| Known Remaining Headless Quirk | Dummy audio driver exit warning | Documented: Godot `--headless` Dummy audio driver logs `ObjectDB` audio playback warning on abrupt `quit()` after `AudioStreamPlayer.play()` in functional tests; `AudioManager._exit_tree()` explicitly stops and clears all streams. |
