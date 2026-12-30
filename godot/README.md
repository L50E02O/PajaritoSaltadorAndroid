# Pajarito Saltador — Godot 4 (Multiplataforma)

Implementación multiplataforma en **Godot Engine 4.x** (GDScript tipado) migrada fielmente desde la versión original de Android en Kotlin (`app/`).

## Requisitos

- **Godot Engine 4.3+** (Standard / GDScript, renderizador `GL Compatibility`).
  - Descarga oficial: https://godotengine.org/download/
- **Export Templates** correspondientes a la versión de Godot instalada (`Editor -> Manage Export Templates`).
- Para exportar a **Android**: JDK 17+, Android SDK (`minSdk 24`, `targetSdk 34`) y keystore de firma.
- Para exportar a **iOS**: macOS con Xcode instalado, cuenta de Apple Developer, certificados y provisioning profiles.

## Ejecución local

### Desde el editor de Godot 4
1. Abrir Godot 4 -> **Import** -> seleccionar `godot/project.godot`.
2. Pulsar **F5** (o botón Play) para ejecutar la escena principal (`res://scenes/main/main.tscn`).

### Desde línea de comandos
```powershell
godot --path godot
```

## Controles multiplataforma

Configurados en `project.godot` (`InputMap`) y gestionados en `GameManager`:

| Acción | Táctil / Ratón | Teclado | Gamepad |
|---|---|---|---|
| Saltar / Iniciar | Toque en pantalla / Clic izquierdo | `Espacio`, `W`, `Flecha Arriba` | Botón Sur (`A` / Cruz) |
| Pausa / Reanudar | Botón de pausa en HUD | `Esc`, `P` | `Start` |
| Invencibilidad (5s / CD 25s) | Botón escudo en barra | `1`, `Q` | Botón Oeste (`X` / Cuadrado) |
| Modo x1.75 (x1.50 real, 30s / CD 25s) | Botón velocidad en barra | `2`, `E` | Botón Norte (`Y` / Triángulo) |
| Romper Tubería (Instant / CD 25s) | Botón romper en barra | `3`, `R` | Botón Este (`B` / Círculo) |
| Mover barra de poderes | Arrastrar manija (3 líneas) | — | — |
| Ajustes y accesibilidad | Botón engranaje en HUD | — | — |

## Arquitectura del proyecto

```text
godot/
├── project.godot            # Viewport lógico 360x640, InputMap, GL Compatibility
├── default_bus_layout.tres  # Buses Master, Music y SFX
├── export_presets.cfg       # Presets: Android, Windows, Linux, Web, macOS, iOS
├── scenes/                  # Escenas modulares (main, game_world, bird, obstacles, ui)
├── scripts/
│   ├── core/                # GameConstants, PhysicsHelper, CollisionUtils, GameSimulation, GameManager
│   ├── player/              # PlayerController, BirdRenderer
│   ├── obstacles/           # PipeData, CollectibleData, PipeTumble, ObstacleManager, ObstaclesRenderer
│   ├── game/                # CollisionManager, ScoreManager, DifficultyManager, BackgroundRenderer
│   ├── powerups/            # PowerUpData, PowerUpManager
│   ├── audio/               # AudioManager (música en bucle + pool SFX)
│   ├── persistence/         # SaveManager (ConfigFile multiplataforma user://game_prefs.cfg)
│   └── ui/                  # PowerBarGeometry, CooldownArc, PowerBar, SettingsDialog, UIManager
├── resources/
│   ├── sprites/             # 7 iconos vectoriales SVG convertidos desde Android XML
│   └── audio/               # lofi_background.mp3 + 4 tonos SFX (.wav)
└── tests/                   # Suite automatizada headless (7 suites, 90+ casos)
```

## Pruebas automatizadas

La suite de pruebas en `godot/tests/` reproduce los casos de prueba JUnit del proyecto Android original más pruebas de puntuación, dificultad, colisiones, persistencia y casos límite sin dependencias externas:

```powershell
godot --headless --path godot -s res://tests/test_runner.gd
godot --headless --path godot -s res://tests/test_integration.gd
```

Salida esperada: código de salida `0` si todas las pruebas pasan.

## Guía de exportación por plataforma

Los presets base ya están definidos en `godot/export_presets.cfg` (excluyendo `tests/*`):

### Windows (x86_64)
```powershell
New-Item -ItemType Directory -Force godot/builds/windows | Out-Null
godot --headless --path godot --export-release "Windows Desktop" builds/windows/PajaritoSaltador.exe
```

### Linux (x86_64)
```bash
mkdir -p godot/builds/linux
godot --headless --path godot --export-release "Linux" builds/linux/PajaritoSaltador.x86_64
```

### Web (HTML5 / WebAssembly)
Preset configurado con `variant/thread_support=false` para compatibilidad sin requerir cabeceras COOP/COEP estrictas, y renderizador `GL Compatibility` (WebGL2):
```powershell
New-Item -ItemType Directory -Force godot/builds/web | Out-Null
godot --headless --path godot --export-release "Web" builds/web/index.html
```
Servir localmente `godot/builds/web/` con cualquier servidor HTTP estático (ej. `python -m http.server 8080 -d godot/builds/web`).

### Android (APK / AAB)
1. Configurar rutas de Android SDK y Debug/Release Keystore en `Editor -> Editor Settings -> Export -> Android`.
2. Exportar:
```powershell
New-Item -ItemType Directory -Force godot/builds/android | Out-Null
godot --headless --path godot --export-release "Android" builds/android/pajarito-saltador.apk
```

### macOS
- Exportable desde Godot 4 (`"macOS"` preset -> `.zip` / `.dmg`). Para distribución fuera de equipo local requiere firma con Apple Developer ID y notarización en macOS.

### iOS
- **Requisito obligatorio:** equipo con **macOS** y **Xcode** instalado, además de Apple Developer Program (certificados y provisioning profile).
- Desde Godot en macOS, exportar el preset `"iOS"` genera el proyecto Xcode listo para compilar, firmar y desplegar en simulador o dispositivo físico. **No existe compilación iOS validada en este entorno Windows.**
