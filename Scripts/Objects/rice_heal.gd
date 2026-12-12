extends Area2D

@export var heal_value : float = 10

func _ready() -> void:
	if not body_entered.is_connected(player_enterd):
		body_entered.connect(player_enterd)

func player_enterd(body : Node2D) -> void:
	if body.is_in_group("player"):
		PlayerManager.increase_health(heal_value)
		queue_free()
