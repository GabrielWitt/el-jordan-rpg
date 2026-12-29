extends Node
## Registers keyboard input actions at startup so project.godot stays minimal and clean.
## Movement actions use deadzone 0.0 so VirtualJoystick.deadzone_ratio (0.2) is the single
## source of truth for smooth 360-degree analog input without double-deadzone clipping.


func _enter_tree() -> void:
	_ensure_action("move_up", [KEY_W, KEY_UP], 0.0)
	_ensure_action("move_down", [KEY_S, KEY_DOWN], 0.0)
	_ensure_action("move_left", [KEY_A, KEY_LEFT], 0.0)
	_ensure_action("move_right", [KEY_D, KEY_RIGHT], 0.0)
	_ensure_action("interact", [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER], 0.5)
	_ensure_action("toggle_lang", [KEY_L], 0.5)


func _ensure_action(action_name: StringName, keycodes: Array[int], deadzone: float) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, deadzone)
	else:
		InputMap.action_set_deadzone(action_name, deadzone)
	for code in keycodes:
		if not _has_key_event(action_name, code):
			var ev := InputEventKey.new()
			ev.physical_keycode = code as Key
			ev.keycode = code as Key
			InputMap.action_add_event(action_name, ev)


func _has_key_event(action_name: StringName, code: int) -> bool:
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey:
			var ke := existing as InputEventKey
			if ke.physical_keycode == code or ke.keycode == code:
				return true
	return false
