class_name Settings extends ColorRect

@onready var animator: AnimationPlayer = $AnimationPlayer

@onready var master_volume: HSlider = $Menu/VBoxContainer/MasterSlider
@onready var master_percent: Label = $Menu/VBoxContainer/Master/Percent
@onready var music_volume: HSlider = $Menu/VBoxContainer/MusicSlider
@onready var music_percent: Label = $Menu/VBoxContainer/Music/Percent
@onready var sfx_volume: HSlider = $Menu/VBoxContainer/SFXSlider
@onready var sfx_percent: Label = $Menu/VBoxContainer/SFX/Percent
@onready var buttonSFX: AudioStreamPlayer = $SFX/ButtonSFX

func _ready() -> void:
	animator.play("RESET")
	master_volume.value_changed.connect(master_changed)
	music_volume.value_changed.connect(music_changed)
	sfx_volume.value_changed.connect(sfx_changed)
	
	animator.play("display")
	set_current_values()

func set_current_values() -> void:
	master_volume.value = db_to_linear(AudioServer.get_bus_index("Master"))
	music_volume.value = db_to_linear(AudioServer.get_bus_index("Music"))
	sfx_volume.value = db_to_linear(AudioServer.get_bus_index("SFX"))

func reset_to_defaults() -> void:
	buttonSFX.play()
	master_volume.value = 1
	music_volume.value = 1
	sfx_volume.value = 1

func master_changed(value: float) -> void:
	volume_slider_changed(AudioServer.get_bus_index("Master"), value)
	master_percent.text = str(int(value * 100)) + "%"

func music_changed(value: float) -> void:
	volume_slider_changed(AudioServer.get_bus_index("Music"), value)
	music_percent.text = str(int(value * 100)) + "%"

func sfx_changed(value: float) -> void:
	volume_slider_changed(AudioServer.get_bus_index("SFX"), value)
	sfx_percent.text = str(int(value * 100)) + "%"

func volume_slider_changed(bus_index: int, value: float) -> void:
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func close_menu() -> void:
	buttonSFX.play()
	animator.play_backwards("display")
	await animator.animation_finished
	queue_free()
