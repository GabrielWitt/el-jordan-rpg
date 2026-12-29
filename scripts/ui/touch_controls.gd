extends CanvasLayer
class_name TouchControls
## Native Godot 4.8 VirtualJoystick (dynamic mode on the left half) + large
## multitouch action button (bottom-right).
##
## Features:
## - Dynamic VirtualJoystick: appears wherever touched on the left half.
## - Smooth 360-degree analog movement with ~0.2 deadzone and semi-transparent base/tip.
## - Independent touch-index tracking so moving + pressing the action button work together.
## - Safe-area aware layout (Android/iOS/Web viewport-fit=cover insets + orientation changes).
## - Automatically hidden on desktop while keeping keyboard controls fully active.

signal interact_pressed()

const JOYSTICK_SIZE: float = 96.0
const TIP_SIZE: float = 44.0
const JOYSTICK_DEADZONE: float = 0.2
const ACTION_BUTTON_SIZE: float = 82.0
const HUD_TOP_CLEARANCE: float = 52.0

var _is_touch_device: bool = false
var _temp_hidden: bool = false
var _action_touch_index: int = -1

var _action_style_normal: StyleBoxFlat
var _action_style_pressed: StyleBoxFlat

@onready var root: Control = $Root
@onready var joystick: VirtualJoystick = $Root/MoveJoystick
@onready var action_button: PanelContainer = $Root/ActionButton
@onready var action_label: Label = $Root/ActionButton/ActionLabel


func _ready() -> void:
	_is_touch_device = _detect_touch_device()
	_configure_joystick()
	_configure_action_button()
	_apply_safe_area_layout()
	_sync_visibility()

	get_viewport().size_changed.connect(_apply_safe_area_layout)
	GameLocale.locale_changed.connect(_refresh_labels)
	_refresh_labels(GameLocale.current_locale)


func _exit_tree() -> void:
	_action_touch_index = -1


func is_touch_enabled() -> bool:
	return _is_touch_device


func set_temporarily_hidden(hidden: bool) -> void:
	_temp_hidden = hidden
	if hidden:
		_release_action_touch()
		if _is_touch_device:
			for action_name in ["move_left", "move_right", "move_up", "move_down"]:
				if Input.is_action_pressed(action_name):
					Input.action_release(action_name)
	_sync_visibility()


func _input(event: InputEvent) -> void:
	if not visible or not _is_touch_device:
		return
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _action_touch_index == -1 and action_button.get_global_rect().has_point(touch.position):
				_action_touch_index = touch.index
				_set_action_pressed(true)
				interact_pressed.emit()
				get_viewport().set_input_as_handled()
		elif touch.index == _action_touch_index:
			_release_action_touch()
			get_viewport().set_input_as_handled()


func _configure_joystick() -> void:
	joystick.joystick_mode = VirtualJoystick.JOYSTICK_DYNAMIC
	joystick.visibility_mode = VirtualJoystick.VISIBILITY_WHEN_TOUCHED
	joystick.joystick_size = JOYSTICK_SIZE
	joystick.tip_size = TIP_SIZE
	joystick.deadzone_ratio = JOYSTICK_DEADZONE
	joystick.clampzone_ratio = 1.0
	joystick.initial_offset_ratio = Vector2(0.35, 0.72)
	joystick.action_left = &"move_left"
	joystick.action_right = &"move_right"
	joystick.action_up = &"move_up"
	joystick.action_down = &"move_down"
	joystick.mouse_filter = Control.MOUSE_FILTER_PASS
	joystick.focus_mode = Control.FOCUS_NONE

	# Semi-transparent circular base & tip StyleBoxes
	var base_normal := _make_circle_style(
		Color(0.10, 0.09, 0.07, 0.34),
		Color(0.95, 0.85, 0.58, 0.55),
		int(JOYSTICK_SIZE * 0.5),
		2
	)
	var base_pressed := _make_circle_style(
		Color(0.14, 0.12, 0.08, 0.42),
		Color(0.98, 0.88, 0.58, 0.72),
		int(JOYSTICK_SIZE * 0.5),
		2
	)
	var tip_normal := _make_circle_style(
		Color(0.96, 0.88, 0.66, 0.48),
		Color(1.0, 0.96, 0.84, 0.70),
		int(TIP_SIZE * 0.5),
		2
	)
	var tip_pressed := _make_circle_style(
		Color(0.98, 0.84, 0.46, 0.68),
		Color(1.0, 0.97, 0.86, 0.88),
		int(TIP_SIZE * 0.5),
		2
	)

	joystick.add_theme_stylebox_override("normal_joystick", base_normal)
	joystick.add_theme_stylebox_override("pressed_joystick", base_pressed)
	joystick.add_theme_stylebox_override("normal_tip", tip_normal)
	joystick.add_theme_stylebox_override("pressed_tip", tip_pressed)


func _configure_action_button() -> void:
	var radius := int(ACTION_BUTTON_SIZE * 0.5)
	_action_style_normal = _make_circle_style(
		Color(0.70, 0.47, 0.14, 0.56),
		Color(0.98, 0.86, 0.52, 0.82),
		radius,
		3
	)
	_action_style_pressed = _make_circle_style(
		Color(0.92, 0.66, 0.22, 0.78),
		Color(1.0, 0.95, 0.72, 0.96),
		radius,
		3
	)
	action_button.pivot_offset = Vector2(ACTION_BUTTON_SIZE * 0.5, ACTION_BUTTON_SIZE * 0.5)
	action_button.custom_minimum_size = Vector2(ACTION_BUTTON_SIZE, ACTION_BUTTON_SIZE)
	action_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	action_button.add_theme_stylebox_override("panel", _action_style_normal)


func _set_action_pressed(is_pressed: bool) -> void:
	action_button.add_theme_stylebox_override(
		"panel",
		_action_style_pressed if is_pressed else _action_style_normal
	)
	action_button.scale = Vector2(0.92, 0.92) if is_pressed else Vector2.ONE


func _release_action_touch() -> void:
	_action_touch_index = -1
	_set_action_pressed(false)


func _apply_safe_area_layout() -> void:
	var insets := _get_safe_insets_viewport()
	var left_pad := maxf(insets.x, 8.0)
	var top_pad := maxf(insets.y, 6.0)
	var right_pad := maxf(insets.z, 22.0)
	var bottom_pad := maxf(insets.w, 22.0)

	# Left half dynamic joystick zone (clears top-left HUD hearts/title and safe insets)
	joystick.anchor_left = 0.0
	joystick.anchor_top = 0.0
	joystick.anchor_right = 0.5
	joystick.anchor_bottom = 1.0
	joystick.offset_left = left_pad
	joystick.offset_top = top_pad + HUD_TOP_CLEARANCE
	joystick.offset_right = 0.0
	joystick.offset_bottom = -bottom_pad

	# Large circular action button at bottom-right inside safe area
	action_button.anchor_left = 1.0
	action_button.anchor_top = 1.0
	action_button.anchor_right = 1.0
	action_button.anchor_bottom = 1.0
	action_button.offset_left = -right_pad - ACTION_BUTTON_SIZE
	action_button.offset_top = -bottom_pad - ACTION_BUTTON_SIZE
	action_button.offset_right = -right_pad
	action_button.offset_bottom = -bottom_pad


func _get_safe_insets_viewport() -> Vector4:
	# Returns Vector4(left, top, right, bottom) in viewport coordinates.
	var vp_size := get_viewport().get_visible_rect().size
	var win_size := Vector2(DisplayServer.window_get_size())
	var inset := Vector4.ZERO

	if win_size.x > 0.0 and win_size.y > 0.0:
		var safe_rect := DisplayServer.get_display_safe_area()
		if safe_rect.size.x > 0 and safe_rect.size.y > 0:
			var scale_x := vp_size.x / win_size.x
			var scale_y := vp_size.y / win_size.y
			inset.x = maxf(0.0, float(safe_rect.position.x) * scale_x)
			inset.y = maxf(0.0, float(safe_rect.position.y) * scale_y)
			inset.z = maxf(0.0, (win_size.x - float(safe_rect.end.x)) * scale_x)
			inset.w = maxf(0.0, (win_size.y - float(safe_rect.end.y)) * scale_y)

	# On mobile Web (viewport-fit=cover), also query CSS env(safe-area-inset-*) if available.
	if OS.has_feature("web") and _is_touch_device:
		var css_insets := _read_web_safe_insets()
		inset.x = maxf(inset.x, css_insets.x)
		inset.y = maxf(inset.y, css_insets.y)
		inset.z = maxf(inset.z, css_insets.z)
		inset.w = maxf(inset.w, css_insets.w)

	return inset


func _read_web_safe_insets() -> Vector4:
	var js := """
	(function() {
		try {
			var probe = document.createElement('div');
			probe.style.position = 'fixed';
			probe.style.top = '0';
			probe.style.left = '0';
			probe.style.paddingLeft = 'env(safe-area-inset-left, 0px)';
			probe.style.paddingTop = 'env(safe-area-inset-top, 0px)';
			probe.style.paddingRight = 'env(safe-area-inset-right, 0px)';
			probe.style.paddingBottom = 'env(safe-area-inset-bottom, 0px)';
			probe.style.visibility = 'hidden';
			probe.style.pointerEvents = 'none';
			document.body.appendChild(probe);
			var cs = getComputedStyle(probe);
			var res = [
				parseFloat(cs.paddingLeft) || 0,
				parseFloat(cs.paddingTop) || 0,
				parseFloat(cs.paddingRight) || 0,
				parseFloat(cs.paddingBottom) || 0,
				window.innerWidth || 1,
				window.innerHeight || 1
			];
			probe.remove();
			return res.join(',');
		} catch (e) {
			return '0,0,0,0,1,1';
		}
	})();
	"""
	var raw := str(JavaScriptBridge.eval(js, true))
	var parts := raw.split(",")
	if parts.size() != 6:
		return Vector4.ZERO
	var vp_size := get_viewport().get_visible_rect().size
	var iw := maxf(1.0, float(parts[4]))
	var ih := maxf(1.0, float(parts[5]))
	return Vector4(
		float(parts[0]) * (vp_size.x / iw),
		float(parts[1]) * (vp_size.y / ih),
		float(parts[2]) * (vp_size.x / iw),
		float(parts[3]) * (vp_size.y / ih)
	)


func _detect_touch_device() -> bool:
	if OS.has_feature("web"):
		if OS.has_feature("web_android") or OS.has_feature("web_ios"):
			return true
		# Catch iPadOS (reports macOS UA) and coarse-pointer tablets without showing on desktop.
		var is_tablet_js := "Boolean((navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1) || (window.matchMedia && window.matchMedia('(pointer: coarse)').matches))"
		return bool(JavaScriptBridge.eval(is_tablet_js, true))
	return OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")


func _sync_visibility() -> void:
	visible = _is_touch_device and not _temp_hidden


func _refresh_labels(_code: String) -> void:
	action_label.text = GameLocale.tr_key("touch_interact")


func _make_circle_style(bg: Color, border: Color, radius: int, border_w: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_w)
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	return style
