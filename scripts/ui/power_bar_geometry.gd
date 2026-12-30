class_name PowerBarGeometry
extends RefCounted
## Geometría normalizada [0..1] para la barra de poderes arrastrable (equivalente a PowerBarGeometry.kt).

const MIN_X: float = 0.08
const MAX_X: float = 0.92
const MIN_Y: float = 0.10
const MAX_Y: float = 0.92

const DEFAULT_X: float = 0.50
const DEFAULT_Y: float = 0.90


static func clamp_center(x: float, y: float) -> Vector2:
	return Vector2(
		clampf(x, MIN_X, MAX_X),
		clampf(y, MIN_Y, MAX_Y)
	)


static func center_from_legacy_position(position_name: String) -> Vector2:
	match position_name:
		"LEFT":
			return clamp_center(0.12, 0.50)
		"RIGHT":
			return clamp_center(0.88, 0.50)
		_:
			return clamp_center(DEFAULT_X, DEFAULT_Y)
