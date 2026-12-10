extends Area2D

signal targetHitSignal
var targetHit := false



func _on_body_entered(body: Node2D) -> void:
	if body is Tongue:
		targetHit = true
		targetHitSignal.emit()
		



func _on_body_exited(body: Node2D) -> void:
	if body is Tongue:
		targetHit = false
		targetHitSignal.emit()
