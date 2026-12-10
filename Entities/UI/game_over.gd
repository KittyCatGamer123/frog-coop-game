extends ColorRect


func gameOver() -> void:
	visible = true
	get_tree().paused = true
