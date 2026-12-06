extends CreatureMove
class_name Stealth

@export var _is_stealth:bool = false

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	_is_stealth = !_is_stealth
	print("stealth está: ",_is_stealth)
