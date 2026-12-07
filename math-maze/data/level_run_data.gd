extends Resource
class_name LevelRunData

signal key_gained(key_count: int)
signal key_lost(key_count: int)
signal score_changed(new_score: int)

@export var score : int = 0
@export var time : float = 0
@export var keys : int = 0


func add_score(value: int) -> void:
	score += value
	score_changed.emit(score)


func store_time(value: float) -> void:
	time = value


func add_key() -> void:
	keys += 1
	key_gained.emit(keys)


func has_key() -> bool:
	return keys > 0


func remove_key() -> void:
	if keys <= 0:
		return
	keys -= 1
	key_lost.emit(keys)
