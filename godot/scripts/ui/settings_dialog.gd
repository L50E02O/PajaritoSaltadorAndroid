class_name SettingsDialog
extends Control
## Diálogo de Ajustes y accesibilidad con tema claro fijo (equivalente a dialog_settings.xml).

signal settings_confirmed(music_enabled: bool, sfx_enabled: bool)
signal dialog_closed

const COLOR_TEXT_PRIMARY: Color = Color(0.0, 0.0, 0.0, 0.87)
const COLOR_TEXT_SECONDARY: Color = Color(0.0, 0.0, 0.0, 0.60)

var _music_toggle: CheckButton
var _sfx_toggle: CheckButton


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()


func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.55)
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(310.0, 0.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#F5F5F5")
	style.set_corner_radius_all(12)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.custom_minimum_size = Vector2(274.0, 0.0)
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := _make_label("Ajustes y accesibilidad", 20, COLOR_TEXT_PRIMARY, true)
	vbox.add_child(title)

	vbox.add_child(_make_section("Sonido"))

	_music_toggle = _make_toggle("Musica de fondo")
	vbox.add_child(_music_toggle)

	var music_hint := _make_label(
		"Desactiva para silenciar la musica durante el juego.",
		12,
		COLOR_TEXT_SECONDARY,
		false
	)
	music_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(music_hint)

	_sfx_toggle = _make_toggle("Efectos de sonido")
	vbox.add_child(_sfx_toggle)

	vbox.add_child(_make_section("Pantalla y controles"))

	var drag_title := _make_label("Mover la barra de poderes", 14, COLOR_TEXT_PRIMARY, true)
	vbox.add_child(drag_title)

	var drag_detail := _make_label(
		"Arrastra las tres barras al lado de los poderes para ubicar la barra donde te sea mas comodo. En escritorio: Espacio/W/Arriba para saltar, 1/2/3 o Q/E/R para poderes, Esc/P para pausa.",
		12,
		COLOR_TEXT_SECONDARY,
		false
	)
	drag_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(drag_detail)

	vbox.add_child(_make_section("Informacion"))

	var version_label := _make_label(
		"Version: %s (codigo %d) - Godot 4" % [GameConstants.APP_VERSION_NAME, GameConstants.APP_VERSION_CODE],
		12,
		COLOR_TEXT_SECONDARY,
		false
	)
	vbox.add_child(version_label)

	var ok_btn := Button.new()
	ok_btn.text = "Aceptar"
	ok_btn.custom_minimum_size = Vector2(120.0, 44.0)
	ok_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = GameConstants.COLOR_BUTTON_GREEN
	btn_style.set_corner_radius_all(8)
	ok_btn.add_theme_stylebox_override("normal", btn_style)
	ok_btn.add_theme_color_override("font_color", Color.WHITE)
	ok_btn.pressed.connect(_on_ok_pressed)
	vbox.add_child(ok_btn)


func _make_toggle(text: String) -> CheckButton:
	var btn := CheckButton.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_color_override("font_color", COLOR_TEXT_PRIMARY)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT_PRIMARY)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXT_PRIMARY)
	btn.add_theme_color_override("font_hover_pressed_color", COLOR_TEXT_PRIMARY)
	btn.add_theme_color_override("font_focus_color", COLOR_TEXT_PRIMARY)
	return btn


func _make_section(text: String) -> Label:
	var lbl := _make_label(text, 14, Color("#2E7D32"), true)
	return lbl


func _make_label(text: String, font_size: int, color: Color, _bold: bool) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	return lbl


func open_dialog(music_enabled: bool, sfx_enabled: bool) -> void:
	_music_toggle.button_pressed = music_enabled
	_sfx_toggle.button_pressed = sfx_enabled
	visible = true


func _on_ok_pressed() -> void:
	visible = false
	settings_confirmed.emit(_music_toggle.button_pressed, _sfx_toggle.button_pressed)
	dialog_closed.emit()
