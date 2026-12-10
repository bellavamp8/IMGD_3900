extends Sprite2D

@onready var speed_controller = get_node("/root/Game/SpeedController")
@export var door: int = 0
@export var distance_counter: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("timer")
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	door = int(speed_controller.total_door_number)
	distance_counter = int(speed_controller.doors_to_obj)
	$DoorNumber.text = "%03d" % door
	$BarText.text = "Distance To Next Objective: " + "%02d" % distance_counter
