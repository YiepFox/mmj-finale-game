extends Area2D

var _damage: float = 5.0
var _user: Node2D

func _ready() -> void:
	await get_tree().physics_frame
	for body in get_overlapping_bodies():
		if body.has_method("_take_damage") and body != _user:
			body._take_damage(_damage, position)
	queue_free()
