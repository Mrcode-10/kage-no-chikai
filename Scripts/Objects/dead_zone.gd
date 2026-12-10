class_name DeadZone

extends Area2D

func _ready() -> void:
	if not body_entered.is_connected(player_entered_dead_zone) :
		body_entered.connect(player_entered_dead_zone)

func player_entered_dead_zone(body : Node2D) -> void:
	PlayerManager.decrease_health(1000)	
