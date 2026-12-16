extends Resource
class_name RunData

signal no_lives_left
signal life_lost(current_lives: int)

@export var lives : int = 3
@export var correct_streak : int = 0
@export var level_runs : Dictionary[int, LevelRunData] = {}


func _init() -> void:
	lives = 3
	correct_streak = 0
	level_runs = {}
	level_runs[1] = LevelRunData.new()


func remove_life() -> void:
	lives -= 1
	correct_streak = 0
	life_lost.emit(lives)
	if lives <= 0:
		no_lives_left.emit()


func add_score() -> void:
	if level_runs.is_empty():
		return
	var multiplier : float = (float(correct_streak) / 5) + 1
	var points : int = roundi(10 * multiplier)
	level_runs.values().back().add_score(points)
	correct_streak += 1


func get_level_data() -> LevelRunData:
	if level_runs.is_empty():
		return null
	return level_runs.values().back()


func get_current_level() -> int:
	return level_runs.keys().back()


func get_current_level_score() -> int:
	return level_runs.values().back().score


func get_total_score() -> int: 
	var total_score : int = 0
	for level_data : LevelRunData in level_runs.values():
		total_score += level_data.score
	return total_score


func next_level() -> void:
	var next_level_idx : int = level_runs.keys().back() + 1
	level_runs[next_level_idx] = LevelRunData.new()
