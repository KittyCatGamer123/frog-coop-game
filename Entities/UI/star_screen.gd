extends TextureRect

@export var starFill: Texture2D
@export var starBlank: Texture2D

@onready var stars = [$HBoxContainer/Star1/Star, $HBoxContainer/Star2/Star, $HBoxContainer/Star3/Star];
@onready var stats = [$VBoxContainer/Stat/Time, $VBoxContainer/Stat4/TimeToBeat, $VBoxContainer/Stat2/Fireflies, $VBoxContainer/Stat3/Coins];

func showStars() -> void:
	var results =[
		Global.fireflies >= Global.totalFireflies,
		Global.coins >= Global.totalCoins,
		Global.levelTime <= Global.goalTime
	]
	
	stats[0].text = "Time: %s" % [Tools.time_format(int(Global.levelTime))]
	stats[1].text = "Time to beat: %s" % [Tools.time_format(int(Global.goalTime))]
	stats[2].text = "Firefles: %d / %d" % [Global.fireflies, Global.totalFireflies]
	stats[3].text = "Coins: %d / %d" % [Global.coins, Global.totalCoins]
	
	for i in 3:
		stars[i].texture = starFill if results[i] else starBlank
	
	visible = true
	get_tree().paused = true
