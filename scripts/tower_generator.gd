class_name TowerGenerator
extends Node2D

@export
var seed_value: int = GameConstants.TOWER_SEED
@export_range(
	GameConstants.MINIMUM_PLATFORM_COUNT,
	GameConstants.MAXIMUM_PLATFORM_COUNT,
	GameConstants.PLATFORM_COUNT_STEP
)
var generate_count: int = GameConstants.INITIAL_PLATFORM_COUNT
@export
var first_platform_position: Vector2 = GameConstants.FIRST_PLATFORM_POSITION
@export
var platform_scene: PackedScene = preload(GameConstants.PLATFORM_SCENE_PATH)

var random: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	generate_tower(generate_count)


func _process(_delta: float) -> void:
	if GameState.state == GameState.State.GAME_OVER:
		return

	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera == null:
		return

	var visible_bottom: float = (
		camera.global_position.y + get_viewport_rect().size.y * GameConstants.VIEWPORT_CENTER_RATIO
	)
	prune_platforms_below(visible_bottom)


func prune_platforms_below(bottom_y: float) -> int:
	var removed_count: int = 0
	for child: Node in get_children():
		var platform: Node2D = child as Node2D
		if platform != null and platform.global_position.y >= bottom_y:
			remove_child(platform)
			platform.queue_free()
			removed_count += 1
	return removed_count


func minimum_jump_height() -> float:
	return (
		GameConstants.PLAYER_BASE_JUMP_VELOCITY * GameConstants.PLAYER_BASE_JUMP_VELOCITY / (
			2.0 * GameConstants.PLAYER_GRAVITY
		)
	)


func generate_platform_positions(floor_count: int) -> Array[Vector2]:
	var positions: Array[Vector2] = []
	if floor_count <= 0:
		return positions

	random.seed = seed_value
	var current_position: Vector2 = first_platform_position
	var maximum_gap: float = (
		minimum_jump_height() * GameConstants.MAXIMUM_PLATFORM_GAP_RATIO * GameConstants.PLATFORM_GAP_SAFETY_FACTOR
	)
	var minimum_gap: float = maximum_gap * GameConstants.MINIMUM_PLATFORM_GAP_RATIO
	var viewport_width: float = float(
		ProjectSettings.get_setting("display/window/size/viewport_width")
	)

	for floor_index: int in range(floor_count):
		if floor_index > 0:
			current_position.y -= random.randf_range(minimum_gap, maximum_gap)
			current_position.x = random.randf_range(
				GameConstants.PLATFORM_HORIZONTAL_MARGIN,
				viewport_width - GameConstants.PLATFORM_HORIZONTAL_MARGIN
			)
		positions.append(current_position)
	return positions


func generate_tower(floor_count: int) -> void:
	if platform_scene == null:
		push_error(GameConstants.MISSING_PLATFORM_SCENE_ERROR)
		return

	var positions: Array[Vector2] = generate_platform_positions(floor_count)
	for floor_index: int in range(positions.size()):
		var platform_node: Node = platform_scene.instantiate()
		var platform: Node2D = platform_node as Node2D
		if platform == null:
			push_error(GameConstants.INVALID_PLATFORM_ROOT_ERROR)
			platform_node.free()
			continue
		platform.position = positions[floor_index]
		platform.set_meta(GameConstants.FLOOR_INDEX_META_KEY, floor_index)
		add_child(platform)
