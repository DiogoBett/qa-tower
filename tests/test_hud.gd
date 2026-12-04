extends GutTest

const HUD_SCENE: PackedScene = preload("res://scenes/hud.tscn")

var hud: CanvasLayer


func before_each() -> void:
	GameState.restart()
	hud = HUD_SCENE.instantiate() as CanvasLayer
	add_child(hud)
	autofree(hud)


func test_game_over_dialog_style_and_copy() -> void:
	GameState.game_over()

	var title: Label = hud.get_node("Control/GameOverPanel/PanelContent/GameOverLabel")
	var button: Button = hud.get_node("Control/GameOverPanel/PanelContent/RestartButton")
	var blink_tween: Tween = hud.get("game_over_blink_tween") as Tween

	assert_eq(title.text, GameConstants.GAME_OVER_LABEL)
	assert_eq(title.get_theme_color("font_color"), GameConstants.GAME_OVER_COLOR)
	assert_eq(button.text, GameConstants.RESTART_BUTTON_LABEL)
	assert_true(blink_tween.is_running())
