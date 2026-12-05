extends CanvasLayer

@onready var lives_overlay = $HUD/MarginContainer/HBoxContainer/LeftHUD/LivesOverlay
@onready var key_overlay = $HUD/MarginContainer/HBoxContainer/RightHUD/KeyOverlay
@onready var score_overlay = $HUD/MarginContainer/HBoxContainer/RightHUD/ScoreOverlay

# Lives management
func update_lives(current_lives: int) -> void:
	lives_overlay.update_lives(current_lives)

# Score management
func update_score(current_score: int) -> void:
	score_overlay.update_score(current_score)

# Key management
func update_keys(current_keys: int) -> void:
	key_overlay.update_keys(current_keys)

func add_key() -> void:
	key_overlay.add_key()

func use_key() -> bool:
	return key_overlay.use_key()

func get_key_count() -> int:
	return key_overlay.get_key_count()

# HUD visibility
func show_hud() -> void:
	$HUD.show()

func hide_hud() -> void:
	$HUD.hide()

# Reset the HUD for a new game
func reset_hud(starting_lives: int = 3) -> void:
	update_lives(starting_lives)
	update_score(0)
	key_overlay.reset_keys()
