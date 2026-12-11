extends Control


func _main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/start_menu.tscn")

func _invincible() -> void:
	get_tree().call_group("background", "is_invincible")

func _not_invincible() -> void:
	get_tree().call_group("background", "is_not_invincible")

#func _process(delta: float) -> void:
	#if $Invincibility.pressed:
		#_invincible()
	#else:
		#_not_invincible()
	#
