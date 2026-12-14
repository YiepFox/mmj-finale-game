extends CreatureMove
class_name  EarthQuake

@export var _damage:float = 10.0
@export var _max_attack_time: int = 5
@export var _min_attack_time: int = 2
@export var _jump_velocity = 500.0

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	for i in range(randi_range(_min_attack_time, _max_attack_time)):
		if _user is CharacterBody2D:
			var body := _user as CharacterBody2D
			body.velocity.y = -_jump_velocity
			
			while is_instance_valid(body) and not body.is_on_floor():
				await body.get_tree().physics_frame
		
		var target = _context.get("detection_target", null)
		if target:
			if target.is_on_floor():
				target._take_damage(_damage, target.global_position)
