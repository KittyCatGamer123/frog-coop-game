extends CanvasLayer
class_name GameUI

@onready var game_scene: Level = get_tree().current_scene
@onready var game_timer: Timer = $Timer
@onready var timer_display: Label = $Interface/TimerPanel/VBoxContainer/Time

func start_game() -> void:
	game_timer.start(game_scene.level_timer)
	update_timer_display()

func _process(delta: float) -> void:
	if game_scene.game_active:
		update_timer_display()

func update_timer_display() -> void:
	timer_display.text = Tools.time_format(game_timer.time_left)

func _on_timer_timeout() -> void:
	pass # Replace with function body.
