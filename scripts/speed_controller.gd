extends Node2D

# Speed variables
# Acceleration curve scales with both max speed and accel factor
@export var start_speed: float = 150
@export var max_speed: float = 700
@export var accel_factor: float = 0.07
var current_speed = start_speed

# Distance variables
@export var start_distance: float = 300
@export var distance_between_doors: float = 384
var distance = start_distance
var current_door: int = 0

# Objective variables
var distance_between_objectives = 30;
var next_objective_door = distance_between_objectives
var previous_objective_door = 0
@export var doors_to_obj: = 30 # TODO Number below bar
@export var total_door_number = 30 #TODO Number on door
@export var objective_number = 1
var big_clear_lock = false # Makes it so a clear doesn't happen several times when a player meets the objective.
var mini_clear_lock = false
@onready var clear_objective_sound: AudioStreamPlayer2D = $ClearObjectiveSound
@export var miniobjective = 0; #This is the progression value used for spawning, so it's equal to 1/3 of a regular objective.

# Pause variables
var frozen: bool = false # If true, all movement is frozen
var frozen_for_time: bool = false # If true, the freeze timer will tick down and unfreeze when it hits 0
var freeze_timer: float

## Gets the current speed
func get_speed() -> float:
	return current_speed if not frozen else 0.0
	
## Gets the max speed
func get_max_speed() -> float:
	return max_speed
	
## Gets the total distance in units
func get_distance() -> float:
	return distance

## Gets percent distance to next objective (for progress bar)
func get_progress() -> float:
	return (float(current_door) - float(previous_objective_door)) / (float(next_objective_door) - float(previous_objective_door)) * 100

	
# Sets the speed, keeping it within boundaries
func set_speed(speed: float) -> void:
	current_speed = speed
	if current_speed > max_speed:
		current_speed = max_speed
	if current_speed < 0:
		current_speed = 0
		
# Modifies the speed by the given amount (positive or negative), keeping it within boundaries
func change_speed(difference: float) -> void:
	current_speed += difference
	if current_speed > max_speed:
		current_speed = max_speed
	if current_speed < 0:
		current_speed = 0

func reset_speed() -> void:
	current_speed = start_speed

func freeze() -> void:
	frozen = true
	frozen_for_time = false
	
func freeze_for_time(time: float) -> void:
	frozen = true
	frozen_for_time = true
	freeze_timer = time
	
func unfreeze() -> void:
	frozen = false
	get_tree().call_group("player", "is_not_finished")
	get_tree().call_group("background", "scrolling_again")
	
func is_frozen() -> bool:
	return frozen

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:	
	if not frozen:
		# Accelerate
		if current_speed <= max_speed:
			current_speed += (accel_factor * max_speed) / (current_speed + 1)
		
		# Increase distance
		distance += delta * current_speed
		current_door = int(floor(distance)) / distance_between_doors
		
		
		
		
		if (current_door % (distance_between_objectives / 3) == 0) and (current_door != 0):
			if mini_clear_lock != true:
				miniobjectiveclear();
		
		
		if current_door % next_objective_door == 0 && current_door != 0:
			if big_clear_lock != true:
				objectiveclear()
	else:
		if frozen_for_time:
			freeze_timer -= delta
			if freeze_timer <= 0:
				unfreeze()




func objectiveclear() -> void:
	get_tree().call_group("background", "_show_door")
	get_tree().call_group("player", "_objective_clear")
	freeze_for_time(5)
	
	big_clear_lock = true
	clear_objective_sound.play()
	get_tree().call_group("timer", "reset_timer")

	objective_number += 1

	if (objective_number == 2):
		start_speed = 225
		max_speed = 900
		accel_factor = 0.14
		distance_between_objectives = randi_range(57, 63)
	if (objective_number == 3):
		start_speed = 338
		max_speed = 1100
		accel_factor = 0.21
		distance_between_objectives = randi_range(85, 95)
	if (objective_number == 4):
		start_speed = 507
		max_speed = 1500
		accel_factor = 0.28
		distance_between_objectives = randi_range(114, 126)
	if (objective_number == 5):
		start_speed = 507
		max_speed = 1500
		accel_factor = 0.28
		distance_between_objectives = randi_range(114, 126)
	if (objective_number == 6):
		start_speed = 760
		max_speed = 2200
		accel_factor = 0.35
		distance_between_objectives = randi_range(142, 157)
	if (objective_number == 7):
		start_speed = 760
		max_speed = 2200
		accel_factor = 0.35
		distance_between_objectives = randi_range(142, 157)
	if (objective_number == 8):
		start_speed = 1140
		max_speed = 3000
		accel_factor = 0.49
		distance_between_objectives = randi_range(171, 189)
	if (objective_number == 9):
		start_speed = 1140
		max_speed = 3000
		accel_factor = 0.49
		distance_between_objectives = randi_range(171, 189)
	if (objective_number > 9):
		start_speed = 1710
		max_speed = 4000
		accel_factor = 0.56
		distance_between_objectives = randi_range(200, 220)

	current_speed = start_speed
	previous_objective_door = next_objective_door
	next_objective_door += distance_between_objectives

	print("-------------------------------------------------")
	print("OBJECTIVE " + str(objective_number - 1) + " CLEARED!")
	print("-------------------------------------------------")
	print("Next Objective Number: " + str(objective_number))
	print("Next Objective Door: " + str(next_objective_door))
	print("-------------------------------------------------")

	await get_tree().create_timer(10.0).timeout
	big_clear_lock = false
	
	
	
func miniobjectiveclear() -> void:
	mini_clear_lock = true;
	miniobjective += 1;
	await get_tree().create_timer(5.0).timeout # Timer to prevent clear from happening several times upon hitting the required x value.
	mini_clear_lock = false;
