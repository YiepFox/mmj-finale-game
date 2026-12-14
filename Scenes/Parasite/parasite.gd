extends CharacterBody2D
class_name Parasite

@export_category("Settings")
@export var _max_life: float = 5.0
@export var _respawn_lifes:int = 3

@export_group("fish")
var _is_a_fish: bool = false

@export_group("Moves")
## The moves that the parasite can get trought infection
@export var _moves:Array[CreatureMove] = []
## The move's cooldown
var _move_cooldowns:Array[float] = [0.0, 0.0]
## The direction that the player is facing in X axis
var _facing_x:float = 1.0

@export_group("Ground")
## The parasite’s movement on the ground
@export var _default_ground_speed: float = 300.0
var _ground_speed: float
## The force of the jump on land
@export var _ground_jump_force: float = -300.0
## The acceleration and decceleration on the ground
@export var _ground_acceleration: float = 0.2
@export var _ground_push_force: float = 250.0
@export var _ground_hop_force: float = -120.0
@export var _ground_knockback_duration: float = 0.18
@export var _ground_knockback_friction: float = 1200.0

@export_group("Water")
## The parasite’s movement in the water
@export var _default_water_speed: float = 300.0
var _water_speed: float
## The parasite’s propulsion within water
@export var _swiming_impulse: float = -180.0
## The gravity underwater
@export var _water_gravity: float = 250.0
## The maximum speed at which the parasite can sink underwater
@export var _max_water_fall_speed: float = 150.0
## The acceleration and decceleration in the water
@export var _aquatic_acceleration: float = 0.05
## The force of the jump in water when he touch the bottom of the water
@export var _water_jump_force: float = -250.0
@export var _water_push_force: float = 170.0
@export var _water_hop_force: float = -55.0
@export var _water_knockback_duration: float = 0.28
## The higher the value, the heavier the water resistance feels.
@export var _water_drag: float = 3.0


## Check if the player is on dry land
var _is_in_ground: bool = false
## The current enemy that is on the attack_area
var _current_enemy: Enemy = null
## The cooldown of the attack
var _attack_cooldown: float = 0.0
## True if he can attack
var _can_attack: bool = true
var _current_life: float = 0.0
var _is_infected: bool = false
var _base_stats: Dictionary = {}
var _creature_type = "parasite"
var _can_move_attack = true
var _knockback_timer: float = 0.0
var _is_dead = false


func _ready() -> void:
	_water_speed = _default_water_speed
	_ground_speed = _default_ground_speed
	_current_life = _max_life
	_save_base_stats()


func _physics_process(delta: float) -> void:
	print(_current_life)
	if Input.is_action_just_pressed("infect"):
		if _current_enemy and not _is_infected:
			_infect_enemy(_current_enemy)
		elif _is_infected:
			_eject_host()
	if Input.is_action_just_pressed("interact"):
		_is_in_ground = not _is_in_ground

	if _is_in_ground:
		_terrestrial_movement(delta)
	else:
		if _is_a_fish:
			_aquatic_fish_movement(delta)
		else:
			_aquatic_movement(delta)

	if Input.is_action_just_pressed("move_1"):
		_try_use_move(0)
	if Input.is_action_just_pressed("move_2"):
		_try_use_move(1)
	
	if Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right"):
		$Collision.disabled = true
		$WalkCollision.disabled = false
	else:
		$Collision.disabled = false
		$WalkCollision.disabled = true

	if not _can_attack:
		_attack_cooldown -= delta
		if _attack_cooldown <= 0.0:
			_attack_cooldown = 0.0
			_can_attack = true
	
	for i in range(_move_cooldowns.size()):
		if _move_cooldowns[i] > 0.0:
			_move_cooldowns[i] = maxf(0.0, _move_cooldowns[i] - delta)

	move_and_slide()
	_animate()

## Function of the parasite's movement outside of water
func _terrestrial_movement(_delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * _delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = _ground_jump_force

	var direction := Input.get_axis("move_left", "move_right")
	_update_attack_area_facing(direction)
	velocity.x = lerp(velocity.x, direction * _ground_speed, _ground_acceleration * _delta * 60.0)

## Function of the parasite's movement within water
func _aquatic_movement(_delta: float) -> void:
	velocity.y += _water_gravity * _delta
	velocity.y = min(velocity.y, _max_water_fall_speed)

	if Input.is_action_just_pressed("jump"):
		velocity.y = _water_jump_force if is_on_floor() else _swiming_impulse
	
	var drag_factor: float = clamp(_water_drag * _delta, 0.0, 1.0)
	velocity.x = lerp(velocity.x, 0.0, drag_factor)
	
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = lerp(velocity.x, direction * _water_speed, _aquatic_acceleration * _delta * 60.0)
	_update_attack_area_facing(direction)


func _aquatic_fish_movement(_delta: float) -> void:
	var direction := Input.get_vector("move_left","move_right","move_up","move_down")
	velocity = lerp(velocity, direction * _water_speed, _aquatic_acceleration * _delta * 60.0)
	_update_attack_area_facing(direction.x)
	move_and_slide()

func _animate() -> void:
	if velocity.x < 0:
		$Sprite.flip_h = true
		$"attack area".position.x = -17
	elif velocity.x > 0:
		$Sprite.flip_h = false
		$"attack area".position.x = 17
	
	if abs(velocity.x) > 0.1 and (Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right")):
		$Animation.play("walking")
		
		return
		
	$Animation.play("idle")

func _infect_enemy(enemy: Enemy) -> void:
	if (
		enemy == null
		or not enemy.has_method("get_infection_data")
		or not enemy._is_infectable
		or not enemy._is_paralised
	):
		return
		
	_apply_stats_from_dictionary(enemy.get_infection_data())
	_infect_animation(_current_enemy.global_position, _current_enemy)
	_is_infected = true

func _eject_host() -> void:
	if not _is_infected:
		return
	
	_eject_enemy_sprite()
	_apply_stats_from_dictionary(_base_stats)
	_moves.clear()
	_move_cooldowns = [0.0, 0.0]
	_is_infected = false
	
	
func _save_base_stats() -> void:
	_base_stats = {
		"is_a_fish": _is_a_fish,
		"max_life": _max_life,
		"ground_speed": _default_ground_speed,
		"ground_jump_force": _ground_jump_force,
		"ground_acceleration": _ground_acceleration,
		"ground_push_force": _ground_push_force,
		"ground_hop_force": _ground_hop_force,
		"ground_knockback_duration": _ground_knockback_duration,
		"ground_knockback_friction": _ground_knockback_friction,
		"water_speed": _default_water_speed,
		"swiming_impulse": _swiming_impulse,
		"water_gravity": _water_gravity,
		"max_water_fall_speed": _max_water_fall_speed,
		"aquatic_acceleration": _aquatic_acceleration,
		"water_jump_force": _water_jump_force,
		"water_push_force": _water_push_force,
		"water_hop_force": _water_hop_force,
		"water_knockback_duration": _water_knockback_duration,
		"water_drag": _water_drag,
		"moves": _moves,
		"creature_type": _creature_type
	}

func _apply_stats_from_dictionary(data: Dictionary) -> void:
	
	var new_max_life: float = data.get("max_life", _max_life)
	_calculates_infected_current_life(new_max_life)
	_max_life = new_max_life
	
	_is_a_fish = data.get("is_a_fish", _is_a_fish)
	
	_default_ground_speed = data.get("ground_speed", _ground_speed)
	_ground_speed = data.get("ground_speed", _ground_speed)
	_ground_jump_force = data.get("ground_jump_force", _ground_jump_force)
	_ground_acceleration = data.get("ground_acceleration", _ground_acceleration)
	_ground_push_force = data.get("ground_push_force", _ground_push_force)
	_ground_hop_force = data.get("ground_hop_force", _ground_hop_force)
	_ground_knockback_duration = data.get("ground_knockback_duration", _ground_knockback_duration)
	_ground_knockback_friction = data.get("ground_knockback_friction", _ground_knockback_friction)
	
	_default_water_speed = data.get("water_speed", _water_speed)
	_water_speed = data.get("water_speed", _water_speed)
	_swiming_impulse = data.get("swiming_impulse", _swiming_impulse)
	_water_gravity = data.get("water_gravity", _water_gravity)
	_max_water_fall_speed = data.get("max_water_fall_speed", _max_water_fall_speed)
	_aquatic_acceleration = data.get("aquatic_acceleration", _aquatic_acceleration)
	_water_jump_force = data.get("water_jump_force", _water_jump_force)
	_water_push_force = data.get("water_push_force", _water_push_force)
	_water_hop_force = data.get("water_hop_force", _water_hop_force)
	_water_knockback_duration = data.get("water_knockback_duration", _water_knockback_duration)
	_water_drag = data.get("water_drag", _water_drag)
	
	if data.has("creature_type"):
		_creature_type = data.get("creature_type", _creature_type)
	
	_moves.clear()
	_move_cooldowns = [0.0, 0.0]
	if data.has("moves"):
		var raw_moves:Array = data["moves"]
		for i in range(mini(raw_moves.size(), 2)):
			if raw_moves[i] is CreatureMove:
				_moves.append(raw_moves[i])

	if data.has("is_in_ground"):
		_is_in_ground = data["is_in_ground"]


func _update_attack_area_facing(direction: float) -> void:
	if direction > 0.0:
		$"attack area".rotation_degrees = 0.0
		_facing_x = 1.0
	elif direction < 0.0:
		$"attack area".rotation_degrees = 180.0
		_facing_x = -1.0


func _try_use_move(_slot:int) -> bool:
	if _slot < 0 or _slot >= _moves.size() or _slot >= 2:
		return false
	var move := _moves[_slot]
	if move == null or _move_cooldowns[_slot] > 0.0:
		return false
	if move._is_attack == true and not _can_move_attack:
		return false
	
	_move_cooldowns[_slot] = move._cooldown
	var ctx := {
		"facing_x": _facing_x,
		"target": _current_enemy
	}
	move._execute(self, ctx)
	return true


func _on_attack_area_body_entered(body: Node2D) -> void:
	if body is Enemy or body is Seaweed:
		_current_enemy = body


func _on_attack_area_body_exited(body: Node2D) -> void:
	if body == _current_enemy:
		_current_enemy = null


func _calculates_infected_current_life(infected_max: float) -> void:
	if _max_life <= 0.0:
		_current_life = infected_max
		return
	var health_ratio: float = clamp(_current_life / _max_life, 0.0, 1.0)
	_current_life = health_ratio * infected_max


func _infect_animation(_enemy_position, _enemy) -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(self, "scale:y", 0.5, 0.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	await tween.finished
	var tween2 = get_tree().create_tween()
	tween2.tween_property(self, "scale:y", 0.0, 0.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	await tween2.finished
	
	_change_sprite(_enemy)
	global_position = _enemy_position
	_enemy.queue_free()
	_current_enemy = null
	
	scale.y = 1.0


func _change_sprite(_enemy) -> void:
	if _enemy.has_node("Sprite2D"):
		var new_sprite = _enemy.get_node("Sprite2D").duplicate()
		add_child(new_sprite)
	elif _enemy.has_node("AnimatedSprite2D"):
		var new_sprite = _enemy.get_node("AnimatedSprite2D").duplicate()
		add_child(new_sprite)
	
	if _enemy.has_node("CollisionShape2D"):
		var new_collision = _enemy.get_node("CollisionShape2D").duplicate()
		add_child(new_collision)
	
	$Sprite.hide()
	$Collision.disabled = true


func _eject_enemy_sprite() -> void:
	$Sprite.show()
	$Collision.disabled = false
	
	if has_node("Sprite2D"):
		$Sprite2D.queue_free()	
	elif has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.queue_free()

	if has_node("CollisionShape2D"):
		$CollisionShape2D.queue_free()


func _take_damage(_damage_received: float, _from_position: Vector2) -> void:
	_play_hit_flash()
	_current_life -= _damage_received
	if _current_life <= 0:
		_die()
		return
	
	var dir_x: float = sign(global_position.x - _from_position.x)
	
	if not _is_in_ground:
		velocity.x = dir_x * _water_push_force
		velocity.y = _water_hop_force
		_knockback_timer = _water_knockback_duration
	else:
		velocity.x = dir_x * _ground_push_force
		velocity.y = _ground_hop_force
		_knockback_timer = _ground_knockback_duration


func _die():
	if _is_dead:
		return
	_is_dead = true
	_respawn_lifes -= 1
	if _respawn_lifes <= 0:
		if get_tree():
			get_tree().change_scene_to_file("res://Scenes/game_over.tscn")
	else:
		if get_tree():
			get_tree().call_deferred("reload_current_scene")


func _play_hit_flash() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color8(255, 80, 64), 0.1).set_trans(Tween.TRANS_EXPO)
	tween.tween_property(self, "modulate", Color.WHITE, 0.25).set_trans(Tween.TRANS_QUAD)
