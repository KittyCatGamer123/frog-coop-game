extends Area2D
class_name Checkpoint

@onready var Sprite: Sprite2D = $Sprite2D
@onready var Collider: CollisionShape2D = $CollisionShape2D

@export var index := 0

@export_category("Checkpoint Sprite")
@export var checkpointTexture: Texture2D
@export var scaleWidth: float = 1.0
@export var scaleHeight: float = 1.0



func _ready() -> void:
	Sprite.texture = checkpointTexture
	Sprite.scale = Vector2(scaleWidth, scaleHeight)
	
	ResizeColliderToSprite()



func _on_body_entered(body: Node2D) -> void:
	if body is Frog:
		CheckpointManager._activate(self)
		Collider.queue_free()



func _get_spawn_positions() -> Dictionary:
	return {
		Frog.FrogType.TREE: $TreeSpawn.global_position,
		Frog.FrogType.WATER: $WaterSpawn.global_position
	}



func ResizeColliderToSprite() -> void:
	if (Sprite.texture):
		var _spriteSize = Sprite.get_rect().size * Sprite.scale
		
		# Checks if collider has a shape
		if (Collider.shape is RectangleShape2D):
			Collider.shape.extents = _spriteSize / 2
		elif (Collider.shape is CircleShape2D):
			Collider.shape.radius = max(_spriteSize.x, _spriteSize.y) / 2
		else:
			print("Collider shape isn't supported idiot")
	else:
		print("Put a sprite in")
