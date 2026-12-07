extends Node2D
@onready var speed_controller = get_node("/root/Game/SpeedController")

# Amount of time between obstacle spawns
const MIN_SPAWN_INTERVAL: float = 2
const MAX_SPAWN_INTERVAL: float = 4
var spawn_interval: float = randf_range(MIN_SPAWN_INTERVAL, MAX_SPAWN_INTERVAL)

# Distance in units between obstacle spawns within a pattern
const SPACE_BETWEEN_OBSTACLES: float = 150

# Obstacle spawn timer
var _timer: float = 0.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Seed so runs differ from each other.
	randomize()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not speed_controller.is_frozen():
		_timer += delta
		
		if _timer > spawn_interval: # Spawn an obstacle
			_timer = 0.0
			spawn_interval = randf_range(MIN_SPAWN_INTERVAL, MAX_SPAWN_INTERVAL)
			
			var pattern_name
			match speed_controller.miniobjective:
				0, 1, 2: 
					pattern_name = Obstacles.get_patterns_by_stage(0).pick_random()
				3, _: 
					pattern_name = Obstacles.get_patterns_by_stage(1).pick_random()
			
			var pattern = Obstacles.get_pattern(pattern_name)
			for i in range(len(pattern)):
				spawn_obstacle(pattern[i], SPACE_BETWEEN_OBSTACLES * i)




# Instantiates one obstacle at a given offset from the default obstacle position.
func spawn_obstacle(obstacle: Obstacles.Obstacle, offset: int) -> void:
	var obs_scene: PackedScene = load(Obstacles.get_scene_path(obstacle))
	if obs_scene == null:
		push_error("Could not load obstacle scene: %s" % Obstacles.get_scene_path(obstacle))
		return

	var obs_node = obs_scene.instantiate()
	obs_node.position.x = offset
	add_child(obs_node)
