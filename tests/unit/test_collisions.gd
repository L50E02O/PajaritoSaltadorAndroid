class_name TestCollisions
extends TestSuite
## Unit tests for CollisionUtils and CollisionManager (AABB, circle-rect, hitbox, invincibility).


func _init() -> void:
	suite_name = "TestCollisions"
	tier = "unit"


func run_all() -> void:
	_run_case("rect_horizontal_separation", func() -> void:
		assert_false(CollisionUtils.check_rect_collision(Rect2(0, 0, 10, 10), Rect2(20, 0, 10, 10)))
	)
	_run_case("rect_vertical_separation", func() -> void:
		assert_false(CollisionUtils.check_rect_collision(Rect2(0, 0, 10, 10), Rect2(0, 20, 10, 10)))
	)
	_run_case("rect_partial_overlap", func() -> void:
		assert_true(CollisionUtils.check_rect_collision(Rect2(0, 0, 10, 10), Rect2(5, 5, 10, 10)))
	)
	_run_case("rect_full_containment", func() -> void:
		assert_true(CollisionUtils.check_rect_collision(Rect2(0, 0, 100, 100), Rect2(25, 25, 50, 50)))
	)
	_run_case("rect_exact_edge_touch_is_false", func() -> void:
		assert_false(CollisionUtils.check_rect_collision(Rect2(0, 0, 10, 10), Rect2(10, 0, 10, 10)))
	)
	_run_case("rect_symmetry", func() -> void:
		var a := Rect2(0, 0, 15, 15)
		var b := Rect2(10, 10, 15, 15)
		assert_eq(CollisionUtils.check_rect_collision(a, b), CollisionUtils.check_rect_collision(b, a))
		assert_true(CollisionUtils.check_rect_collision(a, b))
	)
	_run_case("circle_far_from_rect", func() -> void:
		assert_false(CollisionUtils.check_circle_rect_collision(50, 50, 5, Rect2(0, 0, 10, 10)))
	)
	_run_case("circle_inside_rect", func() -> void:
		assert_true(CollisionUtils.check_circle_rect_collision(10, 10, 5, Rect2(0, 0, 20, 20)))
	)
	_run_case("circle_touching_edge_and_just_outside", func() -> void:
		assert_true(CollisionUtils.check_circle_rect_collision(7, 5, 3.1, Rect2(10, 0, 10, 10)))
		assert_true(CollisionUtils.check_circle_rect_collision(7, 5, 3.0, Rect2(10, 0, 10, 10)))
		assert_false(CollisionUtils.check_circle_rect_collision(7, 5, 2.9, Rect2(10, 0, 10, 10)))
	)
	_run_case("circle_corner_collision", func() -> void:
		assert_true(CollisionUtils.check_circle_rect_collision(11, 11, 2, Rect2(0, 0, 10, 10)))
	)
	_run_case("create_hitbox_default_and_custom_margins", func() -> void:
		var obj := PhysicsHelper.BirdState.new(10, 20, 40, 30)
		var custom: Rect2 = CollisionUtils.create_hitbox(obj, 5.0, 3.0)
		assert_approx(custom.position.x, 15.0)
		assert_approx(custom.position.y, 23.0)
		assert_approx(custom.size.x, 30.0)
		assert_approx(custom.size.y, 24.0)
		var default_hb: Rect2 = CollisionUtils.create_hitbox(PhysicsHelper.BirdState.new(0, 0, 20, 20))
		assert_approx(default_hb.position.x, 4.0)
		assert_approx(default_hb.size.x, 12.0)
	)
	_run_case("pipe_to_rect_and_is_top_pipe", func() -> void:
		var top_pipe := PipeData.new(100, 0, 54, 200, false, 1)
		var bottom_pipe := PipeData.new(100, 400, 54, 240, false, 1)
		var r: Rect2 = CollisionUtils.pipe_to_rect(top_pipe)
		assert_approx(r.position.x, 100.0)
		assert_approx(r.size.x, 54.0)
		assert_true(top_pipe.is_top_pipe())
		assert_false(bottom_pipe.is_top_pipe())
	)
	_run_case("collision_manager_invincibility_and_dying_guards", func() -> void:
		var cm := CollisionManager.new()
		var bird := PhysicsHelper.BirdState.new(72, 320, 36, 27)
		var pipes: Array[PipeData] = [PipeData.new(72, 0, 54, 640, false, 1)]
		assert_true(cm.check_pipe_collision(bird, pipes, false, false))
		assert_false(cm.check_pipe_collision(bird, pipes, true, false))
		assert_false(cm.check_pipe_collision(bird, pipes, false, true))
	)
