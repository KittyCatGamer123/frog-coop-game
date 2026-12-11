extends CanvasLayer
class_name GameUI

@export var nextLevel : PackedScene
# Reminder that it's in seconds!!!!!!
@export var goalTime := 0

@onready var game_scene: Level = get_tree().current_scene
@onready var game_timer: Timer = $Timer

@onready var timer_panel: TextureRect = $Interface/TimerPanel
@onready var timer_display: Label = $Interface/TimerPanel/Time
@onready var timer_overtime_icon: Label = $Interface/TimerPanel/Overtime

@onready var star_screen: TextureRect = $Interface/StarScreen
@onready var gameOver_screen: ColorRect = $Interface/GameOver

@onready var pause_menu: ColorRect = $Interface/PauseMenu
@onready var pause_animator: AnimationPlayer = $Interface/PauseMenu/AnimationPlayer

@onready var buttonSFX: AudioStreamPlayer = $SFX/ButtonSFX

var settings_object: Settings = null
var settings_scene = preload("res://Entities/UI/SettingsMenu/settings_menu.tscn")

# Position of timer display on screen so that 
# when frogs pass by, we can hide it
var timer_display_area = [Vector2(0,0), Vector2(0,0)]
var timer_display_positions = {
	"Paused": Vector2(800.0,0),
	"Unpaused": Vector2(482.0,0)
}

var overtime_active: bool = false
var overtime_passed: float = 0
const timer_status_colours = {
	false: Color("fab948"),
	true: Color("ff4d36")
}

func _ready() -> void:
	timer_overtime_icon.visible = false
	
	timer_display_area[0] = Vector2(timer_panel.global_position.x, timer_panel.global_position.x + timer_panel.size.x)
	timer_display_area[0] = Vector2(timer_panel.global_position.y, timer_panel.global_position.y + timer_panel.size.y)
	timer_panel.position = timer_display_positions["Unpaused"]
	
	pause_menu.visible = false
	pause_animator.play("RESET")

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
		
		if overtime_active:
			overtime_passed += delta

func _physics_process(delta: float) -> void:
	for f in get_tree().get_nodes_in_group("Frog"):
		timer_panel.self_modulate = Color("ffffffff")
		if (f.position.x > timer_display_area[0].x) and (f.position.x < timer_display_area[0].y):
			if (f.position.y > timer_display_area[1].x) and (f.position.y < timer_display_area[1].y):
				timer_panel.self_modulate = Color("ffffff41")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("game_pause"):
		game_pause_toggle()

func game_pause_toggle() -> void:
	var pause_status: bool = !get_tree().paused
	
	get_tree().paused = pause_status
	
	if settings_object != null and !pause_status:
		await settings_object.close_menu()
	
	if pause_status: 
		pause_menu.visible = true
		pause_animator.play("display")
	else: 
		pause_animator.play_backwards("display")
		await pause_animator.animation_finished
		pause_menu.visible = false
	
	timer_panel.position = timer_display_positions["Paused" if pause_status else "Unpaused"]

func finishLevel() -> void:
	if not game_scene.game_active:
		return
	game_scene.game_active = false
	Global.levelTime = game_scene.level_timer - game_timer.time_left + overtime_passed
	game_timer.paused = true
	star_screen.showStars()
	timer_panel.visible = false

func update_timer_display() -> void:
	timer_display.self_modulate = timer_status_colours[overtime_active]
	
	if !overtime_active:
		timer_display.text = Tools.time_format(game_timer.time_left)
	else:
		timer_display.text = Tools.time_format(overtime_passed)

func _on_timer_timeout() -> void:
	timer_overtime_icon.visible = true
	overtime_active = true
	overtime_passed = 0
	#if not game_scene.game_active:
		#return
	#game_scene.game_active = false
	#gameOver_screen.gameOver()

func _on_next_level_button_pressed() -> void:
	buttonSFX.play()
	get_tree().paused = false
	get_tree().change_scene_to_packed(nextLevel)

func _on_reset_pressed() -> void:
	buttonSFX.play()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_resume_pressed() -> void:
	buttonSFX.play()
	game_pause_toggle()
	
func _on_settings_pressed() -> void:
	buttonSFX.play()
	settings_object = settings_scene.instantiate()
	pause_menu.add_child(settings_object)

func _on_menu_pressed() -> void:
	buttonSFX.play()
	await game_pause_toggle()
	get_tree().change_scene_to_file("res://Scenes/TitleScreen.tscn")
