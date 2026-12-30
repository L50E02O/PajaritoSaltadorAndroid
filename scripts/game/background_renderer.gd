class_name BackgroundRenderer
extends Node2D
## Renderiza cielo degradado, 7 nubes con paralaje y suelo (fiel a GameView.kt).

const CLOUDS: Array[Array] = [
	[0.05, 0.10, 1.0, 0.32],
	[0.38, 0.14, 0.85, 0.26],
	[0.72, 0.09, 1.25, 0.38],
	[0.18, 0.22, 0.75, 0.22],
	[0.55, 0.20, 1.1, 0.30],
	[0.88, 0.16, 0.95, 0.34],
	[0.28, 0.28, 0.65, 0.18],
]

var scroll_x: float = 0.0
var viewport_width: float = GameConstants.VIEWPORT_WIDTH
var viewport_height: float = GameConstants.VIEWPORT_HEIGHT


func update_scroll(new_scroll_x: float) -> void:
	scroll_x = new_scroll_x
	queue_redraw()


func _draw() -> void:
	# 1. Cielo con degradado vertical (#87CEEB -> #E0F7FA hasta 85% altura)
	var sky_grad_h: float = viewport_height * 0.85
	var sky_poly := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(viewport_width, 0.0),
		Vector2(viewport_width, sky_grad_h),
		Vector2(0.0, sky_grad_h),
	])
	var sky_colors := PackedColorArray([
		GameConstants.COLOR_SKY_TOP,
		GameConstants.COLOR_SKY_TOP,
		GameConstants.COLOR_SKY_BOTTOM,
		GameConstants.COLOR_SKY_BOTTOM,
	])
	draw_polygon(sky_poly, sky_colors)
	draw_rect(
		Rect2(0.0, sky_grad_h, viewport_width, viewport_height - sky_grad_h),
		GameConstants.COLOR_SKY_BOTTOM
	)

	# 2. 7 nubes con paralaje
	var period: float = viewport_width + 200.0
	for cloud: Array in CLOUDS:
		var base_x: float = float(cloud[0])
		var y_ratio: float = float(cloud[1])
		var cloud_scale: float = float(cloud[2])
		var parallax: float = float(cloud[3])

		var raw_x: float = fposmod(scroll_x * parallax + base_x * period, period) - 50.0
		var cy: float = viewport_height * y_ratio
		_draw_cloud(raw_x, cy, cloud_scale)

	# 3. Suelo estático (césped 6u + tierra hasta 640)
	var ground_top: float = viewport_height * 0.92
	draw_rect(
		Rect2(0.0, ground_top, viewport_width, 6.0),
		GameConstants.COLOR_GROUND_GRASS
	)
	draw_rect(
		Rect2(0.0, ground_top + 6.0, viewport_width, viewport_height - (ground_top + 6.0)),
		GameConstants.COLOR_GROUND_DIRT
	)


func _draw_cloud(cx: float, cy: float, s: float) -> void:
	var c: Color = GameConstants.COLOR_CLOUD
	draw_circle(Vector2(cx, cy), 18.0 * s, c)
	draw_circle(Vector2(cx + 16.0 * s, cy - 6.0 * s), 22.0 * s, c)
	draw_circle(Vector2(cx + 34.0 * s, cy), 18.0 * s, c)
	draw_circle(Vector2(cx + 16.0 * s, cy + 4.0 * s), 16.0 * s, c)
