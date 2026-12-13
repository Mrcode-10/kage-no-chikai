class_name Player

extends CharacterBody2D

enum State {
	IDLE , RUN , ATTACK , POWER_ATTACK , HURT , SHOT , DEATH , JUMP , LANDING
}

@export var speed : float = 300.0
@export var jump_velocity : float = -400.0
@export var reload_time : float = 1.0
@export var coyote_time : float = 0.5
@export var buffer_time : float = 0.15
@export var arrow_file : PackedScene
@export var stomp_enemy_damage : int = 5
@export var stomp_max_number : int = 3
@export var stomp_timer_duration : float = 3.0
@export var attack_damage : int = 20
@export var pause_menu_file : PackedScene
@export var pause_menu_canvas_layer : CanvasLayer
@export var game_over_scene : PackedScene
@export var attack_sound_frames : Array[int]
var pause_menu_opened : bool = false
var stomp_enemy_count : int = 0
var state : State = State.IDLE
var can_change_state : bool = true
var is_dead : bool = false
var can_jump : bool = true
var jump_button_pressed : bool = false
var attack_frames : Array[int] = [3 , 8 , 14]
var attack_frame_ends : Array[int] = [4 , 9 , 15]
var attack_button_pressed_count : int = 0
var can_landing : bool = false
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var coyote_jump_timer: Timer = $Timers/CoyoteJumpTimer
@onready var buffer_jump_timer: Timer = $Timers/BufferJumpTimer
@onready var arrow_spawn_position_left: Node2D = $ArrowTargets/LeftTarget
@onready var arrow_spawn_position_right: Node2D = $ArrowTargets/RightTarget
@onready var stomp_area: Area2D = $StompArea
@onready var stimp_timer: Timer = $Timers/StimpTimer
@onready var attack_area_left: Area2D = $AttackAreaLeft
@onready var attack_area_right: Area2D = $AttackAreaRight
@onready var audio_player_attack : AudioStreamPlayer = $AudioStreamPlayers/AttackAudioStreamPlayer
@onready var audio_player_bow : AudioStreamPlayer = $AudioStreamPlayers/BowAttackAudioStreamPlayer
@onready var power_attack_audio : AudioStreamPlayer = $AudioStreamPlayers/PowerAttackAudioStreamPlayer
@onready var audio_player_hurt : AudioStreamPlayer = $AudioStreamPlayers/HurtAudioStreamPlayer
@onready var audio_player_death : AudioStreamPlayer = $AudioStreamPlayers/DeathAudioStreamPlayer
@onready var audio_player_jump : AudioStreamPlayer = $AudioStreamPlayers/JumpAudioStreamPlayer

func _ready() -> void:
	# Connect the animation_finished signal to the function.
	if animated_sprite and not animated_sprite.animation_finished.is_connected(
		_on_animated_sprite_2d_animation_finished
	):
		animated_sprite.animation_finished.connect(_on_animated_sprite_2d_animation_finished)

	# Connect the coyote_jump_timer timeout signal to the function.
	if coyote_jump_timer and not coyote_jump_timer.timeout.is_connected(coyote_jump_timer_timeout):
		coyote_jump_timer.timeout.connect(coyote_jump_timer_timeout)

	# Connect the buffer_jump_timer timeout signal to the function.
	if buffer_jump_timer and not buffer_jump_timer.timeout.is_connected(buffer_jump_timer_timeout):
		buffer_jump_timer.timeout.connect(buffer_jump_timer_timeout)

	# Connect the frame_changed signal to the function.
	if animated_sprite and not animated_sprite.frame_changed.is_connected(
		_on_animated_sprite_2d_frame_changed
	):
		animated_sprite.frame_changed.connect(_on_animated_sprite_2d_frame_changed)

	# Connect the stomp_area body_entered signal to the function.
	if stomp_area and not stomp_area.body_entered.is_connected(stomp_enemy):
		stomp_area.body_entered.connect(stomp_enemy)

	# Connect the stimp_timer timeout signal to the function.
	if stimp_timer and not stimp_timer.timeout.is_connected(stomp_timer_timeout):
		stimp_timer.timeout.connect(stomp_timer_timeout)

	# Connect Player Manager Signals to player functions
	if not PlayerManager.player_dead.is_connected(die):
		PlayerManager.player_dead.connect(die)
	if not PlayerManager.player_get_hit.is_connected(get_hurt) :
		PlayerManager.player_get_hit.connect(get_hurt)

	# Set the wait_time and one_shot properties for the timers.
	coyote_jump_timer.wait_time = coyote_time
	buffer_jump_timer.wait_time = buffer_time
	coyote_jump_timer.one_shot = true
	buffer_jump_timer.one_shot = true
	stimp_timer.wait_time = stomp_timer_duration
	stimp_timer.one_shot = true

func _physics_process(delta: float) -> void:
	# update flip_h
	change_flip_h()
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		start_coyote_jump()

	else :
		# reset jump values
		if is_dead:
			change_state(State.DEATH)
		reset_jump()
		stomp_enemy_count = 0
	# Handle state change.
	if not can_change_state or is_dead:
		velocity.x = move_toward(velocity.x, 0, speed)
		move_and_slide()
		return

	# Handle jump.
	if Input.is_action_just_pressed("jump"):
		jump_button_pressed = true
		buffer_jump_timer.start()
		# DEBUG BEGIN
		if OS.is_debug_build():
			print("Jump Buffer Started")
		# DEBUG END
	if can_jump and jump_button_pressed:
		sound_jump()
		velocity.y = jump_velocity
		can_jump = false
		jump_button_pressed = false
		# DEBUG BEGIN
		if OS.is_debug_build():
			print("Player use jump")
		# DEBUG END

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide()
	# update animation
	animation_update()


#--------------------------------- State Handle

func change_state(new_state: State) -> void:
	if state == new_state or state == State.DEATH:
		return

	state = new_state
	Engine.time_scale = 1
	match state:
		State.IDLE:
			animated_sprite.play("idle")
		State.RUN:
			animated_sprite.play("run")
		State.ATTACK:
			animated_sprite.play("attack")
		State.POWER_ATTACK:
			animated_sprite.play("power_attack")
		State.HURT:
			animated_sprite.play("hurt")
		State.SHOT:
			animated_sprite.play("shot")
		State.DEATH:
			sound_death()
			animated_sprite.play("death")
		State.JUMP:
			animated_sprite.play("jump")
		State.LANDING:
			animated_sprite.play("landing")


#--------------------------------- Animation Update
func animation_update() -> void:
	if is_on_floor():
		if abs(velocity.x) >= 0.2 :
			change_state(State.RUN)
			can_landing = false
		elif can_landing and not jump_button_pressed :
			can_landing = false
			can_change_state = false
			change_state(State.LANDING)
		else:
			change_state(State.IDLE)
	else:
		can_landing = true
		change_state(State.JUMP)

func change_flip_h() -> void:
	if Input.is_action_pressed("move_left"):
		animated_sprite.flip_h = true
	elif Input.is_action_pressed("move_right"):
		animated_sprite.flip_h = false

#--------------------------------- Input Handle
func _unhandled_input(event: InputEvent) -> void:
	if state == State.DEATH or is_dead or state == State.HURT:
		return
	if event.is_action_pressed("attack"):
		attack_button_pressed_count += 1
		change_state(State.ATTACK)
		can_change_state = false
		# DEBUG BEGIN
		if OS.is_debug_build():
			print("Attack Button Pressed")
		# DEBUG END
	elif event.is_action_pressed("power_attack"):
		Engine.time_scale = 0.5
		change_state(State.POWER_ATTACK)
		can_change_state = false
	elif event.is_action_pressed("shot"):
		attack_button_pressed_count = 0
		change_state(State.SHOT)
		can_change_state = false
	elif event.is_action_pressed("pause_menu"):
		if not pause_menu_opened :
			pause_menu_create()

	# DEBUG BEGIN
	if OS.is_debug_build():
		if event.is_action_pressed("test_death"):
			PlayerManager.decrease_health(1500)
		elif event.is_action_pressed("test_hurt"):
			PlayerManager.decrease_health(10)
	# DEBUG END


#--------------------------------- Animation Finished Handle
func _on_animated_sprite_2d_animation_finished() -> void:
	if not is_dead:
		if (state == State.ATTACK or
			state == State.POWER_ATTACK or
			state == State.SHOT or
			state == State.LANDING):
			if state == State.ATTACK :
				attack_button_pressed_count = 0
			can_change_state = true
			animation_update()
			# DEBUG BEGIN
			if OS.is_debug_build():
				print("Animation Finished")
			# DEBUG END

		elif state == State.HURT:
			can_change_state = true
			animation_update()
			# DEBUG BEGIN
			if OS.is_debug_build():
				print("Hurt Animation Finished")
			# DEBUG END

	if state == State.DEATH:
		can_change_state = false
		# Create a timer to wait for 1 second before reloading the scene
		await get_tree().create_timer(reload_time).timeout
		# TODO change this to gameover scene
		PlayerManager.reset()
		get_tree().change_scene_to_packed(game_over_scene)


#--------------------------------- Player Manager Functions
func die() -> void:
	is_dead = true
	Engine.time_scale = 1

func get_hurt() -> void:
	if not is_dead:
		Engine.time_scale = 1
		sound_hurt()
		change_state(State.HURT)
		can_change_state = false

#--------------------------------- Coyote Jump
func coyote_jump_timer_timeout() -> void:
	can_jump = false
	# DEBUG BEGIN
	if OS.is_debug_build():
		print("Coyote Jump Timer Ended")
	# DEBUG END

func reset_jump() -> void:
	can_jump = true
	if not coyote_jump_timer.is_stopped():
		coyote_jump_timer.stop()

func start_coyote_jump() -> void:
	if coyote_jump_timer.is_stopped() and can_jump:
		coyote_jump_timer.start()
		# DEBUG BEGIN
		if OS.is_debug_build():
			print("Coyote Jump Timer Started")
		# DEBUG END

#--------------------------------- Buffer Jump
func buffer_jump_timer_timeout() -> void:
	jump_button_pressed = false
	# DEBUG BEGIN
	if OS.is_debug_build():
		print("Jump Buffer Ended")
	# DEBUG END

#--------------------------------- Animation Frame Changed For Attack
func _on_animated_sprite_2d_frame_changed() -> void:
	if animated_sprite.animation == "attack" and animated_sprite.frame in attack_frame_ends:
		if animated_sprite.frame == 4 and attack_button_pressed_count < 2:
			attack_button_pressed_count = 0
			can_change_state = true
			animation_update()
		elif animated_sprite.frame == 9 and attack_button_pressed_count < 3:
			attack_button_pressed_count = 0
			can_change_state = true
			animation_update()
	
	if animated_sprite.animation == "attack" :
		attack_to_konia()
	
	if animated_sprite.animation == "attack" and animated_sprite.frame in attack_frames:
		sound_attack()

	if animated_sprite.animation == "attack" and animated_sprite.frame in attack_frames:
		attack()

	elif animated_sprite.animation == "power_attack" and animated_sprite.frame == 3:
		# TODO
		power_attack()
		sound_power_attack()

	elif animated_sprite.animation == "shot" and animated_sprite.frame == 11 :
		spawn_arrow()
		sound_bow()

#--------------------------------- Spawn Arrow
func spawn_arrow() -> void:
	if arrow_file:
		var arrow_instance : Arrow = arrow_file.instantiate()
		if arrow_instance:
			if animated_sprite.flip_h:
				arrow_instance.global_position = arrow_spawn_position_left.global_position
				arrow_instance.set("direction", -1)
			else:
				arrow_instance.global_position = arrow_spawn_position_right.global_position
				arrow_instance.set("direction", 1)
			# TODO Implement arrow shooting logic here
			get_tree().current_scene.add_child(arrow_instance)

#---------------------------------- Player get damage from enemy
func take_damage(_damage_amount: int) -> void:
	PlayerManager.decrease_health(_damage_amount)


#--------------------------------- Stomp Enemy
func stomp_enemy(enemy: Node2D) -> void:
	# DEBUG BEGIN
	if OS.is_debug_build():
		print("stimp work")
	# DEBUG END
	if enemy.has_method("take_damage_for_enemy"):
		stomp_enemy_count += 1
		enemy.take_damage_for_enemy(stomp_enemy_damage)
		velocity.y = jump_velocity
		if stomp_enemy_count >= stomp_max_number:
			stomp_area.set_deferred("monitoring" , false)
			if stimp_timer.is_stopped():
				stimp_timer.start()
				# DEBUG BEGIN
				if OS.is_debug_build():
					print("Stomp Timer Started")
				# DEBUG END

func stomp_timer_timeout() -> void:
	stomp_enemy_count = 0
	if stomp_area:
		stomp_area.set_deferred("monitoring" , true)

#--------------------------------- Attack Area Damage Functions
func attack_area_damage_bodies(enemies: Array[Node2D]) -> void:
	for enemy in enemies:
		if enemy.has_method("take_damage_for_enemy"):
			enemy.take_damage_for_enemy(attack_damage)

func attack_area_damage_areas(enemies: Array[Area2D]) -> void:
	for enemy in enemies:
		if enemy.has_method("take_damage_for_enemy"):
			enemy.take_damage_for_enemy(attack_damage)

func attack() -> void:
	if animated_sprite.flip_h:
		attack_area_damage_bodies(attack_area_left.get_overlapping_bodies())
		#attack_area_damage_areas(attack_area_left.get_overlapping_areas())
		# DEBUG BEGIN
		if OS.is_debug_build():
			print("Attack Area Left Damage Applied")
		# DEBUG END
	else:
		attack_area_damage_bodies(attack_area_right.get_overlapping_bodies())
		#attack_area_damage_areas(attack_area_right.get_overlapping_areas())
		# DEBUG BEGIN
		if OS.is_debug_build():
			print("Attack Area Right Damage Applied")
		# DEBUG END

func attack_to_konia() -> void:
	if animated_sprite.flip_h:
		#attack_area_damage_bodies(attack_area_left.get_overlapping_bodies())
		attack_area_damage_areas(attack_area_left.get_overlapping_areas())
	else:
		#attack_area_damage_bodies(attack_area_right.get_overlapping_bodies())
		attack_area_damage_areas(attack_area_right.get_overlapping_areas())

#-------------------------------------- Pause Menu Handle
func pause_menu_create() -> void:
	var pause_menu : PauseMenu = pause_menu_file.instantiate() as PauseMenu
	pause_menu.player = self
	pause_menu_opened = true
	pause_menu_canvas_layer.add_child(pause_menu)
	

#-------------------------------------- Power Attack
func power_attack() -> void:
	# TODO check can use power attack
	if PlayerManager.stamina > 0 :
		PlayerManager.decrease_stamina(20)
		Engine.time_scale = 0.5
		PlayerManager.player_power_attack_begin.emit()


#-------------------------------------- Sound Handle
func sound_attack() -> void:
	audio_player_attack.play()
	
func sound_bow() -> void:
	audio_player_bow.play()
	
func sound_power_attack() -> void:
	power_attack_audio.play()

func sound_hurt() -> void:
	audio_player_hurt.play()

func sound_death() -> void:
	audio_player_death.play()

func sound_jump() -> void:
	audio_player_jump.play()
