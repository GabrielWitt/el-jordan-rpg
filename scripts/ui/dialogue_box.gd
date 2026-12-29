extends CanvasLayer
class_name DialogueBox
## Bilingual Zelda-style dialogue box that updates immediately when locale switches.

signal dialogue_opened()
signal dialogue_closed()

var _active: bool = false
var _speaker_key: String = ""
var _line_keys: Array[String] = []
var _line_index: int = 0
var _just_opened: bool = false

@onready var panel: PanelContainer = $Root/Panel
@onready var speaker_label: Label = $Root/Panel/Margin/VBox/SpeakerLabel
@onready var body_label: Label = $Root/Panel/Margin/VBox/BodyLabel
@onready var continue_label: Label = $Root/Panel/Margin/VBox/ContinueLabel


func _ready() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.07, 0.93)
	style.border_color = Color(0.88, 0.72, 0.36, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)

	panel.visible = false
	panel.gui_input.connect(_on_panel_gui_input)
	GameLocale.locale_changed.connect(_on_locale_changed)


func is_active() -> bool:
	return _active


func open_dialogue(speaker_key: String, line_keys: Array[String]) -> void:
	if line_keys.is_empty():
		return
	_speaker_key = speaker_key
	_line_keys = line_keys
	_line_index = 0
	_active = true
	_just_opened = true
	panel.visible = true
	_render_current_line()
	dialogue_opened.emit()


func advance() -> void:
	if not _active:
		return
	if _just_opened:
		_just_opened = false
		return
	_line_index += 1
	if _line_index >= _line_keys.size():
		close_dialogue()
	else:
		_render_current_line()


func close_dialogue() -> void:
	_active = false
	_just_opened = false
	panel.visible = false
	dialogue_closed.emit()


func _process(_delta: float) -> void:
	if _just_opened:
		_just_opened = false


func _on_locale_changed(_code: String) -> void:
	if _active:
		_render_current_line()


func _render_current_line() -> void:
	speaker_label.text = GameLocale.tr_key(_speaker_key)
	body_label.text = GameLocale.tr_key(_line_keys[_line_index])
	continue_label.text = GameLocale.tr_key("dialogue_continue")


func _on_panel_gui_input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance()
	elif event is InputEventScreenTouch and event.pressed:
		advance()
