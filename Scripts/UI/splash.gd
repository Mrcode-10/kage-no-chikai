extends Control

@onready var animation_player : AnimationPlayer = $AnimationPlayer
const skip_time : float = 3.0

func change_scene() -> void:
	get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")
	
	
func _unhandled_input(event: InputEvent) -> void:
	if (
		event.is_pressed() and not event.is_echo() 
		and animation_player.current_animation_position >= skip_time
	):
		change_scene()
