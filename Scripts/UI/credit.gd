extends Control

@onready var anim : AnimationPlayer = $AnimationPlayer

func change_scene() -> void:
	get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and anim.current_animation_position > 2 :
		change_scene()
