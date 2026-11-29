extends Enemy
class_name BladePuffer


func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "blade_puffer"
	return data
