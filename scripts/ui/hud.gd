extends CanvasLayer
class_name GameHUD
## Clean Zelda-style HUD: hearts, chapter badge, current objective, ES/EN toggle, respawn banner.

var _heart_full: Texture2D
var _heart_half: Texture2D
var _heart_empty: Texture2D
var _respawn_timer: float = 0.0

@onready var hearts_row: HBoxContainer = $Root/TopLeft/HeartsRow
@onready var chapter_label: Label = $Root/TopLeft/ChapterLabel
@onready var objective_label: Label = $Root/TopRight/ObjectiveLabel
@onready var lang_button: Button = $Root/TopRight/LangButton
@onready var respawn_banner: PanelContainer = $Root/RespawnBanner
@onready var respawn_label: Label = $Root/RespawnBanner/RespawnLabel
@onready var hint_label: Label = $Root/BottomHint


func _ready() -> void:
	_heart_full = preload("res://assets/sprites/heart_full.png")
	_heart_half = preload("res://assets/sprites/heart_half.png")
	_heart_empty = preload("res://assets/sprites/heart_empty.png")

	_style_banner(respawn_banner, Color(0.24, 0.08, 0.08, 0.9), Color(0.92, 0.56, 0.42, 0.95))
	_style_lang_button()

	respawn_banner.visible = false
	lang_button.pressed.connect(_on_lang_pressed)
	GameLocale.locale_changed.connect(_refresh_texts)
	_refresh_texts(GameLocale.current_locale)


func _process(delta: float) -> void:
	if _respawn_timer > 0.0:
		_respawn_timer = maxf(0.0, _respawn_timer - delta)
		if _respawn_timer <= 0.0:
			respawn_banner.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_lang"):
		GameLocale.toggle_locale()
		get_viewport().set_input_as_handled()


func update_health(current_hp: int, max_hp: int) -> void:
	for child in hearts_row.get_children():
		child.queue_free()

	var total_hearts := int(ceili(float(max_hp) / 2.0))
	for i in range(total_hearts):
		var heart_hp := current_hp - i * 2
		var icon := TextureRect.new()
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.custom_minimum_size = Vector2(24, 24)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		if heart_hp >= 2:
			icon.texture = _heart_full
		elif heart_hp == 1:
			icon.texture = _heart_half
		else:
			icon.texture = _heart_empty
		hearts_row.add_child(icon)


func show_respawn_banner() -> void:
	respawn_banner.visible = true
	_respawn_timer = 1.65


func set_hint_visible(is_visible: bool) -> void:
	hint_label.visible = is_visible


func _refresh_texts(_locale: String) -> void:
	chapter_label.text = "%s • %s" % [GameLocale.tr_key("chapter_title"), GameLocale.tr_key("stage_badge")]
	objective_label.text = GameLocale.tr_key("objective_stage1")
	lang_button.text = GameLocale.tr_key("lang_button")
	respawn_label.text = GameLocale.tr_key("respawn_banner")
	hint_label.text = GameLocale.tr_key("controls_hint")


func _on_lang_pressed() -> void:
	GameLocale.toggle_locale()


func _style_banner(panel: PanelContainer, bg: Color, border: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)


func _style_lang_button() -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.14, 0.12, 0.10, 0.82)
	normal.border_color = Color(0.88, 0.72, 0.36, 0.92)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 8
	normal.content_margin_right = 8
	normal.content_margin_top = 3
	normal.content_margin_bottom = 3
	lang_button.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.24, 0.19, 0.13, 0.92)
	lang_button.add_theme_stylebox_override("hover", hover)
	lang_button.add_theme_stylebox_override("pressed", hover)
	lang_button.focus_mode = Control.FOCUS_NONE
