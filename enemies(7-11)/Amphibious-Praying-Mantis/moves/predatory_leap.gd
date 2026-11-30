extends CreatureMove
class_name PredatoryLeap

@export var _damage:float = 16
@export var _jump_boost:float = 2.0

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	if _user is CharacterBody2D:
		var body := _user as CharacterBody2D
		if _user._is_in_ground and body.is_on_floor():
			body.velocity.y = _user._ground_jump_force * _jump_boost
		elif not _user._is_in_ground:
			body.velocity.y = _user._water_jump_force * _jump_boost
	var target:Enemy = _context.get("target", null)
	if target and target.has_method("_take_damage"):
		target._take_damage(_damage, _user.global_position)
