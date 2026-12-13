extends CharacterBody2D

enum State {
	IDLE , RUN , ATTACK , HURT , DEATH , CAST , PROTECT
}

@export var hp_animation_duration : float = 0.2
@export var protect_change_number : float = 1
@export var stop_distance_x : float = 25
@export var max_health : float = 40
@export var attack_damage : int = 10
@export var normal_damage : int = 5
@export var speed : float = 200
@export var can_chase_player : bool = true
@export var attack_time : float = 2
@export var damage_time : float = 1
@export var attack_first_delay : float = 1
@export var distance : float = 30
@export var cast_attack_min_distance : float = 280.0
@export var chance_number_for_two_attack : float = 0
@export var cast_attack_time : float = 2
@export var konai_file : PackedScene
@export var attack_frames : Array[int] = [2 , 8]
@export var cast_frames : Array[int] = [1,3]
@export var explosion_one : PackedScene
@export var explosion_two : PackedScene
@export var explosion_change : float = 0
@export var is_invulnerable_or_dead_time : float = 0.5
@export var attack_audio_frames : Array[int]
var explosion_targets : Array[Node]
var can_uer_power_attack : bool = false
var can_use_cast_attack : bool = false
var can_use_two_attack : bool = false
var is_distance_ok : bool = true
var health : float = 40
var state : State = State.IDLE
var direction : float = 1.0
var is_player_entered : bool = false
var is_edge : bool = false
var is_invulnerable_or_dead : bool = false
var player : Player
var should_move : bool = false
var can_attack : bool = false
var is_dead : bool = false
var hp_tween : Tween
@onready var is_invulnerable_or_dead_timer : Timer = $Timers/IsInvulnerableOrDeadTimer
@onready var animated_sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape : CollisionShape2D = $CollisionShape2D
@onready var ray_cast_left : RayCast2D = $RayCastNodees/RayCastLeft
@onready var ray_cast_right : RayCast2D = $RayCastNodees/RayCastRight
@onready var ray_cast_left_bottom : RayCast2D = $RayCastNodees/RayCastLeftBottom
@onready var ray_cast_right_bottom : RayCast2D = $RayCastNodees/RayCastRightBottom
@onready var wake_up_area : Area2D = $WakeUpArea
@onready var attack_timer : Timer = $Timers/AttackTimer
@onready var damage_timer : Timer = $Timers/DamageTimer
@onready var damage_area : Area2D = $DamageArea
@onready var attack_to_left_area : Area2D = $AttackAreaNodes/AttackLeftArea
@onready var attack_to_right_area : Area2D = $AttackAreaNodes/AttackRightArea
@onready var cast_timer : Timer = $Timers/CastTimer
@onready var left_target : Node2D = $konaiTargetNodes/LeftTarget
@onready var right_target : Node2D = $konaiTargetNodes/RightTarget
@onready var visible_on_screen_notif : VisibleOnScreenNotifier2D = (
	$VisibleOnScreenNotifier2D
)
@onready var explosion_animated_sprite : AnimatedSprite2D = $ExplosionAnimtedSprite
@onready var hp_bar : ProgressBar = $ProgressBar
@onready var audio_player_attack : AudioStreamPlayer = $AudioStreamPlayers/AttackAudioStreamPlayer
@onready var audio_player : AudioStreamPlayer = $AudioStreamPlayers/AudioStreamPlayer
@onready var audio_player_death : AudioStreamPlayer = $AudioStreamPlayers/DeathAudioStreamPlayer
@onready var audio_player_hit : AudioStreamPlayer = $AudioStreamPlayers/HitAudioStreamPlayer
@onready var audio_player_protect : AudioStreamPlayer = $AudioStreamPlayers/ProtectAudioStreamPlayer2

#--------------------------- Ready and
func _ready() -> void:
	explosion_animated_sprite.hide()
	explosion_targets = get_tree().get_nodes_in_group("explosion_targets")
	health = max_health

	hp_bar.value = (health / max_health) * 100

	if not explosion_animated_sprite.animation_finished.is_connected(explosion_animation_finished):
		explosion_animated_sprite.animation_finished.connect(explosion_animation_finished)
	
	# Connect Wake Up Area Signals
	if not wake_up_area.body_entered.is_connected(wake_up_area_body_entered):
		wake_up_area.body_entered.connect(wake_up_area_body_entered)
	if not wake_up_area.body_exited.is_connected(wake_up_area_body_exited):
		wake_up_area.body_exited.connect(wake_up_area_body_exited)
	# Connect animated sprite Signales
	if not animated_sprite.animation_finished.is_connected(animation_finished):
		animated_sprite.animation_finished.connect(animation_finished)

	if not animated_sprite.frame_changed.is_connected(animation_frame_changed):
		animated_sprite.frame_changed.connect(animation_frame_changed)

	# Connect Damage Area Signals To Functions
	if not damage_area.body_entered.is_connected(damage_to_player_entered):
		damage_area.body_entered.connect(damage_to_player_entered)
	if not damage_area.body_exited.is_connected(damage_to_player_exited):
		damage_area.body_exited.connect(damage_to_player_exited)

	# Connect Cast Timer Signals
	if not cast_timer.timeout.is_connected(cast_timer_timeout):
		cast_timer.timeout.connect(cast_timer_timeout)

	# Connect Visible On Screen Functions To Signals
	if not visible_on_screen_notif.screen_entered.is_connected(visible_on_screen_entered):
		visible_on_screen_notif.screen_entered.connect(visible_on_screen_entered)
	
	if not visible_on_screen_notif.screen_exited.is_connected(visible_on_scrreen_exited):
		visible_on_screen_notif.screen_exited.connect(visible_on_scrreen_exited)
	
	# Connect Player Manaer Power Attack Signal
	if not PlayerManager.player_power_attack.is_connected(power_attack_function):
		PlayerManager.player_power_attack.connect(power_attack_function)

	# Connect Timers Signals
	if not damage_timer.timeout.is_connected(damage_timer_timeout):
		damage_timer.timeout.connect(damage_timer_timeout)
	if not attack_timer.timeout.is_connected(attack_timer_timeout):
		attack_timer.timeout.connect(attack_timer_timeout)
	# Set wait time and ont shot for signals
	attack_timer.wait_time = attack_time
	damage_timer.wait_time = damage_time
	attack_timer.one_shot = false
	damage_timer.one_shot = false
	# Set the delay between attacks.
	attack_timer.wait_time = attack_time
	cast_timer.wait_time = cast_attack_time
	cast_timer.one_shot = false

	# Connect Attack Timer Signal
	if not attack_timer.timeout.is_connected(attack_timer_timeout):
		attack_timer.timeout.connect(attack_timer_timeout)
	# Connect attack area signals
	if not attack_to_left_area.body_entered.is_connected(_on_attack_left_area_body_entered):
		attack_to_left_area.body_entered.connect(_on_attack_left_area_body_entered)
	if not attack_to_left_area.body_exited.is_connected(_on_attack_left_area_body_exited):
		attack_to_left_area.body_exited.connect(_on_attack_left_area_body_exited)
	if not attack_to_right_area.body_entered.is_connected(_on_attack_right_area_body_entered):
		attack_to_right_area.body_entered.connect(_on_attack_right_area_body_entered)
	if not attack_to_right_area.body_exited.is_connected(_on_attack_right_area_body_exited):
		attack_to_right_area.body_exited.connect(_on_attack_right_area_body_exited)


	# is_invulnerable_or_dead_timer handle
	if not is_invulnerable_or_dead_timer.timeout.is_connected(_on_is_invulnerable_or_dead_timer_timeout):
		is_invulnerable_or_dead_timer.timeout.connect(_on_is_invulnerable_or_dead_timer_timeout)
	
	is_invulnerable_or_dead_timer.one_shot = true
	is_invulnerable_or_dead_timer.wait_time = is_invulnerable_or_dead_time

	_check_chance()
#------------------------------- Player Movement

func _physics_process(_delta: float) -> void:
	velocity.x = 0
	if not is_on_floor():
		velocity += get_gravity() * _delta

	# Handle enemy movement
	change_direction()
	# Handle Two attack cast
	if can_use_two_attack :
		_check_distance()
	if state == State.RUN and player != null and not can_use_cast_attack:
		should_move = true
		if  global_position.distance_to(player.global_position) <= distance :
			if player.animated_sprite.flip_h and not animated_sprite.flip_h :
				if global_position.x < player.global_position.x :
					should_move = false
			elif not player.animated_sprite.flip_h and animated_sprite.flip_h :
				if player.global_position.x < global_position.x :
					should_move = false

		if is_on_floor() and should_move and not is_edge:
			velocity.x = speed * direction
	if state == State.PROTECT :
		velocity.x = 0
	move_and_slide()
	# Animation Handle
	if not is_edge :
		update_flip_h()
	if can_use_cast_attack :
		update_flip_h()
	update_animation()

func change_direction() -> void:
	if can_chase_player and player != null :
		if not ray_cast_left_bottom.is_colliding() and not ray_cast_right_bottom.is_colliding() :
			return
		chase_player()
		if ((ray_cast_left.is_colliding()
				or not ray_cast_left_bottom.is_colliding())
				and direction == -1):
			if state != State.DEATH and state != State.HURT:
				is_edge = true
		elif ((ray_cast_right.is_colliding()
				or not ray_cast_right_bottom.is_colliding())
				and direction == 1):
			if state != State.DEATH and state != State.HURT:
				is_edge = true
		else:
			is_edge = false

	else:
		if ray_cast_left.is_colliding() or not ray_cast_left_bottom.is_colliding():
			direction = 1

		elif ray_cast_right.is_colliding() or not ray_cast_right_bottom.is_colliding():
			direction = -1

#------------------------------ State Handle
func change_state(new_state : State) -> void:
	if new_state != state and state != State.DEATH :
		if state == State.HURT and new_state != State.DEATH :
			#is_invulnerable_or_dead = false
			pass
		state = new_state
		match state :
			State.IDLE :
				animated_sprite.play("idle")
			State.HURT :
				animated_sprite.play("hurt")
			State.RUN :
				animated_sprite.play("run")
			State.DEATH :
				animated_sprite.play("death")
			State.ATTACK :
				animated_sprite.play("attack")
			State.CAST :
				animated_sprite.play("cast")
			State.PROTECT :
				animated_sprite.play("protect")
			_:
				pass

#-------------------------------- Animation Handle
func update_animation() -> void :
	if state == State.HURT or state==State.ATTACK or state == State.PROTECT:
		return
	# Animation Handle
	if is_on_floor() :
		if (not is_edge
			and is_distance_ok
			and is_player_entered
			and global_position.distance_to(player.global_position) > distance):
			if can_use_cast_attack :
				change_state(State.IDLE)
			else :
				change_state(State.RUN)

		else:
			change_state(State.IDLE)

	# else :
	# 	#TODO fix this part better
	# 	if velocity.y > 0 :
	# 		change_state(State.FALL)
	# 	else :
	# 		change_state(State.JUMP)

func update_flip_h() -> void :
	if can_use_cast_attack :
		update_flip_h_cast_attack()

	else :
		update_flip_h_near_attack()

func update_flip_h_near_attack() -> void:
	if player != null :
		if abs(global_position.x - player.global_position.x) < 25 :
			velocity.x = 0
			# اضافه کردن PROTECT و CAST به لیست محافظت‌شده‌ها:
			if state != State.DEATH and state != State.HURT and state != State.ATTACK and state != State.PROTECT and state != State.CAST:
				change_state(State.IDLE)
			is_distance_ok = false
			return
		is_distance_ok = true
	else :
		is_distance_ok = true
	if velocity.x > 0 :
		if animated_sprite.flip_h :
			animated_sprite.flip_h = false
			attack_to_left_area.set_deferred("monitoring" , false)
			attack_to_right_area.set_deferred("monitoring" , true)
	elif velocity.x < 0 :
		if not animated_sprite.flip_h :
			animated_sprite.flip_h = true
			attack_to_left_area.set_deferred("monitoring" , true)
			attack_to_right_area.set_deferred("monitoring" , false)

func update_flip_h_cast_attack() -> void:
	if player == null :
		return
	if comparison_player_and_enemy_x() :
		if animated_sprite.flip_h:
			animated_sprite.flip_h = false
			attack_to_left_area.set_deferred("monitoring" , false)
			attack_to_right_area.set_deferred("monitoring" , true)
	else :
		if not animated_sprite.flip_h:
			animated_sprite.flip_h = true
			attack_to_left_area.set_deferred("monitoring" , true)
			attack_to_right_area.set_deferred("monitoring" , false)

func comparison_player_and_enemy_x() -> bool:
	return player.global_position.x > global_position.x

func animation_frame_changed() -> void :
	if state == State.ATTACK and animated_sprite.frame == attack_frames[0] :
		explosion_begin()
	if state == State.ATTACK and animated_sprite.frame in attack_frames:
		attack()
	if state == State.ATTACK and animated_sprite.frame in attack_audio_frames:
		sound_attack()
	#elif state == State.CAST and animated_sprite.frame in cast_frames:
		#cast_spawn()
	
	

#------------------------------- Wake Up Handle
func wake_up_area_body_entered(body : Node2D) -> void:
	if body.is_in_group("player") :
		player = body
		is_player_entered = true
		if not can_use_cast_attack :
			change_state(State.RUN)

func wake_up_area_body_exited(body : Node2D) -> void:
	if body.is_in_group("player"):
		player = null
		is_player_entered = false
		change_state(State.IDLE)
		cast_timer_finish()


#------------------------------ Hurt And Death Handle
func take_damage_for_enemy(damage_number:float) -> void :
	# DEBUG BEGIN
	if OS.is_debug_build():
		print("Enemy 3 get damage from player : enemy side")
	# DEBUG END
	if is_invulnerable_or_dead and not is_dead:
		change_state(State.PROTECT)
	if not is_invulnerable_or_dead and not is_dead:
		if protect() :
			return
		health = maxf(health-damage_number,0)
		hp_animation()
		change_explosion_chance()
		# Death handle
		if health == 0 :
			sound_death()
			is_dead = true
			can_attack = false
			finish_attack()
			death()
		# Hurt Handle
		else :
			sound_hit()
			finish_attack()
			change_state(State.HURT)
		if is_invulnerable_or_dead_timer.is_stopped():
			is_invulnerable_or_dead_timer.start()
			print_debug("boss is_invulnerable_or_dead_timer start ")
		is_invulnerable_or_dead = true

func death() -> void :
	# TODO
	# spawn_heal_item()
	cast_timer_finish()
	damage_area.set_deferred("monitoring",false)
	attack_to_left_area.set_deferred("monitoring" , false)
	attack_to_right_area.set_deferred("monitoring" , false)
	if not damage_timer.is_stopped() :
		damage_timer.stop()
	change_state(State.DEATH)


#---------------------------- Animation Sprite Handle
func animation_finished() -> void :
	if animated_sprite.animation == "hurt" :
		#is_invulnerable_or_dead = false
		if can_attack :
			attack_timer.start()
		change_state(State.RUN)
		update_animation()
	elif animated_sprite.animation == "death" :
		await get_tree().create_timer(1).timeout
		get_tree().change_scene_to_file("res://Scenes/Animation/outro_animation.tscn")
	elif animated_sprite.animation == "attack" :
		change_state(State.IDLE)
		update_animation()
	elif animated_sprite.animation == "cast":
		change_state(State.IDLE)
		update_animation()
	elif animated_sprite.animation == "protect":
		change_state(State.IDLE)
		update_animation()

#--------------------------- Chase Player
func chase_player() -> void :
	if player.global_position.x > global_position.x :
		direction = 1
	elif player.global_position.x < global_position.x :
		direction = -1


#--------------------------- Damage To Player
func damage_to_player_entered(_body : Node2D):
	# BEGIN DEBUG
	if OS.is_debug_build() :
		print("area work good right!")
	# END DEBUG
	if _body.has_method("take_damage") :
		_body.take_damage(normal_damage)
		if damage_timer.is_stopped() :
			damage_timer.start()
			# BRGIN DEBUG
			if OS.is_debug_build() :
				print("enemy attack to player 😎")
			# END DEBUG

func damage_to_player_exited(_body : Node2D):
	if not damage_timer.is_stopped() :
		damage_timer.stop()


#----------------------------- Damage Timer Handle
func damage_timer_timeout() -> void:
	if player == null:
		return
	player.take_damage(normal_damage)


#----------------------------- Attack Handle
# Attack Handle

func attack() -> void :
	# check player isn't null
	if player == null or not can_attack :
		return
	if player.has_method("take_damage") :
		player.take_damage(attack_damage)

func finish_attack() -> void :
	if not attack_timer.is_stopped() :
		attack_timer.stop()


func _on_attack_right_area_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	# after little delay attack to player
	await get_tree().create_timer(attack_first_delay).timeout
	if (
		not is_inside_tree()
		or not attack_to_right_area.overlaps_body(body)
		or player == null
		or state == State.HURT
		or state == State.DEATH
	):
		return
	change_state(State.ATTACK)
	can_attack = true
	if attack_timer.is_stopped() :
		attack_timer.start()


func _on_attack_right_area_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player") :
		return
	finish_attack()
	can_attack = false


func _on_attack_left_area_body_entered(body: Node2D) -> void:
	if body is not Player :
		return
	# after little delay attack to player
	await get_tree().create_timer(attack_first_delay).timeout
	if (
		not is_inside_tree()
		or not attack_to_left_area.overlaps_body(body)
		or player == null
		or state == State.HURT
		or state == State.DEATH
	):
		return
	change_state(State.ATTACK)
	if attack_timer.is_stopped() :
		attack_timer.start()
	can_attack = true


func _on_attack_left_area_body_exited(body: Node2D) -> void:
	if body is not Player :
		return
	finish_attack()
	can_attack = false


#------------------------------- Attack Timer Handle
func attack_timer_timeout() -> void:
	if (
		not is_inside_tree()
		or player == null
		or state == State.HURT
		or state == State.DEATH
		or not can_attack
	):
		return
	change_state(State.ATTACK)


#------------------------------------ Cast
func cast_spawn() -> void:
	if konai_file == null :
		return
	var konai : Konai = konai_file.instantiate()
	if konai != null :
		if animated_sprite.flip_h:
				konai.global_position = left_target.global_position
				konai.set("direction", -1)
		else:
			konai.global_position = right_target.global_position
			konai.set("direction", 1)
		get_tree().current_scene.add_child(konai)


func cast_timer_start() -> void:
	if cast_timer.is_stopped():
		cast_timer.start()

func cast_timer_finish() -> void:
	if not cast_timer.is_stopped():
		cast_timer.stop()

func cast_timer_timeout() -> void:
	if state == State.DEATH or state == State.HURT or is_dead :
		return
	change_state(State.CAST)




#------------------------------------ Two Attack First Check
func _check_chance() -> void:
	if randf() <= chance_number_for_two_attack :
		can_use_two_attack = true

func _check_distance() -> void:
	if player == null :
		return
	if is_edge and not can_attack :
		can_use_cast_attack = true
		cast_timer_start()
		return
	if global_position.distance_to(player.global_position) <= cast_attack_min_distance :
		can_use_cast_attack = false
		cast_timer_finish()
		return
	can_use_cast_attack = true
	cast_timer_start()

#------------------------------------ TODO boss manager for boss
# func boss_dead_function() -> void :
# 	if state == STATE.DEATH :
# 		return
# 	is_invulnerable_or_dead = false
# 	take_damage(1000)


#------------------------------------ Power Attack Handle
func power_attack_function() -> void:
	if can_uer_power_attack :
		is_invulnerable_or_dead = false
		take_damage_for_enemy(60)

func visible_on_screen_entered() -> void:
	can_uer_power_attack = true
	

func visible_on_scrreen_exited() -> void:
	can_uer_power_attack = false

#---------------------------------- Protect Handle
func protect() -> bool:
	var random_number : float = randf()
	if random_number <= protect_change_number :
		sound_protect()
		change_state(State.PROTECT)
		return true
	return false



#---------------------------------- Explosion Handle
func explosion() -> void:
	var file : PackedScene
	var random_number : int = randi()
	if random_number % 2 == 0 and explosion_one :
		file = explosion_one
	elif explosion_two :
		file = explosion_two
	if file == null :
		return
	for target in explosion_targets :
		var item = file.instantiate()
		get_tree().current_scene.add_child(item)
		item.global_position = (target as Node2D).global_position
	
func explosion_check_chance() -> bool:
	return randf() <= explosion_change

func change_explosion_chance() -> void:
	if health > 160 and health <= 200 :
		explosion_change = 0.2
		protect_change_number = 0.5
		is_invulnerable_or_dead_time = 1
		is_invulnerable_or_dead_timer.wait_time = is_invulnerable_or_dead_time
		
	elif health <= 160 and health > 120 :
		explosion_change = 0.4
		protect_change_number = 0.6
		is_invulnerable_or_dead_time = 1.5
		is_invulnerable_or_dead_timer.wait_time = is_invulnerable_or_dead_time
	
	elif health <= 120 and health > 80 :
		explosion_change = 0.5
		protect_change_number = 0.65
		is_invulnerable_or_dead_time = 2
		is_invulnerable_or_dead_timer.wait_time = is_invulnerable_or_dead_time
	
	elif health <= 80 :
		explosion_change = 0.6
		protect_change_number = 0.7
		is_invulnerable_or_dead_time = 2.5
		is_invulnerable_or_dead_timer.wait_time = is_invulnerable_or_dead_time

func explosion_begin() -> void:
	if explosion_targets and explosion_check_chance():
		explosion_animated_sprite.show()
		explosion_animated_sprite.play("default")
		sound()

func explosion_animation_finished() -> void:
	explosion()
	explosion_animated_sprite.hide()


#--------------------------------------- Hp Bar Handle
func hp_animation() -> void:
	if hp_tween and hp_tween.is_valid():
		hp_tween.kill()
	hp_tween = create_tween()
	hp_tween.tween_property(
		hp_bar , "value" , (health / max_health) * 100, hp_animation_duration
	)

#--------------------------------------- Is Invulnerable Or Dead Timer Handle
func _on_is_invulnerable_or_dead_timer_timeout() -> void:
	is_invulnerable_or_dead = false
	
	
#--------------------------------------- Audio Handle
func sound_attack() -> void:
	audio_player_attack.play()

func sound() -> void:
	audio_player.play()

func sound_death() -> void:
	audio_player_death.play()
	
func sound_hit() -> void:
	audio_player_hit.play()
	
func sound_protect() -> void:
	audio_player_protect.play()
