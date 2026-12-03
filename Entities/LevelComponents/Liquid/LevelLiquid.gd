@tool
extends Area2D
class_name LevelLiquid

var is_editor = false
enum LiquidType { POSION, WATER, DEATH }
const LiquidColours = {
	LiquidType.POSION: Color("65994eaa"),
	LiquidType.WATER: Color("4e8f99aa"),
	LiquidType.DEATH: Color("994e80aa")
}

@export var Type := LiquidType.POSION: 
	set(v): Type = v; set_liquid(v);
	get: return Type

func _ready() -> void:
	is_editor = Engine.is_editor_hint()
	$CollisionPolygon2D.polygon = $Polygon2D.polygon

func set_liquid(liquid: LiquidType) -> void:
	$Polygon2D.color = LiquidColours[liquid]

func _on_body_entered(body: Node2D) -> void:
	if body is Frog:
		if body.Type == LiquidType.DEATH:
			for frog in get_tree().get_nodes_in_group("Frog"):
				frog._respawn()
			return
		
		if body.Type != Type:
			for frog in get_tree().get_nodes_in_group("Frog"):
				frog._respawn()
