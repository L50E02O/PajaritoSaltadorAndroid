class_name ScoreManager
extends RefCounted
## Gestiona puntuación actual y récord histórico.

signal score_changed(new_score: int)
signal high_score_changed(new_high_score: int)

var score: int = 0
var high_score: int = 0


func set_high_score(value: int) -> void:
	high_score = maxi(0, value)


func reset_score() -> void:
	score = 0
	score_changed.emit(score)


func add_point() -> int:
	score += 1
	score_changed.emit(score)
	return score


func commit_high_score() -> bool:
	if score > high_score:
		high_score = score
		high_score_changed.emit(high_score)
		return true
	return false
