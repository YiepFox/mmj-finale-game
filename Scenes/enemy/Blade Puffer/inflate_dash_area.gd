extends Area2D

var _damage
var _duration
var _repeat_damage
var _user

func _ready() -> void:
	await get_tree().physics_frame
	for i in range(_repeat_damage):
		for body in get_overlapping_bodies():
			await get_tree().physics_frame
			if body.has_method("_take_damage"):
				body._take_damage(_damage, position)
		
		position = _user.position
		await get_tree().create_timer(_duration/_repeat_damage).timeout
	queue_free()
