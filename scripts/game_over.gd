extends Control


func _restart() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _exit() -> void:
	get_tree().quit()
