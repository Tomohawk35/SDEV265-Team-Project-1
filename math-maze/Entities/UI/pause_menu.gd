extends CanvasLayer
class_name PauseMenu

signal resume_game

@onready var menu = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ButtonContainer

@onready var resume_button: Button = %ResumeButton
@onready var settings_button: Button = %SettingsButton
@onready var new_game_button: Button = %NewGameButton
@onready var quit_button: Button = %QuitButton


func _ready():
	hide()
	resume_button.pressed.connect(_on_resume_button_pressed)
	settings_button.pressed.connect(open_settings)
	new_game_button.pressed.connect(new_game)
	quit_button.pressed.connect(quit_game)


#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("ui_cancel"):
		#if visible:
			#resume_game()
		#else:
			#pause_game()
#
		#get_viewport().set_input_as_handled()


func pause_game():
	get_tree().paused = true
	show()
	resume_button.grab_focus()


func _on_resume_button_pressed() -> void:
	resume_game.emit()


func open_settings():
	print("Settings coming soon!")


func new_game():
	GameManager.new_game()


func quit_game():
	get_tree().quit()
