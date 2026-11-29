extends CreatureMove
class_name  CuttingForceps

@export var _damage:float = 6.0


func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	
	var target:Enemy = _context.get("target", null)
	if target and target.has_method("_take_damage"):
		target._take_damage(_damage, _user.global_position)
