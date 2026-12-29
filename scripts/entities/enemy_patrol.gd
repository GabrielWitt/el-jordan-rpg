extends CharacterBody2D
class_name EnemyPatrol
## Jericho Patrol Guard enemy with simple PATROL -> CHASE -> RETURN FSM,
## safe-camp boundary respect, alert telegraph icon, and contact damage.

enum State { PATROL, CHASE, RETURN }

@export var patrol_speed: float = 46.0
@export var chase_speed: float = 72.0
@export var detect_radius: float = 128.0
@export var lose_radius: float = 195.0
@export var contact_damage: int = 1
@export var camp_safe_x: float = 355.0

var patrol_points: Array[Vector2] = []
var paused: bool = false

var _state: State = State.PATROL
var _waypoint_idx: int = 0
var _wait_timer: float = 0.0
var _anim_timer: float = 0.0
var _anim_frame: int = 0
var _facing: String = "down"
var _frames: Dictionary = {}
var _target_player: Player = null
var _hurt_cooldown: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var alert_sprite: Sprite2D = $AlertIcon
@onready var hitbox: Area2D = $Hitbox


func _ready() -> void:
	_frames = {
		"down": [
			preload("res://assets/sprites/enemy_down_0.png"),
			preload("res://assets/sprites/enemy_down_1.png"),
		],
		"up": [
			preload("res://assets/sprites/enemy_up_0.png"),
			preload("res://assets/sprites/enemy_up_1.png"),
		],
		"left": [
			preload("res://assets/sprites/enemy_left_0.png"),
			preload("res://assets/sprites/enemy_left_1.png"),
		],
		"right": [
			preload("res://assets/sprites/enemy_right_0.png"),
			preload("res://assets/sprites/enemy_right_1.png"),
		],
	}
	if patrol_points.is_empty():
		patrol_points = [global_position]
	alert_sprite.visible = false
	_apply_frame()


func _physics_process(delta: float) -> void:
	if _hurt_cooldown > 0.0:
		_hurt_cooldown = maxf(0.0, _hurt_cooldown - delta)

	if paused:
		velocity = Vector2.ZERO
		alert_sprite.visible = false
		return

	if _target_player == null:
		var found := get_tree().get_first_node_in_group("player")
		if found is Player:
			_target_player = found as Player

	var move_vec := Vector2.ZERO
	var player_valid := (
		_target_player != null
		and is_instance_valid(_target_player)
		and _target_player.global_position.x > camp_safe_x
	)
	var dist_to_player := INF
	if player_valid:
		dist_to_player = global_position.distance_to(_target_player.global_position)

	match _state:
		State.PATROL:
			alert_sprite.visible = false
			if player_valid and dist_to_player <= detect_radius:
				_state = State.CHASE
				alert_sprite.visible = true
			else:
				move_vec = _step_patrol(delta)

		State.CHASE:
			alert_sprite.visible = true
			alert_sprite.position.y = -25.0 + sin(Time.get_ticks_msec() * 0.015) * 1.8
			if not player_valid or dist_to_player > lose_radius or global_position.x < camp_safe_x + 12.0:
				_state = State.RETURN
				alert_sprite.visible = false
			else:
				var dir := (_target_player.global_position - global_position).normalized()
				move_vec = dir * chase_speed

		State.RETURN:
			alert_sprite.visible = false
			if player_valid and dist_to_player <= detect_radius * 0.85:
				_state = State.CHASE
			else:
				var target_pt := patrol_points[_waypoint_idx]
				var to_pt := target_pt - global_position
				if to_pt.length() <= 6.0:
					_state = State.PATROL
					_wait_timer = 0.5
				else:
					move_vec = to_pt.normalized() * patrol_speed * 1.1

	velocity = move_vec
	move_and_slide()
	_update_animation(move_vec, delta)
	_check_contact_damage()


func _step_patrol(delta: float) -> Vector2:
	if _wait_timer > 0.0:
		_wait_timer = maxf(0.0, _wait_timer - delta)
		return Vector2.ZERO

	var target_pt := patrol_points[_waypoint_idx]
	var to_pt := target_pt - global_position
	if to_pt.length() <= 6.0:
		_waypoint_idx = (_waypoint_idx + 1) % patrol_points.size()
		_wait_timer = 0.75
		return Vector2.ZERO

	return to_pt.normalized() * patrol_speed


func _update_animation(move_vec: Vector2, delta: float) -> void:
	if move_vec.length() > 4.0:
		if absf(move_vec.x) > absf(move_vec.y):
			_facing = "right" if move_vec.x > 0.0 else "left"
		else:
			_facing = "down" if move_vec.y > 0.0 else "up"
		_anim_timer += delta
		var interval := 0.16 if _state == State.CHASE else 0.24
		if _anim_timer >= interval:
			_anim_timer = 0.0
			_anim_frame = 1 - _anim_frame
	else:
		_anim_timer = 0.0
		_anim_frame = 0
	_apply_frame()


func _check_contact_damage() -> void:
	if _hurt_cooldown > 0.0:
		return
	for body in hitbox.get_overlapping_bodies():
		if body is Player:
			(body as Player).take_damage(contact_damage, global_position)
			_hurt_cooldown = 0.65
			break


func _apply_frame() -> void:
	var dir_frames: Array = _frames.get(_facing, _frames.get("down", []))
	if dir_frames.size() >= 2:
		sprite.texture = dir_frames[_anim_frame]
