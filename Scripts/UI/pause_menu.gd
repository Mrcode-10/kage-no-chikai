class_name PauseMenu

extends Control

var player : Player
@export var delay_time : float = 0.2
@onready var resume_button : Button = (
	$VBoxContainer/CenterContainer2/ResumeButton
)
@onready var quit_to_main_menu_button : Button = (
	$VBoxContainer/CenterContainer3/QuitToMainMenuButton
)
@onready var hover_sound : AudioStreamPlayer = $HoverAudioStreamPlayer
@onready var click_sound : AudioStreamPlayer = $ClickAudioStreamPlayer

func _ready() -> void:
	get_tree().paused = true

	# Connect Pressed Signals
	if not resume_button.pressed.is_connected(resume_game_button_pressed):
		resume_button.pressed.connect(resume_game_button_pressed)

	if not quit_to_main_menu_button.pressed.is_connected(quit_game_button_pressed):
		quit_to_main_menu_button.pressed.connect(quit_game_button_pressed)

	# Connect Hover Signals
	if not resume_button.mouse_entered.is_connected(hover_on_button):
		resume_button.mouse_entered.connect(hover_on_button)

	if not quit_to_main_menu_button.mouse_entered.is_connected(hover_on_button) :
		quit_to_main_menu_button.mouse_entered.connect(hover_on_button)

	# Connect Button Down Signals
	if not resume_button.button_down.is_connected(button_down):
		resume_button.button_down.connect(button_down)

	if not quit_to_main_menu_button.button_down.is_connected(button_down) :
		quit_to_main_menu_button.button_down.connect(button_down)


#------------------------------------ Button Pressed
func resume_game_button_pressed() -> void:
	delay()
	get_tree().paused = false
	player.pause_menu_opened = false
	queue_free()

func quit_game_button_pressed() -> void:
	delay()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")

func delay() -> void:
	await get_tree().create_timer(delay_time).timeout


#------------------------------------- Hover Function
func hover_on_button() -> void:
	hover_sound.play()


#-------------------------------------- Button Down
func button_down() -> void:
	click_sound.play()

#-------------------------------------- Unhandle Input
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_menu"):
		resume_game_button_pressed()
