extends Node2D

@onready var door = $"."
@onready var animated_sprite = $AnimatedSprite2D
@onready var scrolling = false
@onready var speed_controller = get_node("/root/Game/SpeedController")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_hide_door()
	_close_door()

func _hide_door() -> void:
	door.hide()

func _show_door() -> void:
	door.show()

func _open_door() -> void:
	animated_sprite.play("Open")

func _close_door() -> void:
	animated_sprite.play("Closed")

func _original_position() -> void:
	door.position.x = 659
	door.position.y = 407

func is_scrolling() -> void:
	scrolling = false

func scrolling_again() -> void:
	scrolling = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if scrolling:
		door.position.x = door.position.x - (speed_controller.get_speed()  * delta)
		if door.position.x <= -1500:
			_hide_door()
			_close_door()
			_original_position()
			is_scrolling()
		if door.position.x <= 200:
			get_tree().call_group("player", "_show_butler")
			#get_tree().call_group("background", "is_invincible")
		#if door.position.x <= 0:
			#get_tree().call_group("background", "is_not_invincible")
	else:
		door.position.x = door.position.x
