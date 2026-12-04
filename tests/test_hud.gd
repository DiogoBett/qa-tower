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


func test_game_and_controls_panels_share_bottom_corner_dimensions() -> void:
	var game_panel: Control = hud.get_node("Control/GamePanel")
	var controls_panel: Control = hud.get_node("Control/ControlsPanel")

	assert_eq(game_panel.anchor_top, 1.0)
	assert_eq(game_panel.anchor_bottom, 1.0)
	assert_eq(controls_panel.anchor_top, 1.0)
	assert_eq(controls_panel.anchor_bottom, 1.0)
	assert_eq(
		game_panel.offset_right - game_panel.offset_left,
		controls_panel.offset_right - controls_panel.offset_left
	)
	assert_eq(
		game_panel.offset_bottom - game_panel.offset_top,
		controls_panel.offset_bottom - controls_panel.offset_top
	)
