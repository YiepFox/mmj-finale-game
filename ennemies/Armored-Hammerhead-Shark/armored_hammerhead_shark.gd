extends Enemy
class_name ArmoredHammerheadShark

func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "fish"
	return data


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if _parasite:
		if _timer <= 0.0:
			_timer = _move_delay
			var random = randi_range(0, 3)
			if random == 0 and not _parasite_attack:
				var new_dir = 0
				if _parasite.global_position.x > global_position.x:
					new_dir = 1
				elif _parasite.global_position.x < global_position.x:
					new_dir = -1
				_update_attack_area_facing(new_dir)
				_try_use_move(1)
			if _parasite_attack:
				if not _try_use_move(0):
					if random == 0:
						_try_use_move(1)
		else:
			_timer -= delta
