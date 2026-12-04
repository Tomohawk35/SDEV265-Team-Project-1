# Nothing is working - use as placeholder 

extends Control

# Button references
@onready var button_container: VBoxContainer = $CenterContainer/MarginContainer/VBoxContainer/ButtonContainer

@onready var new_game_button: Button = button_container.get_node("NewGameButton")
@onready var high_score_button: Button = button_container.get_node("HighScoreButton")
@onready var credits_button: Button = button_container.get_node("CreditsButton")
@onready var settings_button: Button = button_container.get_node("SettingsButton")
@onready var quit_button: Button = button_container.get_node("QuitButton")

func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Connect button signals
	new_game_button.pressed.connect(_on_new_game_pressed)
	high_score_button.pressed.connect(_on_high_score_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

# I need to connect each button later

# New Game
func _on_new_game_pressed() -> void:
	print("New Game selected")


# High Scores
func _on_high_score_pressed() -> void:
	print("High Scores selected")


# Credits
func _on_credits_pressed() -> void:
	print("Credits selected")


# Settings
func _on_settings_pressed() -> void:
	print("Settings selected")


# Quit Game
func _on_quit_pressed() -> void:
	get_tree().quit()
