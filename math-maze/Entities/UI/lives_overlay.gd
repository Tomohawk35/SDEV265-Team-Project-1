extends PanelContainer

# using export to not pathfind
@export var full_heart: Texture2D
@export var empty_heart: Texture2D

@onready var hearts: Array[TextureRect] = [
	$MarginContainer/HBoxContainer/Heart1,
	$MarginContainer/HBoxContainer/Heart2,
	$MarginContainer/HBoxContainer/Heart3
]

# update_lives holds the empty and full real time - to show empty, change (3) to (2) during test phase.
func _ready() -> void:
	GameManager.run_data.life_lost.connect(_on_life_lost)
	update_lives(GameManager.run_data.lives)

# incase hearts are unable to be located
func update_lives(current_lives: int) -> void:
	if full_heart == null or empty_heart == null:
		push_warning("Heart textures have not been assigned!")
		return

	for i in range(hearts.size()):
		if i < current_lives:
			hearts[i].texture = full_heart
		else:
			hearts[i].texture = empty_heart


func _on_life_lost(lives: int) -> void:
	update_lives(lives)
