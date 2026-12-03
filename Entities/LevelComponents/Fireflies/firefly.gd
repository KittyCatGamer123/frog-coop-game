extends Node2D




func _on_body_entered(body: Node2D) -> void:
	if body is Frog:
		Global.fireflies += 1
		self.queue_free()
		print(Global.fireflies)
