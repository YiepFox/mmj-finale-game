extends Enemy
class_name PulsingJelly


func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "pulsing_jellyfish"
	return data
