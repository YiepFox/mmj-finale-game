extends CreatureMove
class_name Stealth

@export var _is_stealth:bool = false
@export var _stealth_max_time = 2.0
var _stealth_timer
var _speed_diviside = 2.0

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	if not _is_stealth:
		_stealth_timer = _user.get_tree().create_timer(_stealth_max_time)
		
	_is_stealth = !_is_stealth
	
	if _is_stealth:
		if _user is Enemy:
			var tween = _user.get_tree().create_tween()
			tween.tween_property(_user, "modulate:a", 0.0, 0.3)
			_user._can_move_attack = false
			_user._ground_speed = _user._ground_speed / _speed_diviside
			_user._water_speed = _user._water_speed / _speed_diviside
		elif _user is Parasite:
			var tween2 = _user.get_tree().create_tween()
			tween2.tween_property(_user, "modulate:a", 0.3, 0.3)
			_user._can_move_attack = false
			_user._ground_speed = _user._ground_speed / _speed_diviside
			_user._water_speed = _user._water_speed / _speed_diviside
	else:
		_user._ground_speed = _user._default_ground_speed
		_user._water_speed = _user._default_water_speed
		_user.modulate.a = 1.0
		_user._can_move_attack = true
	
	await _stealth_timer.timeout
	_is_stealth = false
	_user._ground_speed = _user._default_ground_speed
	_user._water_speed = _user._default_water_speed
	_user._can_move_attack = true
	var tween3 = _user.get_tree().create_tween()
	tween3.tween_property(_user, "modulate:a", 1.0, 0.3)
