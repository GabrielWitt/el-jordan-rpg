extends Node2D
## Stage 1 playable map: Israelite Camp facing the Jordan River (Joshua 1).
## Builds tile terrain, animated river/campfire, colliders, camp props, NPC, and patrol enemy.

const TILE_SIZE: int = 32
const MAP_COLS: int = 30
const MAP_ROWS: int = 18
const RIVER_START_COL: int = 24

var _water_sprites: Array[Sprite2D] = []
var _water_textures: Array[Texture2D] = []
var _water_timer: float = 0.0
var _water_frame: int = 0

var _campfire_sprite: Sprite2D = null
var _campfire_textures: Array[Texture2D] = []
var _campfire_timer: float = 0.0
var _campfire_frame: int = 0
var _campfire_glow: Polygon2D = null

var _tex_grass0: Texture2D
var _tex_grass1: Texture2D
var _tex_flower: Texture2D
var _tex_dirt: Texture2D
var _tex_sand: Texture2D
var _tex_cliff: Texture2D
var _tex_tent: Texture2D
var _tex_palm: Texture2D
var _tex_boulder: Texture2D
var _tex_bush: Texture2D
var _tex_sign: Texture2D
var _tex_stone: Texture2D

@onready var terrain_layer: Node2D = $Terrain
@onready var entities_layer: Node2D = $Entities
@onready var colliders_layer: Node2D = $WorldColliders
@onready var player: Player = $Entities/Player
@onready var scout_npc: CampNPC = $Entities/ScoutNPC
@onready var patrol_enemy: EnemyPatrol = $Entities/PatrolEnemy
@onready var hud: GameHUD = $GameHUD
@onready var dialogue_box: DialogueBox = $DialogueBox
@onready var touch_controls: TouchControls = $TouchControls


func _ready() -> void:
	_load_textures()
	_build_terrain()
	_build_world_boundaries()
	_build_props()
	_configure_entities()
	_wire_signals()


func _process(delta: float) -> void:
	_water_timer += delta
	if _water_timer >= 0.55:
		_water_timer = 0.0
		_water_frame = 1 - _water_frame
		var tex := _water_textures[_water_frame]
		for spr in _water_sprites:
			spr.texture = tex

	if _campfire_sprite != null:
		_campfire_timer += delta
		if _campfire_timer >= 0.19:
			_campfire_timer = 0.0
			_campfire_frame = 1 - _campfire_frame
			_campfire_sprite.texture = _campfire_textures[_campfire_frame]
		if _campfire_glow != null:
			var pulse := 1.0 + sin(Time.get_ticks_msec() * 0.008) * 0.08
			_campfire_glow.scale = Vector2(pulse, pulse)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_trigger_interact()
		get_viewport().set_input_as_handled()


func _load_textures() -> void:
	_tex_grass0 = preload("res://assets/sprites/grass_0.png")
	_tex_grass1 = preload("res://assets/sprites/grass_1.png")
	_tex_flower = preload("res://assets/sprites/grass_flower.png")
	_tex_dirt = preload("res://assets/sprites/dirt_path.png")
	_tex_sand = preload("res://assets/sprites/sand_bank.png")
	_tex_cliff = preload("res://assets/sprites/cliff_rock.png")
	_tex_tent = preload("res://assets/sprites/tent.png")
	_tex_palm = preload("res://assets/sprites/tree_palm.png")
	_tex_boulder = preload("res://assets/sprites/rock_boulder.png")
	_tex_bush = preload("res://assets/sprites/bush.png")
	_tex_sign = preload("res://assets/sprites/signpost.png")
	_tex_stone = preload("res://assets/sprites/jordan_stone.png")
	_water_textures = [
		preload("res://assets/sprites/water_0.png"),
		preload("res://assets/sprites/water_1.png"),
	]
	_campfire_textures = [
		preload("res://assets/sprites/campfire_0.png"),
		preload("res://assets/sprites/campfire_1.png"),
	]


func _build_terrain() -> void:
	for y in range(MAP_ROWS):
		for x in range(MAP_COLS):
			var spr := Sprite2D.new()
			spr.centered = false
			spr.position = Vector2(x * TILE_SIZE, y * TILE_SIZE)

			if x >= RIVER_START_COL:
				spr.texture = _water_textures[0]
				_water_sprites.append(spr)
			elif y == 0 or y == MAP_ROWS - 1 or x == 0:
				spr.texture = _tex_cliff
			elif _is_sand_tile(x, y):
				spr.texture = _tex_sand
			elif _is_path_tile(x, y):
				spr.texture = _tex_dirt
			else:
				var h := (x * 17 + y * 31) % 13
				if h == 0:
					spr.texture = _tex_flower
				elif h % 2 == 0:
					spr.texture = _tex_grass0
				else:
					spr.texture = _tex_grass1

			terrain_layer.add_child(spr)


func _is_sand_tile(x: int, y: int) -> bool:
	if x >= RIVER_START_COL - 2 and x < RIVER_START_COL:
		return true
	if x == RIVER_START_COL - 3 and (y % 4 == 1 or y == 9 or y == 8):
		return true
	return false


func _is_path_tile(x: int, y: int) -> bool:
	# Camp clearing around tent, campfire & Caleb (softened corners)
	if x >= 5 and x <= 10 and y >= 7 and y <= 11:
		if (x == 5 or x == 10) and (y == 7 or y == 11):
			return false
		return true
	# Main path leading east toward the patrol & Jordan shore
	if x >= 11 and x <= 21 and y >= 8 and y <= 9:
		return true
	# Patrol meadow clearing (softened corners)
	if x >= 15 and x <= 19 and y >= 7 and y <= 12:
		if (x == 15 or x == 19) and (y == 7 or y == 12):
			return false
		return true
	return false


func _build_world_boundaries() -> void:
	var w := float(MAP_COLS * TILE_SIZE)
	var h := float(MAP_ROWS * TILE_SIZE)
	var river_x := float(RIVER_START_COL * TILE_SIZE)

	# Top cliff wall
	_add_rect_collider(Vector2(w * 0.5, TILE_SIZE * 0.5), Vector2(w, TILE_SIZE))
	# Bottom cliff wall
	_add_rect_collider(Vector2(w * 0.5, h - TILE_SIZE * 0.5), Vector2(w, TILE_SIZE))
	# Left cliff wall
	_add_rect_collider(Vector2(TILE_SIZE * 0.5, h * 0.5), Vector2(TILE_SIZE, h))
	# Jordan River shoreline barrier (player stops at the sand bank)
	_add_rect_collider(Vector2(river_x + (w - river_x) * 0.5, h * 0.5), Vector2(w - river_x, h))


func _build_props() -> void:
	# Soft dual-layer warm campfire glow underneath entities
	_campfire_glow = _make_circle_glow(Vector2(290, 278), 58.0, Color(1.0, 0.66, 0.22, 0.11))
	_campfire_glow.z_index = -5
	terrain_layer.add_child(_campfire_glow)
	var inner_glow := _make_circle_glow(Vector2(0, 0), 34.0, Color(1.0, 0.78, 0.36, 0.14))
	_campfire_glow.add_child(inner_glow)

	# Camp tent seated right at the northern edge of the camp clearing
	_add_prop(_tex_tent, Vector2(226, 224), Vector2(0, -28), Vector2(74, 34), Vector2(0, -8))

	# Animated campfire (anchored at base for accurate Y-sorting)
	var fire_anchor := Node2D.new()
	fire_anchor.position = Vector2(290, 286)
	_campfire_sprite = Sprite2D.new()
	_campfire_sprite.texture = _campfire_textures[0]
	_campfire_sprite.position = Vector2(0, -12)
	fire_anchor.add_child(_campfire_sprite)
	entities_layer.add_child(fire_anchor)
	_add_circle_collider(Vector2(290, 282), 11.0)

	# Wooden signpost near camp exit pointing east
	_add_prop(_tex_sign, Vector2(374, 244), Vector2(0, -14), Vector2(14, 10), Vector2(0, -6))

	# Memorial stone marker by the Jordan shore (foreshadows Joshua 3-4)
	_add_prop(_tex_stone, Vector2(726, 298), Vector2(0, -14), Vector2(22, 14), Vector2(0, -6))

	# Date palms framing camp & riverbank
	var palm_positions: Array[Vector2] = [
		Vector2(102, 138),
		Vector2(106, 454),
		Vector2(360, 130),
		Vector2(410, 498),
		Vector2(692, 158),
		Vector2(686, 458),
		Vector2(736, 422),
	]
	for pos in palm_positions:
		_add_prop(_tex_palm, pos, Vector2(0, -36), Vector2(16, 12), Vector2(0, -6))

	# Olive bushes
	var bush_positions: Array[Vector2] = [
		Vector2(142, 270),
		Vector2(148, 406),
		Vector2(304, 144),
		Vector2(458, 188),
		Vector2(462, 476),
		Vector2(640, 190),
		Vector2(624, 472),
	]
	for pos in bush_positions:
		_add_prop(_tex_bush, pos, Vector2(0, -12), Vector2(20, 12), Vector2(0, -6))

	# Sandstone boulders
	var boulder_positions: Array[Vector2] = [
		Vector2(86, 328),
		Vector2(492, 134),
		Vector2(578, 492),
		Vector2(716, 216),
	]
	for pos in boulder_positions:
		_add_prop(_tex_boulder, pos, Vector2(0, -12), Vector2(22, 14), Vector2(0, -6))


func _add_prop(
	tex: Texture2D,
	pivot_pos: Vector2,
	sprite_offset: Vector2,
	col_size: Vector2,
	col_offset: Vector2
) -> void:
	var anchor := Node2D.new()
	anchor.position = pivot_pos
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.position = sprite_offset
	anchor.add_child(spr)
	entities_layer.add_child(anchor)
	_add_rect_collider(pivot_pos + col_offset, col_size)


func _add_rect_collider(center: Vector2, size: Vector2) -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = center
	colliders_layer.add_child(cs)


func _add_circle_collider(center: Vector2, radius: float) -> void:
	var shape := CircleShape2D.new()
	shape.radius = radius
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = center
	colliders_layer.add_child(cs)


func _make_circle_glow(center: Vector2, radius: float, color: Color) -> Polygon2D:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	var steps := 24
	for i in range(steps):
		var angle := (TAU * float(i)) / float(steps)
		pts.append(Vector2(cos(angle) * radius, sin(angle) * radius * 0.72))
	poly.polygon = pts
	poly.color = color
	poly.position = center
	return poly


func _configure_entities() -> void:
	player.global_position = Vector2(292, 344)
	player.spawn_position = player.global_position

	scout_npc.global_position = Vector2(232, 286)
	scout_npc.speaker_key = "npc_name_scout"
	scout_npc.line_keys.assign(["scout_line_1", "scout_line_2", "scout_line_3"])

	patrol_enemy.global_position = Vector2(544, 212)
	patrol_enemy.patrol_points.assign([
		Vector2(544, 212),
		Vector2(612, 314),
		Vector2(508, 404),
	])
	patrol_enemy.camp_safe_x = 355.0

	hud.update_health(player.current_hp, player.max_hp)


func _wire_signals() -> void:
	player.health_changed.connect(hud.update_health)
	player.player_fell.connect(_on_player_fell)
	scout_npc.interaction_requested.connect(_on_npc_interaction)
	dialogue_box.dialogue_opened.connect(_on_dialogue_opened)
	dialogue_box.dialogue_closed.connect(_on_dialogue_closed)
	touch_controls.interact_pressed.connect(_trigger_interact)


func _trigger_interact() -> void:
	if dialogue_box.is_active():
		dialogue_box.advance()
		return
	if scout_npc.can_interact():
		scout_npc.interact()


func _on_npc_interaction(speaker_key: String, line_keys: Array[String]) -> void:
	dialogue_box.open_dialogue(speaker_key, line_keys)


func _on_dialogue_opened() -> void:
	player.movement_locked = true
	patrol_enemy.paused = true
	scout_npc.set_prompt_enabled(false)
	touch_controls.set_temporarily_hidden(true)
	hud.set_hint_visible(false)


func _on_dialogue_closed() -> void:
	player.movement_locked = false
	patrol_enemy.paused = false
	scout_npc.set_prompt_enabled(true)
	touch_controls.set_temporarily_hidden(false)
	hud.set_hint_visible(true)


func _on_player_fell() -> void:
	hud.show_respawn_banner()
