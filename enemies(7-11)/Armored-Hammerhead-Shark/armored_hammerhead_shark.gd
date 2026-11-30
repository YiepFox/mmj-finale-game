extends Enemy
class_name ArmoredHammerheadShark

func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "fish"
	return data
