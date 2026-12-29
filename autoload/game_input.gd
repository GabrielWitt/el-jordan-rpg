extends Node
## Registers keyboard input actions at startup so project.godot stays minimal and clean.


func _enter_tree() -> void:
	_ensure_action("move_up", [KEY_W, KEY_UP])
	_ensure_action("move_down", [KEY_S, KEY_DOWN])
	_ensure_action("move_left", [KEY_A, KEY_LEFT])
	_ensure_action("move_right", [KEY_D, KEY_RIGHT])
	_ensure_action("interact", [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER])
	_ensure_action("toggle_lang", [KEY_L])


func _ensure_action(action_name: StringName, keycodes: Array[int]) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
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
