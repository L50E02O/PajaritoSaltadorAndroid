class_name PowerUpManager
extends RefCounted
## Gestor centralizado de superpoderes equivalente a PowerUpManager.kt.

signal power_state_changed

var invincibility: PowerUpData
var speed_x2: PowerUpData
var break_pipe: PowerUpData
var all_power_ups: Array[PowerUpData] = []


func _init() -> void:
	invincibility = PowerUpData.new(
		"Invencibilidad",
		GameConstants.INVINCIBILITY_DURATION_MS,
		GameConstants.POWER_COOLDOWN_MS
	)
	speed_x2 = PowerUpData.new(
		"Modo x1.75",
		GameConstants.SPEED_DURATION_MS,
		GameConstants.POWER_COOLDOWN_MS
	)
	break_pipe = PowerUpData.new(
		"Romper Tuberia",
		GameConstants.BREAK_PIPE_DURATION_MS,
		GameConstants.POWER_COOLDOWN_MS
	)
	all_power_ups = [invincibility, speed_x2, break_pipe]


func activate(power: PowerUpData) -> bool:
	if not power.is_ready():
		return false
	power.last_used_ms = Time.get_ticks_msec()
	if power.duration_ms > 0:
		power.is_active = true
		power.active_timer = float(power.duration_ms) / 1000.0
	else:
		power.is_active = false
		power.cooldown_timer = float(power.cooldown_ms) / 1000.0
	power_state_changed.emit()
	return true


func deactivate(power: PowerUpData) -> void:
	power.is_active = false
	power.active_timer = 0.0
	power.cooldown_timer = float(power.cooldown_ms) / 1000.0
	power_state_changed.emit()


func update(delta_time: float) -> void:
	if delta_time <= 0.0:
		return
	for power: PowerUpData in all_power_ups:
		if power.is_active:
			power.active_timer -= delta_time
			if power.active_timer <= 0.0:
				deactivate(power)
		elif power.cooldown_timer > 0.0:
			power.cooldown_timer = maxf(0.0, power.cooldown_timer - delta_time)


func reduce_all_cooldowns(percentage: float) -> void:
	var clamped_pct: float = maxf(0.0, percentage)
	var changed: bool = false
	for power: PowerUpData in all_power_ups:
		if power.cooldown_timer > 0.0:
			var reduction: float = (float(power.cooldown_ms) / 1000.0) * clamped_pct
			power.cooldown_timer = maxf(0.0, power.cooldown_timer - reduction)
			changed = true
	if changed:
		power_state_changed.emit()


func reset() -> void:
	for power: PowerUpData in all_power_ups:
		power.is_active = false
		power.active_timer = 0.0
		power.cooldown_timer = 0.0
		power.last_used_ms = 0
	power_state_changed.emit()
