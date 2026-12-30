class_name CollisionUtils
extends RefCounted
## Utilidades geométricas de detección de colisiones equivalentes a CollisionUtils.kt.


static func check_rect_collision(rect1: Rect2, rect2: Rect2) -> bool:
	return (
		rect1.position.x < rect2.position.x + rect2.size.x
		and rect1.position.x + rect1.size.x > rect2.position.x
		and rect1.position.y < rect2.position.y + rect2.size.y
		and rect1.position.y + rect1.size.y > rect2.position.y
	)


static func check_circle_rect_collision(
	circle_x: float,
	circle_y: float,
	radius: float,
	rect: Rect2
) -> bool:
	var closest_x: float = clampf(circle_x, rect.position.x, rect.position.x + rect.size.x)
	var closest_y: float = clampf(circle_y, rect.position.y, rect.position.y + rect.size.y)
	var dx: float = circle_x - closest_x
	var dy: float = circle_y - closest_y
	return (dx * dx + dy * dy) <= (radius * radius)


static func create_hitbox(
	obj: PhysicsHelper.BirdState,
	margin_x: float = GameConstants.BIRD_HITBOX_MARGIN_X,
	margin_y: float = GameConstants.BIRD_HITBOX_MARGIN_Y
) -> Rect2:
	return Rect2(
		obj.x + margin_x,
		obj.y + margin_y,
		maxf(0.0, obj.width - margin_x * 2.0),
		maxf(0.0, obj.height - margin_y * 2.0)
	)


static func pipe_to_rect(pipe: PipeData) -> Rect2:
	return Rect2(pipe.x, pipe.y, pipe.width, pipe.height)
