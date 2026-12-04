class_name TowerGenerator
extends Node2D

@export var seed_value: int = 4701
@export_range(1, 2000, 1) var generate_count: int = 120
@export var first_platform_position: Vector2 = Vector2(480.0, 480.0)
@export var platform_scene: PackedScene = preload("res://scenes/platform.tscn")

var random: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	generate_tower(generate_count)


func minimum_jump_height() -> float:
	return 620.0 * 620.0 / (2.0 * 1600.0)


func generate_platform_positions(floor_count: int) -> Array[Vector2]:
	var positions: Array[Vector2] = []
	if floor_count <= 0:
		return positions

	random.seed = seed_value
	var current_position: Vector2 = first_platform_position
	var maximum_gap: float = minimum_jump_height() * 0.8 * 0.99
	var minimum_gap: float = maximum_gap * 0.55

	for floor_index: int in range(floor_count):
		if floor_index > 0:
			current_position.y -= random.randf_range(minimum_gap, maximum_gap)
			current_position.x = random.randf_range(80.0, 880.0)
		positions.append(current_position)
	return positions


func generate_tower(floor_count: int) -> void:
	if platform_scene == null:
		push_error("TowerGenerator requires a platform scene.")
		return

	var positions: Array[Vector2] = generate_platform_positions(floor_count)
	for floor_index: int in range(positions.size()):
		var platform_node: Node = platform_scene.instantiate()
		var platform: Node2D = platform_node as Node2D
		if platform == null:
			push_error("The platform scene root must be a Node2D.")
			platform_node.free()
			continue
		platform.position = positions[floor_index]
		platform.set_meta("floor_index", floor_index)
		add_child(platform)
