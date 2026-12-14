class_name GameConstants
extends RefCounted

const INPUT_ACTION_MOVE_LEFT: StringName = &"move_left"
const INPUT_ACTION_MOVE_RIGHT: StringName = &"move_right"
const INPUT_ACTION_JUMP: StringName = &"jump"

const PLAYER_GRAVITY: float = 1600.0
const PLAYER_BASE_JUMP_VELOCITY: float = 620.0
const PLAYER_MAX_JUMP_VELOCITY: float = 900.0
const PLAYER_MAX_HORIZONTAL_SPEED: float = 400.0
const PLAYER_HORIZONTAL_ACCELERATION: float = 2200.0
const PLAYER_HORIZONTAL_FRICTION: float = 2600.0
const PLAYER_WALL_MARGIN: float = 12.0

const TOWER_SEED: int = 4701
const INITIAL_PLATFORM_COUNT: int = 120
const MINIMUM_PLATFORM_COUNT: int = 1
const MAXIMUM_PLATFORM_COUNT: int = 2000
const PLATFORM_COUNT_STEP: int = 1
const FIRST_PLATFORM_POSITION: Vector2 = Vector2(480.0, 480.0)
const PLATFORM_SCENE_PATH: String = "res://scenes/platform.tscn"
const PLATFORM_HORIZONTAL_MARGIN: float = 80.0
const PLATFORM_HALF_HEIGHT: float = 7.0
const FLOOR_INDEX_META_KEY: StringName = &"floor_index"
const MINIMUM_PLATFORM_GAP_RATIO: float = 0.55
const MAXIMUM_PLATFORM_GAP_RATIO: float = 0.8
const PLATFORM_GAP_SAFETY_FACTOR: float = 0.99
const MISSING_PLATFORM_SCENE_ERROR: String = "TowerGenerator requires a platform scene."
const INVALID_PLATFORM_ROOT_ERROR: String = "The platform scene root must be a Node2D."

const CAMERA_INITIAL_SCROLL_SPEED: float = 14.0
const CAMERA_SCROLL_ACCELERATION: float = 0.15
const CAMERA_SCROLL_SPEED_PER_FLOOR: float = 0.5
const CAMERA_FOLLOW_OFFSET: float = 100.0
const SCORE_FLOOR_HEIGHT: float = 80.0
const VIEWPORT_CENTER_RATIO: float = 0.5

const UNIT_ZONE_FLOOR_LIMIT: int = 20
const INTEGRATION_ZONE_FLOOR_LIMIT: int = 50
const UNIT_ZONE_NAME: String = "Unit"
const INTEGRATION_ZONE_NAME: String = "Integration"
const END_TO_END_ZONE_NAME: String = "End-to-End"
const UNIT_ZONE_COLOR: Color = Color(0.3, 0.85, 0.52, 1.0)
const INTEGRATION_ZONE_COLOR: Color = Color(1.0, 0.72, 0.24, 1.0)
const END_TO_END_ZONE_COLOR: Color = Color(1.0, 0.38, 0.4, 1.0)

const GAME_TITLE_LABEL: String = "Game"
const GAME_FLOOR_LABEL: String = "Floor"
const GAME_COMBO_LABEL: String = "Combo"
const GAME_DIFFICULTY_LABEL: String = "Difficulty"
const COMBO_VALUE_FORMAT: String = "x%d"
const GAME_OVER_LABEL: String = "Game Over"
const GAME_OVER_COLOR: Color = Color(1.0, 0.25, 0.3, 1.0)
const GAME_OVER_BLINK_MIN_ALPHA: float = 0.15
const GAME_OVER_BLINK_DURATION: float = 0.35
const RESTART_BUTTON_LABEL: String = "Play Again"
const CONTROLS_TITLE_LABEL: String = "Controls"
const CONTROL_LEFT_LABEL: String = "Left"
const CONTROL_RIGHT_LABEL: String = "Right"
const CONTROL_JUMP_LABEL: String = "Jump"
const CONTROL_LEFT_KEY_LABEL: String = "A"
const CONTROL_RIGHT_KEY_LABEL: String = "D"
const CONTROL_JUMP_KEY_LABEL: String = "SPACE"
const INITIAL_SCORE: int = 0
const INITIAL_COMBO: int = 0
const INITIAL_FLOOR_INDEX: int = 0
