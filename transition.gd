extends Area2D

@export_file_path("*tscn") var path

func _on_body_entered(body: Node2D) -> void:
	if body is Parasite:
		get_tree().change_scene_to_file(path)
