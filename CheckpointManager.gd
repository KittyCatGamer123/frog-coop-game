extends Node

var active_index := -1
var spawn_positions := {}



func _activate(checkP: Checkpoint) -> void:
	if checkP.index <= active_index:
		return
	active_index = checkP.index
	spawn_positions = checkP._get_spawn_positions()



func _apply_to(frog: Frog) -> void:
	if spawn_positions.has(frog.Type):
		frog.global_position = spawn_positions[frog.Type]



func _reset() -> void:
	active_index = -1
	spawn_positions.clear()
