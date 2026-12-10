extends Node2D


@export var targets: Array [Area2D] = []
var winner := false

func _ready() -> void:
	for target in targets:
		target.targetHitSignal.connect(_checkWin)

func _checkWin() -> void:
	if winner:
		return
	
	if targets.all(func(target): return target.targetHit):
		winner = true
		
		get_tree().current_scene.get_node("GameUI").finishLevel()
		
		print("level completed")
