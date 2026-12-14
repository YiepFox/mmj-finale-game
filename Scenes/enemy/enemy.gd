extends CharacterBody2D
class_name Enemy

enum Actions {
	MOVE_RIGHT,
	MOVE_LEFT,
	NONE,
	JUMP
}

enum FishActions {
	MOVE_RIGHT,
	MOVE_LEFT,
	NONE,
	MOVE_UP,
	MOVE_DOWN
}

@export_group("brain")
@export_file("*.json") var _brain_path
@export_file("*.json") var _training_data_path

@warning_ignore("unused_private_class_variable")
@export var _is_infectable:bool = true

@export_group("fish")
@export var _is_a_fish: bool = false

@export_group("Life")
@export var _max_life: float = 5.0

@export_group("Moves")
@export var _moves:Array[CreatureMove] = []
@export var _move_cooldowns:Array[float] = [0.0, 0.0]
@export var _move_delay: float = 0.5
var _can_move_attack = true
var _timer: float

@export_group("Ground")
@export var _default_ground_speed: float = 300.0
var _ground_speed: float
@export var _ground_jump_force: float = -300.0
@export var _ground_acceleration: float = 0.2
@export var _ground_push_force: float = 350.0
@export var _ground_hop_force: float = -150.0
@export var _ground_knockback_duration: float = 0.18
@export var _ground_knockback_friction: float = 1200.0
@export var _is_in_ground: bool = false

@export_group("Water")
@export var _default_water_speed: float = 300.0
var _water_speed: float
@export var _swiming_impulse: float = -180.0
@export var _water_jump_force: float = -250.0
@export var _aquatic_acceleration: float = 0.05
@export var _water_push_force: float = 250.0
@export var _water_hop_force: float = -55.0
@export var _water_knockback_duration: float = 0.28
@export var _water_gravity: float = 220.0
@export var _max_water_fall_speed: float = 130.0
## The higher the value, the heavier the water resistance feels.
@export var _water_drag: float = 3.0

var _parasite = null
var _parasite_attack = null

var _current_life: float
var _knockback_timer: float = 0.0

var _w = []
var _b = []
var _activations = []
var _decision_default_delay: float = 0.2
var _decision_timer: float
var _training_data: Dictionary = {
	"inputs": [],
	"target": []
}

var _direction = 0
var _fish_direction: Vector2 = Vector2.ZERO
var _jump = false

var _facing_x: float = 1.0

@export_group("Combo")

var _combo = 0
var _combo_timer = 0.0
var _is_combo: bool = false

var _paralyse_timer = 0.0
var _is_paralised: bool = false

@export var _combo_max_interval: float = 0.8
@export var _final_combo: int = 3
@export var _paralysed_time: float = 3.0

func _ready() -> void:
	_water_speed = _default_water_speed
	_ground_speed = _default_ground_speed
	_current_life = _max_life
	_timer = _move_delay
	_decision_timer = _decision_default_delay
	_read_json_brain(_brain_path)
	"""var data = _read_training_data(_training_data_path)
	_learn(0.1, data["inputs"], data["target"])"""
	
	if has_node("ParasiteDetection"):
		var parasite_detection: Area2D = $ParasiteDetection
		parasite_detection.body_entered.connect(_on_body_entered)
		parasite_detection.body_exited.connect(_on_body_exited)
	
	if has_node("EnnemyAttackArea"):
		var parasite_detection: Area2D = $EnnemyAttackArea
		parasite_detection.body_entered.connect(_on_body_attack_entered)
		parasite_detection.body_exited.connect(_on_body_attack_exited)


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		_is_in_ground = not _is_in_ground

	if _knockback_timer > 0.0:
		_knockback_timer -= delta
	
	for i in range(_move_cooldowns.size()):
		if _move_cooldowns[i] > 0.0:
			_move_cooldowns[i] = maxf(0.0, _move_cooldowns[i] - delta)

	if not _is_in_ground:
		if _is_a_fish:
			_aquatic_fish_movement(delta)
		else:
			_apply_water_physics(delta)
	else:
		_apply_ground_physics(delta)
	
	if _is_combo:
		_combo_timer -= delta
		if _combo_timer <= 0:
			_is_combo = false
	
	if _is_paralised:
		modulate.a = 0.7
		_paralyse_timer -= delta
		if _paralyse_timer <= 0:
			_is_paralised = false
			modulate.a = 1.0
	
	_decision_timer -= delta
	if _decision_timer <= 0.0:
		if _parasite:
			
			"""_training_data["inputs"].append(_get_inputs(_parasite))
			var t: int = 0
			if Input.is_action_pressed("ui_right"):
				_training_data["target"].append(Actions.MOVE_RIGHT)
				t = Actions.MOVE_RIGHT
			elif Input.is_action_pressed("ui_left"):
				_training_data["target"].append(Actions.MOVE_LEFT)
				t = Actions.MOVE_LEFT
			elif Input.is_action_pressed("ui_up"):
				_training_data["target"].append(Actions.JUMP)
				t = Actions.JUMP
			else:
				_training_data["target"].append(Actions.NONE)
				t = Actions.NONE
			
			_save_training_data(_training_data_path)
			_act(t)"""
			
			
			"""_training_data["inputs"].append(_get_inputs(_parasite))
			var t: int = 0
			if Input.is_action_pressed("ui_right"):
				_training_data["target"].append(FishActions.MOVE_RIGHT)
				t = FishActions.MOVE_RIGHT
			elif Input.is_action_pressed("ui_left"):
				_training_data["target"].append(FishActions.MOVE_LEFT)
				t = FishActions.MOVE_LEFT
			elif Input.is_action_pressed("ui_up"):
				_training_data["target"].append(FishActions.MOVE_UP)
				t = FishActions.MOVE_UP
			elif Input.is_action_pressed("ui_down"):
				_training_data["target"].append(FishActions.MOVE_DOWN)
				t = FishActions.MOVE_DOWN
			else:
				_training_data["target"].append(FishActions.NONE)
				t = FishActions.NONE
			
			_save_training_data(_training_data_path)
			_fish_act(t)"""
			
			if _is_a_fish:
				_fish_act(_predict(_get_inputs(_parasite)))
			else:
				_act(_predict(_get_inputs(_parasite)))
		else:
			_jump = false
			_fish_direction = Vector2.ZERO
			_direction = 0.0
		_decision_timer = _decision_default_delay
	
	_update_attack_area_facing(_direction)
	move_and_slide()


func _apply_ground_physics(_delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * _delta

	if _knockback_timer > 0.0 or is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, _ground_knockback_friction * _delta)
	
	if _is_a_fish:
		velocity.x = lerp(velocity.x, _fish_direction.x * _ground_speed, _ground_acceleration * _delta * 60.0)
	else:
		velocity.x = lerp(velocity.x, _direction * _ground_speed, _ground_acceleration * _delta * 60.0)


func _apply_water_physics(_delta: float) -> void:
	# Limited gravity in water
	velocity.y += _water_gravity * _delta
	velocity.y = min(velocity.y, _max_water_fall_speed)
	
	if _jump:
		velocity.y = _water_jump_force if is_on_floor() else _swiming_impulse
		_jump = false
	
	# Water resistance on both axes (gradually slows down momentum and upward/downward movement)
	var drag_factor: float = clamp(_water_drag * _delta, 0.0, 1.0)
	velocity.x = lerp(velocity.x, 0.0, drag_factor)
	if _knockback_timer > 0.0 and velocity.y < 0.0:
		velocity.y = lerp(velocity.y, 0.0, drag_factor * 0.85)
	
	velocity.x = lerp(velocity.x, _direction * _water_speed, _aquatic_acceleration * _delta * 60.0)


func _aquatic_fish_movement(_delta: float) -> void:
	velocity = lerp(velocity, _fish_direction * _water_speed, _aquatic_acceleration * _delta * 60.0)
	_update_attack_area_facing(_fish_direction.x)
	move_and_slide()



func _take_damage(_damage_received: float, _from_position: Vector2) -> void:
	_current_life -= _damage_received
	if _current_life <= 0:
		_die()
		return
		
	if not _combo_timer <= 0.0 and _is_combo:
		_combo += 1
		_combo_timer = _combo_max_interval
	else:
		_combo = 0
		_combo_timer = _combo_max_interval
	_is_combo = true
	if _combo >= _final_combo:
		_combo = 0
		_is_combo = false
		_combo_timer = _combo_max_interval
		
		_paralyse_timer = _paralysed_time
		_is_paralised = true
	
	var dir_x: float = sign(global_position.x - _from_position.x)
	
	if not _is_in_ground:
		velocity.x = dir_x * _water_push_force
		velocity.y = _water_hop_force
		_knockback_timer = _water_knockback_duration
	else:
		velocity.x = dir_x * _ground_push_force
		velocity.y = _ground_hop_force
		_knockback_timer = _ground_knockback_duration

	_play_hit_flash()


func get_infection_data() -> Dictionary:
	var data = {
		"is_a_fish": _is_a_fish,
		
		"max_life": _max_life,
		"is_in_ground": _is_in_ground,
		
		"ground_speed": _default_ground_speed,
		"ground_jump_force": _ground_jump_force,
		"ground_acceleration": _ground_acceleration,
		"ground_push_force": _ground_push_force,
		"ground_hop_force": _ground_hop_force,
		"ground_knockback_duration": _ground_knockback_duration,
		"ground_knockback_friction": _ground_knockback_friction,
		
		"water_speed": _default_water_speed,
		"swiming_impulse": _swiming_impulse,
		"water_jump_force": _water_jump_force,
		"aquatic_acceleration": _aquatic_acceleration,
		"water_push_force": _water_push_force,
		"water_hop_force": _water_hop_force,
		"water_knockback_duration": _water_knockback_duration,
		"water_gravity": _water_gravity,
		"max_water_fall_speed": _max_water_fall_speed,
		"water_drag": _water_drag,
	}
	
	var copied_moves:Array[CreatureMove] = []
	for i in range(mini(_moves.size(), 2)):
		copied_moves.append(_moves[i])
	data["moves"] = copied_moves
	
	return data


func _play_hit_flash() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color8(255, 80, 64), 0.1).set_trans(Tween.TRANS_EXPO)
	tween.tween_property(self, "modulate", Color.WHITE, 0.25).set_trans(Tween.TRANS_QUAD)


func _die() -> void:
	queue_free()


func _create_network() -> void:
	_create_layer(4, 4)
	_create_layer(8, 4)
	_create_layer(4, 8)


func _create_fish_network() -> void:
	_create_layer(4, 4)
	_create_layer(8, 4)
	_create_layer(5, 8)


func _create_layer(x, inputs) -> void:
	var a = []
	var c = []
	for i in range(x):
		var b = []
		for j in range(inputs):
			b.append(randf())
		a.append(b)
		c.append(randf())
	_b.append(c)
	_w.append(a)


func _learn(_learning_rate: float, _inputs: Array, _target: Array) -> void:
	
	for epoch in range(1000):
		await get_tree().process_frame
		if epoch%100 == 0:
			print("epoch: ", epoch)
			print("\n", _w)
		for t in range(_inputs.size()):
			var target
			if _is_a_fish:
				target = _create_target(_target[t], FishActions.size())
			else:
				target = _create_target(_target[t], Actions.size())
			var outputs: Array = _predict(_inputs[t])
			var deltas: Array = []
			deltas.resize(_w.size())
			var last_layer: int = _w.size() - 1
			deltas[last_layer] = []
				
			for neuron in range(_w[last_layer].size()):
				
				var activation: float = outputs[neuron]
				var error: float = activation - target[neuron]
				var delta: float = 2.0 * error * _sigmoid_derivate(activation) / float(target.size())
				
				deltas[last_layer].append(delta)
				
			for layer in range(last_layer - 1, -1, -1):
				
				deltas[layer] = []
				for neuron in range(_w[layer].size()):
					var error: float = 0.0
					
					for next_neuron in range(_w[layer + 1].size()):
						error += _w[layer + 1][next_neuron][neuron] * deltas[layer + 1][next_neuron]
					
					var activation: float = _activations[layer][neuron]
					var delta: float = error * _ReLU_derivate(activation)
					
					deltas[layer].append(delta)
					
			for layer in range(_w.size()):
				var previous: Array
				
				if layer == 0:
					previous = _inputs[t]
				else:
					previous = _activations[layer - 1]
				
				for neuron in range(_w[layer].size()):
					var delta: float = deltas[layer][neuron]
					
					for i in range(_w[layer][neuron].size()):
						_w[layer][neuron][i] -= _learning_rate * delta * previous[i]
						
					_b[layer][neuron] -= _learning_rate * delta
	print("leeeeets gooooooooooooooooo")
	_save_brain(_brain_path)

func _predict(_Inputs: Array):
	_activations.clear()
	
	var z = _Inputs
	for layer in range(_w.size()):
		var b = []
		for neuron in range(len(_w[layer])):
			var a = []
			for i in range(len(z)):
				a.append(z[i] * _w[layer][neuron][i])
			
			if layer == 0:
				b.append(_sum(a) + _b[layer][neuron])
			elif layer == _w.size()-1:
				b.append(_sigmoid(_sum(a) + _b[layer][neuron]))
			else:
				b.append(_ReLU(_sum(a) + _b[layer][neuron]))
		
		_activations.append(b)
		z = b
		
	return z


func _sigmoid(_x: float) -> float:
	return 1.0 / (1.0 + exp(-_x))


func _sigmoid_derivate(_x: float) -> float:
	return _x * (1.0 - _x)


func _ReLU(_x: float):
	return maxf(0.01 * _x, _x)


func _ReLU_derivate(_x: float):
	return 1.0 if _x > 0.0 else 0.01


func _sum(_list: Array) -> float:
	var a: float = 0.0
	for i in range(len(_list)):
		a += _list[i]
	return a


func _action_index(_outputs: Array) -> int:
	var x: int = 0
	for i in range(len(_outputs)):
		if _outputs[i] > _outputs[x]:
			x = i
	return x


func _create_target(_index, _size) -> Array:
	var list = []
	for i in range(_size):
		list.append(0.0)
	list[_index] = 1.0
	return list


func _get_inputs(parasite):
	var inputs = []
	inputs.append((parasite.position.x - position.x)/1000)
	inputs.append((parasite.position.y - position.y)/1000)
	inputs.append(parasite.velocity.x/1000)
	inputs.append(parasite.velocity.y/1000)
	return inputs
	


func _update_attack_area_facing(direction: float) -> void:
	if direction > 0.0:
		if has_node("EnnemyAttackArea"):
			$EnnemyAttackArea.rotation_degrees = 0.0
		_facing_x = 1.0
	elif direction < 0.0:
		if has_node("EnnemyAttackArea"):
			$EnnemyAttackArea.rotation_degrees = 180.0
		_facing_x = -1.0


func _act(output):
	_direction = 0
	if _is_paralised or _parasite.modulate.a <= 0.4:
		return
	var action = output
	if typeof(action) == TYPE_ARRAY:
		action = _action_index(action)
	match action:
		Actions.MOVE_RIGHT:
			print("MOVE RIGHT")
			_direction = 1
		Actions.MOVE_LEFT:
			print("MOVE_LEFT")
			_direction = -1
		Actions.NONE:
			print("NONE")
			return
		Actions.JUMP:
			print("JUMP")
			_jump = true


func _fish_act(output):
	_fish_direction = Vector2.ZERO
	if _is_paralised or _parasite.modulate.a <= 0.4:
		return
	var action = output
	if typeof(action) == TYPE_ARRAY:
		action = _action_index(action)
	match action:
		FishActions.MOVE_RIGHT:
			print("MOVE RIGHT")
			_fish_direction = Vector2.RIGHT
		FishActions.MOVE_LEFT:
			print("MOVE_LEFT")
			_fish_direction = Vector2.LEFT
		FishActions.NONE:
			print("NONE")
			_fish_direction = Vector2.ZERO
		FishActions.MOVE_UP:
			print("MOVE_UP")
			_fish_direction = Vector2.UP
		FishActions.MOVE_DOWN:
			print("MOVE_DOWN")
			_fish_direction = Vector2.DOWN

func _read_json_brain(path):
	var file = FileAccess.open(path, FileAccess.READ)
	var json = file.get_as_text()
	var data = JSON.parse_string(json)
	_w = data["w"]
	_b = data["b"]

func _save_brain(path):
	var data: Dictionary = {
		"w" = _w,
		"b" = _b
	}
	var brain_json = FileAccess.open(path, FileAccess.WRITE)
	print(brain_json)
	var json_text = JSON.stringify(data, "\t")
	brain_json.store_string(json_text)
	print("saved")


func _read_training_data(path):
	var file = FileAccess.open(path, FileAccess.READ)
	var json = file.get_as_text()
	var data = JSON.parse_string(json)
	return data


func _save_training_data(path):
	var json = FileAccess.open(path, FileAccess.WRITE)
	var json_text = JSON.stringify(_training_data, "\t")
	json.store_string(json_text)


func _on_body_entered(body: Node2D):
	if body is Parasite:
		_parasite = body


func _on_body_exited(body: Node2D):
	if body is Parasite:
		_parasite = null


func _on_body_attack_entered(body: Node2D):
	if body is Parasite:
		_parasite_attack = body


func _on_body_attack_exited(body: Node2D):
	if body is Parasite:
		_parasite_attack = null


func _try_use_move(_slot:int) -> bool:
	if _is_paralised:
		return false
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
		"target": _parasite_attack,
		"detection_target": _parasite
	}
	move._execute(self, ctx)
	return true
