extends CharacterBody2D
class_name Player
## Top-down Zelda-style player controller with 8-direction movement, facing
## animation, health (half-heart units), knockback, invulnerability frames, and respawn.

signal health_changed(current_hp: int, max_hp: int)
signal player_fell()

@export var move_speed: float = 122.0
@export var max_hp: int = 6
@export var invulnerability_duration: float = 1.05
@export var knockback_strength: float = 210.0

var current_hp: int = 6
var facing: String = "up"
var movement_locked: bool = false
var spawn_position: Vector2 = Vector2.ZERO

var _anim_timer: float = 0.0
var _anim_frame: int = 0
var _invuln_timer: float = 0.0
var _knockback_vel: Vector2 = Vector2.ZERO
var _respawning: bool = false

var _frames: Dictionary = {}

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position
	current_hp = max_hp
	_frames = {
		"down": [
			preload("res://assets/sprites/player_down_0.png"),
			preload("res://assets/sprites/player_down_1.png"),
		],
		"up": [
			preload("res://assets/sprites/player_up_0.png"),
			preload("res://assets/sprites/player_up_1.png"),
		],
		"left": [
			preload("res://assets/sprites/player_left_0.png"),
			preload("res://assets/sprites/player_left_1.png"),
		],
		"right": [
			preload("res://assets/sprites/player_right_0.png"),
			preload("res://assets/sprites/player_right_1.png"),
		],
	}
	_apply_frame()
	health_changed.emit(current_hp, max_hp)


func _physics_process(delta: float) -> void:
	if _invuln_timer > 0.0:
		_invuln_timer = maxf(0.0, _invuln_timer - delta)
		sprite.visible = int(_invuln_timer * 18.0) % 2 == 0
	else:
		sprite.visible = true

	if _respawning:
		velocity = Vector2.ZERO
		return

	if _knockback_vel.length() > 8.0:
		velocity = _knockback_vel
		_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 820.0 * delta)
		move_and_slide()
		return

	if movement_locked:
		velocity = Vector2.ZERO
		_anim_frame = 0
		_apply_frame()
		return

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down", 0.0)
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()

	velocity = input_vec * move_speed
	move_and_slide()

	if input_vec.length() > 0.1:
		if absf(input_vec.x) > absf(input_vec.y):
			facing = "right" if input_vec.x > 0.0 else "left"
		else:
			facing = "down" if input_vec.y > 0.0 else "up"
		_anim_timer += delta
		if _anim_timer >= 0.16:
			_anim_timer = 0.0
			_anim_frame = 1 - _anim_frame
	else:
		_anim_timer = 0.0
		_anim_frame = 0

	_apply_frame()


func take_damage(amount: int, source_position: Vector2) -> void:
	if _invuln_timer > 0.0 or _respawning or movement_locked:
		return

	current_hp = maxi(0, current_hp - amount)
	_invuln_timer = invulnerability_duration
	var push_dir := (global_position - source_position).normalized()
	if push_dir == Vector2.ZERO:
		push_dir = Vector2.LEFT
	_knockback_vel = push_dir * knockback_strength
	health_changed.emit(current_hp, max_hp)

	var cam := get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		_flash_camera_shake(cam)

	if current_hp <= 0:
		_begin_respawn()


func _begin_respawn() -> void:
	_respawning = true
	player_fell.emit()
	var timer := get_tree().create_timer(1.2)
	timer.timeout.connect(_finish_respawn)


func _finish_respawn() -> void:
	global_position = spawn_position
	current_hp = max_hp
	facing = "up"
	_knockback_vel = Vector2.ZERO
	_invuln_timer = 0.8
	_respawning = false
	_apply_frame()
	health_changed.emit(current_hp, max_hp)


func _flash_camera_shake(cam: Camera2D) -> void:
	var tween := create_tween()
	tween.tween_property(cam, "offset", Vector2(4, -3), 0.04)
	tween.tween_property(cam, "offset", Vector2(-4, 3), 0.04)
	tween.tween_property(cam, "offset", Vector2(2, 1), 0.04)
	tween.tween_property(cam, "offset", Vector2.ZERO, 0.04)


func _apply_frame() -> void:
	var dir_frames: Array = _frames.get(facing, _frames.get("down", []))
	if dir_frames.size() >= 2:
		sprite.texture = dir_frames[_anim_frame]
