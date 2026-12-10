extends Control


@export var animation_duration : float = 0.4
var hp_tween : Tween
var stamina_tween : Tween
@onready var hp : ProgressBar = (
	$MarginContainer/VBoxContainer/CenterContainer/HP
)
@onready var stamina : ProgressBar = (
	$MarginContainer/VBoxContainer/CenterContainer2/Stamina
)


func _ready() -> void:
	hp.value = PlayerManager.health
	
	stamina.value = PlayerManager.stamina


	if not PlayerManager.health_change.is_connected(hp_animation):
		PlayerManager.health_change.connect(hp_animation)
	
	if not PlayerManager.change_stamina.is_connected(stamina_animation):
		PlayerManager.change_stamina.connect(stamina_animation)


#-------------------------------- Animation Handle
func hp_animation(value : float) -> void:
	if hp_tween and hp_tween.is_valid():
		hp_tween.kill()
	hp_tween = create_tween()
	hp_tween.tween_property(
		hp , "value" , value , animation_duration
	)

func stamina_animation(value : float) -> void:
	if stamina_tween and stamina_tween.is_valid():
		stamina_tween.kill()
	stamina_tween = create_tween()
	stamina_tween.tween_property(
		stamina , "value" , value , animation_duration
	)
