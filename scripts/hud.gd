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


func _ready() -> void:
	GameState.changed.connect(_refresh)
	restart_button.pressed.connect(_restart)
	_refresh()


func _refresh() -> void:
	floor_label.text = GameConstants.FLOOR_LABEL_FORMAT % GameState.score
	combo_label.text = GameConstants.COMBO_LABEL_FORMAT % GameState.combo
	zone_label.text = GameState.zone_name()
	game_over_label.text = GameConstants.GAME_OVER_LABEL
	restart_button.text = GameConstants.RESTART_BUTTON_LABEL
	game_over_panel.visible = GameState.state == GameState.State.GAME_OVER


func _restart() -> void:
	GameState.restart()
	get_tree().reload_current_scene()
