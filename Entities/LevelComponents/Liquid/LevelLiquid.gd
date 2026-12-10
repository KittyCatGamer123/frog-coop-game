@tool
extends Area2D
class_name LevelLiquid

var is_editor = false
enum LiquidType { POSION, WATER, DEATH }
const LiquidColours = {
	LiquidType.POSION: Color("7c3ce1"),
	LiquidType.WATER: Color("4e8f99"),
	LiquidType.DEATH: Color("994e80")
}

@export var Type := LiquidType.POSION: 
	set(v): Type = v; set_liquid(v);
	get: return Type

func _ready() -> void:
	is_editor = Engine.is_editor_hint()
	$CollisionPolygon2D.polygon = $Polygon2D.polygon
	set_liquid(Type)

func set_liquid(liquid: LiquidType) -> void:
	$Polygon2D.color = LiquidColours[liquid]
	
	$Polygon2D.visible = true
	$PosionLight.visible = false
	$Bubbles.emitting = false
	$DeathParticles.emitting = false
	$DeathParticles.visible = false
	
	match liquid:
		LiquidType.POSION:
			$Polygon2D.self_modulate = Color("ffffff44")
			$PosionLight.visible = true
		LiquidType.WATER:
			$Bubbles.emitting = true
			$Bubbles.visible = true
			set_water_particles()
		LiquidType.DEATH:
			$Polygon2D.self_modulate = Color("ffffffb4")
			$DeathParticles.emitting = true
			$DeathParticles.visible = true

func set_water_particles() -> void:
	# Ignore this terrible code lol
	var width_minmax: Array = [0,0]
	var height_minmax: Array = [0,0]
	
	for n in $Polygon2D.polygon:
		if n.x > width_minmax[1]:
			width_minmax[1] = float(n.x)
		elif n.x < width_minmax[0]:
			width_minmax[0] = float(n.x)
		
		if n.y > height_minmax[1]:
			height_minmax[1] = float(n.y)
		elif n.y < height_minmax[0]:
			height_minmax[0] = float(n.y)
	
	var mid_x = (width_minmax[0] + width_minmax[1]) / 2.0
	var mid_y = (height_minmax[0] + height_minmax[1]) / 2.0
	var spawn_x = mid_x
	var spawn_y = (height_minmax[0] + height_minmax[1]) * 0.75
	
	var dist = position.distance_to(Vector2(width_minmax[1], height_minmax[1]))
	
	$Bubbles.position = Vector2(spawn_x, spawn_y)
	($Bubbles.process_material as ParticleProcessMaterial).emission_box_extents = Vector3(mid_x * 0.9, mid_y * 0.5, 0)
	($Bubbles.process_material as ParticleProcessMaterial).scale_max = dist / 200

func _on_body_entered(body: Node2D) -> void:
	if body is Frog:
		if body.Type == LiquidType.DEATH:
			body._respawn()
			return
			
		if body.Type != Type:
			body._respawn()
