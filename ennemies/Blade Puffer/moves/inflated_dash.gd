class_name InflatedDash
extends CreatureMove

@export var _dash_force:float = 420.0
@export var _damage:float = 5.0
@export var _inflate:float = 1.5
@export var _duration:float = 1.0
@export var _repeat_damage:int = 3

func _execute(_user:Node2D, _context: Dictionary = {}) -> void:
	var dir_x:float = _context.get("facing_x", 1.0)
	if dir_x == 0.0:
		dir_x = 1.0
	_user.velocity.x = dir_x * _dash_force
	
	var tween = _user.get_tree().create_tween()
	
	tween.tween_property(
		_user, "scale", Vector2(_inflate, _inflate), 0.2
	).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	
	var inflated_area_scene = preload("res://ennemies/Blade Puffer/inflate_dash_area.tscn")
	var inflated_area = inflated_area_scene.instantiate()
	inflated_area.position = _user.position
	inflated_area._damage = _damage
	inflated_area._duration = _duration
	inflated_area._repeat_damage = _repeat_damage
	inflated_area._user = _user
	_user.get_parent().add_child(inflated_area)
		
	await _user.get_tree().create_timer(_duration).timeout
	
	if not is_instance_valid(_user):
		return
		
	var tween2 = _user.get_tree().create_tween()
	tween2.tween_property(_user, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_EXPO)
