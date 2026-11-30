extends Area2D

var _damage: float = 5.0

func _ready() -> void:
	await get_tree().physics_frame
	for body in get_overlapping_bodies():
		if body.has_method("_take_damage"):
			body._take_damage(_damage, position)
	queue_free()
