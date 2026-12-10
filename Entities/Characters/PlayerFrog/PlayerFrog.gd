@tool
extends CharacterBody2D
class_name Frog

var is_editor = false
enum FrogType { TREE, WATER }
const type_name = { FrogType.TREE: "tree", FrogType.WATER: "water" }
var frog_name = "tree"

var tongue_mode_active: bool = false
var tongue_object: Tongue = null
@onready var tongue_leftpos: Vector2 = $SpawnTongueLeft.position
@onready var tongue_rightpos: Vector2 = $SpawnTongueRight.position

@onready var sprite_frames = $SpriteFrames
@onready var player_above_cast = $PlayerAboveCast
@onready var area_collider: Area2D = $Area2D
@onready var tongue_length_label: Label = $RemainingLength
var tongue_scene = load("res://Entities/Characters/Tongue/Tongue.tscn")

@onready var jump_sfx: AudioStreamPlayer2D = $SFX/JumpSFX
@onready var land_sfx: AudioStreamPlayer2D = $SFX/LandSFX
@onready var tongue_sfx: AudioStreamPlayer2D = $SFX/TongueSFX
@onready var step_sfx: AudioStreamPlayer2D = $SFX/StepSFX
@onready var water_land_sfx: AudioStreamPlayer2D = $SFX/WaterLandSFX
@onready var water_jump_sfx: AudioStreamPlayer2D = $SFX/WaterJumpSFX

@onready var land_effect: GPUParticles2D = $LandParticle

var step_cooldown: float = 0.0

@export var Type := FrogType.TREE:
	set(v): Type = v; set_frog(v);
	get: return Type

@export var MaxMovementSpeed: float = 250.0
@export var AccelerationSpeed: float = 1000.0
@export var DecelerationSpeed: float = 1200.0
@export var JumpForce: float = 300.0

# How much the jump is dampened after letting go of jump.
# Higher number = more float, lower number = sharper fall
@export var JumpDamping: float = 0.3

@export var TongueLengthLimit: int = 120
@export var PushForce: float = 100.0

var in_water: bool = false

var start_pos: Vector2

func _ready() -> void:
	is_editor = Engine.is_editor_hint()
	start_pos = global_position
	if not is_editor:
		CheckpointManager._apply_to(self)
	sprite_frames.flip_h = (global_position.x >= 0)
	tongue_length_label.text = str(TongueLengthLimit)
	set_frog(Type)

func set_frog(type: FrogType) -> void:
	frog_name = type_name[type]
	if sprite_frames:
		sprite_frames.play(frog_name + "_idle")

func player_movement(delta: float) -> void:
	if tongue_mode_active:
		return

	var direction: float = Input.get_axis(frog_name+"_left", frog_name+"_right")
	if direction != 0:
		velocity.x = move_toward(velocity.x, direction * MaxMovementSpeed, AccelerationSpeed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, DecelerationSpeed)

func player_jump() -> void:
	if tongue_mode_active:
		return

	var jump_id = frog_name+"_jump"

	if Input.is_action_just_pressed(jump_id) and (is_on_floor() or in_water):
		velocity.y = -JumpForce
		
		if in_water:
			water_jump_sfx.play()
		else:
			jump_sfx.play()

	if Input.is_action_just_released(jump_id) and velocity.y < 0:
		velocity.y *= JumpDamping

func animation_frame_update() -> void:
	if tongue_mode_active:
		sprite_frames.play(frog_name+"_tongue")
	else:
		var direction: float = Input.get_axis(frog_name+"_left", frog_name+"_right")
		if direction != 0:
			sprite_frames.flip_h = direction <= 0
		
		if is_on_floor():
			if abs(velocity.x) > 1:
				sprite_frames.play(frog_name+"_walk")
			else:
				sprite_frames.play(frog_name+"_idle")
		else:
			sprite_frames.play(frog_name+"_midair")

func _physics_process(delta: float) -> void:
	if is_editor:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed(frog_name+"_tongue"):
		if tongue_mode_active:
			tongue_object.destroy()
		else:
			velocity.x = 0
			tongue_object = tongue_scene.instantiate()
			tongue_mode_active = true
			add_child(tongue_object)

			var spawn_pos = tongue_leftpos if sprite_frames.flip_h else tongue_rightpos
			tongue_object.position = spawn_pos
	
	var was_in_water: bool = in_water
	
	in_water = false
	for n in area_collider.get_overlapping_areas():
		if n is LevelLiquid:
			if n.Type == LevelLiquid.LiquidType.WATER:
				in_water = true
				break
	
	if in_water and not was_in_water:
		water_land_sfx.play()
	
	player_movement(delta)
	animation_frame_update()
	player_jump()

	if tongue_mode_active:
		tongue_length_label.text = str(int(tongue_object.tongue_limit - tongue_object.calculate_tongue_length()))

	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collision_moveable = collision.get_collider()
		if collision_moveable.is_in_group("Moveable") and abs(collision_moveable.get_linear_velocity().x) < MaxMovementSpeed:
			collision_moveable.apply_central_impulse(collision.get_normal() * -PushForce)
	
	var was_on_floor: bool = is_on_floor()
	
	move_and_slide()
	
	if not was_on_floor and is_on_floor() and not in_water:
		land_effect.restart()
		land_effect.emitting = true
		land_sfx.play()
	
	play_step_sound(delta)

func _draw() -> void:
	if tongue_object == null:
		return

	var tongue_path = tongue_object.tongue_path.duplicate()

	if tongue_path.size() < 2:
		return

	if tongue_object.alive:
		tongue_path.insert(0,Vector2(0,0))
	else:
		tongue_path.append(Vector2(0,0))

	for i in range(1, tongue_path.size()):
		draw_line(tongue_path[i - 1], tongue_path[i], Color("#ff7373"), 1.5, true)

func _respawn() -> void:
	velocity = Vector2.ZERO
	global_position = start_pos
	CheckpointManager._apply_to(self)

func play_step_sound(delta: float) -> void:
	step_cooldown = maxf(0.0, step_cooldown - delta)

	if tongue_mode_active or not is_on_floor() or is_zero_approx(velocity.x):
		return

	if step_cooldown > 0.0:
		return

	step_sfx.play()
	step_cooldown = 0.3
