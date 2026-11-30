extends Enemy
class_name AlgaeEel

func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "algae_eel"
	return data
