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
