extends CanvasLayer
class_name GameUI

@export var nextLevel : PackedScene
# Reminder that it's in seconds!!!!!!
@export var goalTime := 0

@onready var game_scene: Level = get_tree().current_scene
@onready var game_timer: Timer = $Timer
@onready var timer_display: Label = $Interface/TimerPanel/VBoxContainer/Time
@onready var star_screen: ColorRect = $Interface/StarScreen
@onready var gameOver_screen: ColorRect = $Interface/GameOver

func start_game() -> void:
	Global.resetLevelStats(
		get_tree().get_nodes_in_group("Coins").size(),
		get_tree().get_nodes_in_group("Fireflies").size(),
		goalTime
	)
	
	game_timer.start(game_scene.level_timer)
	update_timer_display()

func _process(delta: float) -> void:
	if game_scene.game_active:
		update_timer_display()

func finishLevel() -> void:
	if not game_scene.game_active:
		return
	game_scene.game_active = false
	Global.levelTime = game_scene.level_timer - game_timer.time_left
	game_timer.paused = true
	star_screen.showStars()
	

func update_timer_display() -> void:
	timer_display.text = Tools.time_format(game_timer.time_left)

func _on_timer_timeout() -> void:
	if not game_scene.game_active:
		return
	game_scene.game_active = false
	gameOver_screen.gameOver()


func _on_next_level_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_packed(nextLevel)
	


func _on_reset_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
