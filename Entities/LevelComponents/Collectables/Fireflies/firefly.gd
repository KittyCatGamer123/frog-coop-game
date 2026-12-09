extends Area2D




func _on_body_entered(body: Node2D) -> void:
	if body is Tongue:
		Global.fireflies += 1
		self.queue_free()
		print("Fireflies - ", Global.fireflies)
