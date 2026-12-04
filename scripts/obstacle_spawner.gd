extends Node2D
@onready var speed_controller = get_node("/root/Game/SpeedController")

# List of obstacles
enum Obstacle {
	POTTED_PLANT,
	WET_FLOOR_SIGN,
	TOWEL_CART_EMPTY,
	TREE
}

enum Obstacle2 {
	POTTED_PLANT,
	WET_FLOOR_SIGN,
	#TOWEL_CART_EMPTY
}

# Paths to obstacle scenes
const ObstaclePaths: Dictionary = {
	Obstacle.POTTED_PLANT: "res://scenes/obstacles/potted_plant.tscn",
	Obstacle.WET_FLOOR_SIGN: "res://scenes/obstacles/wet_floor_sign.tscn",
	Obstacle.TOWEL_CART_EMPTY: "res://scenes/obstacles/towel_cart_empty.tscn",
	Obstacle.TREE: "res://scenes/obstacles/tree.tscn"
}

# Amount of time between obstacle spawns
const MIN_SPAWN_INTERVAL: float = 2
const MAX_SPAWN_INTERVAL: float = 4
var spawn_interval: float = randf_range(MIN_SPAWN_INTERVAL, MAX_SPAWN_INTERVAL)

var _timer: float = 0.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Seed so runs differ from each other.
	randomize()
	spawn_obstacle()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_timer += delta
	if _timer < spawn_interval:
		return

	_timer = 0.0
	spawn_interval = randf_range(MIN_SPAWN_INTERVAL, MAX_SPAWN_INTERVAL)
	spawn_obstacle()


# Instantiates one obstacle at a random free spawn point.
func spawn_obstacle() -> void:
	var obstacle
	print(speed_controller.miniobjective)
	match speed_controller.miniobjective:
		0: 
			obstacle = Obstacle2.values().pick_random()
		1: 
			obstacle = Obstacle2.values().pick_random()
		2: 
			obstacle = Obstacle2.values().pick_random()
		3: 
			obstacle = Obstacle.values().pick_random()
		_:
			obstacle = Obstacle.values().pick_random()
	var obs_scene: PackedScene = load(ObstaclePaths.get(obstacle))
	if obs_scene == null:
		push_error("Could not load obstacle scene: %s" % ObstaclePaths.get(obstacle))
		return

	add_child(obs_scene.instantiate())
