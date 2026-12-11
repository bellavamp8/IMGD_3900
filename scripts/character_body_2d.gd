extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -675.0
const JUMP_CUTOFF_FACTOR = 0.7
var deathsoundlock = 0;
var fastfeetlock = 0;
const FAST_FEET_THRESHOLD = 0.8 # Percentage of max speed at which to trigger fast feet

var jump_sound = preload("res://audio/sound effects/bc_jump1.wav")
var heavy_hit = preload("res://audio/sound effects/bc_hitheavy_muffled.wav")
var light_hit = preload("res://audio/sound effects/bc_hitlight_muffled.wav")
const FAST_FEET_VOLUME = 0.07

var sliding = 0;
var downdash = 0;
@onready var speed_controller = get_node("/root/Game/SpeedController")
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var footsteps: AudioStreamPlayer = $footsteps
@onready var sweating = false
@onready var alive = true
@onready var fire = false
@onready var unpaused = true
@onready var finished = false
@onready var DeathSound: AudioStreamPlayer2D = $DeathSound
@onready var FastFeet: AudioStreamPlayer = $FastFeet
@onready var CollisionBox: CollisionShape2D = $CollisionShape2D
@onready var SlideBox: CollisionShape2D = $CollisionShape2D_Slide
@onready var butler = $".."
@onready var starting_x = butler.position.x
@onready var starting_y = butler.position.y

var step_timer: float = 0.0



func _ready() -> void:
	FastFeet.play();
	FastFeet.set_volume_linear(0)


func footstepspeed(delta: float) -> void:
	if not alive or speed_controller.is_frozen() or not is_on_floor() or sliding == 1:
		footsteps.stop()
		step_timer = 0.0
		return

	var speed_ratio: float = 0.0
	if speed_controller.max_speed > 0:
		speed_ratio = clampf(speed_controller.current_speed / speed_controller.max_speed, 0.0, 1.0)

	var interval: float = lerp(0.5, 0.08, speed_ratio)
	
	step_timer -= delta
	if step_timer <= 0.0:
		footsteps.play()
		step_timer = interval
			
func play_jump_sound():
	var jump_sound_player = $sound_effects
	jump_sound_player.stream = jump_sound
	jump_sound_player.play()

func play_heavy_hit_sound():
	var heavy_hit_sound_player = $sound_effects
	heavy_hit_sound_player.stream = heavy_hit
	heavy_hit_sound_player.play()

func play_light_hit_sound():
	var light_hit_sound_player = $sound_effects
	light_hit_sound_player.stream = light_hit
	light_hit_sound_player.play()

func pause_animation() -> void:
	unpaused = false

func play_animation() -> void:
	unpaused = true

func is_sweating() -> void:
	sweating = true

func is_not_sweating() -> void:
	sweating = false

func is_alive() -> void:
	alive = false

func is_on_fire() -> void:
	fire = true

func is_not_on_fire() -> void:
	fire = false

func is_finished() -> void:
	finished = true

func is_not_finished() -> void:
	finished = false

func _physics_process(delta: float) -> void:
	footstepspeed(delta)
	
	if unpaused:
		if not finished:
			if alive:
				if sliding == 0:
					# Add the gravity.
					if not is_on_floor():
						velocity += (get_gravity() * delta*0.8)
						CollisionBox.disabled = false
						SlideBox.disabled = true
					
					if is_on_floor():
						downdash = 0;
						
					if is_on_floor() and sweating and fire:
						animated_sprite.play("Run (fire sweat)")
					elif is_on_floor() and fire:
						animated_sprite.play("Run (fire)")
					elif is_on_floor() and sweating:
						animated_sprite.play("Run (sweat)")
					elif is_on_floor():
						animated_sprite.play("Run")
				
				# Handle fast feet
				if speed_controller.current_speed >= speed_controller.max_speed * FAST_FEET_THRESHOLD:
					is_on_fire()
					if (fastfeetlock == 0):
						fastfeetlock = 1;
						FastFeet.set_volume_linear(FAST_FEET_VOLUME);
				else:
					is_not_on_fire()
					FastFeet.set_volume_linear(0);
					fastfeetlock = 0;

				# Handle all user inputs
				if not speed_controller.is_frozen():
					# Handle jump.
					if Input.is_action_just_pressed("jump") and is_on_floor():
						sliding = 0;
						velocity.y = JUMP_VELOCITY
						play_jump_sound()
						if sweating and fire:
							animated_sprite.play("Jump (fire sweat)")
						elif fire:
							animated_sprite.play("Jump (fire)")
						elif sweating:
							animated_sprite.play("Jump (sweat)")
						else:
							animated_sprite.play("Jump")
							
					# Slide
					if Input.is_action_just_pressed("slide"):
						if is_on_floor():
							if (sliding != 1):
								sliding = 1;
								CollisionBox.disabled = true
								SlideBox.disabled = false
								if sweating and fire:
									animated_sprite.play("Slide (fire sweat)")
								elif fire:
									animated_sprite.play("Slide (fire)")
								elif sweating:
									animated_sprite.play("Slide (sweat)")
								else:
									animated_sprite.play("Slide")
								await get_tree().create_timer(0.75).timeout
								sliding = 0;
								CollisionBox.disabled = false
								SlideBox.disabled = true
								
					# Down Dash
						elif (downdash == 0):
							downdash = 1;
							velocity.y = 750;
							if sweating and fire:
								animated_sprite.play("Down (fire sweat)")
							elif fire:
								animated_sprite.play("Down (fire)")
							elif sweating:
								animated_sprite.play("Down (sweat)")
							else:
								animated_sprite.play("Down")
							
						
					# Handle jump interrupt
					# If player stops holding the jump button before the apex of the jump (i.e. while their Y
					# velocity is upwards), then their velocity gets multiplied by a factor between 0 and 1,
					# which reduces their jump height less if they held the button for longer
					if Input.is_action_just_released("jump") and velocity.y < 0.0:
						velocity.y *= JUMP_CUTOFF_FACTOR
						
			else:
				if (deathsoundlock == 0):
					deathsoundlock = 1;
					DeathSound.play();
				animated_sprite.play("Fall")
				if animated_sprite.get_frame() == 2:
					animated_sprite.pause()
				animation_player.play("Death")
				footsteps.set_stream_paused(true)
	else:
		animated_sprite.pause()

	move_and_slide()

func _objective_clear() -> void:
	is_finished()
	animated_sprite.play("Stop")
	animation_player.play("Objective (Get to door)")

func _show_butler() -> void:
	butler.show()

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Death":
		get_tree().change_scene_to_file("res://scenes/game_over.tscn")
	if anim_name == "Objective (Get to door)":
		get_tree().call_group("background", "_open_door")
		animated_sprite.play("Walk Up")
		animation_player.play("Objective (Walk in door)")
	if anim_name == "Objective (Walk in door)":
		butler.hide()
		animation_player.play("Back to start")
