extends Enemy
class_name AmphibiousPrayingMantis

func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "amphibious"
	return data
