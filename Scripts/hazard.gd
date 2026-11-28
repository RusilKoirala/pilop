extends Area2D


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController and body.invulnerable:
		return
	$"../Camera2D".add_trauma(5)
	print("hit")
