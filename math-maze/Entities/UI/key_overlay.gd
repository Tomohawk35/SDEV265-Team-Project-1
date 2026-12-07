extends PanelContainer

#signal key_count_changed(count: int)

@onready var green_key_count: Label = $MarginContainer/GreenKeyContainer/GreenKeyCount

var green_keys: int = 0


func _ready() -> void:
	GameManager.run_data.get_level_data().key_gained.connect(_update_key_counter)
	GameManager.run_data.get_level_data().key_lost.connect(_update_key_counter)
	_update_key_counter(GameManager.run_data.get_level_data().keys)


func _update_key_counter(key_count: int) -> void:
	green_key_count.text = "x " + str(key_count)
