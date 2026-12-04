extends GutTest


func before_each() -> void:
	GameState.restart()


func test_scroll_speed_increases_with_floor_progress() -> void:
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main: Node2D = main_scene.instantiate() as Node2D
	add_child(main)
	autofree(main)

	var camera: Camera2D = main.get_node("CameraRig") as Camera2D
	var player: CharacterBody2D = main.get_node("Player") as CharacterBody2D
	var starting_player_y: float = float(camera.get("starting_player_y"))
	player.global_position.y = (starting_player_y - 20.0 * GameConstants.SCORE_FLOOR_HEIGHT)
	camera.global_position.y = player.global_position.y + GameConstants.CAMERA_FOLLOW_OFFSET

	camera._process(1.0 / 60.0)

	assert_eq(GameState.score, 20)
	assert_gt(float(camera.get("scroll_speed")), GameConstants.CAMERA_INITIAL_SCROLL_SPEED)


func test_stationary_player_loses_when_scrolled_off_screen() -> void:
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main: Node2D = main_scene.instantiate() as Node2D
	add_child(main)
	autofree(main)

	var camera: Camera2D = main.get_node("CameraRig") as Camera2D
	var initial_camera_y: float = camera.global_position.y
	for _step: int in range(60):
		camera._process(1.0)
		if GameState.state == GameState.State.GAME_OVER:
			break

	assert_gt(camera.global_position.y, initial_camera_y)
	assert_eq(GameState.state, GameState.State.GAME_OVER)


func test_camera_follows_upward_and_detects_a_fall_below_view() -> void:
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main: Node2D = main_scene.instantiate() as Node2D
	add_child(main)
	autofree(main)

	var camera: Camera2D = main.get_node("CameraRig") as Camera2D
	var player: CharacterBody2D = main.get_node("Player") as CharacterBody2D
	player.global_position.y = camera.global_position.y - 200.0
	player.velocity.y = -1.0
	var initial_camera_y: float = camera.global_position.y
	camera._process(1.0 / 60.0)

	assert_lt(camera.global_position.y, initial_camera_y)
	assert_almost_eq(
		camera.global_position.y,
		player.global_position.y + GameConstants.CAMERA_FOLLOW_OFFSET,
		0.01
	)

	player.global_position.y = camera.global_position.y + main.get_viewport_rect().size.y
	camera._process(1.0 / 60.0)
	assert_eq(GameState.state, GameState.State.GAME_OVER)
