## Static class to hold obstacles, paths to obstacles, and lists of obstacles for each progression stage
class_name Obstacles

## Enum of all obstacles.
enum Obstacle {
	BLANK, # Used in patterns, spawns no obstacle but takes the width of an obstacle
	POTTED_PLANT,
	WET_FLOOR_SIGN,
	CLEANING_CART_EMPTY,
	CLEANING_CART_MOP,
	CLEANING_CART_TOWELS,
	TREE,
	CHANDELIER,
}

# Paths to obstacle scenes
static var _scene_paths: Dictionary = {
	Obstacle.POTTED_PLANT: "res://scenes/obstacles/potted_plant.tscn",
	Obstacle.WET_FLOOR_SIGN: "res://scenes/obstacles/wet_floor_sign.tscn",
	Obstacle.CLEANING_CART_EMPTY: "res://scenes/obstacles/cleaning_cart_empty.tscn",
	Obstacle.CLEANING_CART_MOP: "res://scenes/obstacles/cleaning_cart_mop.tscn",
	Obstacle.CLEANING_CART_TOWELS: "res://scenes/obstacles/cleaning_cart_towels.tscn",
	Obstacle.TREE: "res://scenes/obstacles/tree.tscn",
	Obstacle.CHANDELIER: "res://scenes/obstacles/chandelier.tscn",
}

## Returns the resource location path for a given obstacle's scene.
static func get_scene_path(obstacle: Obstacle) -> String:
	return _scene_paths.get(obstacle)

# Lists of obstacle patterns by stage
# Each list contains the patterns that get introduced in that stage, not including previous ones
static var _patterns_by_stage: Dictionary = {
	0: ["single_plant", "single_wfs", "two_plants", "single_chandelier"],
	1: ["single_tree", "single_cc_empty", "single_cc_mop", "single_cc_towels", "sign_and_cart", "tree_and_plants"],
}

## Returns all patterns that can generate at the current stage.
static func get_patterns_by_stage(stage: int) -> Array:
	var toReturn = []
	for i in range(stage + 1):
		toReturn.append_array(_patterns_by_stage.get(i))
	return toReturn

# List of all obstacle patterns
# Each pattern is a list of obstacles that will spawn in the specified order
static var _patterns: Dictionary = {
	# Length 1
	"single_plant": [Obstacle.POTTED_PLANT],
	"single_wfs": [Obstacle.WET_FLOOR_SIGN],
	"single_tree": [Obstacle.TREE],
	"single_cc_empty": [Obstacle.CLEANING_CART_EMPTY],
	"single_cc_mop": [Obstacle.CLEANING_CART_MOP],
	"single_cc_towels": [Obstacle.CLEANING_CART_TOWELS],
	"single_chandelier": [Obstacle.CHANDELIER],
	
	# Length 2
	"two_plants": [Obstacle.POTTED_PLANT, Obstacle.POTTED_PLANT],
	"sign_and_cart": [Obstacle.WET_FLOOR_SIGN, Obstacle.CLEANING_CART_EMPTY],
	
	# Length 3
	"tree_and_plants": [Obstacle.POTTED_PLANT, Obstacle.TREE, Obstacle.POTTED_PLANT],
}

## Returns the requested pattern as an array of obstacles.
static func get_pattern(pattern: String) -> Array:
	return _patterns.get(pattern)
