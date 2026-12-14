extends GutTest

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")

var player: PlayerController


func before_each() -> void:
	GameState.restart()
	player = PLAYER_SCENE.instantiate() as PlayerController
	add_child(player)
	autofree(player)


func test_acceleration_and_friction() -> void:
	player.apply_horizontal_input(1.0, 0.1)
	assert_almost_eq(player.velocity.x, 220.0, 0.01)

	player.apply_horizontal_input(0.0, 0.05)
	assert_almost_eq(player.velocity.x, 90.0, 0.01)


func test_jump_apex_increases_with_horizontal_speed() -> void:
	var low_speed_apex: float = _simulate_apex(0.0)
	var high_speed_apex: float = _simulate_apex(player.max_horizontal_speed)
	var expected_low_apex: float = (
		player.base_jump_velocity * player.base_jump_velocity / (2.0 * player.gravity)
	)
	var expected_high_apex: float = (
		player.max_jump_velocity * player.max_jump_velocity / (2.0 * player.gravity)
	)

	assert_almost_eq(low_speed_apex, expected_low_apex, 3.0)
	assert_almost_eq(high_speed_apex, expected_high_apex, 4.0)
	assert_gt(high_speed_apex, low_speed_apex)


func test_lands_on_platform() -> void:
	var floor_body: StaticBody2D = StaticBody2D.new()
	floor_body.position = Vector2(480.0, 100.0)
	floor_body.set_meta(GameConstants.FLOOR_INDEX_META_KEY, 4)
	add_child(floor_body)
	autofree(floor_body)

	var floor_shape: CollisionShape2D = CollisionShape2D.new()
	var floor_rectangle: RectangleShape2D = RectangleShape2D.new()
	floor_rectangle.size = Vector2(300.0, 20.0)
	floor_shape.shape = floor_rectangle
	floor_body.add_child(floor_shape)

	player.position = Vector2(480.0, 50.0)
	player.velocity = Vector2.ZERO
	var delta: float = 1.0 / 60.0
	for _step: int in range(120):
		player._physics_process(delta)
		if player.is_on_floor():
			break

	assert_true(player.is_on_floor())
	assert_eq(GameState.score, 4)
	assert_eq(GameState.combo, 1)


func test_bounces_inward_at_both_screen_edges() -> void:
	player.global_position.x = 0.0
	player.velocity.x = -100.0
	player._bounce_at_screen_edges()
	assert_eq(player.global_position.x, player.wall_margin)
	assert_eq(player.velocity.x, 100.0)

	var screen_width: float = player.get_viewport_rect().size.x
	player.global_position.x = screen_width
	player.velocity.x = 100.0
	player._bounce_at_screen_edges()
	assert_eq(player.global_position.x, screen_width - player.wall_margin)
	assert_eq(player.velocity.x, -100.0)


func test_physics_stops_after_game_over() -> void:
	player.position = Vector2(100.0, 100.0)
	player.velocity = Vector2(120.0, -300.0)
	GameState.game_over()

	player._physics_process(1.0 / 60.0)

	assert_eq(player.position, Vector2(100.0, 100.0))
	assert_eq(player.velocity, Vector2(120.0, -300.0))


func test_visual_flips_with_horizontal_velocity() -> void:
	var sprite: Sprite2D = player.get_node("Visual") as Sprite2D
	assert_not_null(sprite)
	assert_not_null(sprite.texture)

	player.velocity.x = -120.0
	player._update_visual_facing()
	assert_true(sprite.flip_h)

	player.velocity.x = 120.0
	player._update_visual_facing()
	assert_false(sprite.flip_h)


func _simulate_apex(horizontal_speed: float) -> float:
	player.position = Vector2(480.0, 300.0)
	player.velocity = Vector2(horizontal_speed, 0.0)
	player.start_jump()

	var apex_height: float = 0.0
	var vertical_displacement: float = 0.0
	var delta: float = 1.0 / 120.0
	player.set_physics_process(false)
	for _step: int in range(160):
		player._physics_process(delta)
		vertical_displacement += player.velocity.y * delta
		apex_height = maxf(apex_height, -vertical_displacement)
		if player.velocity.y >= 0.0:
			break
	player.set_physics_process(true)
	return apex_height
