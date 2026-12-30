class_name ObstaclesRenderer
extends Node2D
## Renderiza tuberías retro con degradado de 3 paradas, piezas giratorias y coleccionables pulsantes.

var pipes: Array[PipeData] = []
var collectibles: Array[CollectibleData] = []
var tumble_pairs: Array[PipeTumble.Pair] = []


func sync_data(
	p_pipes: Array[PipeData],
	p_collectibles: Array[CollectibleData],
	p_tumbles: Array[PipeTumble.Pair]
) -> void:
	pipes = p_pipes
	collectibles = p_collectibles
	tumble_pairs = p_tumbles
	queue_redraw()


func _draw() -> void:
	for pipe: PipeData in pipes:
		_draw_retro_pipe(pipe.x, pipe.y, pipe.width, pipe.height, pipe.is_top_pipe())

	for pair: PipeTumble.Pair in tumble_pairs:
		_draw_tumble_piece(pair.top)
		_draw_tumble_piece(pair.bottom)

	for c: CollectibleData in collectibles:
		if not c.collected:
			_draw_collectible(c)


func _draw_retro_pipe(x: float, y: float, w: float, h: float, is_top: bool) -> void:
	if w <= 0.0 or h <= 0.0:
		return
	var cap_h: float = minf(w * 0.28, h)
	var overhang: float = w * 0.12
	var cap_x: float = x - overhang
	var cap_w: float = w + overhang * 2.0
	var cap_y: float = (y + h - cap_h) if is_top else y

	# Cuerpo de tubería (degradado horizontal 3 paradas: 0% dark -> 35% light -> 100% mid)
	_draw_horizontal_3stop_rect(x, y, w, h)
	draw_rect(Rect2(x, y, w, h), GameConstants.COLOR_PIPE_BORDER, false, 2.0)

	# Tapa / borde de la tubería
	_draw_horizontal_3stop_rect(cap_x, cap_y, cap_w, cap_h)
	draw_rect(Rect2(cap_x, cap_y, cap_w, cap_h), GameConstants.COLOR_PIPE_BORDER, false, 2.0)


func _draw_horizontal_3stop_rect(x: float, y: float, w: float, h: float) -> void:
	var split_x: float = x + w * 0.35
	# Segmento izquierdo: 0% -> 35%
	var left_poly := PackedVector2Array([
		Vector2(x, y),
		Vector2(split_x, y),
		Vector2(split_x, y + h),
		Vector2(x, y + h),
	])
	var left_colors := PackedColorArray([
		GameConstants.COLOR_PIPE_DARK,
		GameConstants.COLOR_PIPE_LIGHT,
		GameConstants.COLOR_PIPE_LIGHT,
		GameConstants.COLOR_PIPE_DARK,
	])
	draw_polygon(left_poly, left_colors)

	# Segmento derecho: 35% -> 100%
	var right_poly := PackedVector2Array([
		Vector2(split_x, y),
		Vector2(x + w, y),
		Vector2(x + w, y + h),
		Vector2(split_x, y + h),
	])
	var right_colors := PackedColorArray([
		GameConstants.COLOR_PIPE_LIGHT,
		GameConstants.COLOR_PIPE_MID,
		GameConstants.COLOR_PIPE_MID,
		GameConstants.COLOR_PIPE_LIGHT,
	])
	draw_polygon(right_poly, right_colors)


func _draw_tumble_piece(piece: PipeTumble.Piece) -> void:
	var pivot_x: float = piece.x + piece.width * 0.5
	var pivot_y: float = (piece.y + piece.height) if piece.is_top_pipe else piece.y
	draw_set_transform(Vector2(pivot_x, pivot_y), deg_to_rad(piece.rotation_deg), Vector2.ONE)
	_draw_retro_pipe(
		piece.x - pivot_x,
		piece.y - pivot_y,
		piece.width,
		piece.height,
		piece.is_top_pipe
	)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_collectible(c: CollectibleData) -> void:
	var pulse: float = 1.0 + sin(c.animation_phase) * 0.15
	var r: float = c.radius * pulse
	var center := Vector2(c.x, c.y)

	# Resplandor exterior cian
	draw_circle(center, r * 2.1, Color(0.0, 229.0 / 255.0, 1.0, 0.12))
	draw_circle(center, r * 1.5, GameConstants.COLOR_COLLECTIBLE_GLOW)
	# Núcleo púrpura-cian
	draw_circle(center, r, GameConstants.COLOR_COLLECTIBLE_PURPLE)
	draw_circle(center - Vector2(r * 0.15, r * 0.15), r * 0.72, GameConstants.COLOR_COLLECTIBLE_CYAN)
	# Brillo especular blanco
	draw_circle(center - Vector2(r * 0.25, r * 0.25), r * 0.22, Color.WHITE)
