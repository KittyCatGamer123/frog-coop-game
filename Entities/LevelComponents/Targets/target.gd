extends Area2D

signal targetHitSignal
var targetHit := false

func _on_body_entered(body: Node2D) -> void:
	if body is Tongue and Frog.FrogType.WATER:
		targetHit = true
		targetHitSignal.emit()
		



func _on_body_exited(body: Node2D) -> void:
	if body is Tongue and Frog.FrogType.WATER:
		targetHit = false
		targetHitSignal.emit()
