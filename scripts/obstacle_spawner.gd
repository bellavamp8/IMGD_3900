extends Node2D
@onready var speed_controller = get_node("/root/Game/SpeedController")

# Amount of time between obstacle spawns

# Distance in units between obstacles within a pattern
const SPACE_BETWEEN_OBSTACLES: float = 200
# Distance in units between obstacle patterns
const MIN_SPAWN_DISTANCE: float = 300
const MAX_SPAWN_DISTANCE: float = 900
var spawn_distance: float

# Location the last pattern was spawned at
var last_spawn_location: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Seed so runs differ from each other.
	randomize()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not speed_controller.is_frozen():		
		if speed_controller.get_distance() - last_spawn_location >= spawn_distance: # Spawn an obstacle
			last_spawn_location = speed_controller.get_distance()
			spawn_distance = randf_range(MIN_SPAWN_DISTANCE, MAX_SPAWN_DISTANCE)
			spawn_distance += speed_controller.objective_number * 150 # Increase distance between spawns at higher objectives
			
			var pattern_name = Obstacles.get_patterns_by_stage(speed_controller.miniobjective).pick_random()
			var pattern = Obstacles.get_pattern(pattern_name)
			
			for i in range(len(pattern)):
				spawn_obstacle(pattern[i], SPACE_BETWEEN_OBSTACLES * i)
				spawn_distance += SPACE_BETWEEN_OBSTACLES




# Instantiates one obstacle at a given offset from the default obstacle position.
func spawn_obstacle(obstacle: Obstacles.Obstacle, offset: int) -> void:
	if obstacle != Obstacles.Obstacle.BLANK:
		var obs_scene: PackedScene = load(Obstacles.get_scene_path(obstacle))
		if obs_scene == null:
			push_error("Could not load obstacle scene: %s" % Obstacles.get_scene_path(obstacle))
			return

		var obs_node = obs_scene.instantiate()
		obs_node.position.x = offset
		add_child(obs_node)
