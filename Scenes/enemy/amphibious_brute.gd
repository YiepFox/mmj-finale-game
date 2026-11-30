extends Enemy
class_name AmphibiousBrute


func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "amphibious_brute"
	return data
