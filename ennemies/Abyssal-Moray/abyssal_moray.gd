extends Enemy
class_name AbyssalMoray

func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "fish"
	return data


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if _parasite:
		if _timer <= 0.0:
			_timer = _move_delay
			if _parasite_attack:
				_try_use_move(0)
			elif abs(_parasite.global_position.x - global_position.x) > 400:
				_try_use_move(1)
		else:
			_timer -= delta
