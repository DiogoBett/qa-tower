extends GutTest


func test_fixed_seed_generates_reachable_floors() -> void:
	var generator: TowerGenerator = TowerGenerator.new()
	autofree(generator)
	generator.seed_value = 918273

	var positions: Array[Vector2] = generator.generate_platform_positions(1000)
	var repeated_positions: Array[Vector2] = generator.generate_platform_positions(1000)
	assert_eq(positions.size(), 1000)
	assert_eq(positions, repeated_positions)

	var maximum_reachable_gap: float = (
		generator.minimum_jump_height() * GameConstants.MAXIMUM_PLATFORM_GAP_RATIO
	)
	for floor_index: int in range(1, positions.size()):
		var gap: float = positions[floor_index - 1].y - positions[floor_index].y
		assert_gt(gap, 0.0)
		assert_lt(gap, maximum_reachable_gap)
		assert_gte(positions[floor_index].x, GameConstants.PLATFORM_HORIZONTAL_MARGIN)
		assert_lte(
			positions[floor_index].x,
			float(
				ProjectSettings.get_setting("display/window/size/viewport_width")
			) - GameConstants.PLATFORM_HORIZONTAL_MARGIN
		)


func test_empty_requests_and_distinct_seeds() -> void:
	var generator: TowerGenerator = TowerGenerator.new()
	autofree(generator)
	assert_eq(generator.generate_platform_positions(0), [])
	assert_eq(generator.generate_platform_positions(-1), [])

	generator.seed_value = 1
	var first_layout: Array[Vector2] = generator.generate_platform_positions(10)
	generator.seed_value = 2
	var second_layout: Array[Vector2] = generator.generate_platform_positions(10)
	assert_ne(first_layout, second_layout)


func test_generated_platforms_have_sequential_floor_metadata() -> void:
	var generator: TowerGenerator = TowerGenerator.new()
	generator.generate_count = 3
	add_child(generator)
	autofree(generator)

	assert_eq(generator.get_child_count(), 3)
	for floor_index: int in range(generator.get_child_count()):
		var platform: Node = generator.get_child(floor_index)
		assert_true(platform.has_meta(GameConstants.FLOOR_INDEX_META_KEY))
		assert_eq(int(platform.get_meta(GameConstants.FLOOR_INDEX_META_KEY)), floor_index)


func test_prune_platforms_below_removes_offscreen_platforms() -> void:
	var generator: TowerGenerator = TowerGenerator.new()
	generator.generate_count = 5
	add_child(generator)
	autofree(generator)

	var cutoff_y: float = (generator.get_child(1) as Node2D).global_position.y
	var removed_count: int = generator.prune_platforms_below(cutoff_y)

	assert_eq(removed_count, 2)
	assert_eq(generator.get_child_count(), 3)
	for remaining: Node in generator.get_children():
		assert_lt((remaining as Node2D).global_position.y, cutoff_y)
	await get_tree().process_frame


func test_process_prunes_platforms_below_active_camera() -> void:
	GameState.restart()
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main: Node2D = main_scene.instantiate() as Node2D
	add_child(main)
	autofree(main)

	var generator: TowerGenerator = main.get_node("TowerGenerator") as TowerGenerator
	var camera: Camera2D = main.get_node("CameraRig") as Camera2D
	var initial_count: int = generator.get_child_count()

	camera.global_position.y = 0.0
	generator._process(1.0 / 60.0)

	assert_lt(generator.get_child_count(), initial_count)
	for remaining: Node in generator.get_children():
		assert_ne(int(remaining.get_meta(GameConstants.FLOOR_INDEX_META_KEY)), 0)
	await get_tree().process_frame
