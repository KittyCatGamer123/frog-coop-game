extends ColorRect

@export var starFill: Texture2D
@export var starBlank: Texture2D

@onready var stars = [$HBoxContainer/Star1/Star, $HBoxContainer/Star2/Star, $HBoxContainer/Star3/Star];
@onready var stats = [];

func showStars() -> void:
	var results =[
		Global.fireflies >= Global.totalFireflies,
		Global.coins >= Global.totalCoins,
		Global.levelTime <= Global.goalTime
	]
	
	# Labels here lad
	
	for i in 3:
		stars[i].texture = starFill if results[i] else starBlank
	
	visible = true
	get_tree().paused = true
