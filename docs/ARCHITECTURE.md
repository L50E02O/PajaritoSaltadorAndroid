# Architecture & Testability Diagnosis — Pajarito Saltador (Godot 4.8)

## 1. Engine & Runtime Baseline
- **Engine:** Godot Engine `4.8.stable` (GDScript, strictly typed).
- **Renderer:** `GL Compatibility` (chosen for broad compatibility across WebGL2/HTML5, low/mid-range Android devices, Windows, Linux, and macOS).
- **Logical Viewport:** `360 × 640` (9:16 portrait), `canvas_items` stretch mode with `expand` aspect and centered aspect-fill world transform in `GameManager._fit_world_to_viewport()`.
- **Autoloads / Singletons:** None. All state and dependencies are explicitly composed inside `GameManager` (`scenes/main/main.tscn`), eliminating hidden global mutable state.

## 2. Layered Architecture

```mermaid
flowchart TB
    subgraph Presentation ["Presentation Layer (SceneTree Nodes)"]
        GM["GameManager (Node)"]
        BG["BackgroundRenderer (Node2D)"]
        OBS_R["ObstaclesRenderer (Node2D)"]
        BIRD_R["BirdRenderer (Node2D)"]
        UI["UIManager (CanvasLayer)"]
        PB["PowerBar / CooldownArc (Control)"]
        SD["SettingsDialog (Control)"]
        AM["AudioManager (Node)"]
    end

    subgraph Domain ["Pure Simulation Layer (RefCounted, Headless-Testable)"]
        SIM["GameSimulation"]
        PC["PlayerController"]
        OM["ObstacleManager (Object Pool)"]
        CM["CollisionManager"]
        PUM["PowerUpManager"]
        SM["ScoreManager"]
        DM["DifficultyManager"]
        PHYS["PhysicsHelper"]
        COL["CollisionUtils"]
        PBG["PowerBarGeometry"]
    end

    subgraph Persistence ["Offline Persistence (RefCounted)"]
        SAVE["SaveManager (ConfigFile)"]
    end

    GM --> SIM
    GM --> SAVE
    GM --> AM
    GM --> UI
    GM --> BG
    GM --> OBS_R
    GM --> BIRD_R
    UI --> PB
    UI --> SD
    SIM --> PC
    SIM --> OM
    SIM --> CM
    SIM --> PUM
    SIM --> SM
    SIM --> DM
    PC --> PHYS
    CM --> COL
    SAVE --> PBG
```

## 3. Component Responsibilities

| Component | Script | Base Type | Responsibility |
|---|---|---|---|
| `GameConstants` | `scripts/core/game_constants.gd` | `RefCounted` | All gameplay, physics, timing, difficulty, and palette constants. |
| `PhysicsHelper` | `scripts/core/physics_helper.gd` | `RefCounted` | Pure stateless physics functions (`apply_gravity`, `apply_jump`, `clamp_velocity`) and `BirdState`. |
| `CollisionUtils` | `scripts/core/collision_utils.gd` | `RefCounted` | Strict AABB (`<`/`>`), circle-vs-AABB (`<=`), hitbox margins (`4u`), and pipe rect conversion. |
| `PlayerController` | `scripts/player/player_controller.gd` | `RefCounted` | Bird kinematics, FPS-independent rotation lerp, wing phase, ceiling clamp, lethal floor bound, death state. |
| `ObstacleManager` | `scripts/obstacles/obstacle_manager.gd` | `RefCounted` | Pooled `PipeData` & `CollectibleData` spawning, horizontal scroll, pair scoring, break-pipe targeting, tumble physics. |
| `CollisionManager` | `scripts/game/collision_manager.gd` | `RefCounted` | Coordinates bird-vs-pipe checks (invincibility bypass) and collectible pickup detection. |
| `PowerUpManager` | `scripts/powerups/power_up_manager.gd` | `RefCounted` | Manages `invincibility` (5s/25s), `speed_x2` (30s/25s, `1.50x` multiplier), `break_pipe` (0s/25s), and 15% CDR. |
| `ScoreManager` | `scripts/game/score_manager.gd` | `RefCounted` | Score increment, reset, and high-score commit signals. |
| `DifficultyManager` | `scripts/game/difficulty_manager.gd` | `RefCounted` | Scales gravity (`+10%`), pipe speed (`+15%`), and spawn interval (`max(0.8, 1.5/(1+0.1*lvl))`) every 25 points. |
| `GameSimulation` | `scripts/core/game_simulation.gd` | `RefCounted` | Deterministic state machine (`START`, `PLAYING`, `PAUSED`, `GAME_OVER`) and fixed/clamped step update. |
| `SaveManager` | `scripts/persistence/save_manager.gd` | `RefCounted` | `ConfigFile` offline persistence (`user://game_prefs.cfg`) with injectable path for test isolation and corruption recovery. |
| `PowerBarGeometry` | `scripts/ui/power_bar_geometry.gd` | `RefCounted` | Normalized `[0..1]` drag-clamping (`X∈[0.08,0.92]`, `Y∈[0.10,0.92]`) and legacy position migration. |
| `AudioManager` | `scripts/audio/audio_manager.gd` | `Node` | Looping background music (`Music` bus) and pooled 4-channel SFX (`SFX` bus) with `_exit_tree()` cleanup. |
| `GameManager` | `scripts/core/game_manager.gd` | `Node` | Scene composition, `InputMap` + touch/mouse debounce (`80ms`), viewport scaling, OS focus/pause lifecycle. |

## 4. Phase 0 Testability Audit Findings

1. **Zero Hidden Globals:** No Autoload singletons; every simulation class is instantiated directly with explicit parameters.
2. **Deterministic RNG Injection:** `GameSimulation` and `ObstacleManager` accept an optional `RandomNumberGenerator`, enabling bit-exact reproducible pipe gaps and collectible spawns.
3. **Time Control:** All physics, spawning, power-up durations, cooldowns, and tumble animations advance solely via explicit `delta_time` parameters (clamped to `[0.0, 0.05]`). No `SceneTreeTimer`, `create_timer()`, or wall-clock expiration logic exists in gameplay simulation.
4. **Isolated Persistence:** `SaveManager._init(p_save_path)` accepts a custom `user://` path so tests never read or mutate the player's actual `user://game_prefs.cfg`.
5. **Identified Potential Risks & Mitigations:**
   - **Touch debounce (`Time.get_ticks_msec()`):** Lives in `GameManager._handle_jump_or_start()` (presentation boundary), not in `GameSimulation`, keeping core logic 100% clock-independent.
   - **Headless dummy audio driver:** In `--headless` runs, `AudioStreamPlayer.play()` can trigger a known Godot Dummy driver exit warning if `quit()` runs immediately after playback starts; `AudioManager._exit_tree()` stops and clears streams explicitly.
   - **Negative/corrupt persisted values:** `SaveManager.load_data()` clamps `high_score` with `maxi(0, ...)`, clamps normalized power-bar coordinates, and falls back to defaults on `ConfigFile` parse errors.
