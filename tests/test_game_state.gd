extends GutTest


func before_each() -> void:
	GameState.restart()


func test_score_only_advances() -> void:
	GameState.update_floor(3)
	GameState.update_floor(5)
	GameState.update_floor(4)

	assert_eq(GameState.score, 5)


func test_combo_resets_on_regular_landing() -> void:
	GameState.register_landing(2)
	assert_eq(GameState.combo, 1)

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
