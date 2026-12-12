extends Node2D

enum ControllerEnum{
	MODERN , CLASSIC
}

signal change_controller_signal

var controller : ControllerEnum = ControllerEnum.CLASSIC

func _ready() -> void:
	change_controller(ControllerEnum.CLASSIC)

func change_controller(new_controller:ControllerEnum) -> void:
	controller = new_controller
	match controller:
		ControllerEnum.MODERN:
			add_action("move_right" , [create_key_event(KEY_D)])
			add_action("move_left" , [create_key_event(KEY_A)])
			add_action("jump" , [create_key_event(KEY_SPACE)])
			add_action("attack", [create_mouse_event(MOUSE_BUTTON_LEFT)])
			add_action("power_attack", [create_mouse_event(MOUSE_BUTTON_MIDDLE)])
			add_action("shot", [create_mouse_event(MOUSE_BUTTON_RIGHT)])
		ControllerEnum.CLASSIC:
			add_action("move_right" , [create_key_event(KEY_RIGHT)])
			add_action("move_left" , [create_key_event(KEY_LEFT)])
			add_action("jump" , [create_key_event(KEY_Z)])
			add_action("attack", [create_key_event(KEY_X)])
			add_action("power_attack", [create_key_event(KEY_V)])
			add_action("shot", [create_key_event(KEY_C)])
	
func add_action(action_name : StringName , events : Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	InputMap.action_erase_events(action_name)
	for event in events:
		InputMap.action_add_event(action_name , event)

func create_key_event(code : Key) -> InputEventKey:
	var event : InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	return event

func create_mouse_event(code : MouseButton) -> InputEventMouseButton:
	var event : InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = code
	return event
