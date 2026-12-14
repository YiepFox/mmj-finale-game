class_name HydroSwimming
extends CreatureMove

@export var _dash_force:float = 650.0

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	var dir_x:float = _context.get("facing_x", 1.0)
	if dir_x == 0.0:
		dir_x = 1.0
	_user.velocity.x = dir_x * _dash_force
