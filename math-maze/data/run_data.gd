extends Resource
class_name RunData

signal no_lives_left

@export var lives : int = 3
@export var correct_streak : int = 0
@export var level_runs : Dictionary[int, LevelRunData] = {}


func remove_life() -> void:
	lives -= 1
	if lives <= 0:
		no_lives_left.emit()


func add_score() -> void:
	if level_runs.is_empty():
		return
	var multiplier : float = (correct_streak / 5) + 1
	var points : int = roundi(10 * multiplier)
	level_runs.values().back().add_score(points)
	correct_streak += 1

func get_level_data() -> LevelRunData:
	if level_runs.is_empty():
		return null
	return level_runs.values().back()
