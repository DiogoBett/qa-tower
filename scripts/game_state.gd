extends Node

signal changed

enum State {PLAYING, GAME_OVER}

var score: int = GameConstants.INITIAL_SCORE
var combo: int = GameConstants.INITIAL_COMBO
var state: State = State.PLAYING


func update_floor(floor_number: int) -> void:
	if floor_number > score:
		score = floor_number
		changed.emit()


func register_landing(skipped_platforms: int) -> void:
	if skipped_platforms > 0:
		combo += 1
	else:
		combo = 0
	changed.emit()


func game_over() -> void:
	if state != State.GAME_OVER:
		state = State.GAME_OVER
		changed.emit()


func restart() -> void:
	score = GameConstants.INITIAL_SCORE
	combo = GameConstants.INITIAL_COMBO
	state = State.PLAYING
	changed.emit()


func zone_name() -> String:
	if score < GameConstants.UNIT_ZONE_FLOOR_LIMIT:
		return GameConstants.UNIT_ZONE_NAME
	if score < GameConstants.INTEGRATION_ZONE_FLOOR_LIMIT:
		return GameConstants.INTEGRATION_ZONE_NAME
	return GameConstants.END_TO_END_ZONE_NAME


func zone_color() -> Color:
	if score < GameConstants.UNIT_ZONE_FLOOR_LIMIT:
		return GameConstants.UNIT_ZONE_COLOR
	if score < GameConstants.INTEGRATION_ZONE_FLOOR_LIMIT:
		return GameConstants.INTEGRATION_ZONE_COLOR
	return GameConstants.END_TO_END_ZONE_COLOR
