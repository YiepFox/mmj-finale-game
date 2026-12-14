extends Enemy
class_name CurrentRay


func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "current_ray"
	return data
