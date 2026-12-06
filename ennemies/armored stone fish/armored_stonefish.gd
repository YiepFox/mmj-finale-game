extends Enemy
class_name ArmoredStonefish


func get_infection_data() -> Dictionary:
	var data := super.get_infection_data()
	data["creature_type"] = "armored_stonefish"
	return data
