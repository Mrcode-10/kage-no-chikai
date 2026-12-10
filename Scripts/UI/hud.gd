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


	if not PlayerManager.health_change.is_connected(hp_animation):
		PlayerManager.health_change.connect(hp_animation)

	#TODO do this for stamina


#-------------------------------- Animation Handle
func hp_animation(value : float) -> void:
	if hp_tween and hp_tween.is_valid():
		hp_tween.kill()
	hp_tween = create_tween()
	hp_tween.tween_property(
		hp , "value" , value , animation_duration
	)

func stamina_animation() -> void:
	if stamina_tween and stamina_tween.is_valid():
		stamina_tween.kill()
	stamina_tween = create_tween()
	# TODO do this with stamina
	stamina_tween.tween_property(
		stamina , "value" , PlayerManager.health , animation_duration
	)
