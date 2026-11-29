extends CreatureMove
class_name SeismicHeadbutt

@export var _dash_force:float = 800.0
@export var _damage:float = 25.0

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	var dir_x:float = _context.get("facing_x", 1.0)
	if dir_x == 0:
		dir_x = 1.0
	_user.velocity.x = dir_x * _dash_force
	
	var target:Enemy = _context.get("target", null)
	if target and target.has_method("_take_damage"):
		target._take_damage(_damage, _user.global_position)
	
