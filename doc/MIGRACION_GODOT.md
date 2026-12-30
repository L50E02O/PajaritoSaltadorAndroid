# Documentación de Migración a Godot 4 — Pajarito Saltador

## 1. Matriz de Trazabilidad Completa

| Funcionalidad original | Implementación Kotlin (`app/`) | Equivalente Godot 4 (`godot/`) | Estado |
|---|---|---|---|
| Viewport virtual 360×640 y escalado aspect-fill | `GameView.kt` (`360x640`, `max(scaleX, scaleY)`) | `project.godot` + `GameManager._fit_world_to_viewport()` | Migrado |
| Movimiento del personaje y física | `GameLogic.updateBird()`, `Physics.kt` (`g=1068.8`, `jump=268.8`, `maxV=428.8`) | `PhysicsHelper`, `PlayerController`, `GameConstants` | Migrado |
| Rotación y animación de alas/muerte | `GameView.drawBird()`, `birdWingPhase`, `birdRotation` | `PlayerController` (lerp independiente de FPS) + `BirdRenderer` | Migrado |
| Obstáculos (tuberías retro + pares) | `GameLogic.spawnPipe()`, `updatePipes()`, `RetroPipeDrawer.kt` | `ObstacleManager` (con pooling) + `ObstaclesRenderer` | Migrado |
| Animación de tubería rota (tumble) | `PipeTumblePair`, `GameLogic.updatePipeTumbleAnimations()` | `PipeTumble`, `ObstacleManager.destroy_pair()`, `ObstaclesRenderer` | Migrado |
| Colisiones AABB y círculo-rectángulo | `CollisionUtils.kt` (margen 4u, `<`/`>` estricto, `<=` círculo) | `CollisionUtils` + `CollisionManager` | Migrado |
| Coleccionables (orbe CDR -15%) | `Collectible` (35% prob., `r=10.8`, `-3.75s` a cooldowns) | `CollectibleData`, `ObstacleManager`, `ObstaclesRenderer` | Migrado |
| Superpoderes (3 poderes) | `PowerUpManager.kt` (`Invencibilidad` 5s/25s, `Modo x1.75` 30s/25s `x1.50`, `Romper Tubería` 0s/25s) | `PowerUpData`, `PowerUpManager`, `GameSimulation` | Migrado |
| Cooldowns y arcos visuales | `CooldownArcView.kt` | `CooldownArc` (`scripts/ui/cooldown_arc.gd`) | Migrado |
| Barra de poderes arrastrable | `MainActivity.setupPowerBarDrag()`, `PowerBarGeometry.kt` | `PowerBarGeometry` + `PowerBar` (táctil y ratón) | Migrado |
| Puntuación y récord | `GameLogic.updatePipes()`, `GameViewModel.kt` | `ScoreManager` + `SaveManager` | Migrado |
| Progresión de dificultad | `GameLogic.increaseDifficulty()` (cada 25 pts) | `DifficultyManager` (con corrección de reset de `pipe_spawn_interval`) | Migrado |
| Estados del juego | `GameState { START, PLAYING, PAUSED, GAME_OVER }` | `GameSimulation.GameState` | Migrado |
| Fondo (cielo degradado, 7 nubes paralaje, suelo) | `GameView.drawBackground()` | `BackgroundRenderer` | Migrado |
| Música de fondo | `MusicService.kt` (`lofi_background.mp3`, loop, vol 0.4) | `AudioManager` (`AudioStreamPlayer`, bus `Music`) | Migrado |
| Efectos de sonido (4 tonos) | `SoundEffectsPlayer.kt` (`ToneGenerator` Android) | `AudioManager` (`sfx_score/collectible/power/break.wav`, bus `SFX`) | Migrado |
| Persistencia multiplataforma | `SharedPreferences("game_prefs")` | `SaveManager` (`ConfigFile` en `user://game_prefs.cfg`) | Migrado |
| Pantallas UI y Ajustes | `activity_main.xml`, `dialog_settings.xml`, `strings.xml` | `UIManager`, `PowerBar`, `SettingsDialog` | Migrado |
| Iconos vectoriales | 7 VectorDrawable XML en `res/drawable/` | 7 `.svg` en `godot/resources/sprites/` + `godot/icon.svg` | Migrado |
| Controles multiplataforma | `GameView.onTouchEvent` (debounce 80ms) | `InputMap` (Táctil, Ratón, Teclado, Gamepad) + debounce 80ms | Migrado |
| Ciclo de vida / pérdida de foco | `MainActivity.onPause()` / `onResume()` | `GameManager._notification()` | Migrado |
| Pruebas automatizadas | 91 pruebas JUnit en `app/src/test/` | 7 suites GDScript headless (`test_runner.gd`: **91/91 PASS**) + prueba de integración (`test_integration.gd`: **PASS**) ejecutadas en Godot 4.8-stable | Validado |

## 2. Registro de Decisiones Técnicas

1. **Separación pura de lógica (`RefCounted`) vs. nodos Godot:** `GameSimulation`, `PlayerController`, `ObstacleManager`, `CollisionManager`, `PowerUpManager`, `ScoreManager`, `DifficultyManager`, `PowerBarGeometry` y `SaveManager` son independientes de escena y de sistema operativo.
2. **Física independiente de la tasa de refresco:** `delta` acotado a `[0.0, 0.05]`; la interpolación de rotación del pájaro usa `1.0 - pow(0.9, delta * 60.0)` para comportarse igual a 60Hz, 90Hz, 120Hz o 144Hz.
3. **Corrección de bug de Android:** En `GameLogic.kt`, `startGame()` no restablecía `pipeSpawnInterval` a `1.5f` tras alcanzar puntuación ≥ 25. En `DifficultyManager.reset()` se restablece correctamente a `1.5`.
4. **Fidelidad en `Modo x1.75`:** Se conserva el multiplicador real del código original (`1.50`) y la aplicación de `effective_delta` a tuberías, coleccionables, fondo y temporizadores de poderes.
5. **Reemplazo multiplataforma de `ToneGenerator`:** Como `android.media.ToneGenerator` es exclusivo de Android, se generaron 4 archivos `.wav` ligeros equivalentes (`sfx_score.wav`, `sfx_collectible.wav`, `sfx_power.wav`, `sfx_break.wav`) reproducidos por un pool de `AudioStreamPlayer`.
6. **Renderizador `GL Compatibility`:** Seleccionado para garantizar soporte en WebGL2 (HTML5/WASM), Android gama baja/media y escritorio sin requisitos de Vulkan.
7. **Object Pooling:** `ObstacleManager` reutiliza instancias de `PipeData` y `CollectibleData` para minimizar presión en memoria durante partidas largas.

## 3. Resultados de Validación, Exportaciones y Limitaciones

### Pruebas automatizadas ejecutadas en Godot 4.8-stable
- **`test_runner.gd`**: **91 pasadas, 0 fallidas** (`TestCollisionUtils` 14, `TestPhysics` 12, `TestPowerUpData` 11, `TestPowerUpManager` 23, `TestGameLogic` 23, `TestPowerBarGeometry` 4, `TestPersistenceAndLifecycle` 4).
- **`test_integration.gd`**: **PASS** (carga de `main.tscn`, flujo `START -> PLAYING -> PAUSED -> PLAYING -> Settings -> GAME_OVER -> Restart -> START`, activación de los 3 poderes desde UI).

### Estado real de exportaciones (Godot 4.8-stable)
| Plataforma | Exportación | Validación real | Notas |
|---|---|---|---|
| **Windows (x86_64)** | Exitosa (`godot/builds/windows/PajaritoSaltador.exe`, ~105 MB) | **Validada** (ejecución smoke exit 0) | PCK embebido, autocontenido |
| **Linux (x86_64)** | Exitosa (`godot/builds/linux/PajaritoSaltador.x86_64`, ~76.7 MB) | Exportación verificada (sin runtime Linux local) | PCK embebido, autocontenido |
| **Web (HTML5/WASM)** | Exitosa (`godot/builds/web/index.html`, PCK 925 KB, WASM 32 MB) | **Validada con Playwright MCP** (WebGL2, 0 errores/warnings en consola, inicio, salto, Game Over, persistencia de récord, resoluciones 450×800 y 1280×720) | Single-threaded (`GL Compatibility`) |
| **Android (APK)** | Pendiente configuración local en Editor Settings | Pendiente | Godot reportó 3 ajustes pendientes en el editor: Debug Keystore, Java SDK (JDK 17) y Android SDK `cmdline-tools/latest` |
| **macOS / iOS** | Presets creados en `export_presets.cfg` | No compilados | Requieren macOS + Xcode + certificados de Apple |

### Correcciones aplicadas tras validación visual en Playwright
- Convertidos 14 colores hex de formato ARGB (Android) a RGBA (Godot) en `power_bar.gd` y `settings_dialog.gd` (corrigiendo contraste del diálogo de ajustes y borde/fondo de los botones de poderes).
- Corregido el orden de `add_child()` + `set_anchors_and_offsets_preset(PRESET_FULL_RECT)` en `ui_manager.gd`, `power_bar.gd` y `settings_dialog.gd` para anclar correctamente la barra de poderes abajo (`y = 0.90`) y centrar diálogos en cualquier resolución.
- Añadido `godot/builds/.gdignore` para evitar re-importación de artefactos exportados.

### Proyecto Android original
- Conservado íntegramente sin modificaciones en `app/` y `releases/` (ejecutar `./gradlew.bat test` requiere JDK 17–21; el equipo tiene JDK 25 por defecto).
