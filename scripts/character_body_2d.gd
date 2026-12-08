extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -675.0
const JUMP_CUTOFF_FACTOR = 0.7
var deathsoundlock = 0;
var fastfeetlock = 0;


var jump_sound = preload("res://audio/sound effects/bc_jump1.wav")
var heavy_hit = preload("res://audio/sound effects/bc_hitheavy_muffled.wav")
var light_hit = preload("res://audio/sound effects/bc_hitlight_muffled.wav")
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
@onready var DeathSound: AudioStreamPlayer2D = $DeathSound
@onready var FastFeet: AudioStreamPlayer = $FastFeet
@onready var CollisionBox: CollisionShape2D = $CollisionShape2D
@onready var SlideBox: CollisionShape2D = $CollisionShape2D_Slide

var step_timer: float = 0.0



func _ready() -> void:
	FastFeet.play();


func  footstepspeed(delta: float) -> void:
	if not alive or not is_on_floor() or sliding == 1:
		footsteps.stop()
		step_timer = 0.0
		return

	var speed_ratio: float = 0.0
	if speed_controller.max_speed > 0:
		speed_ratio = clampf(speed_controller.current_speed / speed_controller.max_speed, 0.0, 1.0)

	var interval: float = lerp(1.00, 0.1, speed_ratio)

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

func _physics_process(delta: float) -> void:
	if unpaused:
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
					footsteps.set_stream_paused(false)
					animated_sprite.play("Run (fire sweat)")
				elif is_on_floor() and fire:
					footsteps.set_stream_paused(false)
					animated_sprite.play("Run (fire)")
				elif is_on_floor() and sweating:
					footsteps.set_stream_paused(false)
					animated_sprite.play("Run (sweat)")
				elif is_on_floor():
					footsteps.set_stream_paused(false)
					animated_sprite.play("Run")
			
				if speed_controller.current_speed >= speed_controller.max_speed:
					is_on_fire()
					if (fastfeetlock == 0):
						fastfeetlock = 1;
						FastFeet.play();
			else:
				is_not_on_fire()
				FastFeet.stop();
				fastfeetlock = 0;

			# Handle all user inputs
			if not speed_controller.is_frozen():
				# Handle jump.
				if Input.is_action_just_pressed("ui_accept") and is_on_floor():
					sliding = 0;
					velocity.y = JUMP_VELOCITY
					play_jump_sound()
					footsteps.set_stream_paused(true)
					if sweating and fire:
						footsteps.set_stream_paused(true)
						animated_sprite.play("Jump (fire sweat)")
					elif fire:
						footsteps.set_stream_paused(true)
						animated_sprite.play("Jump (fire)")
					elif sweating:
						footsteps.set_stream_paused(true)
						animated_sprite.play("Jump (sweat)")
					else:
						footsteps.set_stream_paused(true)
						animated_sprite.play("Jump")
						
				# Slide
				if Input.is_action_just_pressed("slide"):
					if is_on_floor():
						if (sliding != 1):
							print("SLIDING START"); #####DEBUG ONLY
							sliding = 1;
							CollisionBox.disabled = true
							SlideBox.disabled = false
							if sweating and fire:
								footsteps.set_stream_paused(true)
								animated_sprite.play("Slide (fire sweat)")
							elif fire:
								footsteps.set_stream_paused(true)
								animated_sprite.play("Slide (fire)")
							elif sweating:
								footsteps.set_stream_paused(true)
								animated_sprite.play("Slide (sweat)")
							else:
								footsteps.set_stream_paused(true)
								animated_sprite.play("Slide")
							await get_tree().create_timer(0.75).timeout
							sliding = 0;
							CollisionBox.disabled = false
							SlideBox.disabled = true
							print("SLIDING END"); #####DEBUG ONLY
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
				if Input.is_action_just_released("ui_accept") and velocity.y < 0.0:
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


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Death":
		get_tree().change_scene_to_file("res://scenes/game_over.tscn")
