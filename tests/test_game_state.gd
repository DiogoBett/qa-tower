extends GutTest


func before_each() -> void:
	GameState.restart()


func test_score_only_advances() -> void:
	GameState.update_floor(3)
	GameState.update_floor(5)
	GameState.update_floor(4)

	assert_eq(GameState.score, 5)


func test_zone_color_matches_difficulty() -> void:
	assert_eq(GameState.zone_color(), GameConstants.UNIT_ZONE_COLOR)

	GameState.update_floor(GameConstants.UNIT_ZONE_FLOOR_LIMIT)
	assert_eq(GameState.zone_color(), GameConstants.INTEGRATION_ZONE_COLOR)

	GameState.update_floor(GameConstants.INTEGRATION_ZONE_FLOOR_LIMIT)
	assert_eq(GameState.zone_color(), GameConstants.END_TO_END_ZONE_COLOR)


func test_zone_names_change_at_exact_floor_boundaries() -> void:
	assert_eq(GameState.zone_name(), GameConstants.UNIT_ZONE_NAME)

	GameState.update_floor(GameConstants.UNIT_ZONE_FLOOR_LIMIT - 1)
	assert_eq(GameState.zone_name(), GameConstants.UNIT_ZONE_NAME)
	GameState.update_floor(GameConstants.UNIT_ZONE_FLOOR_LIMIT)
	assert_eq(GameState.zone_name(), GameConstants.INTEGRATION_ZONE_NAME)

	GameState.update_floor(GameConstants.INTEGRATION_ZONE_FLOOR_LIMIT - 1)
	assert_eq(GameState.zone_name(), GameConstants.INTEGRATION_ZONE_NAME)
	GameState.update_floor(GameConstants.INTEGRATION_ZONE_FLOOR_LIMIT)
	assert_eq(GameState.zone_name(), GameConstants.END_TO_END_ZONE_NAME)


func test_combo_resets_on_regular_landing() -> void:
	GameState.register_landing(2)
	assert_eq(GameState.combo, 1)
	GameState.register_landing(1)
	assert_eq(GameState.combo, 2)

	GameState.register_landing(0)
	assert_eq(GameState.combo, 0)


func test_game_over_and_restart() -> void:
	GameState.update_floor(8)
	GameState.register_landing(1)
	GameState.game_over()

	assert_eq(GameState.state, GameState.State.GAME_OVER)

	GameState.restart()
	assert_eq(GameState.state, GameState.State.PLAYING)
	assert_eq(GameState.score, 0)
	assert_eq(GameState.combo, 0)
