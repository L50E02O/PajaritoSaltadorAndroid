class_name AudioManager
extends Node
## Gestiona música de fondo en bucle y efectos de sonido (equivalente a MusicService + SoundEffectsPlayer).

const MUSIC_PATH: String = "res://resources/audio/lofi_background.mp3"
const SFX_SCORE_PATH: String = "res://resources/audio/sfx_score.wav"
const SFX_COLLECTIBLE_PATH: String = "res://resources/audio/sfx_collectible.wav"
const SFX_POWER_PATH: String = "res://resources/audio/sfx_power.wav"
const SFX_BREAK_PATH: String = "res://resources/audio/sfx_break.wav"

const DEFAULT_MUSIC_LINEAR_VOLUME: float = 0.4
const SFX_POOL_SIZE: int = 4

var music_enabled: bool = true
var sfx_enabled: bool = true

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _sfx_streams: Dictionary = {}
var _music_paused_position: float = 0.0
var _music_was_paused: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_music_player()
	_setup_sfx_pool()


func _exit_tree() -> void:
	if _music_player != null:
		_music_player.stop()
		_music_player.stream = null
	for player: AudioStreamPlayer in _sfx_players:
		if player != null:
			player.stop()
			player.stream = null
	_sfx_players.clear()
	_sfx_streams.clear()


func _setup_music_player() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.bus = &"Music" if AudioServer.get_bus_index(&"Music") >= 0 else &"Master"
	_music_player.volume_db = linear_to_db(DEFAULT_MUSIC_LINEAR_VOLUME)
	if ResourceLoader.exists(MUSIC_PATH):
		var stream: AudioStream = load(MUSIC_PATH) as AudioStream
		if stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = true
		_music_player.stream = stream
	add_child(_music_player)


func _setup_sfx_pool() -> void:
	var sfx_bus: StringName = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
	for i: int in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.name = "SfxPlayer_%d" % i
		player.bus = sfx_bus
		player.volume_db = linear_to_db(0.88)
		add_child(player)
		_sfx_players.append(player)

	_load_sfx(&"score", SFX_SCORE_PATH)
	_load_sfx(&"collectible", SFX_COLLECTIBLE_PATH)
	_load_sfx(&"power", SFX_POWER_PATH)
	_load_sfx(&"break", SFX_BREAK_PATH)


func _load_sfx(key: StringName, path: String) -> void:
	if ResourceLoader.exists(path):
		var stream: AudioStream = load(path) as AudioStream
		if stream != null:
			_sfx_streams[key] = stream


func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	if music_enabled:
		play_music()
	else:
		pause_music()


func set_sfx_enabled(enabled: bool) -> void:
	sfx_enabled = enabled


func play_music() -> void:
	if not music_enabled or _music_player == null or _music_player.stream == null:
		return
	if _music_player.playing:
		return
	if _music_was_paused:
		_music_player.play(_music_paused_position)
		_music_was_paused = false
	else:
		_music_player.play()


func pause_music() -> void:
	if _music_player == null:
		return
	if _music_player.playing:
		_music_paused_position = _music_player.get_playback_position()
		_music_was_paused = true
		_music_player.stop()


func restart_music() -> void:
	if _music_player == null or _music_player.stream == null:
		return
	_music_paused_position = 0.0
	_music_was_paused = false
	if music_enabled:
		_music_player.stop()
		_music_player.play(0.0)


func is_music_playing() -> bool:
	return _music_player != null and _music_player.playing


func play_score_point() -> void:
	_play_sfx(&"score")


func play_collectible_bonus() -> void:
	_play_sfx(&"collectible")


func play_power_activated() -> void:
	_play_sfx(&"power")


func play_pipe_destroyed() -> void:
	_play_sfx(&"break")


func _play_sfx(key: StringName) -> void:
	if not sfx_enabled or _sfx_players.is_empty():
		return
	if not _sfx_streams.has(key):
		return
	var player: AudioStreamPlayer = _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	player.stream = _sfx_streams[key] as AudioStream
	player.play()
