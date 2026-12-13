extends Area2D

@export var heal_value : float = 10
@onready var audio_stream_player : AudioStreamPlayer2D = $AudioStreamPlayer2D

func _ready() -> void:
	if not body_entered.is_connected(player_enterd):
		body_entered.connect(player_enterd)

func player_enterd(body : Node2D) -> void:
	if body.is_in_group("player"):
		PlayerManager.increase_health(heal_value)
		audio_stream_player.play()
		hide()
		set_deferred("monitoring" , false)
		await audio_stream_player.finished
		queue_free()
