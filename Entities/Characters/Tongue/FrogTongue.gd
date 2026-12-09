extends CharacterBody2D
class_name Tongue

var tongue_path: Array[Vector2] = []
var tongue_of: String = "Tree"
var tongue_limit: int = -1

@export var TongueSpeed = 300.0
@onready var player_frog: Frog = get_parent()
@onready var tongue_hitbox: CollisionPolygon2D = $CollisionPolygon2D
var alive: bool = true

var sound_cooldown: float = 0.1


func _ready() -> void:
	tongue_of = player_frog.frog_name
	tongue_limit = player_frog.TongueLengthLimit
	
	player_frog.tongue_sfx.play()
	
	await get_tree().create_timer(0).timeout
	tongue_hitbox.disabled = false
	add_position_to_path()

func tongue_movement() -> void:
	var tongue_len: int = int(calculate_tongue_length())
	var remaining: int = tongue_limit - tongue_len
	
	if remaining <= 0:
		velocity = Vector2.ZERO
		position = tongue_path[-1]
		return
	
	var direction: float = Input.get_axis(tongue_of+"_left", tongue_of+"_right")
	if direction != 0:
		velocity.x = TongueSpeed * direction
		add_position_to_path()
	else:
		velocity.x = 0
	
	var updir = Input.get_action_strength(tongue_of+"_jump")
	if updir == 1:
		velocity.y = TongueSpeed * -updir
		add_position_to_path()
	else:
		velocity.y = 0
	

func destroy() -> void:
	if not alive:
		return
	
	alive = false
	tongue_hitbox.disabled = true
	tongue_path.reverse()
	
	while not tongue_path.is_empty():
		position = tongue_path[0]
		tongue_path.remove_at(0)
		await get_tree().create_timer(0).timeout
	
	player_frog.tongue_mode_active = false
	await get_tree().create_timer(0).timeout
	queue_free()

func add_position_to_path() -> void:
	var new_pos = player_frog.to_local(global_position)
	var tongue_len: float = calculate_tongue_length()
	
	if tongue_path.is_empty():
		tongue_path.append(new_pos)
		return
	
	var prev_pos: Vector2 = tongue_path[-1]
	var remaining: float = tongue_limit - tongue_len
	var distance: float = prev_pos.distance_to(new_pos)
	
	if distance > remaining:
		new_pos = prev_pos + (new_pos - prev_pos).normalized() * remaining
	
	if tongue_path[-1] != new_pos:
		tongue_path.append(new_pos)

func calculate_tongue_length() -> float:
	var dist: float = 0
	for idx in range(0,len(tongue_path)):
		if idx == 0: continue
		var curr = tongue_path[idx]
		var prev = tongue_path[idx-1]
		dist += curr.distance_to(prev)
	return floor(dist)

func round_vector_points(vec2: Vector2) -> Vector2:
	vec2.x = Tools.round_to_dec(vec2.x, 2)
	vec2.y = Tools.round_to_dec(vec2.x, 2)
	return vec2

func _physics_process(_delta: float) -> void:
	player_frog.queue_redraw()
	
	if alive:
		var previous_position = position
		
		move_and_slide()
		tongue_movement()
		play_step_sound(_delta, previous_position)

func play_step_sound(delta: float, previous_position: Vector2) -> void:
	sound_cooldown = maxf(0.0, sound_cooldown - delta)
	
	if position.is_equal_approx(previous_position):
		return
	
	if sound_cooldown > 0.0:
		return
	
	player_frog.tongue_sfx.play()
	sound_cooldown = 0.1
