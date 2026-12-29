extends CanvasLayer
class_name TouchControls
## Translucent virtual D-pad and Interact button wired directly to Godot Input actions.
## Works cleanly with both multi-touch screens and desktop mouse clicks in Web builds.

signal interact_pressed()

var _active_actions: Dictionary = {}

@onready var btn_up: Button = $Root/DPad/Up
@onready var btn_down: Button = $Root/DPad/Down
@onready var btn_left: Button = $Root/DPad/Left
@onready var btn_right: Button = $Root/DPad/Right
@onready var btn_interact: Button = $Root/ActionButton


func _ready() -> void:
	_bind_direction(btn_up, "move_up")
	_bind_direction(btn_down, "move_down")
	_bind_direction(btn_left, "move_left")
	_bind_direction(btn_right, "move_right")

	_style_button(btn_up, Color(0.12, 0.10, 0.08, 0.55), Color(0.92, 0.84, 0.64, 0.7))
	_style_button(btn_down, Color(0.12, 0.10, 0.08, 0.55), Color(0.92, 0.84, 0.64, 0.7))
	_style_button(btn_left, Color(0.12, 0.10, 0.08, 0.55), Color(0.92, 0.84, 0.64, 0.7))
	_style_button(btn_right, Color(0.12, 0.10, 0.08, 0.55), Color(0.92, 0.84, 0.64, 0.7))
	_style_button(btn_interact, Color(0.68, 0.45, 0.14, 0.74), Color(0.98, 0.86, 0.52, 0.95), 24)

	btn_interact.button_down.connect(_on_interact_down)
	GameLocale.locale_changed.connect(_refresh_labels)
	_refresh_labels(GameLocale.current_locale)


func _exit_tree() -> void:
	for action_name in _active_actions.keys():
		if Input.is_action_pressed(action_name):
			Input.action_release(action_name)


func _bind_direction(btn: Button, action_name: String) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.button_down.connect(func() -> void:
		_active_actions[action_name] = true
		Input.action_press(action_name)
	)
	btn.button_up.connect(func() -> void:
		_active_actions.erase(action_name)
		Input.action_release(action_name)
	)
	btn.mouse_exited.connect(func() -> void:
		if _active_actions.has(action_name) and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_active_actions.erase(action_name)
			Input.action_release(action_name)
	)


func _on_interact_down() -> void:
	interact_pressed.emit()


func _refresh_labels(_code: String) -> void:
	btn_interact.text = GameLocale.tr_key("touch_interact")


func _style_button(btn: Button, bg: Color, border: Color, radius: int = 7) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = border
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(radius)
	btn.add_theme_stylebox_override("normal", normal)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.lightened(0.22)
	btn.add_theme_stylebox_override("hover", pressed)
	btn.add_theme_stylebox_override("pressed", pressed)
