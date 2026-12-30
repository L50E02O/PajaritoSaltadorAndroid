class_name UIManager
extends CanvasLayer
## Coordina pantallas (Inicio, Pausa, Game Over), HUD superior, barra de poderes y diálogo de ajustes.

signal start_requested
signal resume_requested
signal quit_to_menu_requested
signal restart_requested
signal pause_requested
signal settings_requested
signal invincibility_requested
signal speed_requested
signal break_pipe_requested
signal power_bar_moved(normalized_center: Vector2)
signal settings_confirmed(music_enabled: bool, sfx_enabled: bool)

const ICON_PAUSE: String = "res://resources/sprites/ic_pause.svg"
const ICON_SETTINGS: String = "res://resources/sprites/ic_settings_gear.svg"

var _root: Control
var _start_screen: Control
var _pause_screen: Control
var _game_over_screen: Control
var _power_bar: PowerBar
var _settings_dialog: SettingsDialog

var _score_label: Label
var _high_score_label: Label
var _final_score_label: Label
var _pause_button: Button
var _settings_button: Button


func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.name = "UIRoot"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_build_start_screen()
	_build_pause_screen()
	_build_game_over_screen()
	_build_power_bar()
	_build_hud()
	_build_settings_dialog()


func _build_overlay_panel(panel_name: String) -> VBoxContainer:
	var overlay := ColorRect.new()
	overlay.name = panel_name
	overlay.color = GameConstants.COLOR_OVERLAY_DARK
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	center.add_child(vbox)
	return vbox


func _build_start_screen() -> void:
	var vbox: VBoxContainer = _build_overlay_panel("StartScreen")
	_start_screen = vbox.get_parent().get_parent() as Control

	vbox.add_child(_make_title_label("Pajarito Saltador", 38))
	vbox.add_child(_make_info_label("Toca para saltar", 18, Color.WHITE))
	vbox.add_child(_make_info_label("Evita los tubos", 16, Color.WHITE))
	vbox.add_child(_make_info_label("Recoge items para reducir cooldowns", 14, Color("#80DEEA")))

	var btn: Button = _make_action_button("Comenzar", GameConstants.COLOR_BUTTON_GREEN)
	btn.pressed.connect(func() -> void: start_requested.emit())
	vbox.add_child(btn)


func _build_pause_screen() -> void:
	var vbox: VBoxContainer = _build_overlay_panel("PauseScreen")
	_pause_screen = vbox.get_parent().get_parent() as Control
	_pause_screen.visible = false

	vbox.add_child(_make_title_label("Pausa", 40))

	var resume_btn: Button = _make_action_button("Reanudar", GameConstants.COLOR_BUTTON_GREEN)
	resume_btn.pressed.connect(func() -> void: resume_requested.emit())
	vbox.add_child(resume_btn)

	var quit_btn: Button = _make_action_button("Salir al Menu", GameConstants.COLOR_BUTTON_SECONDARY)
	quit_btn.pressed.connect(func() -> void: quit_to_menu_requested.emit())
	vbox.add_child(quit_btn)


func _build_game_over_screen() -> void:
	var vbox: VBoxContainer = _build_overlay_panel("GameOverScreen")
	_game_over_screen = vbox.get_parent().get_parent() as Control
	_game_over_screen.visible = false

	vbox.add_child(_make_title_label("Game Over", 40))

	_final_score_label = _make_title_label("Puntuacion: 0", 28)
	vbox.add_child(_final_score_label)

	var restart_btn: Button = _make_action_button("Jugar de Nuevo", GameConstants.COLOR_BUTTON_GREEN)
	restart_btn.pressed.connect(func() -> void: restart_requested.emit())
	vbox.add_child(restart_btn)


func _build_power_bar() -> void:
	_power_bar = PowerBar.new()
	_power_bar.name = "PowerBar"
	_power_bar.invincibility_pressed.connect(func() -> void: invincibility_requested.emit())
	_power_bar.speed_pressed.connect(func() -> void: speed_requested.emit())
	_power_bar.break_pipe_pressed.connect(func() -> void: break_pipe_requested.emit())
	_power_bar.position_committed.connect(func(c: Vector2) -> void: power_bar_moved.emit(c))
	_root.add_child(_power_bar)


func _build_hud() -> void:
	var hud_top := HBoxContainer.new()
	hud_top.name = "HudTop"
	hud_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hud_top.offset_left = 12.0
	hud_top.offset_top = 12.0
	hud_top.offset_right = -12.0
	hud_top.offset_bottom = 64.0
	hud_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hud_top)

	var spacer_left := Control.new()
	spacer_left.custom_minimum_size = Vector2(96.0, 48.0)
	spacer_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_top.add_child(spacer_left)

	_score_label = Label.new()
	_score_label.text = "0"
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_score_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_score_label.add_theme_font_size_override("font_size", 36)
	_score_label.add_theme_color_override("font_color", Color.WHITE)
	_score_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	_score_label.add_theme_constant_override("shadow_offset_x", 2)
	_score_label.add_theme_constant_override("shadow_offset_y", 2)
	_score_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_top.add_child(_score_label)

	var right_box := HBoxContainer.new()
	right_box.custom_minimum_size = Vector2(96.0, 48.0)
	right_box.alignment = BoxContainer.ALIGNMENT_END
	right_box.add_theme_constant_override("separation", 4)
	right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_top.add_child(right_box)

	_pause_button = _make_icon_button(ICON_PAUSE, "Pausa [Esc/P]")
	_pause_button.visible = false
	_pause_button.pressed.connect(func() -> void: pause_requested.emit())
	right_box.add_child(_pause_button)

	_settings_button = _make_icon_button(ICON_SETTINGS, "Ajustes y accesibilidad")
	_settings_button.pressed.connect(func() -> void: settings_requested.emit())
	right_box.add_child(_settings_button)

	_high_score_label = Label.new()
	_high_score_label.text = "Record: 0"
	_high_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_high_score_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_high_score_label.offset_left = -180.0
	_high_score_label.offset_top = 60.0
	_high_score_label.offset_right = -16.0
	_high_score_label.offset_bottom = 88.0
	_high_score_label.add_theme_font_size_override("font_size", 16)
	_high_score_label.add_theme_color_override("font_color", Color.WHITE)
	_high_score_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	_high_score_label.add_theme_constant_override("shadow_offset_x", 1)
	_high_score_label.add_theme_constant_override("shadow_offset_y", 1)
	_high_score_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_high_score_label)


func _build_settings_dialog() -> void:
	_settings_dialog = SettingsDialog.new()
	_settings_dialog.name = "SettingsDialog"
	_settings_dialog.settings_confirmed.connect(
		func(m: bool, s: bool) -> void: settings_confirmed.emit(m, s)
	)
	_root.add_child(_settings_dialog)


func _make_title_label(text: String, font_size: int) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_shadow_color", Color.BLACK)
	lbl.add_theme_constant_override("shadow_offset_x", 2)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	return lbl


func _make_info_label(text: String, font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	return lbl


func _make_action_button(text: String, bg_color: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(210.0, 50.0)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 20)
	btn.add_theme_color_override("font_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = bg_color.lightened(0.1)
	btn.add_theme_stylebox_override("hover", hover)
	var pressed := style.duplicate() as StyleBoxFlat
	pressed.bg_color = bg_color.darkened(0.15)
	btn.add_theme_stylebox_override("pressed", pressed)
	return btn


func _make_icon_button(icon_path: String, tooltip: String) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(48.0, 48.0)
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.tooltip_text = tooltip
	btn.icon = load(icon_path) as Texture2D
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.expand_icon = true
	return btn


func update_score(score: int) -> void:
	_score_label.text = str(score)


func update_high_score(high_score: int) -> void:
	_high_score_label.text = "Record: %d" % high_score


func set_power_bar_position(center: Vector2) -> void:
	_power_bar.set_normalized_center(center)


func sync_power_ups(manager: PowerUpManager, is_playing: bool) -> void:
	_power_bar.sync_power_ups(manager, is_playing)


func open_settings(music_enabled: bool, sfx_enabled: bool) -> void:
	_settings_dialog.open_dialog(music_enabled, sfx_enabled)


func is_settings_open() -> bool:
	return _settings_dialog != null and _settings_dialog.visible


func sync_for_state(state: GameSimulation.GameState, final_score: int, manager: PowerUpManager) -> void:
	_start_screen.visible = (state == GameSimulation.GameState.START)
	_pause_screen.visible = (state == GameSimulation.GameState.PAUSED)
	_game_over_screen.visible = (state == GameSimulation.GameState.GAME_OVER)
	_pause_button.visible = (state == GameSimulation.GameState.PLAYING)
	_power_bar.visible = (
		state == GameSimulation.GameState.START
		or state == GameSimulation.GameState.PLAYING
	)
	if state == GameSimulation.GameState.GAME_OVER:
		_final_score_label.text = "Puntuacion: %d" % final_score
	_power_bar.sync_power_ups(manager, state == GameSimulation.GameState.PLAYING)
