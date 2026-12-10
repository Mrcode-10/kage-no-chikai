class_name Konai

extends Area2D

@export var speed: float = 400.0
@export var damage: int = 10
@export var max_distance : float = 1000.0
var direction : float = 1.0
var tween : Tween = null
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var visible_on_screen : VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

func _ready() -> void:
	# set the flip h of the arrow based on the direction variable
	if direction < 0 :
		animated_sprite.flip_h = true
	else :
		animated_sprite.flip_h = false
		
	if not visible_on_screen.screen_exited.is_connected(visible_on_screen_notifier_2d_screen_exited):
		visible_on_screen.screen_exited.connect(visible_on_screen_notifier_2d_screen_exited)

	if not PlayerManager.player_power_attack.is_connected(power_atttack_function):
		PlayerManager.player_power_attack.connect(power_atttack_function)

	#if tween == null:
		#tween = create_tween()
		#tween.tween_property(
			#self , "global_position",
			#global_position + Vector2(direction * max_distance, 0),
			#max_distance / speed
		#)
		#tween.tween_callback(tween_completed)
		
func _physics_process(delta: float) -> void:
	global_position = global_position + direction * speed * Vector2(1,0) * delta

#------------------------ Body Entered
func _body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
	if tween != null:
		tween.kill()
	queue_free()

#------------------------ Animation Finished
func tween_completed() -> void:
	if tween != null:
		tween.kill()
	queue_free()


func take_damage_for_enemy(_value : float) -> void:
	queue_free()
	

#------------------------------------ Visible On Screen Handle
func visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
	
	
#------------------------------------- Power Attack Handle
func power_atttack_function() ->void:
	queue_free()
