extends Enemy
class_name PulsingJelly


func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "pulsing_jellyfish"
	return data


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	
	if not _timer <= 0.0:
		_timer -= delta


func _on_vertical_dash_area_body_entered(body: Node2D) -> void:
	if body is Parasite:
		if _timer <= 0.0:
			_try_use_move(1)
