extends Control


@onready var menu_container: CenterContainer = %MenuContainer
@onready var main_button_container: VBoxContainer = %MainButtonContainer
@onready var new_game_button: Button = %NewGameButton
@onready var high_score_button: Button = %HighScoreButton
@onready var credits_button: Button = %CreditsButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton

@onready var game_mode_button_container: VBoxContainer = %GameModeButtonContainer
@onready var normal_mode_button: Button = %NormalModeButton
@onready var endless_mode_button: Button = %EndlessModeButton
@onready var mode_back_button: Button = %ModeBackButton

@onready var settings_container: VBoxContainer = %SettingsContainer
@onready var master_slider: HSlider = %MasterSlider
@onready var master_value_label: Label = %MasterValueLabel
@onready var bgm_slider: HSlider = %BGMSlider
@onready var bgm_value_label: Label = %BGMValueLabel
@onready var sfx_slider: HSlider = $SettingsContainer/HBoxContainer2/SFXSlider
@onready var sfx_value_label: Label = %SFXValueLabel
@onready var settings_back_button: Button = %SettingsBackButton

@onready var credits_container: VBoxContainer = %CreditsContainer
@onready var credits_back_button: Button = %CreditsBackButton
@onready var footer: Label = %Footer


func _ready() -> void:
	footer.text = "VERSION " + str(ProjectSettings.get_setting("application/config/version"))
	menu_container.show()
	settings_container.hide()
	credits_container.hide()
	game_mode_button_container.hide()
	
	var master_value : float = AudioManager.get_master_volume()
	master_value_label.text = str(master_value)
	master_slider.value = master_value
	
	var bgm_value : float = AudioManager.get_bgm_volume()
	bgm_value_label.text = str(bgm_value)
	bgm_slider.value = bgm_value
	
	var sfx_value : float = AudioManager.get_sfx_volume()
	sfx_value_label.text = str(sfx_value)
	sfx_slider.value = sfx_value

	new_game_button.mouse_entered.connect(_on_button_hover)
	high_score_button.mouse_entered.connect(_on_button_hover)
	credits_button.mouse_entered.connect(_on_button_hover)
	settings_button.mouse_entered.connect(_on_button_hover)
	quit_button.mouse_entered.connect(_on_button_hover)
	normal_mode_button.mouse_entered.connect(_on_button_hover)
	endless_mode_button.mouse_entered.connect(_on_button_hover)
	mode_back_button.mouse_entered.connect(_on_button_hover)
	settings_back_button.mouse_entered.connect(_on_button_hover)
	bgm_slider.mouse_entered.connect(_on_button_hover)
	sfx_slider.mouse_entered.connect(_on_button_hover)
	master_slider.mouse_entered.connect(_on_button_hover)
	
	new_game_button.pressed.connect(_on_button_click)
	high_score_button.pressed.connect(_on_button_click)
	credits_button.pressed.connect(_on_button_click)
	settings_button.pressed.connect(_on_button_click)
	quit_button.pressed.connect(_on_button_click)
	normal_mode_button.pressed.connect(_on_button_click)
	endless_mode_button.pressed.connect(_on_button_click)
	mode_back_button.pressed.connect(_on_button_click)
	bgm_slider.drag_started.connect(_on_button_click)
	sfx_slider.drag_started.connect(_on_button_click)
	master_slider.drag_started.connect(_on_button_click)
	settings_back_button.pressed.connect(_on_button_click)
	
	new_game_button.pressed.connect(_on_new_game_pressed)
	high_score_button.pressed.connect(_on_high_score_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	normal_mode_button.pressed.connect(_on_normal_mode_button_pressed)
	endless_mode_button.pressed.connect(_on_endless_mode_button_pressed)
	mode_back_button.pressed.connect(_on_mode_back_button_pressed)
	
	settings_back_button.pressed.connect(_on_settings_back_button_pressed)
	bgm_slider.value_changed.connect(_on_bgm_slider_value_changed)
	sfx_slider.value_changed.connect(_on_sfx_slider_value_changed)
	master_slider.value_changed.connect(_on_master_slider_value_changed)
	
	credits_back_button.pressed.connect(_on_credits_back_button_pressed)


func _on_new_game_pressed() -> void:
	main_button_container.hide()
	game_mode_button_container.show()


func _on_high_score_pressed() -> void:
	# TODO: Add high scores
	print("High Scores selected")


func _on_credits_pressed() -> void:
	AudioManager.open_menu_player.play()
	menu_container.hide()
	credits_container.show()


func _on_settings_pressed() -> void:
	AudioManager.open_menu_player.play()
	menu_container.hide()
	settings_container.show()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_normal_mode_button_pressed() -> void:
	GameManager.new_game()


func _on_endless_mode_button_pressed() -> void:
	GameManager.new_game(true)


func _on_mode_back_button_pressed() -> void:
	game_mode_button_container.hide()
	main_button_container.show()


func _on_settings_back_button_pressed() -> void:
	AudioManager.close_menu_player.play()
	AudioManager.save_settings()
	settings_container.hide()
	menu_container.show()


func _on_credits_back_button_pressed() -> void:
	AudioManager.close_menu_player.play()
	credits_container.hide()
	menu_container.show()


func _on_master_slider_value_changed(value: float) -> void:
	AudioManager.set_master_volume(value)
	master_value_label.text = str(value)


func _on_bgm_slider_value_changed(value: float) -> void:
	AudioManager.set_bgm_volume(value)
	bgm_value_label.text = str(value)


func _on_sfx_slider_value_changed(value: float) -> void:
	AudioManager.set_sfx_volume(value)
	sfx_value_label.text = str(value)


#func percent_to_db(value: float) -> float:
	#if value <= 0:
		#return -80.0
	#return linear_to_db(value / 100.0)


func _on_button_hover() -> void:
	AudioManager.button_hover_player.play()


func _on_button_click() -> void:
	AudioManager.button_click_player.play()
