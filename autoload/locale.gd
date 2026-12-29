extends Node
## Bilingual localization autoload (Spanish default / English).
## All player-facing strings belong here to keep ES/EN parity clean across stages.

signal locale_changed(new_locale: String)

var current_locale: String = "es"

const TRANSLATIONS: Dictionary = {
	"es": {
		"chapter_title": "Cap. 1: El Jordán",
		"stage_badge": "Etapa 1",
		"objective_stage1": "Habla con el Explorador (E) y cruza cerca del Jordán",
		"controls_hint": "WASD/Flechas: Mover  •  E/Espacio: Hablar  •  L: ES/EN",
		"touch_interact": "E",
		"lang_button": "ES / EN",
		"respawn_banner": "¡Has caído! Regresando al campamento...",
		"npc_name_scout": "Explorador Caleb",
		"npc_prompt": "E",
		"dialogue_continue": "▼ E / Tocar",
		"scout_line_1": "¡Shalom, viajero! Este es nuestro campamento junto al río Jordán. El agua aún corre con fuerza.",
		"scout_line_2": "Primero debemos entrar en Jericó y buscar a Rahab antes de cruzar. Solo tras el cruce en seco recogeremos las 12 piedras.",
		"scout_line_3": "Ten cuidado al este: un patrullero de Jericó vigila el camino. Muévete con WASD/flechas o el pad táctil.",
	},
	"en": {
		"chapter_title": "Ch. 1: The Jordan",
		"stage_badge": "Stage 1",
		"objective_stage1": "Talk to the Scout (E) and explore near the Jordan",
		"controls_hint": "WASD/Arrows: Move  •  E/Space: Talk  •  L: ES/EN",
		"touch_interact": "E",
		"lang_button": "EN / ES",
		"respawn_banner": "You fell! Returning to camp...",
		"npc_name_scout": "Scout Caleb",
		"npc_prompt": "E",
		"dialogue_continue": "▼ E / Tap",
		"scout_line_1": "Shalom, traveler! This is our camp by the Jordan River. The waters still rush strong.",
		"scout_line_2": "First we must infiltrate Jericho and find Rahab before crossing. Only on the dry riverbed will we gather the 12 stones.",
		"scout_line_3": "Stay sharp to the east: a Jericho patrol guard watches the path. Move with WASD/arrows or the touch pad.",
	},
}


func tr_key(key: String) -> String:
	var table: Dictionary = TRANSLATIONS.get(current_locale, TRANSLATIONS["es"])
	if table.has(key):
		return String(table[key])
	var fallback: Dictionary = TRANSLATIONS["es"]
	return String(fallback.get(key, key))


func toggle_locale() -> void:
	set_locale("en" if current_locale == "es" else "es")


func set_locale(code: String) -> void:
	var normalized := "en" if code == "en" else "es"
	if normalized == current_locale:
		return
	current_locale = normalized
	locale_changed.emit(current_locale)
