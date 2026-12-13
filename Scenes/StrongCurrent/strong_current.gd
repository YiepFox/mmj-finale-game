extends Area2D

@export var _direction = 1
@export var _force = 200.0

func _ready() -> void:
	$Sprite2D.flip_h = true if _direction == -1 else false


func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is Parasite:
			if body._creature_type == "current_ray" and Input.is_action_pressed("move_2"):
				pass
			else:
				body.velocity.x = _force * _direction
				
		elif body is Enemy and not (body is Rock or body is Seaweed):
			body.velocity.x = _force * _direction
