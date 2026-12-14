extends CharacterBody2D
class_name Seaweed

var _is_cuted = false

func _cut_self() -> void:
	if _is_cuted == false:
		$Sprite2D.scale.y = 0.5
		_is_cuted = true
