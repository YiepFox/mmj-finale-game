class_name Jet
extends CreatureMove

@export var _jet_force:float = -420.0

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	_user.velocity.y = _jet_force
