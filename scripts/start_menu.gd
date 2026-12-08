extends Control

func _start() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _exit() -> void:
	get_tree().quit()

func _credits() -> void:
	get_tree().change_scene_to_file("res://scenes/credits.tscn")

func _help() -> void:
	get_tree().change_scene_to_file("res://scenes/instructions.tscn")
