extends Enemy
class_name LeapingFrog

func get_infection_data() -> Dictionary:
	var data:= super.get_infection_data()
	data["creature_type"] = "amphybious"
	return data


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if _parasite:
		if _timer <= 0.0:
			_timer = _move_delay
		if is_on_floor():
			_act(Actions.JUMP)
