extends Node2D
class_name LevelScene

enum States { PLAYING, QUESTION, PAUSE }

const MAIN_MENU : PackedScene = preload("uid://yhednt3gdohl")
const LEVEL_SCENE_UID : String = "uid://sr8dydw7kpyy"

@export var tile_map_layer: TileMapLayer
@export var object_layer: TileMapLayer
@export var camera_2d: Camera2D

var level_idx : int
var layout_data : Array = []
var current_position : Vector2i
var target_position : Vector2i
var current_state : States = States.PLAYING
var time_active : bool = false
var time_elapsed : float = 0.0

@onready var steps_player: AudioStreamPlayer = %StepsPlayer
@onready var key_pickup_player: AudioStreamPlayer = %KeyPickupPlayer
@onready var door_open_player: AudioStreamPlayer = %DoorOpenPlayer
@onready var door_locked_player: AudioStreamPlayer = %DoorLockedPlayer
@onready var wall_bump_player: AudioStreamPlayer = %WallBumpPlayer
@onready var level_complete_player: AudioStreamPlayer = %LevelCompletePlayer
@onready var game_over_player: AudioStreamPlayer = %GameOverPlayer
@onready var monster_destroyed_player: AudioStreamPlayer = %MonsterDestroyedPlayer
@onready var damage_taken_player: AudioStreamPlayer = %DamageTakenPlayer

@onready var pause_menu: PauseMenu = $PauseMenu
@onready var math_popup: MathPopup = $CanvasLayer/MathPopup
@onready var lives_overlay: PanelContainer = %LivesOverlay
@onready var key_overlay: PanelContainer = %KeyOverlay
@onready var score_overlay: PanelContainer = %ScoreOverlay
@onready var level_label: Label = %LevelLabel
@onready var time_label: Label = %TimeLabel

@onready var level_recap_panel: PanelContainer = %LevelRecapPanel
@onready var level_time_label: Label = %LevelTimeLabel
@onready var level_score_label: Label = %LevelScoreLabel
@onready var total_score_label: Label = %TotalScoreLabel
@onready var next_level_button: Button = %NextLevelButton



func _ready() -> void:
	math_popup.hide()
	level_recap_panel.hide()
	math_popup.question_answered.connect(_on_question_answered)
	GameManager.run_data.no_lives_left.connect(_on_no_lives_left)
	#pause_menu.resume_game.connect(_on_resume_game)
	level_label.text = "LEVEL " + str(level_idx)
	time_active = true
	next_level_button.mouse_entered.connect(AudioManager.button_hover_player.play)
	next_level_button.pressed.connect(AudioManager.button_click_player.play)
	next_level_button.pressed.connect(_on_next_level_button_pressed)


func _process(delta: float) -> void:
	if time_active:
		time_elapsed += delta
		var minutes : int = floori(time_elapsed / 60)
		var seconds : int = floori(time_elapsed - (minutes * 60))
		time_label.text = "%02d:%02d" % [minutes, seconds]


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("down"):
		if current_state != States.PLAYING:
			return
		var new_pos : Vector2i = current_position + Vector2i.DOWN
		attempt_move(new_pos)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("up"):
		if current_state != States.PLAYING:
			return
		var new_pos : Vector2i = current_position + Vector2i.UP
		attempt_move(new_pos)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("left"):
		if current_state != States.PLAYING:
			return
		var new_pos : Vector2i = current_position + Vector2i.LEFT
		attempt_move(new_pos)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("right"):
		if current_state != States.PLAYING:
			return
		var new_pos : Vector2i = current_position + Vector2i.RIGHT
		attempt_move(new_pos)
		get_viewport().set_input_as_handled()
	# elif event.is_action_pressed("debug"):
	# 	time_active = false
	# 	GameManager.run_data.get_level_data().store_time(time_elapsed)
	# 	GameManager.next_level()


func attempt_move(new_pos: Vector2i) -> void:
	if new_pos.x < 0 or new_pos.y < 0:
		print("Out of bounds")
		return
	if new_pos.x >= layout_data[0].size() or new_pos.y >= layout_data.size():
		print("Out of bounds")
		return
	
	var cell_type : MazeGenerator.TileType = layout_data[new_pos.y][new_pos.x]
	match cell_type:
		MazeGenerator.TileType.WALL:
			wall_bump_player.play()
			return
		
		MazeGenerator.TileType.FLOOR:
			move_to(new_pos)
		
		MazeGenerator.TileType.KEY:
			key_pickup_player.play()
			GameManager.run_data.get_level_data().add_key()
			layout_data[new_pos.y][new_pos.x] = MazeGenerator.TileType.FLOOR
			move_to(new_pos)
			#print("Collect key")
		
		MazeGenerator.TileType.DOOR:
			if GameManager.run_data.get_level_data().has_key():
				door_open_player.play()
				GameManager.run_data.get_level_data().remove_key()
				layout_data[new_pos.y][new_pos.x] = MazeGenerator.TileType.FLOOR
				move_to(new_pos)
			else:
				door_locked_player.play()
		
		MazeGenerator.TileType.EXIT:
			if GameManager.run_data.get_level_data().has_key():
				door_open_player.play()
				GameManager.run_data.get_level_data().remove_key()
				move_to(new_pos)
				time_active = false
				_show_level_recap()
				#GameManager.run_data.get_level_data().store_time(time_elapsed)
				#level_complete_player.finished.connect(GameManager.next_level)
				#GameManager.next_level()
			else:
				door_locked_player.play()
		
		MazeGenerator.TileType.MONSTER:
			current_state = States.QUESTION
			time_active = true
			target_position = new_pos
			math_popup.generate_problem(level_idx)
		
		MazeGenerator.TileType.START:
			move_to(new_pos)


func move_to(new_pos: Vector2i) -> void:
	steps_player.play()
	object_layer.erase_cell(current_position)
	object_layer.set_cell(new_pos, 0, Vector2i(0, 0), 1)
	current_position = new_pos
	update_camera_position()


func update_camera_position() -> void:
	camera_2d.global_position = current_position * 16


func initialize_level(_level_idx: int) -> void:
	level_idx = _level_idx
	var map_layout : Array = GameManager.level_layouts["level"][str(level_idx)]
	layout_data = map_layout.duplicate(true)
	
	# Setup base tile map layer
	for y in range(map_layout.size()):
		for x in range(map_layout[y].size()):
			var tile_type : int = map_layout[y][x]
			match tile_type:
				MazeGenerator.TileType.WALL:
					tile_map_layer.set_cell(Vector2i(x, y), 5, Vector2i(1, 0))
				MazeGenerator.TileType.FLOOR:
					tile_map_layer.set_cell(Vector2i(x, y), 8, Vector2i(0, 0))
				MazeGenerator.TileType.START:
					tile_map_layer.set_cell(Vector2i(x, y), 8, Vector2i(0, 0))
				MazeGenerator.TileType.EXIT:
					tile_map_layer.set_cell(Vector2i(x, y), 8, Vector2i(0, 0))
				MazeGenerator.TileType.DOOR:
					tile_map_layer.set_cell(Vector2i(x, y), 8, Vector2i(0, 0))
				MazeGenerator.TileType.KEY:
					tile_map_layer.set_cell(Vector2i(x, y), 8, Vector2i(0, 0))
				MazeGenerator.TileType.MONSTER:
					tile_map_layer.set_cell(Vector2i(x, y), 8, Vector2i(0, 0))
				_:
					pass

	# Add objects
	for y in range(map_layout.size()):
		for x in range(map_layout[y].size()):
			var tile_type : int = map_layout[y][x]
			match tile_type:
				MazeGenerator.TileType.START:
					# TODO: Spawn player
					current_position = Vector2i(x, y)
					object_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0), 1)
					update_camera_position()
				MazeGenerator.TileType.EXIT:
					object_layer.set_cell(Vector2i(x, y), 8, Vector2i(1, 1))
				MazeGenerator.TileType.WALL:
					object_layer.set_cell(Vector2i(x, y), 8, Vector2i(1, 0))
				MazeGenerator.TileType.DOOR:
					object_layer.set_cell(Vector2i(x, y), 8, Vector2i(2, 0))
				MazeGenerator.TileType.KEY:
					object_layer.set_cell(Vector2i(x, y), 7, Vector2i(0, 0))
				MazeGenerator.TileType.MONSTER:
					object_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0), 2)
				_:
					pass


func _on_question_answered(is_correct: bool) -> void:
	if is_correct:
		#AudioManager.popup_open_player.play()
		monster_destroyed_player.play()
		GameManager.run_data.add_score()
		layout_data[target_position.y][target_position.x] = MazeGenerator.TileType.FLOOR
		move_to(target_position)
	else:
		#AudioManager.error_player.play()
		damage_taken_player.play()
		GameManager.run_data.remove_life()
	
	time_active = true
	current_state = States.PLAYING


func _on_no_lives_left() -> void:
	game_over_player.play()
	game_over_player.finished.connect(GameManager.game_over)


#func _on_resume_game() -> void:
	#current_state = States.PLAYING
	#pause_menu.hide()

func _show_level_recap() -> void:
	level_complete_player.play()
	level_recap_panel.show()
	level_time_label.text = "%.1f" % time_elapsed
	level_score_label.text = str(GameManager.run_data.get_current_level_score())
	total_score_label.text = str(GameManager.run_data.get_total_score())
	GameManager.run_data.get_level_data().store_time(time_elapsed)
	next_level_button.grab_focus.call_deferred()


func _on_next_level_button_pressed() -> void:
	GameManager.next_level()
