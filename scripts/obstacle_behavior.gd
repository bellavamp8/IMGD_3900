extends Node2D

@onready var speed_controller = get_node("/root/Game/SpeedController")
@onready var obstacle_spawner = get_node("/root/Game/ObstacleSpawner")
@onready var character_body = get_node("/root/Game/Player/CharacterBody2D")
@onready var area: Area2D = $Area2D
@onready var scrolling = true
@onready var invincible = false

## List of all animated sprites that comprise the obstacle
@export var animated_sprites: Array[AnimatedSprite2D]
## List of speed multipliers for when each collision shape is hit, in the same order as the shapes (e.g. 0.4 will reduce player speed *to* 40%)
@export var collision_speed_multipliers: Array[float]
@export var hit_sound: AudioStreamPlayer2D
## Shifts the sprite by this amount on hit for a more realistic tip over
@export var tip_over_distance: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area.body_shape_entered.connect(_on_body_shape_entered)
	for sprite in animated_sprites:
		sprite.play("Idle")

func is_scrolling() -> void:
	scrolling = false

func scrolling_again() -> void:
	scrolling = true

func is_invincible() -> void:
	invincible = true
	print("invincible")

func is_not_invincible() -> void:
	invincible = false
	print("vincible")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if scrolling:
		self.position.x = self.position.x - (speed_controller.get_speed()  * delta)
		if position.x <= -1500:
			queue_free() # Delete this node
	else:
		self.position.x = self.position.x

func _on_body_shape_entered(_body_rid: RID, body: Node2D, _body_shape_index: int, local_shape_index: int) -> void:
	if body is CharacterBody2D:
		var speed_multiplier = collision_speed_multipliers[local_shape_index]
		if not invincible:
			speed_controller.set_speed(speed_controller.get_speed() * speed_multiplier)
		area.set_deferred("monitoring", false)
		for sprite in animated_sprites:
			sprite.play("Hit")
			self.position.x += tip_over_distance
		hit_sound.play()
