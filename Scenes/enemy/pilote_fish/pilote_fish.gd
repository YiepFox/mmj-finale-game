extends Enemy
class_name PiloteFish


func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "PiloteFish"
	return data
	
