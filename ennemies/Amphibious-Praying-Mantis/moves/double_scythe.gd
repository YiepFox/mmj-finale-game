extends CreatureMove
class_name  DoubleScythe

@export var _damage:float = 9.0
@export var _dash_force:float = 100
@export var _attack_delay: float = 0.5
const _MAX_ATTAC_TIME:float = 2

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	var dir_x:float = _context.get("facing_x", 1.0)
	if dir_x == 0.0:
		dir_x = 1.0
	if _user is CharacterBody2D:
		var body := _user as CharacterBody2D
		body.velocity.x = dir_x * _dash_force
	
	var target = _context.get("target", null)
	for i in range(_MAX_ATTAC_TIME):
		if target and target.has_method("_take_damage"):
			target._take_damage(_damage, _user.global_position)
			await target.get_tree().create_timer(_attack_delay).timeout
