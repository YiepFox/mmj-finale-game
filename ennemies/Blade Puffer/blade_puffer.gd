extends Enemy
class_name BladePuffer

func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "blade_puffer"
	return data


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if _parasite:
		if _timer <= 0.0:
			if _parasite_attack:
				_timer = _move_delay
				_try_use_move(1)
		else:
			_timer -= delta


func _on_move_0_area_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		if _timer <= 0.0:
			_timer = _move_delay
			_try_use_move(0)
