extends Resource
class_name MazeConfig

const MONSTER_COUNT_RANGE : Vector2i = Vector2i(8, 25)
const REGION_BRANCH_COUNT_RANGE : Vector2i = Vector2i(2, 4)
const MAX_DIFFICULTY : int = 10


@export var difficulty : int

@export var width : int
@export var height : int

@export var maze_seed : int = 0
@export var randomize_seed : bool = true

#@export_group("Doors")
#@export var min_doors : int = 2
#@export var max_doors : int = 5
#@export var min_door_spacing : int = 8

@export_group("Keys")
@export var guaranteed_keys_per_zone : int = 1
@export var bonus_keys : int = 2

@export_group("Dead Ends")
@export var extra_dead_end_branches : int = 10

@export_group("Monsters")
@export var monster_density := 0.08
@export var safe_start_radius : int = 5

@export_group("Validation")
@export var minimum_solution_length : int = 20

@export_group("Maze Data")
@export var start_position : Vector2i = Vector2i(-1, -1)
@export var exit_position : Vector2i = Vector2i(-1, -1)
@export var main_path : Array[Vector2i]
@export var num_doors : int = -1
@export var region_branch_count : int = 1
@export var region_branch_max_length : int = 6
@export var door_indices : Array[int] = []
@export var door_positions : Array[Vector2i] = []
@export var regions : Array[MazeRegion] = []
@export var maze_grid : Array[Array] = []
@export var monster_positions : Array[Vector2i] = []
@export var monster_count : int = 0


func _init(_difficulty: int = 1) -> void:
	difficulty = _difficulty
	var difficulty_factor : float = float(difficulty) / MAX_DIFFICULTY
	width = 20 + randi_range(1, 2) * difficulty
	height = 20 + randi_range(1, 2) * difficulty
	num_doors = lerp(2, 5, difficulty_factor)
	region_branch_count = lerp(
		REGION_BRANCH_COUNT_RANGE.x,
		REGION_BRANCH_COUNT_RANGE.y,
		difficulty_factor
	)
	monster_count = lerp(
		MONSTER_COUNT_RANGE.x,
		MONSTER_COUNT_RANGE.y,
		difficulty_factor
	)




func print_details() -> void:
	print("Difficulty: ", str(difficulty))
	print("Grid: ")
	print(maze_grid)
	
