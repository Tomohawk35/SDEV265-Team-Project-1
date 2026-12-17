extends CanvasLayer
class_name PauseMenu

#signal resume_game

#@onready var menu = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ButtonContainer

@onready var resume_button: Button = %ResumeButton
@onready var settings_button: Button = %SettingsButton
@onready var main_menu_button: Button = %MainMenuButton
@onready var quit_button: Button = %QuitButton
@onready var pause_menu_container: VBoxContainer = %PauseMenuContainer

@onready var settings_container: VBoxContainer = %SettingsContainer
@onready var master_slider: HSlider = %MasterSlider
@onready var master_value_label: Label = %MasterValueLabel
@onready var bgm_slider: HSlider = %BGMSlider
@onready var bgm_value_label: Label = %BGMValueLabel
@onready var sfx_slider: HSlider = %SFXSlider
@onready var sfx_value_label: Label = %SFXValueLabel
@onready var settings_back_button: Button = %SettingsBackButton


func _ready():
	hide()
	resume_button.pressed.connect(_on_resume_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	quit_button.pressed.connect(quit_game)

	var master_value : float = AudioManager.get_master_volume()
	master_value_label.text = str(master_value)
	master_slider.value = master_value
	
	var bgm_value : float = AudioManager.get_bgm_volume()
	bgm_value_label.text = str(bgm_value)
	bgm_slider.value = bgm_value
	
	var sfx_value : float = AudioManager.get_sfx_volume()
	sfx_value_label.text = str(sfx_value)
	sfx_slider.value = sfx_value

	resume_button.mouse_entered.connect(_on_button_hover)
	settings_button.mouse_entered.connect(_on_button_hover)
	main_menu_button.mouse_entered.connect(_on_button_hover)
	quit_button.mouse_entered.connect(_on_button_hover)
	settings_back_button.mouse_entered.connect(_on_button_hover)
	bgm_slider.mouse_entered.connect(_on_button_hover)
	sfx_slider.mouse_entered.connect(_on_button_hover)
	master_slider.mouse_entered.connect(_on_button_hover)

	resume_button.pressed.connect(_on_button_click)
	settings_button.pressed.connect(_on_button_click)
	main_menu_button.pressed.connect(_on_button_click)
	quit_button.pressed.connect(_on_button_click)
	settings_back_button.pressed.connect(_on_button_click)
	bgm_slider.drag_started.connect(_on_button_click)
	sfx_slider.drag_started.connect(_on_button_click)
	master_slider.drag_started.connect(_on_button_click)

	settings_back_button.pressed.connect(_on_settings_back_button_pressed)
	bgm_slider.value_changed.connect(_on_bgm_slider_value_changed)
	sfx_slider.value_changed.connect(_on_sfx_slider_value_changed)
	master_slider.value_changed.connect(_on_master_slider_value_changed)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		if visible:
			resume_game()
		else:
			pause_game()

		get_viewport().set_input_as_handled()


func pause_game():
	AudioManager.open_menu_player.play()
	get_tree().paused = true
	show()
	resume_button.grab_focus()


func resume_game() -> void:
	AudioManager.close_menu_player.play()
	hide()
	get_tree().paused = false


func _on_resume_button_pressed() -> void:
	# AudioManager.select_player.play()
	resume_game()


func _on_settings_button_pressed() -> void:
	# AudioManager.select_player.play()
	settings_container.show()
	pause_menu_container.hide()


func _on_main_menu_button_pressed() -> void:
	# AudioManager.select_player.play()
	get_tree().paused = false
	GameManager.return_to_main_menu()


func quit_game() -> void:
	# AudioManager.select_player.play()
	get_tree().quit()


func _on_settings_back_button_pressed() -> void:
	AudioManager.close_menu_player.play()
	AudioManager.save_settings()
	settings_container.hide()
	pause_menu_container.show()


func _on_master_slider_value_changed(value: float) -> void:
	AudioManager.set_master_volume(value)
	master_value_label.text = str(value)


func _on_bgm_slider_value_changed(value: float) -> void:
	AudioManager.set_bgm_volume(value)
	bgm_value_label.text = str(value)


func _on_sfx_slider_value_changed(value: float) -> void:
	AudioManager.set_sfx_volume(value)
	sfx_value_label.text = str(value)


func _on_button_hover() -> void:
	AudioManager.button_hover_player.play()


func _on_button_click() -> void:
	AudioManager.button_click_player.play()
