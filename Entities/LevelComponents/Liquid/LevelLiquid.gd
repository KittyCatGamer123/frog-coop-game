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
	
	$GPUParticles2D.emitting = false
	if liquid == LiquidType.WATER:
		$GPUParticles2D.emitting = true
		set_water_particles()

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
	
	$GPUParticles2D.position = Vector2(spawn_x, spawn_y)
	($GPUParticles2D.process_material as ParticleProcessMaterial).emission_box_extents = Vector3(mid_x * 0.9, mid_y * 0.5, 0)
	($GPUParticles2D.process_material as ParticleProcessMaterial).scale_max = dist / 300

func _on_body_entered(body: Node2D) -> void:
	if body is Frog:
		if body.Type == LiquidType.DEATH:
			for frog in get_tree().get_nodes_in_group("Frog"):
				frog._respawn()
			return
			
		if body.Type != Type:
			for frog in get_tree().get_nodes_in_group("Frog"):
				frog._respawn()
