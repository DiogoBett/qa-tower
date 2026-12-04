extends Node

signal changed

enum State { PLAYING, GAME_OVER }

var score: int = 0
var combo: int = 0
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
	score = 0
	combo = 0
	state = State.PLAYING
	changed.emit()


func zone_name() -> String:
	if score < 20:
		return "Unit"
	if score < 50:
		return "Integration"
	return "End-to-End"
