extends GutTest


func before_each() -> void:
	GameState.restart()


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
