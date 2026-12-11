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
	GHOST,
	GLASS_CARRIERS,
	PLANK_CARRIERS,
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
	Obstacle.GHOST: "res://scenes/obstacles/ghost.tscn",
	Obstacle.GLASS_CARRIERS: "res://scenes/obstacles/glass_carriers.tscn",
	Obstacle.PLANK_CARRIERS: "res://scenes/obstacles/plank_carriers.tscn",
}

## Returns the resource location path for a given obstacle's scene.
static func get_scene_path(obstacle: Obstacle) -> String:
	return _scene_paths.get(obstacle)

# Lists of obstacle patterns by miniobjective/difficulty stage
# Each list contains the patterns that get introduced in that stage, not including previous ones
static var _patterns_by_stage: Dictionary = {
	# Objective 1
	0: ["single_plant"],
	1: ["single_wfs"],
	2: ["two_plants"],
	# Objective 2
	3: ["single_chandelier"],
	4: ["sign_and_chandelier", "chandelier_and_plant", "single_tree"],
	5: ["tree_and_chandelier", "plant_altar", "three_plants"],
	# Objective 3
	6: ["single_cart_empty", "sign_and_cart_empty", "single_pc"],
	7: ["single_cart_mop", "single_cart_towels", "tree_and_her_kids", "plant_pc", "pc_altar"],
	8: ["sign_and_cart_mop", "sign_and_cart_towels"],
	# Objective 4
	9: ["single_ghost"],
	10: ["single_gc", "wet_glass", "towel_glass"],
	11: ["line_of_carts_empty", "haunted_cart"],
	# Objective 5
	12: ["line_of_carts_mop", "line_of_carts_towels"],
	13: ["jumpscare_1", "jumpscare_2"],
	14: [],
}

## Returns all patterns that can generate at the current difficulty stage (miniobjective).
static func get_patterns_by_stage(stage: int) -> Array:
	var toReturn = []
	for i in range(stage + 1):
		var stage_patterns = _patterns_by_stage.get(i)
		if stage_patterns != null:
			toReturn.append_array(stage_patterns)
	return toReturn

# List of all obstacle patterns
# Each pattern is a list of obstacles that will spawn in the specified order
static var _patterns: Dictionary = {
	# Length 1
	"single_plant": [Obstacle.POTTED_PLANT],
	"single_wfs": [Obstacle.WET_FLOOR_SIGN],
	"single_tree": [Obstacle.TREE],
	"single_chandelier": [Obstacle.CHANDELIER],
	"single_cart_empty": [Obstacle.CLEANING_CART_EMPTY],
	"single_cart_mop": [Obstacle.CLEANING_CART_MOP],
	"single_cart_towels": [Obstacle.CLEANING_CART_TOWELS],
	"single_ghost": [Obstacle.GHOST],
	"single_gc": [Obstacle.GLASS_CARRIERS],
	"single_pc": [Obstacle.PLANK_CARRIERS],
	
	# Length 2
	"two_plants": [Obstacle.POTTED_PLANT, Obstacle.POTTED_PLANT],
	"sign_and_cart_empty": [Obstacle.WET_FLOOR_SIGN, Obstacle.CLEANING_CART_EMPTY],
	"sign_and_cart_mop": [Obstacle.WET_FLOOR_SIGN, Obstacle.CLEANING_CART_MOP],
	"sign_and_cart_towels": [Obstacle.WET_FLOOR_SIGN, Obstacle.CLEANING_CART_TOWELS],
	"sign_and_chandelier": [Obstacle.WET_FLOOR_SIGN, Obstacle.CHANDELIER],
	"chandelier_and_plant": [Obstacle.CHANDELIER, Obstacle.POTTED_PLANT],
	
	# Length 3
	"three_plants": [Obstacle.POTTED_PLANT, Obstacle.POTTED_PLANT, Obstacle.POTTED_PLANT],
	"tree_and_her_kids": [Obstacle.POTTED_PLANT, Obstacle.TREE, Obstacle.POTTED_PLANT],
	"tree_and_chandelier": [Obstacle.TREE, Obstacle.BLANK, Obstacle.CHANDELIER],
	"plant_altar": [Obstacle.CHANDELIER, Obstacle.POTTED_PLANT, Obstacle.CHANDELIER],
	"line_of_carts_empty": [Obstacle.CLEANING_CART_EMPTY, Obstacle.CLEANING_CART_EMPTY, Obstacle.CLEANING_CART_EMPTY],
	"line_of_carts_mop": [Obstacle.CLEANING_CART_EMPTY, Obstacle.CLEANING_CART_MOP, Obstacle.CLEANING_CART_EMPTY],
	"line_of_carts_towels": [Obstacle.CLEANING_CART_EMPTY, Obstacle.CLEANING_CART_TOWELS, Obstacle.CLEANING_CART_EMPTY],
	"wet_glass": [Obstacle.GLASS_CARRIERS, Obstacle.BLANK, Obstacle.WET_FLOOR_SIGN],
	"haunted_cart": [Obstacle.CLEANING_CART_MOP, Obstacle.BLANK, Obstacle.GHOST],
	"plant_pc": [Obstacle.POTTED_PLANT, Obstacle.BLANK, Obstacle.PLANK_CARRIERS],
	"towel_glass": [Obstacle.CLEANING_CART_TOWELS, Obstacle.BLANK, Obstacle.GLASS_CARRIERS],

	# Longer
	"pc_altar": [Obstacle.CHANDELIER, Obstacle.PLANK_CARRIERS, Obstacle.BLANK, Obstacle.CHANDELIER],
	"jumpscare_1": [Obstacle.PLANK_CARRIERS, Obstacle.CHANDELIER, Obstacle.POTTED_PLANT, Obstacle.CHANDELIER, Obstacle.GHOST],
	"jumpscare_2": [Obstacle.TREE, Obstacle.BLANK, Obstacle.GLASS_CARRIERS, Obstacle.BLANK, Obstacle.CLEANING_CART_EMPTY, Obstacle.BLANK, Obstacle.GHOST],
}

## Returns the requested pattern as an array of obstacles.
static func get_pattern(pattern: String) -> Array:
	return _patterns.get(pattern)
