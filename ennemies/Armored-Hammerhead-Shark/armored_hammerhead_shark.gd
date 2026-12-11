extends Enemy
class_name ArmoredHammerheadShark

func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "fish"
	return data


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_timer -= delta
	if _timer <= 0.0:
		_timer = _move_delay
		if _parasite_attack:
			_try_use_move(0)
