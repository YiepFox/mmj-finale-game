class_name RazorSpikes
extends CreatureMove

@export var _damage: float = 5.0

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	var blade_area_scene = load("res://Scenes/enemy/Blade Puffer/razor_area.tscn")
	var blade_area = blade_area_scene.instantiate()
	blade_area.position = _user.position
	blade_area._damage = _damage
	_user.get_parent().add_child(blade_area)
