extends Control

@onready var speed_controller = get_node("/root/Game/SpeedController")

func _restart() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	speed_controller.unpause()

func _exit() -> void:
	get_tree().quit()

func _main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/start_menu.tscn")
