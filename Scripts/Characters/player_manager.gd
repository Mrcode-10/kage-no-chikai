extends Node

signal health_change(value)
signal player_dead
signal player_get_hit
signal player_power_attack
signal player_power_attack_begin
signal change_stamina(value)

var can_use_stamina_count : int = 5
var invincibility_frames_time : float = 1
var stamina : float = 100 :
	set(value):
		stamina = value
		change_stamina.emit(value)
var invincibility_id : int =  0
var is_player_alive : bool = true
var player_can_get_hit : bool = true
var health : int = 100 :
	set(value):
		health = value
		health_change.emit(health)

#------------------------- Health Manager
func decrease_health(value : int) -> void:
	if not player_can_get_hit or not is_player_alive:
		return
	health = max(health - value, 0)
	if health == 0 :
		is_player_alive = false
		player_dead.emit()
		# DEBUG BEGIN
		if OS.is_debug_build() :
			print("Player Health : " + str(health))
		# DEBUG END
	else :
		player_get_hit.emit()
		# DEBUG BEGIN
		if OS.is_debug_build() :
			print("Player Health : " + str(health))
		# DEBUG END
	player_can_get_hit = false
	invincibility_frames()

func increase_health(value : int) -> void:
	health = min(health + value , 100)

#------------------------ Game Over Functions

func reset() -> void :
	stamina = 100
	can_use_stamina_count = 5
	invincibility_id = 0
	health = 100
	player_can_get_hit = true
	is_player_alive = true

#------------------------- Player Invincibility Frames

func  invincibility_frames() -> void :
	invincibility_id += 1
	var my_id := invincibility_id
	await get_tree().create_timer(invincibility_frames_time , true).timeout
	if my_id != invincibility_id :
		return
	player_can_get_hit = true

#------------------------- Player Stamina Handle
func decrease_stamina(value : float):
	can_use_stamina_count -= 1
	stamina = max(stamina - value, 0)

func increase_stamina(value : float):
	stamina = min(stamina + value , 100)
