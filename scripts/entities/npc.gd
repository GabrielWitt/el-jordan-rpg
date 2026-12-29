extends StaticBody2D
class_name CampNPC
## Friendly NPC with idle breathing animation, proximity prompt, and bilingual dialogue trigger.

signal interaction_requested(speaker_key: String, line_keys: Array[String])

@export var speaker_key: String = "npc_name_scout"
@export var line_keys: Array[String] = ["scout_line_1", "scout_line_2", "scout_line_3"]

var _player_in_range: bool = false
var _idle_timer: float = 0.0
var _idle_frame: int = 0
var _prompt_base_y: float = -26.0
var _frames: Array[Texture2D] = []

@onready var sprite: Sprite2D = $Sprite2D
@onready var prompt_sprite: Sprite2D = $TalkPrompt
@onready var interact_area: Area2D = $InteractArea


func _ready() -> void:
	_frames = [
		preload("res://assets/sprites/npc_down_0.png"),
		preload("res://assets/sprites/npc_down_1.png"),
	]
	sprite.texture = _frames[0]
	_prompt_base_y = prompt_sprite.position.y
	prompt_sprite.visible = false
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_idle_timer += delta
	if _idle_timer >= 0.62:
		_idle_timer = 0.0
		_idle_frame = 1 - _idle_frame
		sprite.texture = _frames[_idle_frame]

	if prompt_sprite.visible:
		prompt_sprite.position.y = _prompt_base_y + sin(Time.get_ticks_msec() * 0.007) * 2.5


func can_interact() -> bool:
	return _player_in_range


func interact() -> void:
	if not _player_in_range:
		return
	interaction_requested.emit(speaker_key, line_keys)


func set_prompt_enabled(enabled: bool) -> void:
	prompt_sprite.visible = enabled and _player_in_range


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		prompt_sprite.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		prompt_sprite.visible = false
