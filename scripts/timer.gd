extends Panel

@onready var speed_controller = get_node("/root/Game/SpeedController")

@export var time: float = 60.0
@export var running = true
@export var minutes: int = 0
@export var seconds: int = 0
@export var msec: int = 0
@export var alarmlock: int = 0;

@onready var alarm: AudioStreamPlayer2D = $AlarmSound

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("timer")
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not speed_controller.is_paused():
		time -= delta
		if time <= 10:
			if (alarmlock == 0):
				alarmlock = 1;
				get_tree().call_group("player", "is_sweating")
				alarm.play();
		else:
			alarmlock = 0;
		if time <= 0.0:
			time = 0.0
			get_tree().call_group("background", "is_scrolling")
			get_tree().call_group("player", "is_alive")
			
	msec = fmod(time, 1) * 1000
	seconds = fmod(time, 60)
	minutes = time / 60
	$Minutes.text = "%02d:" % minutes
	$Seconds.text = "%02d." % seconds
	$Msecs.text = "%03d" % msec
		

func reset_timer() -> void:
	time = 60.0
	get_tree().call_group("player", "is_not_sweating")

func pause_timer() -> void:
	running = false

func start_timer() -> void:
	running = true

func format_timer() -> String:
	return "%02d:%02d.%03d" % [minutes, seconds, msec]
