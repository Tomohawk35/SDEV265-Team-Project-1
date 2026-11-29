extends RefCounted
class_name MazeGenerator

enum TileType {
	WALL,
	FLOOR,
	START,
	EXIT,
	DOOR,
	KEY,
	MONSTER
}

const DIRS : Array[Vector2i] = [
	Vector2i.UP,
	Vector2i.DOWN,
	Vector2i.LEFT,
	Vector2i.RIGHT
]

const SURROUNDING_DIRS : Array[Vector2i] = [
		Vector2i(0, -1),
		Vector2i(1, -1),
		Vector2i(1, 0),
		Vector2i(1, 1),
		Vector2i(0, 1),
		Vector2i(-1, 1),
		Vector2i(-1, 0),
		Vector2i(-1, -1)
	]

const MIN_PATH_LENGTH : int = 15
const MOVE_TOWARDS_EXIT_PROBABILITY : float = 0.55


static func generate_maze_config(_difficulty: int = 1, min_dist_between_start_and_exit: int = 15) -> MazeConfig:
	var maze_config : MazeConfig = MazeConfig.new(_difficulty)
	if maze_config.randomize_seed:
		maze_config.maze_seed = roundi(Time.get_unix_time_from_system())

	# var rng : RandomNumberGenerator = RandomNumberGenerator.new()
	# rng.seed = maze_config.maze_seed

	# print("\nDetermining start and exit...")
	# print("==============================\n")
	# var start_and_end_points : Dictionary[String, Vector2i] = choose_start_and_exit(maze_config.width, maze_config.height, min_dist_between_start_and_exit, rng)
	# # print(start_and_end_points)
	# maze_config.start_position = start_and_end_points["start"]
	# maze_config.exit_position = start_and_end_points["exit"]
	
	# print("\nGenerating grid wall...")
	# print("==============================\n")
	# var grid : Array[Array] = _create_grid(maze_config.width, maze_config.height)
	
	# grid[maze_config.start_position.y][maze_config.start_position.x] = TileType.START
	# grid[maze_config.exit_position.y][maze_config.exit_position.x] = TileType.EXIT
	# print_grid(grid)
	_create_grid(maze_config)
	return maze_config


static func get_random_edge_cell(width: int, height: int, rng: RandomNumberGenerator) -> Vector2i:
	var side = rng.randi_range(0, 3)
	match side:
		0: # top
			return Vector2i(rng.randi_range(1, width - 2), 0)

		1: # bottom
			return Vector2i(rng.randi_range(1, width - 2), height - 1)

		2: # left
			return Vector2i(0, rng.randi_range(1, height - 2))

		_: # right
			return Vector2i(width - 1, rng.randi_range(1, height - 2))


# static func choose_start_and_exit(width: int, height: int, min_edge_distance: int, rng: RandomNumberGenerator) -> Dictionary[String, Vector2i]:
static func choose_start_and_exit(config: MazeConfig, min_edge_distance: int) -> void:
	config.start_position = Vector2i.ONE * -1 
	config.exit_position = Vector2i.ONE * -1 
	var rng : RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = config.maze_seed
	var start : Vector2i = get_random_edge_cell(config.width, config.height, rng)
	var exit: Vector2i
	var iteration_count : int = 0
	while iteration_count < 101:
		exit = get_random_edge_cell(width, height, rng)
		if (absi(start.x - exit.x) + absi(start.y - exit.y)) >= min_edge_distance:
			break
	if iteration_count < 101:
		config.start_position = start
		config.exit_position = exit
	# return {
	# 	"start": start,
	# 	"exit": exit
	# }


# static func _create_grid(width: int, height: int) -> Array[Array]:
static func _create_grid(config: MazeConfig) -> void:
	# var grid : Array[Array] = []
	config.maze_grid = []
	for y in config.height:
		var row : Array = []
		for x in config.width:
			row.append(TileType.WALL)
		config.maze_grid.append(row)
	# return grid


# static func _carve_main_path(grid: Array[Array], start: Vector2i, exit: Vector2i, min_path_length: int, rng: RandomNumberGenerator) -> Array[Vector2i]:
static func carve_main_path(config: MazeConfig, min_path_length: int) -> void:
	var path : Array[Vector2i] = [config.start_position]
	var current_pos : Vector2i = config.start_position
	var bad_pos : Vector2i
	var iterations : int = 0

	while iterations < 100:
		#print("Current Position: ", str(current_pos))
		# iterations += 1

		if current_pos == config.exit_position:
			if path.size() >= min_path_length:
				break
			elif path.size() > 3:
				path.pop_back()
				bad_pos = path.pop_back()
				current_pos = path.back()
				continue
			else:
				path = [config.start_position]
				current_pos = config.start_position
				continue
		
		
		var candidates : Array[Vector2i] = []
		
		for dir in DIRS:
			var next_pos : Vector2i = current_pos + dir

			# Check if the next position is within the grid boundaries
			if next_pos.x < 0 or next_pos.y < 0 or next_pos.x >= config.width or next_pos.y >= config.height:
				continue
			
			# Check if the next position is an edge cell
			if next_pos.x == 0 or next_pos.y == 0 or next_pos.x == config.width - 1 or next_pos.y == config.height - 1:
				if next_pos == config.exit_position and path.size() >= min_path_length:
					path.append(next_pos)
					break
				continue
			
			candidates.append(next_pos)
		
		if path.back() == config.exit_position:
			break
		
		# Remove candidates that are already in the path
		for candidate in candidates.duplicate():
			if candidate in path or (bad_pos != null and candidate == bad_pos):
				candidates.erase(candidate)
		
		if candidates.size() == 0:
			bad_pos = path.pop_back()
			if path.is_empty():
				push_error("Cannot calculate path")
				break
			current_pos = path.back()
			continue
		
		candidates.sort_custom(
			func(a, b):
				return a.distance_to(config.exit_position) < b.distance_to(config.exit_position)
		)
		
		var next : Vector2i
		
		var rng : RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = config.maze_seed

		# Move towards exit 70% of the time
		if candidates.size() == 1:
			next = candidates[0]
		elif path.size() >= min_path_length:
			if rng.randf() < MOVE_TOWARDS_EXIT_PROBABILITY:
				next = candidates[0]
			else:
				next = candidates[rng.randi_range(0, candidates.size() - 1)]
		elif rng.randf() < MOVE_TOWARDS_EXIT_PROBABILITY:
			next = candidates[rng.randi_range(0, candidates.size() - 1)]
		else:
			next = candidates[0]
		
		
		current_pos = next
		path.append(current_pos)

		iterations += 1
	
	if iterations == 100:
		for pos in path:
			grid[pos.y][pos.x] = TileType.FLOOR
		grid[start.y][start.x] = TileType.START
		grid[exit.y][exit.x] = TileType.EXIT
		path = []
	
	return path
