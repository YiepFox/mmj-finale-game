extends CreatureMove
class_name Scythe

@export var _damage:float = 2.0
@export var _dash_force:float = 300
@export var _max_attack_time: int = 3
@export var _min_attack_time: int = 2
@export var _attack_time_interval: float = 0.2

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	var dir_x:float = _context.get("facing_x", 1.0)
	if dir_x == 0.0:
		dir_x = 1.0
	if _user is CharacterBody2D:
		var body := _user as CharacterBody2D
		body.velocity.x = dir_x * _dash_force
	
	var target = _context.get("target", null)
	for i in range(randi_range(_min_attack_time, _max_attack_time)):
		if target and target.has_method("_take_damage"):
			target._take_damage(_damage, _user.global_position)
		if is_instance_valid(_user):
			await _user.get_tree().create_timer(_attack_time_interval).timeout
