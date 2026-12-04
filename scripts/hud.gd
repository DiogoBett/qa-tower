extends CanvasLayer

@onready
var floor_label: Label = $Control/FloorLabel
@onready
var combo_label: Label = $Control/ComboLabel
@onready
var zone_label: Label = $Control/ZoneLabel
@onready
var game_over_panel: PanelContainer = $Control/GameOverPanel
@onready
var game_over_label: Label = $Control/GameOverPanel/PanelContent/GameOverLabel
@onready
var restart_button: Button = $Control/GameOverPanel/PanelContent/RestartButton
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


func _ready() -> void:
	GameState.changed.connect(_refresh)
	restart_button.pressed.connect(_restart)
	_setup_controls()
	_refresh()


func _refresh() -> void:
	floor_label.text = GameConstants.FLOOR_LABEL_FORMAT % GameState.score
	combo_label.text = GameConstants.COMBO_LABEL_FORMAT % GameState.combo
	zone_label.text = GameState.zone_name()
	zone_label.add_theme_color_override("font_color", GameState.zone_color())
	game_over_label.text = GameConstants.GAME_OVER_LABEL
	restart_button.text = GameConstants.RESTART_BUTTON_LABEL
	game_over_panel.visible = GameState.state == GameState.State.GAME_OVER


func _setup_controls() -> void:
	controls_title_label.text = GameConstants.CONTROLS_TITLE_LABEL
	left_action_label.text = GameConstants.CONTROL_LEFT_LABEL
	right_action_label.text = GameConstants.CONTROL_RIGHT_LABEL
	jump_action_label.text = GameConstants.CONTROL_JUMP_LABEL
	left_key_label.text = GameConstants.CONTROL_LEFT_KEY_LABEL
	right_key_label.text = GameConstants.CONTROL_RIGHT_KEY_LABEL
	jump_key_label.text = GameConstants.CONTROL_JUMP_KEY_LABEL


func _restart() -> void:
	GameState.restart()
	get_tree().reload_current_scene()
