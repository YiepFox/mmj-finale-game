extends Enemy
class_name AmphibiousPrayingMantis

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
				if random == 1:
					_try_use_move(1)
				else:
					_try_use_move(0)
		else:
			_timer -= delta
