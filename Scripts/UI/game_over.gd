extends Control

var flag : bool = true
@onready var animation_player : AnimationPlayer = $AnimationPlayer

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("enter"):
		if not flag :
				return
		flag = false
		animation_player.play("finish")
	elif event.is_action_pressed("esc"):
		if not flag :
				return
		flag = false
		animation_player.play("finish2")


func change_scene_to_level1() -> void:

	get_tree().change_scene_to_file("res://Scenes/Levels/level_1.tscn")
	
func change_scene_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")
