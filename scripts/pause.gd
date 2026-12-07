extends Control

@onready var pause = $"."
@onready var paused = false

func _ready():
	pause.hide()

func _process(_delta):
	if Input.is_action_just_pressed("pause"):
		if paused == false:
			_show()
			paused = true
		else:
			_resume()
			paused = false

func _show() -> void:
	get_tree().paused = true
	paused = true
	pause.show()

func _resume() -> void:
	get_tree().paused = false
	paused = false
	pause.hide()

func _main_menu() -> void:
	get_tree().paused = false
	paused = false
	pause.hide()
	get_tree().change_scene_to_file("res://scenes/start_menu.tscn")

func _exit() -> void:
	get_tree().quit()
