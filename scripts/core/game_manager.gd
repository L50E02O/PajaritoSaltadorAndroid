class_name GameManager
extends Node
## Coordinador principal del juego en Godot 4: integra simulación, renderers, audio, persistencia, UI e input.

@onready var world_root: Node2D = $WorldRoot
@onready var background_renderer: BackgroundRenderer = $WorldRoot/BackgroundRenderer
@onready var obstacles_renderer: ObstaclesRenderer = $WorldRoot/ObstaclesRenderer
@onready var bird_renderer: BirdRenderer = $WorldRoot/BirdRenderer
@onready var audio_manager: AudioManager = $AudioManager
@onready var ui_manager: UIManager = $UIManager

var simulation: GameSimulation
var save_manager: SaveManager

var _jump_queued: bool = false
var _last_touch_ms: int = -1000
var _last_score_for_sfx: int = 0
var _ui_frame_counter: int = 0


func _ready() -> void:
	save_manager = SaveManager.new()
	simulation = GameSimulation.new(GameConstants.VIEWPORT_WIDTH, GameConstants.VIEWPORT_HEIGHT)
	simulation.set_high_score(save_manager.high_score)

	audio_manager.music_enabled = save_manager.music_enabled
	audio_manager.sfx_enabled = save_manager.sfx_enabled

	_connect_simulation_signals()
	_connect_ui_signals()

	ui_manager.update_score(0)
	ui_manager.update_high_score(save_manager.high_score)
	ui_manager.set_power_bar_position(save_manager.power_bar_center)
	ui_manager.sync_for_state(simulation.state, 0, simulation.power_up_manager)

	get_viewport().size_changed.connect(_fit_world_to_viewport)
	_fit_world_to_viewport()
	_sync_renderers()

	if save_manager.music_enabled:
		audio_manager.play_music()


func _connect_simulation_signals() -> void:
	simulation.score_changed.connect(_on_score_changed)
	simulation.high_score_changed.connect(_on_high_score_changed)
	simulation.game_over_triggered.connect(_on_game_over)
	simulation.pause_changed.connect(_on_pause_changed)
	simulation.collectible_picked.connect(_on_collectible_picked)
	simulation.state_changed.connect(_on_state_changed)


func _connect_ui_signals() -> void:
	ui_manager.start_requested.connect(_start_game)
	ui_manager.restart_requested.connect(_start_game)
	ui_manager.resume_requested.connect(func() -> void: simulation.resume_game())
	ui_manager.quit_to_menu_requested.connect(_quit_to_menu)
	ui_manager.pause_requested.connect(func() -> void: simulation.pause_game())
	ui_manager.settings_requested.connect(_open_settings)
	ui_manager.invincibility_requested.connect(_activate_invincibility)
	ui_manager.speed_requested.connect(_activate_speed)
	ui_manager.break_pipe_requested.connect(_activate_break_pipe)
	ui_manager.power_bar_moved.connect(
		func(c: Vector2) -> void: save_manager.set_power_bar_center(c.x, c.y)
	)
	ui_manager.settings_confirmed.connect(_on_settings_confirmed)


func _fit_world_to_viewport() -> void:
	if world_root == null:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	# Aspect-fill centrado idéntico a GameView.render() (scale = max(scaleX, scaleY))
	var scale_x: float = vp_size.x / GameConstants.VIEWPORT_WIDTH
	var scale_y: float = vp_size.y / GameConstants.VIEWPORT_HEIGHT
	var s: float = maxf(scale_x, scale_y)
	world_root.scale = Vector2(s, s)
	world_root.position = Vector2(
		(vp_size.x - GameConstants.VIEWPORT_WIDTH * s) * 0.5,
		(vp_size.y - GameConstants.VIEWPORT_HEIGHT * s) * 0.5
	)


func _unhandled_input(event: InputEvent) -> void:
	if ui_manager.is_settings_open():
		return

	if event.is_action_pressed(&"pause_game"):
		if simulation.state == GameSimulation.GameState.PLAYING:
			simulation.pause_game()
		elif simulation.state == GameSimulation.GameState.PAUSED:
			simulation.resume_game()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed(&"power_invincibility"):
		_activate_invincibility()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed(&"power_speed"):
		_activate_speed()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed(&"power_break"):
		_activate_break_pipe()
		get_viewport().set_input_as_handled()
		return

	var is_jump_trigger: bool = false
	if event.is_action_pressed(&"jump"):
		is_jump_trigger = true
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		is_jump_trigger = true
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			is_jump_trigger = true

	if is_jump_trigger:
		_handle_jump_or_start()
		get_viewport().set_input_as_handled()


func _handle_jump_or_start() -> void:
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_touch_ms < GameConstants.TOUCH_COOLDOWN_MS:
		return
	_last_touch_ms = now_ms

	if simulation.state == GameSimulation.GameState.START:
		_start_game()
		_jump_queued = true
	elif simulation.state == GameSimulation.GameState.PLAYING:
		_jump_queued = true


func _process(delta: float) -> void:
	var should_jump: bool = _jump_queued
	_jump_queued = false

	simulation.update(delta, should_jump)
	_sync_renderers()

	_ui_frame_counter += 1
	if _ui_frame_counter % 6 == 0 and simulation.state == GameSimulation.GameState.PLAYING:
		ui_manager.sync_power_ups(simulation.power_up_manager, true)


func _sync_renderers() -> void:
	background_renderer.update_scroll(simulation.background_scroll_x)
	obstacles_renderer.sync_data(
		simulation.obstacles.pipes,
		simulation.obstacles.collectibles,
		simulation.obstacles.pipe_tumble_animations
	)
	bird_renderer.sync_state(
		simulation.player.bird,
		simulation.player.wing_phase,
		simulation.player.is_dying,
		simulation.player.death_animation_time,
		simulation.power_up_manager.invincibility.is_active,
		simulation.power_up_manager.speed_x2.is_active
	)


func _start_game() -> void:
	_last_score_for_sfx = 0
	simulation.start_game()
	audio_manager.restart_music()
	ui_manager.sync_power_ups(simulation.power_up_manager, true)


func _quit_to_menu() -> void:
	simulation.return_to_start()
	audio_manager.pause_music()


func _open_settings() -> void:
	if simulation.state == GameSimulation.GameState.PLAYING:
		simulation.pause_game()
	ui_manager.open_settings(save_manager.music_enabled, save_manager.sfx_enabled)


func _on_settings_confirmed(music_enabled: bool, sfx_enabled: bool) -> void:
	save_manager.set_music_enabled(music_enabled)
	save_manager.set_sfx_enabled(sfx_enabled)
	audio_manager.set_music_enabled(music_enabled)
	audio_manager.set_sfx_enabled(sfx_enabled)


func _activate_invincibility() -> void:
	if simulation.activate_invincibility():
		audio_manager.play_power_activated()
		ui_manager.sync_power_ups(simulation.power_up_manager, true)


func _activate_speed() -> void:
	if simulation.activate_speed_x2():
		audio_manager.play_power_activated()
		ui_manager.sync_power_ups(simulation.power_up_manager, true)


func _activate_break_pipe() -> void:
	if simulation.destroy_nearest_pipe():
		audio_manager.play_pipe_destroyed()
		ui_manager.sync_power_ups(simulation.power_up_manager, true)


func _on_score_changed(new_score: int) -> void:
	ui_manager.update_score(new_score)
	if simulation.state == GameSimulation.GameState.PLAYING and new_score > _last_score_for_sfx:
		audio_manager.play_score_point()
	_last_score_for_sfx = new_score


func _on_high_score_changed(new_high_score: int) -> void:
	save_manager.update_high_score(new_high_score)
	ui_manager.update_high_score(new_high_score)


func _on_game_over(final_score: int) -> void:
	audio_manager.pause_music()
	ui_manager.sync_for_state(GameSimulation.GameState.GAME_OVER, final_score, simulation.power_up_manager)


func _on_pause_changed(is_paused: bool) -> void:
	if is_paused:
		audio_manager.pause_music()
	elif save_manager.music_enabled:
		audio_manager.play_music()


func _on_collectible_picked() -> void:
	audio_manager.play_collectible_bonus()
	ui_manager.sync_power_ups(simulation.power_up_manager, simulation.state == GameSimulation.GameState.PLAYING)


func _on_state_changed(new_state: GameSimulation.GameState) -> void:
	ui_manager.sync_for_state(new_state, simulation.get_score(), simulation.power_up_manager)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			if simulation != null and simulation.state == GameSimulation.GameState.PLAYING:
				simulation.pause_game()
			if audio_manager != null:
				audio_manager.pause_music()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_WM_WINDOW_FOCUS_IN:
			if (
				simulation != null
				and simulation.state == GameSimulation.GameState.PLAYING
				and save_manager != null
				and save_manager.music_enabled
				and audio_manager != null
			):
				audio_manager.play_music()
