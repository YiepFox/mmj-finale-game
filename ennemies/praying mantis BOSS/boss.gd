extends Enemy
class_name PrayingMantisBOSS

@export var _paralized_push: float = 2000
@export var _paralized_bounce: float = -100
@export var _paralized_timer_push: float = 2.0
@export var _push_delay: float = 1.0

func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "amphibious"
	return data


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if _parasite:
		if _timer <= 0.0:
			_timer = _move_delay
			if _parasite_attack:
				var random = randi_range(0, 2)
				if random > 0: _try_use_move(0)
				else: _try_use_move(1)
				print(random)
				
			else:
				_try_use_move(1)
		else:
			_timer -= delta
		
		if _is_paralised:
			
			await get_tree().create_timer(_push_delay).timeout
			if is_instance_valid(_parasite):
				var dir_x: float = sign(_parasite.position.x - global_position.x)
				
				_parasite.velocity.x = dir_x * _paralized_push
				_parasite.velocity.y = _paralized_bounce
				_parasite._knockback_timer = _ground_knockback_duration
				_is_paralised = false
				modulate.a = 1.0


func _on_music_start_body_entered(body: Node2D) -> void:
	if body is Parasite:
		$AudioStreamPlayer.play()
