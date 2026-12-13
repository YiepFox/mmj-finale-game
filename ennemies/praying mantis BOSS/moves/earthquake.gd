extends CreatureMove
class_name  EarthQuake

@export var _damage:float = 9.0
@export var _max_attack_time: int = 5
@export var _min_attack_time: int = 2
@export var _jump_velocity = 200.0

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	for i in range(randi_range(_min_attack_time, _max_attack_time)):
		if _user is CharacterBody2D:
			var body := _user as CharacterBody2D
			body.velocity.y = -_jump_velocity
			
			body.move_and_slide()
			while not body.is_on_floor():
				await body.get_tree().physics_frame
