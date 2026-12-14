extends CanvasLayer

@onready
var game_title_label: Label = $Control/GamePanel/PanelContent/GameTitle
@onready
var floor_name_label: Label = $Control/GamePanel/PanelContent/FloorRow/FloorNameLabel
@onready
var floor_value_label: Label = $Control/GamePanel/PanelContent/FloorRow/FloorValue/FloorValueLabel
@onready
var combo_name_label: Label = $Control/GamePanel/PanelContent/ComboRow/ComboNameLabel
@onready
var combo_value_label: Label = $Control/GamePanel/PanelContent/ComboRow/ComboValue/ComboValueLabel
@onready
var difficulty_name_label: Label = (
	$Control/GamePanel/PanelContent/DifficultyRow/DifficultyNameLabel
)
@onready
var zone_label: Label = ($Control/GamePanel/PanelContent/DifficultyRow/ZoneValue/ZoneLabel)
@onready
var game_over_panel: PanelContainer = $Control/GameOverPanel
@onready
var game_over_label: Label = $Control/GameOverPanel/PanelContent/GameOverLabel
@onready
var restart_button: Button = $Control/GameOverPanel/PanelContent/RestartButton
@onready
var controls_panel: PanelContainer = $Control/ControlsPanel
@onready
var touch_controls: Node2D = get_node_or_null("TouchControls") as Node2D
@onready
var controls_title_label: Label = $Control/ControlsPanel/PanelContent/ControlsTitle
@onready
var left_action_label: Label = $Control/ControlsPanel/PanelContent/LeftRow/LeftActionLabel
@onready
var right_action_label: Label = $Control/ControlsPanel/PanelContent/RightRow/RightActionLabel
@onready
var jump_action_label: Label = $Control/ControlsPanel/PanelContent/JumpRow/JumpActionLabel
@onready
var left_key_label: Label = $Control/ControlsPanel/PanelContent/LeftRow/LeftKey/LeftKeyLabel
@onready
var right_key_label: Label = $Control/ControlsPanel/PanelContent/RightRow/RightKey/RightKeyLabel
@onready
var jump_key_label: Label = $Control/ControlsPanel/PanelContent/JumpRow/JumpKey/JumpKeyLabel

var game_over_blink_tween: Tween


func _ready() -> void:
	GameState.changed.connect(_refresh)
	restart_button.pressed.connect(_restart)
	_setup_game()
	_setup_controls()
	_refresh()


func _refresh() -> void:
	floor_value_label.text = str(GameState.score)
	combo_value_label.text = GameConstants.COMBO_VALUE_FORMAT % GameState.combo
	zone_label.text = GameState.zone_name()
	zone_label.add_theme_color_override("font_color", GameState.zone_color())
	game_over_label.text = GameConstants.GAME_OVER_LABEL
	game_over_label.add_theme_color_override("font_color", GameConstants.GAME_OVER_COLOR)
	restart_button.text = GameConstants.RESTART_BUTTON_LABEL
	game_over_panel.visible = GameState.state == GameState.State.GAME_OVER
	if touch_controls != null:
		touch_controls.visible = not game_over_panel.visible
	if game_over_panel.visible:
		_start_game_over_blink()
	else:
		_stop_game_over_blink()


func _setup_game() -> void:
	game_title_label.text = GameConstants.GAME_TITLE_LABEL
	floor_name_label.text = GameConstants.GAME_FLOOR_LABEL
	combo_name_label.text = GameConstants.GAME_COMBO_LABEL
	difficulty_name_label.text = GameConstants.GAME_DIFFICULTY_LABEL


func _setup_controls() -> void:
	controls_panel.visible = not _is_touch_device()
	controls_title_label.text = GameConstants.CONTROLS_TITLE_LABEL
	left_action_label.text = GameConstants.CONTROL_LEFT_LABEL
	right_action_label.text = GameConstants.CONTROL_RIGHT_LABEL
	jump_action_label.text = GameConstants.CONTROL_JUMP_LABEL
	left_key_label.text = GameConstants.CONTROL_LEFT_KEY_LABEL
	right_key_label.text = GameConstants.CONTROL_RIGHT_KEY_LABEL
	jump_key_label.text = GameConstants.CONTROL_JUMP_KEY_LABEL


func _start_game_over_blink() -> void:
	if game_over_blink_tween != null and game_over_blink_tween.is_running():
		return

	game_over_label.modulate.a = 1.0
	game_over_blink_tween = create_tween().set_loops()
	game_over_blink_tween.tween_property(
		game_over_label,
		"modulate:a",
		GameConstants.GAME_OVER_BLINK_MIN_ALPHA,
		GameConstants.GAME_OVER_BLINK_DURATION
	)
	game_over_blink_tween.tween_property(
		game_over_label,
		"modulate:a",
		1.0,
		GameConstants.GAME_OVER_BLINK_DURATION
	)


func _stop_game_over_blink() -> void:
	if game_over_blink_tween != null:
		game_over_blink_tween.kill()
		game_over_blink_tween = null
	game_over_label.modulate.a = 1.0


func _is_touch_device() -> bool:
	return DisplayServer.is_touchscreen_available()


func _restart() -> void:
	GameState.restart()
	get_tree().reload_current_scene()
