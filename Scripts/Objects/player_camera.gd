class_name PlayerCamera

extends Camera2D

@export var hurt_stregth : float = 10
@export var hurt_duration : float = 0.25
@export var dead_stregth : float = 20
@export var dead_duration : float = 0.5
@export var power_attack_zoom_out_amount : float = 0.95
@export var power_attack_zoom_out_duration : float = 0.15
@export var power_attack_hold_duration : float = 0.2
@export var power_attack_zoom_in_duration : float = 0.1
@export var power_attack_shake_stregth : float = 15
@export var power_attack_shake_duration : float = 0.3

var zoom_tween : Tween
var base_camera_zoom : Vector2
var tween : Tween

func _ready() -> void:
	base_camera_zoom = zoom
	
	if not PlayerManager.player_get_hit.is_connected(player_get_hurt_function) :
		PlayerManager.player_get_hit.connect(player_get_hurt_function)
		
	if not PlayerManager.player_dead.is_connected(player_dead_function) :
		PlayerManager.player_dead.connect(player_dead_function)
	
	if not PlayerManager.player_power_attack_begin.is_connected(power_attack_function):
		PlayerManager.player_power_attack_begin.connect(power_attack_function)
	
	
func shake(stregth : float , duration : float) -> void :
	if tween and tween.is_valid() :
		tween.kill()
	tween = create_tween()
	tween.tween_method(add_shake_to_camera.bind(stregth) , 1.0 , 0.0 , duration)
	tween.tween_callback(reset_camera_shake)
	
func add_shake_to_camera(amount : float , stregth : float ) -> void :
	offset = Vector2(randf_range(-1.0 , 1) , randf_range(-1.0 , 1)) * stregth * amount
	
func reset_camera_shake() -> void :
	offset = Vector2.ZERO

func player_get_hurt_function() -> void :
	shake(hurt_stregth , hurt_duration)
	
func player_dead_function() -> void :
	shake(dead_stregth , dead_duration)
	
func power_attack_function() -> void :
	if zoom_tween and zoom_tween.is_valid() :
		zoom_tween.kill()
	zoom_tween = create_tween()
	zoom_tween.set_ignore_time_scale(true)
	zoom_tween.tween_property(self, "zoom", base_camera_zoom * power_attack_zoom_out_amount, power_attack_zoom_out_duration)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	zoom_tween.tween_interval(power_attack_hold_duration)
	zoom_tween.tween_property(self, "zoom", base_camera_zoom, power_attack_zoom_in_duration)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	zoom_tween.tween_callback(power_attack_shake_function)
	await zoom_tween.finished
	PlayerManager.player_power_attack.emit()
	Engine.time_scale = 1

func power_attack_shake_function() -> void :
	shake(power_attack_shake_stregth, power_attack_shake_duration)
