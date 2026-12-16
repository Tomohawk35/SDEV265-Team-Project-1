extends Node

enum GameModes { NORMAL, ENDLESS }

const LEVEL_SCENE_UID : String = "uid://sr8dydw7kpyy"
const LEVEL_LAYOUTS_PATH : String = "res://data/level_layouts.json"
const MAIN_MENU : PackedScene = preload("uid://yhednt3gdohl")

var level_layouts : Dictionary
var run_data : RunData
var game_mode : GameModes = GameModes.NORMAL

func _ready() -> void:
	level_layouts = load_json_dict(LEVEL_LAYOUTS_PATH)


func load_json_dict(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		push_error("File not found: " + file_path)
		return {}
	
	var json_text = FileAccess.get_file_as_string(file_path)
	var parsed_data = JSON.parse_string(json_text)
	
	if parsed_data is Dictionary:
		return parsed_data
	else:
		push_error("Failed to parse JSON or root is not a Dictionary.")
		return {}


func new_game(is_endless_mode: bool = false) -> void:
	if is_endless_mode:
		game_mode = GameModes.ENDLESS
	else:
		game_mode = GameModes.NORMAL
	
	run_data = RunData.new()
	# run_data.level_runs[4] = LevelRunData.new()
	_load_level()


func next_level() -> void:
	if run_data == null:
		return
	
	if game_mode == GameModes.NORMAL and run_data.level_runs.keys().back() >= 10:
		_game_completed()
		return
	
	run_data.next_level()
	_load_level()


func _load_level() -> void:
	var level_scene : PackedScene = ResourceLoader.load(LEVEL_SCENE_UID)
	if level_scene:
		var level_instance : LevelScene = level_scene.instantiate() as LevelScene
		var level_difficulty : int = run_data.level_runs.keys().back()
		level_instance.initialize_level(level_difficulty)
		get_tree().change_scene_to_node(level_instance)


func _game_completed() -> void:
	return_to_main_menu()


func game_over() -> void:
	return_to_main_menu()


func return_to_main_menu() -> void:
	# TODO : Store Results
	run_data = null
	get_tree().change_scene_to_packed(MAIN_MENU)
