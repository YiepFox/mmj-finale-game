extends CreatureMove
class_name FlowTurbine

@export var _dash_force: float = 400.0
@export var _damage: float = 16.0
@export var _damage_interval: float = 0.25
@export var _max_duration: float = 1.5 # 0 or negative = no time limit

var _is_turbinning: bool = false
var _turbine_session: int = 0

func _execute(_user: Node2D, _context: Dictionary = {}) -> void:
	if _is_turbinning:
		_stop_turbine()
		return

	if not is_instance_valid(_user) or not _user.is_inside_tree():
		return

	var raw_dir = _context.get("facing_x", 1.0)
	var dir_x: float = 1.0 if raw_dir == null else float(raw_dir)
	if is_zero_approx(dir_x):
		dir_x = 1.0
	else:
		dir_x = sign(dir_x)

	_is_turbinning = true
	_turbine_session += 1
	var current_session := _turbine_session

	await _do_turbine(_user, dir_x, current_session)

func _stop_turbine() -> void:
	_is_turbinning = false
	_turbine_session += 1

func _do_turbine(_user: Node2D, _dir_x: float, _session: int) -> void:
	var damage_timer: float = 0.0
	var elapsed: float = 0.0

	while _is_turbinning and _session == _turbine_session:
		if not is_instance_valid(_user) or not _user.is_inside_tree():
			_stop_turbine()
			break

		await _user.get_tree().physics_frame
		if not _is_turbinning or _session != _turbine_session or not is_instance_valid(_user):
			break

		var delta: float = _user.get_physics_process_delta_time()
		elapsed += delta
		damage_timer += delta

		if _max_duration > 0.0 and elapsed >= _max_duration:
			_stop_turbine()
			break

		if _user is CharacterBody2D:
			var body := _user as CharacterBody2D
			body.velocity.x = _dir_x * _dash_force
			body.move_and_slide()
		elif "velocity" in _user:
			_user.velocity.x = _dir_x * _dash_force

		if damage_timer >= _damage_interval:
			damage_timer = 0.0
			var target: Enemy = _user.get("_current_enemy")
			if is_instance_valid(target) and target.has_method("_take_damage"):
				target._take_damage(_damage, _user.global_position)
