extends Node2D

var animation_count : int = 0
var can_change_animation : bool = true
@onready var animation_player : AnimationPlayer = $MangaAnimationPlayer
@onready var audio_player_esc : AudioStreamPlayer = $EscAudioStreamPlayer
var flag : bool = true

func _ready() -> void:
	if not animation_player.animation_finished.is_connected(animation_finished):
		animation_player.animation_finished.connect(animation_finished)

#---------------------------------------- Manga Animation Player Handle
func animation_handler() -> void:
	animation_count += 1
	match animation_count:
		1:
			animation_player.play("animation1")
		2:
			animation_player.play("animation2")
		3:
			animation_player.play("animation3")
		4:
			animation_player.play("animation4")
		5:
			animation_player.play("animation5")
		6:
			animation_player.play("animation6")
		7:
			animation_player.play("animation7")
		8:
			animation_player.play("animation8")
		9:
			animation_player.play("animation9")
		10:
			animation_player.play("animation10")
		11:
			animation_player.play("animation11")
		12:
			animation_player.play("animtion12")
		13:
			animation_player.play("animation13")
	can_change_animation = false
			
func animation_finished(anim_name : StringName) -> void:
	can_change_animation = true
			
#--------------------------------------------- Input Handle
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("enter") and can_change_animation and flag:
		animation_handler()
	elif event.is_action_pressed("esc") and flag:
		flag = false
		audio_player_esc.play()
		animation_player.play("animation13")


#----------------------------------------------- Change Scene
func change_scene() -> void:
	get_tree().change_scene_to_file("res://Scenes/Levels/level_1.tscn")
