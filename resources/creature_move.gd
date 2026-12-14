class_name CreatureMove
extends Resource

@export var _move_name:String = ""
@export var _cooldown:float = 0.6
@export var _is_special:bool = false
@export var _is_attack: bool = false

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	pass
