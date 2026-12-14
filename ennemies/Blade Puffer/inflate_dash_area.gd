extends Area2D

var _damage
var _duration
var _repeat_damage
var _user: Node2D

func _ready() -> void:
	await get_tree().physics_frame
	for i in range(_repeat_damage):
		
		for body in get_overlapping_bodies():
			await get_tree().physics_frame
			if body.has_method("_take_damage"):
				if body != _user:
					body._take_damage(_damage, position)
		
		if _user:
			position = _user.position
		else:
			queue_free()
		await get_tree().create_timer(_duration/_repeat_damage).timeout
	queue_free()
