extends Camera2D

@export
var player_path: NodePath
@export
var initial_scroll_speed: float = GameConstants.CAMERA_INITIAL_SCROLL_SPEED
@export
var scroll_acceleration: float = GameConstants.CAMERA_SCROLL_ACCELERATION
@export
var follow_offset: float = GameConstants.CAMERA_FOLLOW_OFFSET
@export
var score_floor_height: float = GameConstants.SCORE_FLOOR_HEIGHT

var scroll_speed: float = GameConstants.CAMERA_INITIAL_SCROLL_SPEED
var starting_player_y: float = 0.0

@onready
var player: CharacterBody2D = get_node_or_null(player_path) as CharacterBody2D


func _ready() -> void:
	scroll_speed = initial_scroll_speed
	if player != null:
		starting_player_y = player.global_position.y


func _process(delta: float) -> void:
	if player == null or GameState.state == GameState.State.GAME_OVER:
		return

	scroll_speed += scroll_acceleration * delta
	var follow_y: float = player.global_position.y + follow_offset
	if follow_y < global_position.y and player.velocity.y < 0.0:
		global_position.y = follow_y
	else:
		global_position.y += scroll_speed * delta

	var floors_reached: int = int(
		floor(maxf(0.0, (starting_player_y - player.global_position.y) / score_floor_height))
	)
	GameState.update_floor(floors_reached)

	var viewport_half_height: float = (
		get_viewport_rect().size.y * GameConstants.VIEWPORT_CENTER_RATIO
	)
	var visible_top: float = global_position.y - viewport_half_height
	var visible_bottom: float = global_position.y + viewport_half_height
	if player.global_position.y < visible_top or player.global_position.y > visible_bottom:
		GameState.game_over()
