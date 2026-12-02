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


static func generate_maze_config(_difficulty: int = 1) -> MazeConfig:
	var maze_config : MazeConfig = MazeConfig.new(_difficulty)
	if maze_config.randomize_seed:
		maze_config.maze_seed = roundi(Time.get_unix_time_from_system())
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
	if config.start_position != -Vector2i.ONE:
		config.maze_grid[config.start_position.y][config.start_position.x] = TileType.WALL
	config.start_position = -Vector2i.ONE

	if config.exit_position != -Vector2i.ONE:
		config.maze_grid[config.exit_position.y][config.exit_position.x] = TileType.WALL
	config.exit_position = -Vector2i.ONE

	var rng : RandomNumberGenerator = RandomNumberGenerator.new()
	# rng.seed = config.maze_seed
	var start : Vector2i = get_random_edge_cell(config.width, config.height, rng)
	var exit: Vector2i
	var iteration_count : int = 0
	while iteration_count < 101:
		exit = get_random_edge_cell(config.width, config.height, rng)
		if (absi(start.x - exit.x) + absi(start.y - exit.y)) >= min_edge_distance:
			break
	if iteration_count < 101:
		config.start_position = start
		config.exit_position = exit
		config.maze_grid[config.start_position.y][config.start_position.x] = TileType.START
		config.maze_grid[config.exit_position.y][config.exit_position.x] = TileType.EXIT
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


const ITERATION_LIMIT : int = 300

# static func _carve_main_path(grid: Array[Array], start: Vector2i, exit: Vector2i, min_path_length: int, rng: RandomNumberGenerator) -> Array[Vector2i]:
static func carve_main_path(config: MazeConfig, min_path_length: int) -> void:
	if config.start_position == -Vector2i.ONE or config.exit_position == -Vector2i.ONE:
		return
	
	if config.main_path.size() > 0:
		for pos in config.main_path:
			config.maze_grid[pos.y][pos.x] = TileType.WALL
			config.maze_grid[config.start_position.y][config.start_position.x] = TileType.START
			config.maze_grid[config.exit_position.y][config.exit_position.x] = TileType.EXIT
		config.main_path = []

	var path : Array[Vector2i] = [config.start_position]
	var current_pos : Vector2i = config.start_position
	var bad_pos : Vector2i
	var iterations : int = 0

	var rng : RandomNumberGenerator = RandomNumberGenerator.new()
	# rng.seed = config.maze_seed

	while iterations < ITERATION_LIMIT:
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
	
	if iterations == ITERATION_LIMIT:
		path.clear()
		config.main_path = path
	else:
		config.main_path = path
		for pos in path:
			config.maze_grid[pos.y][pos.x] = TileType.FLOOR
		config.maze_grid[config.start_position.y][config.start_position.x] = TileType.START
		config.maze_grid[config.exit_position.y][config.exit_position.x] = TileType.EXIT



# func _calculate_door_positions(grid: Array[Array], path: Array[Vector2i], door_count: int) -> Array[int]:
static func determine_door_positions(config: MazeConfig) -> void:
	var door_indices : Array[int] = []
	var grid : Array[Array] = config.maze_grid
	var path : Array[Vector2i] = config.main_path
	var door_count : int = config.num_doors

	if door_count <= 0 or path.size() < 3 or grid.is_empty():
		return

	for i in range(door_count):
		var t : float = float(i + 1) / float(door_count + 1)
		var target_idx : int = clampi(int(t * path.size()), 1, path.size() - 2)
		var selected_idx : int = -1

		for distance in range(path.size()):
			var candidates : Array[int] = []
			if distance == 0:
				candidates.append(target_idx)
			else:
				candidates.append(target_idx - distance)
				candidates.append(target_idx + distance)

			for candidate_idx in candidates:
				if candidate_idx <= 0 or candidate_idx >= path.size() - 1:
					continue
				if candidate_idx in door_indices:
					continue
				if not _has_two_wall_segments_around(grid, path[candidate_idx]):
					continue

				selected_idx = candidate_idx
				break

			if selected_idx >= 0:
				break

		if selected_idx >= 0:
			door_indices.append(selected_idx)

	door_indices.sort()
	config.door_indices = door_indices
	config.door_positions = []
	for door_idx : int in door_indices:
		var door_pos : Vector2i = path[door_idx]
		config.door_positions.append(door_pos)
		config.maze_grid[door_pos.y][door_pos.x] = TileType.DOOR



static func _has_two_wall_segments_around(grid: Array[Array], pos: Vector2i) -> bool:
	if grid.is_empty() or grid[0].is_empty():
		return false

	var wall_neighbors : Array[bool] = []
	for dir in SURROUNDING_DIRS:
		wall_neighbors.append(_is_wall_at(grid, pos + dir))

	var wall_segments : int = 0
	for i in range(wall_neighbors.size()):
		var previous_idx : int = (i - 1 + wall_neighbors.size()) % wall_neighbors.size()
		if wall_neighbors[i] and not wall_neighbors[previous_idx]:
			wall_segments += 1

	if wall_segments == 0 and wall_neighbors.has(true):
		wall_segments = 1

	return wall_segments >= 2


static func _is_wall_at(grid: Array[Array], pos: Vector2i) -> bool:
	if pos.x < 0 or pos.y < 0:
		return false
	if pos.y >= grid.size() or pos.x >= grid[pos.y].size():
		return false
	return grid[pos.y][pos.x] == TileType.WALL


# func _build_regions(path: Array[Vector2i], door_indices: Array[int]) -> Array[MazeRegion]:
static func build_regions(config: MazeConfig) -> void:
	var regions : Array[MazeRegion] = []
	var start_idx : int = 0
	var path : Array[Vector2i] = config.main_path
	var door_indices : Array[int] = config.door_indices
	
	if path.is_empty() or door_indices.is_empty():
		return
	
	for i in range(door_indices.size()):
		var region : MazeRegion = MazeRegion.new()
		region.index = i
		var end_idx : int = door_indices[i]
		for p in range(start_idx, end_idx):
			region.path_tiles.append(path[p])
		region.ending_door = path[end_idx]
		regions.append(region)
		start_idx = end_idx

	var final_region : MazeRegion = MazeRegion.new()
	final_region.index = regions.size()
	for p in range(start_idx, path.size()):
		final_region.path_tiles.append(path[p])
	regions.append(final_region)
	
	config.regions = regions
