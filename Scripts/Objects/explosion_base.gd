extends Area2D

@export var damage : float = 10
@export var animated_sprite : AnimatedSprite2D

#-------------------------------------- Ready
func _ready() -> void:
	# Conncet Signals To Functions
	if not animated_sprite.animation_finished.is_connected(animation_finished):
		animated_sprite.animation_finished.connect(animation_finished)
	if not body_entered.is_connected(player_entered):
		body_entered.connect(player_entered)
	
#-------------------------------------- Animation Finish Handle
func animation_finished() -> void:
	queue_free()


#-------------------------------------- Area Handle
func player_entered(body : Node2D) -> void:
	if body.is_in_group("player") or body is Player:
		PlayerManager.decrease_health(damage)
