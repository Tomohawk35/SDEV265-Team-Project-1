extends Resource
class_name LevelRunData

@export var score : int = 0
@export var time : float = 0
@export var keys : int = 0


func add_score(value: int) -> void:
	score += value


func store_time(value: float) -> void:
	time = value


func add_key() -> void:
	keys += 1


func has_key() -> bool:
	return keys > 0


func remove_key() -> void:
	if keys <= 0:
		return
	keys -= 1
