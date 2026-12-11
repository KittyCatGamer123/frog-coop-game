extends Control

# Lazy implementation
# Last vector2 will be the tongue end position
const TonguePositions = {
	Frog.FrogType.TREE: {
		"Play": [
			Vector2(2.0,2.25),
			Vector2(50.881, 2.25),
			Vector2(50.881, -68.75),
			Vector2(72.0,-68.75),
			Vector2(72.407, -68.7)
		],
		"Settings": [
			Vector2(2.0,2.25),
			Vector2(50.881, 2.25),
			Vector2(50.881, -41.75),
			Vector2(62.0,-41.75),
			Vector2(63.6, -41.75)
		],
		"Quit": [
			Vector2(2.0,2.25),
			Vector2(50.881, 2.25),
			Vector2(50.881, 8.0),
			Vector2(72.0, 8.0),
			Vector2(71.5, 8.3)
		]
	},
	Frog.FrogType.WATER: {
		"Play": [
			Vector2(-2.0,2.25),
			Vector2(-30.881, 2.25),
			Vector2(-30.881, -68.75),
			Vector2(-60.0,-68.75),
			Vector2(-59.67, -68.7)
		],
		"Settings": [
			Vector2(-2.0,2.25),
			Vector2(-30.881, 2.25),
			Vector2(-30.881, -41.75),
			Vector2(-50.0,-41.75),
			Vector2(-50.0, -41.7)
		],
		"Quit": [
			Vector2(-2.0,2.25),
			Vector2(-30.881, 2.25),
			Vector2(-30.881, 8.0),
			Vector2(-60, 8.0),
			Vector2(-58.7, 7.7)
		]
	}
}

var settings_scene = preload("res://Entities/UI/SettingsMenu/settings_menu.tscn")

@onready var buttonSFX: AudioStreamPlayer = $"../../SFX/ButtonSFX"

func _ready() -> void:
	set_tongue("Play")

func set_tongue(button_id: String) -> void:
	var tree = TonguePositions[Frog.FrogType.TREE][button_id]
	$"../../TreeFrog/Line2D".points = tree.slice(0,4)
	$"../../TreeFrog/Line2D/TongueEnd".position = tree[-1]
	
	var water = TonguePositions[Frog.FrogType.WATER][button_id]
	$"../../WaterFrog/Line2D".points = water.slice(0,4)
	$"../../WaterFrog/Line2D/TongueEnd".position = water[-1]

func _on_play_pressed() -> void:
	buttonSFX.play()
	get_tree().change_scene_to_file("res://Scenes/Levels/LevelOne.tscn")

func _on_settings_pressed() -> void:
	buttonSFX.play()
	var s = settings_scene.instantiate()
	add_child(s)

func _on_quit_pressed() -> void:
	buttonSFX.play()
	get_tree().quit()


func _on_play_button_mouse_entered() -> void: set_tongue("Play")
func _on_settings_button_mouse_entered() -> void: set_tongue("Settings")
func _on_quit_button_mouse_entered() -> void: set_tongue("Quit")
