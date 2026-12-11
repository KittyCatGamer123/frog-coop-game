extends Area2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var pickUpSFX: AudioStreamPlayer2D = $SFX/PickUpSFX

func _ready() -> void:
	sprite.play("default")

func _on_body_entered(body: Node2D) -> void:
	if body is Frog:
		Global.coins += 1
		set_deferred("monitoring", false)
		anim.play("pickup")
		pickUpSFX.play()

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	self.queue_free()
