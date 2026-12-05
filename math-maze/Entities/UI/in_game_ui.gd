extends CanvasLayer

@onready var lives_overlay = $HUD/MarginContainer/HBoxContainer/LeftHUD/LivesOverlay
@onready var key_overlay = $HUD/MarginContainer/HBoxContainer/RightHUD/KeyOverlay
@onready var score_overlay = $HUD/MarginContainer/HBoxContainer/RightHUD/ScoreOverlay


func update_lives(current_lives: int) -> void:
	lives_overlay.update_lives(current_lives)


func update_score(current_score: int) -> void:
	score_overlay.update_score(current_score)


func show_hud() -> void:
	$HUD.show()


func hide_hud() -> void:
	$HUD.hide()
