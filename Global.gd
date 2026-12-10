extends Node

# Fireflies are collectable via the tongue
var fireflies = 0
var totalFireflies = 0;
# Coins are collectable via the body
var coins = 0
var totalCoins = 0;

var goalTime = 60.0;
var levelTime = 0;

func resetLevelStats(coinT: int, fireflyT: int, goalT: float):
	fireflies = 0
	totalFireflies = fireflyT
	coins = 0
	totalCoins = coinT
	goalTime = goalT
