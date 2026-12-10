extends Control


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("enter"):
		get_tree().change_scene_to_file("res://Scenes/Levels/level_1.tscn")
	elif event.is_action_pressed("esc"):
		get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")
