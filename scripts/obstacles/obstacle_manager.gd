class_name ObstacleManager
extends RefCounted
## Gestiona generación, movimiento, pooling, puntuación y destrucción de obstáculos y coleccionables.

var viewport_width: float
var viewport_height: float
var pipe_width: float
var pipe_gap: float
var collectible_radius: float

var pipes: Array[PipeData] = []
var collectibles: Array[CollectibleData] = []
var pipe_tumble_animations: Array[PipeTumble.Pair] = []

var pipe_spawn_timer: float = 0.0
var pipe_id_counter: int = 0

var _pipe_pool: Array[PipeData] = []
var _collectible_pool: Array[CollectibleData] = []
var _rng: RandomNumberGenerator


func _init(
	p_viewport_width: float = GameConstants.VIEWPORT_WIDTH,
	p_viewport_height: float = GameConstants.VIEWPORT_HEIGHT,
	p_rng: RandomNumberGenerator = null
) -> void:
	viewport_width = p_viewport_width
	viewport_height = p_viewport_height
	pipe_width = viewport_width * GameConstants.PIPE_WIDTH_FACTOR
	pipe_gap = viewport_height * GameConstants.PIPE_GAP_FACTOR
	collectible_radius = viewport_width * GameConstants.COLLECTIBLE_RADIUS_FACTOR
	if p_rng != null:
		_rng = p_rng
	else:
		_rng = RandomNumberGenerator.new()
		_rng.randomize()


func reset() -> void:
	for pipe: PipeData in pipes:
		_pipe_pool.append(pipe)
	pipes.clear()
	for collectible: CollectibleData in collectibles:
		_collectible_pool.append(collectible)
	collectibles.clear()
	pipe_tumble_animations.clear()
	pipe_spawn_timer = 0.0
	pipe_id_counter = 0


func _acquire_pipe(
	p_x: float,
	p_y: float,
	p_width: float,
	p_height: float,
	p_passed: bool,
	p_pair_id: int
) -> PipeData:
	if not _pipe_pool.is_empty():
		var reused: PipeData = _pipe_pool.pop_back()
		reused.configure(p_x, p_y, p_width, p_height, p_passed, p_pair_id)
		return reused
	return PipeData.new(p_x, p_y, p_width, p_height, p_passed, p_pair_id)


func _acquire_collectible(p_x: float, p_y: float, p_radius: float) -> CollectibleData:
	if not _collectible_pool.is_empty():
		var reused: CollectibleData = _collectible_pool.pop_back()
		reused.configure(p_x, p_y, p_radius, false, 0.0)
		return reused
	return CollectibleData.new(p_x, p_y, p_radius, false, 0.0)


func spawn_pipe() -> void:
	var min_gap_y: float = viewport_height * GameConstants.PIPE_MIN_GAP_Y_FACTOR
	var max_gap_y: float = viewport_height - pipe_gap - min_gap_y
	var gap_y: float = _rng.randf_range(min_gap_y, max_gap_y)
	var pair_id: int = pipe_id_counter
	pipe_id_counter += 1

	var top_pipe: PipeData = _acquire_pipe(viewport_width, 0.0, pipe_width, gap_y, false, pair_id)
	var bottom_y: float = gap_y + pipe_gap
	var bottom_pipe: PipeData = _acquire_pipe(
		viewport_width,
		bottom_y,
		pipe_width,
		viewport_height - bottom_y,
		false,
		pair_id
	)
	pipes.append(top_pipe)
	pipes.append(bottom_pipe)

	if _rng.randf() < GameConstants.COLLECTIBLE_SPAWN_CHANCE:
		var collectible_x: float = viewport_width + pipe_width * 0.5 + pipe_width * 1.5
		var collectible_y: float = gap_y + pipe_gap * 0.5
		collectibles.append(_acquire_collectible(collectible_x, collectible_y, collectible_radius))


## Actualiza tuberías y retorna cuántos pares completos fueron superados en este frame.
func update_pipes(
	effective_delta: float,
	pipe_speed: float,
	spawn_interval: float,
	bird_x: float
) -> int:
	if effective_delta <= 0.0:
		return 0

	pipe_spawn_timer += effective_delta
	if pipe_spawn_timer >= spawn_interval:
		spawn_pipe()
		pipe_spawn_timer = 0.0

	var points_earned: int = 0
	for pipe: PipeData in pipes:
		pipe.x -= pipe_speed * effective_delta
		if not pipe.passed and pipe.x + pipe_width < bird_x:
			pipe.passed = true
			var other_passed: bool = false
			for candidate: PipeData in pipes:
				if candidate != pipe and candidate.pair_id == pipe.pair_id and candidate.passed:
					other_passed = true
					break
			if other_passed:
				points_earned += 1

	var i: int = pipes.size() - 1
	while i >= 0:
		if pipes[i].x + pipe_width < GameConstants.PIPE_CLEANUP_X:
			_pipe_pool.append(pipes[i])
			pipes.remove_at(i)
		i -= 1

	return points_earned


func update_collectibles(effective_delta: float, pipe_speed: float) -> void:
	if effective_delta <= 0.0:
		return
	var i: int = collectibles.size() - 1
	while i >= 0:
		var c: CollectibleData = collectibles[i]
		c.x -= pipe_speed * effective_delta
		c.animation_phase += effective_delta * 4.0
		if c.collected or c.x < GameConstants.PIPE_CLEANUP_X:
			_collectible_pool.append(c)
			collectibles.remove_at(i)
		i -= 1


func find_nearest_pipe_ahead(bird_x: float) -> PipeData:
	var nearest: PipeData = null
	for pipe: PipeData in pipes:
		if pipe.x + pipe.width > bird_x:
			if nearest == null or pipe.x < nearest.x:
				nearest = pipe
	return nearest


func destroy_pair(pair_id: int, pipe_speed: float) -> bool:
	var top_pipe: PipeData = null
	var bottom_pipe: PipeData = null
	for pipe: PipeData in pipes:
		if pipe.pair_id == pair_id:
			if pipe.is_top_pipe():
				top_pipe = pipe
			else:
				bottom_pipe = pipe

	if top_pipe == null and bottom_pipe == null:
		return false

	var base_vx: float = -pipe_speed
	if top_pipe != null and bottom_pipe != null:
		var top_piece := PipeTumble.Piece.new(
			top_pipe.x,
			top_pipe.y,
			top_pipe.width,
			top_pipe.height,
			true,
			base_vx - viewport_width * GameConstants.TUMBLE_TOP_VX_EXTRA_FACTOR,
			viewport_height * GameConstants.TUMBLE_TOP_VY_FACTOR,
			GameConstants.TUMBLE_TOP_ROT_VEL_DEG
		)
		var bottom_piece := PipeTumble.Piece.new(
			bottom_pipe.x,
			bottom_pipe.y,
			bottom_pipe.width,
			bottom_pipe.height,
			false,
			base_vx - viewport_width * GameConstants.TUMBLE_BOTTOM_VX_EXTRA_FACTOR,
			viewport_height * GameConstants.TUMBLE_BOTTOM_VY_FACTOR,
			GameConstants.TUMBLE_BOTTOM_ROT_VEL_DEG
		)
		pipe_tumble_animations.append(PipeTumble.Pair.new(top_piece, bottom_piece))

	var i: int = pipes.size() - 1
	while i >= 0:
		if pipes[i].pair_id == pair_id:
			_pipe_pool.append(pipes[i])
			pipes.remove_at(i)
		i -= 1

	return true


func update_tumble_animations(delta_time: float) -> void:
	if delta_time <= 0.0 or pipe_tumble_animations.is_empty():
		return
	var tumble_gravity: float = viewport_height * GameConstants.TUMBLE_GRAVITY_FACTOR
	var i: int = pipe_tumble_animations.size() - 1
	while i >= 0:
		var pair: PipeTumble.Pair = pipe_tumble_animations[i]
		pair.age += delta_time
		for piece: PipeTumble.Piece in [pair.top, pair.bottom]:
			piece.vel_y += tumble_gravity * delta_time
			piece.x += piece.vel_x * delta_time
			piece.y += piece.vel_y * delta_time
			piece.rotation_deg += piece.rot_vel_deg_per_sec * delta_time

		var offscreen: bool = (
			pair.top.x + pair.top.width < -120.0
			or pair.bottom.x + pair.bottom.width < -120.0
			or pair.top.y > viewport_height + 120.0
			or pair.age > GameConstants.TUMBLE_MAX_AGE
		)
		if offscreen:
			pipe_tumble_animations.remove_at(i)
		i -= 1
