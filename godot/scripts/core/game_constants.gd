class_name GameConstants
extends RefCounted
## Constantes globales del juego migradas fielmente desde PajaritoSaltadorAndroid.

const VIEWPORT_WIDTH: float = 360.0
const VIEWPORT_HEIGHT: float = 640.0

const MAX_DELTA_TIME: float = 0.05
const TOUCH_COOLDOWN_MS: int = 80

# Física base (proporcional a VIEWPORT_HEIGHT = 640.0)
const GRAVITY_FACTOR: float = 1.67
const JUMP_FORCE_FACTOR: float = 0.42
const MAX_VELOCITY_FACTOR: float = 0.67

# Pájaro (proporcional a VIEWPORT_WIDTH = 360.0)
const BIRD_START_X_FACTOR: float = 0.2
const BIRD_WIDTH_FACTOR: float = 0.1
const BIRD_HEIGHT_FACTOR: float = 0.075
const BIRD_HITBOX_MARGIN_X: float = 4.0
const BIRD_HITBOX_MARGIN_Y: float = 4.0

# Tuberías
const PIPE_WIDTH_FACTOR: float = 0.15
const PIPE_GAP_FACTOR: float = 0.25
const PIPE_SPEED_FACTOR: float = 0.375
const PIPE_MIN_GAP_Y_FACTOR: float = 0.15
const PIPE_SPAWN_INTERVAL_BASE: float = 1.5
const PIPE_SPAWN_INTERVAL_MIN: float = 0.8
const PIPE_CLEANUP_X: float = -50.0

# Coleccionables
const COLLECTIBLE_SPAWN_CHANCE: float = 0.35
const COLLECTIBLE_RADIUS_FACTOR: float = 0.03
const COLLECTIBLE_COOLDOWN_REDUCTION: float = 0.15

# Dificultad
const DIFFICULTY_SCORE_STEP: int = 25
const DIFFICULTY_GRAVITY_STEP: float = 0.1
const DIFFICULTY_SPEED_STEP: float = 0.15
const DIFFICULTY_SPAWN_STEP: float = 0.1

# Superpoderes
const SPEED_POWER_MULTIPLIER: float = 1.50
const INVINCIBILITY_DURATION_MS: int = 5000
const SPEED_DURATION_MS: int = 30000
const BREAK_PIPE_DURATION_MS: int = 0
const POWER_COOLDOWN_MS: int = 25000

# Animación de tubería rota (tumble)
const TUMBLE_GRAVITY_FACTOR: float = 2.4
const TUMBLE_MAX_AGE: float = 1.4
const TUMBLE_TOP_VX_EXTRA_FACTOR: float = 0.14
const TUMBLE_TOP_VY_FACTOR: float = -0.28
const TUMBLE_TOP_ROT_VEL_DEG: float = 520.0
const TUMBLE_BOTTOM_VX_EXTRA_FACTOR: float = 0.11
const TUMBLE_BOTTOM_VY_FACTOR: float = 0.18
const TUMBLE_BOTTOM_ROT_VEL_DEG: float = -460.0

# Colores (identidad visual original)
const COLOR_SKY_TOP: Color = Color("#87CEEB")
const COLOR_SKY_BOTTOM: Color = Color("#E0F7FA")
const COLOR_CLOUD: Color = Color(1.0, 1.0, 1.0, 120.0 / 255.0)
const COLOR_GROUND_GRASS: Color = Color("#66BB6A")
const COLOR_GROUND_DIRT: Color = Color("#8D6E63")

const COLOR_PIPE_DARK: Color = Color("#225101")
const COLOR_PIPE_LIGHT: Color = Color("#53D501")
const COLOR_PIPE_MID: Color = Color("#328A02")
const COLOR_PIPE_BORDER: Color = Color("#000000")

const COLOR_BIRD_BODY: Color = Color("#FFD700")
const COLOR_BIRD_BODY_DYING: Color = Color("#CCAA00")
const COLOR_BIRD_BEAK: Color = Color("#FF8C00")
const COLOR_BIRD_BEAK_DYING: Color = Color("#CC6600")
const COLOR_BIRD_WING: Color = Color("#FF8C00")
const COLOR_BIRD_WING_DYING: Color = Color("#CC8800")

const COLOR_SHIELD: Color = Color("#FFD700")
const COLOR_SPEED_GLOW: Color = Color(1.0, 120.0 / 255.0, 40.0 / 255.0, 45.0 / 255.0)
const COLOR_DEATH_FLASH: Color = Color(1.0, 0.0, 0.0, 76.0 / 255.0)

const COLOR_COLLECTIBLE_CYAN: Color = Color("#00E5FF")
const COLOR_COLLECTIBLE_PURPLE: Color = Color("#AA00FF")
const COLOR_COLLECTIBLE_GLOW: Color = Color(0.0, 229.0 / 255.0, 1.0, 80.0 / 255.0)

const COLOR_OVERLAY_DARK: Color = Color(0.0, 0.0, 0.0, 0.70)
const COLOR_BUTTON_GREEN: Color = Color("#4CAF50")
const COLOR_BUTTON_SECONDARY: Color = Color("#78909C")
const COLOR_ARC_TRACK: Color = Color(1.0, 1.0, 1.0, 60.0 / 255.0)
const COLOR_ARC_ACTIVE: Color = Color("#FFD700")
const COLOR_ARC_COOLDOWN: Color = Color("#B0BEC5")

const APP_VERSION_NAME: String = "1.1.1"
const APP_VERSION_CODE: int = 2
