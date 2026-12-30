class_name PowerBar
extends Control
## Barra de superpoderes arrastrable equivalente a powerBarRoot + setupPowerBarDrag() en MainActivity.kt.

signal invincibility_pressed
signal speed_pressed
signal break_pipe_pressed
signal position_committed(normalized_center: Vector2)

const ICON_DRAG: String = "res://resources/sprites/ic_drag_handle.svg"
const ICON_SHIELD: String = "res://resources/sprites/ic_shield.svg"
const ICON_SPEED: String = "res://resources/sprites/ic_speed.svg"
const ICON_BREAK: String = "res://resources/sprites/ic_break.svg"

var _bar_container: HBoxContainer
var _drag_handle: TextureRect
var _slots: Array[Dictionary] = []
var _is_dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _normalized_center: Vector2 = Vector2(PowerBarGeometry.DEFAULT_X, PowerBarGeometry.DEFAULT_Y)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	resized.connect(_apply_normalized_position)
	get_viewport().size_changed.connect(_apply_normalized_position)
	call_deferred("_apply_normalized_position")


func _build_ui() -> void:
	_bar_container = HBoxContainer.new()
	_bar_container.name = "PowerUpContainer"
	_bar_container.add_theme_constant_override("separation", 6)
	_bar_container.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_bar_container)

	# Manija de arrastre (3 barras horizontales)
	var handle_panel := Control.new()
	handle_panel.custom_minimum_size = Vector2(36.0, 56.0)
	handle_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	handle_panel.tooltip_text = "Arrastra para mover la barra de poderes"
	handle_panel.gui_input.connect(_on_drag_handle_input)
	_bar_container.add_child(handle_panel)

	_drag_handle = TextureRect.new()
	_drag_handle.texture = load(ICON_DRAG) as Texture2D
	_drag_handle.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_drag_handle.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_drag_handle.set_anchors_preset(Control.PRESET_FULL_RECT)
	_drag_handle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	handle_panel.add_child(_drag_handle)

	# Tres slots de poderes (Invencibilidad, Velocidad, Romper Tubería)
	_slots.clear()
	_slots.append(_create_power_slot(ICON_SHIELD, "Invencibilidad [1/Q]", func() -> void: invincibility_pressed.emit()))
	_slots.append(_create_power_slot(ICON_SPEED, "Modo x1.75 [2/E]", func() -> void: speed_pressed.emit()))
	_slots.append(_create_power_slot(ICON_BREAK, "Romper Tuberia [3/R]", func() -> void: break_pipe_pressed.emit()))


func _create_power_slot(icon_path: String, tooltip: String, callback: Callable) -> Dictionary:
	var slot := Control.new()
	slot.custom_minimum_size = Vector2(64.0, 64.0)
	slot.mouse_filter = Control.MOUSE_FILTER_PASS
	_bar_container.add_child(slot)

	var arc := CooldownArc.new()
	arc.set_anchors_preset(Control.PRESET_FULL_RECT)
	arc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(arc)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(50.0, 50.0)
	btn.position = Vector2(7.0, 7.0)
	btn.size = Vector2(50.0, 50.0)
	btn.tooltip_text = tooltip
	btn.focus_mode = Control.FOCUS_NONE
	btn.icon = load(icon_path) as Texture2D
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.expand_icon = true

	var style_normal := StyleBoxFlat.new()
	style_normal.bg_color = Color(0.216, 0.278, 0.310, 0.80)
	style_normal.border_color = Color(1.0, 1.0, 1.0, 0.50)
	style_normal.set_border_width_all(2)
	style_normal.set_corner_radius_all(25)
	style_normal.set_content_margin_all(8)

	var style_hover := style_normal.duplicate() as StyleBoxFlat
	style_hover.bg_color = Color(0.271, 0.353, 0.392, 0.90)

	var style_pressed := style_normal.duplicate() as StyleBoxFlat
	style_pressed.bg_color = Color(0.149, 0.196, 0.220, 1.0)

	btn.add_theme_stylebox_override("normal", style_normal)
	btn.add_theme_stylebox_override("hover", style_hover)
	btn.add_theme_stylebox_override("pressed", style_pressed)
	btn.add_theme_stylebox_override("disabled", style_normal)
	btn.pressed.connect(callback)
	slot.add_child(btn)

	var cd_label := Label.new()
	cd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cd_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	cd_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	cd_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cd_label.add_theme_font_size_override("font_size", 11)
	cd_label.add_theme_color_override("font_color", Color.WHITE)
	cd_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	cd_label.add_theme_constant_override("shadow_offset_x", 1)
	cd_label.add_theme_constant_override("shadow_offset_y", 1)
	cd_label.visible = false
	slot.add_child(cd_label)

	return {
		"slot": slot,
		"arc": arc,
		"button": btn,
		"label": cd_label,
	}


func set_normalized_center(center: Vector2) -> void:
	_normalized_center = PowerBarGeometry.clamp_center(center.x, center.y)
	_apply_normalized_position()


func _apply_normalized_position() -> void:
	if _bar_container == null:
		return
	var area_size: Vector2 = size
	if area_size.x <= 0.0 or area_size.y <= 0.0:
		area_size = get_viewport_rect().size
	if area_size.x <= 0.0 or area_size.y <= 0.0:
		return
	var bar_size: Vector2 = _bar_container.get_combined_minimum_size()
	_bar_container.size = bar_size
	var target_x: float = _normalized_center.x * area_size.x - bar_size.x * 0.5
	var target_y: float = _normalized_center.y * area_size.y - bar_size.y * 0.5
	_bar_container.position = Vector2(
		clampf(target_x, 0.0, maxf(0.0, area_size.x - bar_size.x)),
		clampf(target_y, 0.0, maxf(0.0, area_size.y - bar_size.y))
	)


func _on_drag_handle_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_is_dragging = true
				_drag_offset = get_local_mouse_position() - _bar_container.position
				accept_event()
			elif _is_dragging:
				_finish_drag()
				accept_event()
	elif event is InputEventMouseMotion and _is_dragging:
		_move_bar_to(get_local_mouse_position() - _drag_offset)
		accept_event()
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_is_dragging = true
			_drag_offset = st.position - _bar_container.position
			accept_event()
		elif _is_dragging:
			_finish_drag()
			accept_event()
	elif event is InputEventScreenDrag and _is_dragging:
		var sd := event as InputEventScreenDrag
		_move_bar_to(sd.position - _drag_offset)
		accept_event()


func _move_bar_to(pos: Vector2) -> void:
	var bar_size: Vector2 = _bar_container.size
	_bar_container.position = Vector2(
		clampf(pos.x, 0.0, maxf(0.0, size.x - bar_size.x)),
		clampf(pos.y, 0.0, maxf(0.0, size.y - bar_size.y))
	)


func _finish_drag() -> void:
	_is_dragging = false
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var center_px: Vector2 = _bar_container.position + _bar_container.size * 0.5
	_normalized_center = PowerBarGeometry.clamp_center(center_px.x / size.x, center_px.y / size.y)
	_apply_normalized_position()
	position_committed.emit(_normalized_center)


func sync_power_ups(manager: PowerUpManager, is_playing: bool) -> void:
	if _slots.size() < 3 or manager == null:
		return
	var powers: Array[PowerUpData] = [
		manager.invincibility,
		manager.speed_x2,
		manager.break_pipe,
	]
	for i: int in range(3):
		var slot_data: Dictionary = _slots[i]
		var power: PowerUpData = powers[i]
		var arc: CooldownArc = slot_data["arc"]
		var btn: Button = slot_data["button"]
		var cd_label: Label = slot_data["label"]

		if not is_playing:
			arc.set_progress(0.0, false)
			btn.disabled = true
			btn.modulate = Color(1.0, 1.0, 1.0, 0.45)
			cd_label.visible = false
		elif power.is_active:
			arc.set_progress(power.active_fraction(), true)
			btn.disabled = true
			btn.modulate = Color.WHITE
			cd_label.visible = false
		elif power.is_on_cooldown():
			arc.set_progress(power.cooldown_fraction(), false)
			btn.disabled = true
			btn.modulate = Color(1.0, 1.0, 1.0, 0.5)
			var secs: int = int(power.cooldown_timer)
			cd_label.text = "%ds" % secs
			cd_label.visible = secs > 0
		else:
			arc.set_progress(0.0, false)
			btn.disabled = false
			btn.modulate = Color.WHITE
			cd_label.visible = false
