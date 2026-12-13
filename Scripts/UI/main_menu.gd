extends Control

@export var delay_time : float = 0.2
@onready var play_button : Button = $MarginContainer/VBoxContainer/CenterContainer2/PlayGameButton
@onready var studio_site_button : Button = (
	$MarginContainer/VBoxContainer/CenterContainer3/StudioSiteButton
)
@onready var quit_game_button : Button = (
	$MarginContainer/VBoxContainer/CenterContainer4/QuitGameButton
)
@onready var change_button : Button = (
	$MarginContainer/VBoxContainer/CenterContainer5/ChangeControlerButton
)
@onready var hover_sound : AudioStreamPlayer = $HoverAudioStreamPlayer
@onready var click_sound : AudioStreamPlayer = $ClickAudioStreamPlayer

func _ready() -> void:
	match Controller.controller :
		Controller.ControllerEnum.MODERN:
			change_button.text = " Controls: Modern (A/D + Mouse + Space) "
		Controller.ControllerEnum.CLASSIC:
			change_button.text = " Controls: Classic (Arrows + ZXCV) "
	# Connect Pressed Signals
	if not play_button.pressed.is_connected(play_game_button_pressed):
		play_button.pressed.connect(play_game_button_pressed)

	if not studio_site_button.pressed.is_connected(studio_site_button_pressed):
		studio_site_button.pressed.connect(studio_site_button_pressed)

	if not quit_game_button.pressed.is_connected(quit_game_button_pressed) :
		quit_game_button.pressed.connect(quit_game_button_pressed)

	# Connect Hover Signals
	if not play_button.mouse_entered.is_connected(hover_on_button):
		play_button.mouse_entered.connect(hover_on_button)
	
	if not change_button.mouse_entered.is_connected(hover_on_button):
		change_button.mouse_entered.connect(hover_on_button)

	if not studio_site_button.mouse_entered.is_connected(hover_on_button):
		studio_site_button.mouse_entered.connect(hover_on_button)

	if not quit_game_button.mouse_entered.is_connected(hover_on_button) :
		quit_game_button.mouse_entered.connect(hover_on_button)

	# Connect Button Down Signals
	if not play_button.button_down.is_connected(button_down):
		play_button.button_down.connect(button_down)

	if not studio_site_button.button_down.is_connected(button_down):
		studio_site_button.button_down.connect(button_down)

	if not quit_game_button.button_down.is_connected(button_down) :
		quit_game_button.button_down.connect(button_down)
	
	if not change_button.button_down.is_connected(button_down):
		change_button.button_down.connect(button_down)

#------------------------------------ Button Pressed
func play_game_button_pressed() -> void:
	await delay()
	get_tree().change_scene_to_file("res://Scenes/Animation/intro_animation.tscn")

func studio_site_button_pressed() -> void:
	await delay()
	OS.shell_open("https://mrcode-10.github.io/my-awesome-site/")

func quit_game_button_pressed() -> void:
	await delay()
	get_tree().quit()

func delay() -> void:
	await get_tree().create_timer(delay_time).timeout


#------------------------------------- Hover Function
func hover_on_button() -> void:
	hover_sound.play()


#-------------------------------------- Button Down
func button_down() -> void:
	click_sound.play()

#-------------------------------------- Change Controler Buttons Handle
func _on_change_controler_button_pressed() -> void:
	match Controller.controller :
		Controller.ControllerEnum.MODERN:
			Controller.change_controller(Controller.ControllerEnum.CLASSIC)
			change_button.text = " Controls: Classic (Arrows + ZXCV) "
		Controller.ControllerEnum.CLASSIC:
			Controller.change_controller(Controller.ControllerEnum.MODERN)
			change_button.text = " Controls: Modern (A/D + Mouse + Space) "
