class_name PlayerController
extends CharacterBody2D

@export
var gravity: float = GameConstants.PLAYER_GRAVITY
@export
var base_jump_velocity: float = GameConstants.PLAYER_BASE_JUMP_VELOCITY
@export
var max_jump_velocity: float = GameConstants.PLAYER_MAX_JUMP_VELOCITY
@export
var max_horizontal_speed: float = GameConstants.PLAYER_MAX_HORIZONTAL_SPEED
@export
var horizontal_acceleration: float = GameConstants.PLAYER_HORIZONTAL_ACCELERATION
@export
var horizontal_friction: float = GameConstants.PLAYER_HORIZONTAL_FRICTION
@export
var wall_margin: float = GameConstants.PLAYER_WALL_MARGIN

var previous_on_floor: bool = false
var last_floor_index: int = GameConstants.INITIAL_FLOOR_INDEX

@onready
var visual: Sprite2D = get_node_or_null("Visual") as Sprite2D


func _physics_process(delta: float) -> void:
	if GameState.state == GameState.State.GAME_OVER:
		return

	if Input.is_action_just_pressed(GameConstants.INPUT_ACTION_JUMP) and is_on_floor():
		start_jump()

	var direction: float = Input.get_axis(
		GameConstants.INPUT_ACTION_MOVE_LEFT,
		GameConstants.INPUT_ACTION_MOVE_RIGHT
	)
	apply_horizontal_input(direction, delta)
	_update_visual_facing()
	velocity.y += gravity * delta
	move_and_slide()
	_bounce_at_screen_edges()
	_track_landing()


func apply_horizontal_input(direction: float, delta: float) -> void:
	if not is_zero_approx(direction):
		velocity.x = move_toward(
			velocity.x,
			direction * max_horizontal_speed,
			horizontal_acceleration * delta
		)
	else:
		velocity.x = move_toward(velocity.x, 0.0, horizontal_friction * delta)


func jump_velocity_for_speed() -> float:
	var speed_ratio: float = clampf(absf(velocity.x) / max_horizontal_speed, 0.0, 1.0)
	return lerpf(base_jump_velocity, max_jump_velocity, speed_ratio)


func start_jump() -> void:
	velocity.y = -jump_velocity_for_speed()


func minimum_jump_height() -> float:
	return base_jump_velocity * base_jump_velocity / (2.0 * gravity)


func _update_visual_facing() -> void:
	if visual == null:
		return
	if velocity.x < -1.0:
		visual.flip_h = true
	elif velocity.x > 1.0:
		visual.flip_h = false


func _bounce_at_screen_edges() -> void:
	var screen_width: float = get_viewport_rect().size.x
	if global_position.x < wall_margin:
		global_position.x = wall_margin
		velocity.x = absf(velocity.x)
	elif global_position.x > screen_width - wall_margin:
		global_position.x = screen_width - wall_margin
		velocity.x = -absf(velocity.x)


func _track_landing() -> void:
	var on_floor_now: bool = is_on_floor()
	if on_floor_now and not previous_on_floor:
		for collision_index: int in range(get_slide_collision_count()):
			var collider: Object = get_slide_collision(collision_index).get_collider()
			if collider.has_meta(GameConstants.FLOOR_INDEX_META_KEY):
				var floor_index: int = int(collider.get_meta(GameConstants.FLOOR_INDEX_META_KEY))
				GameState.register_landing(maxi(0, floor_index - last_floor_index - 1))
				GameState.update_floor(floor_index)
				last_floor_index = floor_index
				break
	previous_on_floor = on_floor_now
