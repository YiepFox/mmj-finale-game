extends Enemy
class_name AmphibiousPrayingMantis

func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "amphibious"
	return data


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_timer -= delta
	if _timer <= 0.0:
		_timer = _move_delay
		if _parasite_attack:
			var random = randi_range(0, 2)
			if random == 1:
				if _try_use_move(1):
					print("BIIIM")
			else:
				if _try_use_move(0):
					print("BOOOOOOOM")
