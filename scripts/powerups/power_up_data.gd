class_name PowerUpData
extends RefCounted
## Modelo de datos de un superpoder equivalente a data class PowerUp en Physics.kt.

var name: String
var duration_ms: int
var cooldown_ms: int
var is_active: bool = false
var active_timer: float = 0.0
var cooldown_timer: float = 0.0
var last_used_ms: int = 0


func _init(
	p_name: String = "",
	p_duration_ms: int = 0,
	p_cooldown_ms: int = GameConstants.POWER_COOLDOWN_MS
) -> void:
	name = p_name
	duration_ms = p_duration_ms
	cooldown_ms = p_cooldown_ms


func is_ready() -> bool:
	return not is_active and cooldown_timer <= 0.0


func is_on_cooldown() -> bool:
	return cooldown_timer > 0.0 and not is_active


func cooldown_fraction() -> float:
	if cooldown_ms <= 0:
		return 0.0
	var total_sec: float = float(cooldown_ms) / 1000.0
	return clampf(cooldown_timer / total_sec, 0.0, 1.0)


func active_fraction() -> float:
	if duration_ms <= 0:
		return 0.0
	var total_sec: float = float(duration_ms) / 1000.0
	return clampf(active_timer / total_sec, 0.0, 1.0)
