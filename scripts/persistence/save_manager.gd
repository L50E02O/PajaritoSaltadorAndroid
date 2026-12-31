class_name SaveManager
extends RefCounted
## Persistencia multiplataforma mediante ConfigFile (equivalente a GameViewModel + SharedPreferences).

const DEFAULT_SAVE_PATH: String = "user://game_prefs.cfg"
const SECTION_GAME: String = "game"
const SECTION_AUDIO: String = "audio"
const SECTION_UI: String = "ui"

var save_path: String
var high_score: int = 0
var music_enabled: bool = true
var sfx_enabled: bool = true
var power_bar_center: Vector2 = Vector2(
	PowerBarGeometry.DEFAULT_X,
	PowerBarGeometry.DEFAULT_Y
)


func _init(p_save_path: String = DEFAULT_SAVE_PATH) -> void:
	save_path = p_save_path
	load_data()


func load_data() -> void:
	_reset_to_defaults()
	var cfg := ConfigFile.new()
	var err: Error = cfg.load(save_path)
	if err != OK:
		return

	high_score = maxi(0, int(cfg.get_value(SECTION_GAME, "high_score", 0)))
	music_enabled = bool(cfg.get_value(SECTION_AUDIO, "music_enabled", true))
	sfx_enabled = bool(cfg.get_value(SECTION_AUDIO, "sfx_enabled", true))

	if cfg.has_section_key(SECTION_UI, "power_bar_center_x"):
		var cx: float = float(cfg.get_value(SECTION_UI, "power_bar_center_x", PowerBarGeometry.DEFAULT_X))
		var cy: float = float(cfg.get_value(SECTION_UI, "power_bar_center_y", PowerBarGeometry.DEFAULT_Y))
		power_bar_center = PowerBarGeometry.clamp_center(cx, cy)
	elif cfg.has_section_key(SECTION_UI, "power_bar_position"):
		var legacy_pos: String = str(cfg.get_value(SECTION_UI, "power_bar_position", "BOTTOM"))
		power_bar_center = PowerBarGeometry.center_from_legacy_position(legacy_pos)
		cfg.erase_section_key(SECTION_UI, "power_bar_position")
		save_data()


func save_data() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION_GAME, "high_score", high_score)
	cfg.set_value(SECTION_AUDIO, "music_enabled", music_enabled)
	cfg.set_value(SECTION_AUDIO, "sfx_enabled", sfx_enabled)
	cfg.set_value(SECTION_UI, "power_bar_center_x", power_bar_center.x)
	cfg.set_value(SECTION_UI, "power_bar_center_y", power_bar_center.y)
	return cfg.save(save_path)


func update_high_score(new_score: int) -> bool:
	if new_score > high_score:
		high_score = new_score
		save_data()
		return true
	return false


func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	save_data()


func set_sfx_enabled(enabled: bool) -> void:
	sfx_enabled = enabled
	save_data()


func set_power_bar_center(cx: float, cy: float) -> void:
	power_bar_center = PowerBarGeometry.clamp_center(cx, cy)
	save_data()


func _reset_to_defaults() -> void:
	high_score = 0
	music_enabled = true
	sfx_enabled = true
	power_bar_center = Vector2(PowerBarGeometry.DEFAULT_X, PowerBarGeometry.DEFAULT_Y)
