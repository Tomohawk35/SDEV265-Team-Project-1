extends PanelContainer

signal key_count_changed(count: int)

@onready var green_key_count: Label = $MarginContainer/VBoxContainer/GreenKeyContainer/GreenKeyCount

var green_keys: int = 0


func _ready() -> void:
	add_to_group("key_overlay")
	update_display()


func add_key() -> void:
	green_keys += 1
	update_display()


func use_key() -> bool:
	if green_keys <= 0:
		return false

	green_keys -= 1
	update_display()
	return true


func get_key_count() -> int:
	return green_keys


func update_display() -> void:
	green_key_count.text = "x " + str(green_keys)
	key_count_changed.emit(green_keys)


func reset_keys() -> void:
	green_keys = 0
	update_display()


func update_keys(current_keys: int) -> void:
	green_keys = maxi(0, current_keys)
	update_display()
