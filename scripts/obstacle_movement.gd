extends Node2D

@onready var speed_controller = get_node("/root/Game/SpeedController")
@onready var area: Area2D = $Area2D
@onready var animated_sprite: AnimatedSprite2D = $Area2D/AnimatedSprite2D
@onready var hit_sound: AudioStreamPlayer2D = $/root/Game/Player/CharacterBody2D/HitSoundLight
@onready var scrolling = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area.body_entered.connect(_on_body_entered)
	animated_sprite.play("Idle")

func is_scrolling() -> void:
	scrolling = false

func scrolling_again() -> void:
	scrolling = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if scrolling:
		self.position.x = self.position.x - (speed_controller.get_speed()  * delta)
		if position.x <= -1500:
			queue_free() # Delete this node
	else:
		self.position.x = self.position.x

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		speed_controller.set_speed(speed_controller.get_speed() * 0.4)
		area.set_deferred("monitoring", false)
		animated_sprite.play("Hit")
		hit_sound.play()
