class_name CollisionManager
extends RefCounted
## Coordina la detección de colisiones entre el jugador, obstáculos y coleccionables.


func check_pipe_collision(
	bird: PhysicsHelper.BirdState,
	pipes: Array[PipeData],
	is_invincible: bool,
	is_dying: bool
) -> bool:
	if is_dying or is_invincible:
		return false
	var bird_hitbox: Rect2 = CollisionUtils.create_hitbox(bird)
	for pipe: PipeData in pipes:
		if CollisionUtils.check_rect_collision(bird_hitbox, CollisionUtils.pipe_to_rect(pipe)):
			return true
	return false


func collect_colliding_items(
	bird: PhysicsHelper.BirdState,
	collectibles: Array[CollectibleData]
) -> int:
	var bird_hitbox: Rect2 = CollisionUtils.create_hitbox(bird)
	var picked_count: int = 0
	for collectible: CollectibleData in collectibles:
		if collectible.collected:
			continue
		if CollisionUtils.check_circle_rect_collision(
			collectible.x,
			collectible.y,
			collectible.radius,
			bird_hitbox
		):
			collectible.collected = true
			picked_count += 1
	return picked_count
