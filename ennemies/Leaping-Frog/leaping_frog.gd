extends Enemy
class_name LeapingFrog

func get_infection_data() -> Dictionary:
	var data:= super.get_infection_data()
	data["creature_type"] = "amphybious"
	return data
