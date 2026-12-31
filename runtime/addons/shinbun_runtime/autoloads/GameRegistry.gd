extends Node
## Central database & unrestricted state registry for PS1 RPG Maker projects.
## Loads SystemDatabaseResource (.tres) and exposes PSX engine settings as editable
## Godot Inspector properties without hardcoded party caps, switch limits, or ceilings.

signal switch_changed(switch_id: int, value: bool)
signal treasure_switch_changed(switch_id: int, value: bool)
signal flag_changed(flag_key: String, value: bool)
signal party_changed(party: Array[Dictionary])
signal inventory_changed(item_id: int, count: int)
signal currency_changed(amount: int)
signal system_flag_changed(flag_idx: int, enabled: bool)
signal system_loaded()
signal game_saved(slot: int)
signal game_loaded(slot: int)
signal save_slot_deleted(slot: int)
signal snapshot_capture_finished()
signal debug_state_changed()

const SNAPSHOT_SIZE := Vector2i(312, 204)

const DEFAULT_EXP_TABLE: Array[int] = [
	0, 0, 10, 25, 47, 80, 129, 202, 311, 474, 718, 1084, 1633,
	2456, 3690, 5541, 8317, 12481, 18727, 28096, 42149, 63228, 94846,
]
const EQUIP_SLOT_NAMES: Array[String] = ["head", "body", "rhand", "lhand", "acc1", "acc2"]
const EQUIP_SLOT_SYS_FLAGS: Dictionary = {
	"head": 2,
	"body": 3,
	"rhand": 4,
	"lhand": 5,
	"acc1": 6,
	"acc2": 7,
}
const SYS_FLAG_MAGIC := 0
const SYS_FLAG_LEVEL := 1
const SYS_FLAG_HEAD := 2
const SYS_FLAG_BODY := 3
const SYS_FLAG_RHAND := 4
const SYS_FLAG_LHAND := 5
const SYS_FLAG_ACC1 := 6
const SYS_FLAG_ACC2 := 7
const SYS_FLAG_SKILL := 8
const SYS_FLAG_GOLD := 9
const SYS_FLAG_MONSTER := 10
const GAME_SYSTEM_FLAG_NAMES: Array[String] = [
	"Magic", "Level", "Head", "Body", "R Hand", "L Hand",
	"Access1", "Access2", "Skill", "Gold", "Monster",
]
const ITEM_BREAK_RATE_TABLE: Array[int] = [0, 1, 5, 10, 30, 50, 80, 100]
const EXTRA_LARGE_MONSTER_WIDTH_PX: int = 240
const STATUS_POISON := 0x01
const STATUS_PARALYZE := 0x02
const STATUS_PETRIFY := 0x04
const STATUS_SILENCE := 0x08
const STATUS_SLEEP := 0x10
const STATUS_CONFUSE := 0x20
const STATUS_ALL := 0x3F
const PLAN_NORMAL_ATTACK := 0
const PLAN_USE_MAGIC := 1
const PLAN_USE_SATK := 2
const PLAN_USE_ITEM := 3
const PLAN_CURE_MAGIC := 4
const PLAN_CURE_SATK := 5
const PLAN_CURE_ITEM := 6
const PLAN_AID_MAGIC := 7
const PLAN_AID_SATK := 8
const PLAN_AID_ITEM := 9
const PLAN_ALL_ENABLED_MASK := 0x3FF
const ABILITY_NONE := 0
const ABILITY_FIRST_ATTACK := 1
const ABILITY_TREASURE_FIND_UP := 2
const ABILITY_HALF_MP_COST := 3
const ABILITY_DOUBLE_MAGIC_DAMAGE := 4
const ABILITY_CRITICAL_HIT_UP := 5
const ABILITY_BATTLE_HEAL := 6
const ABILITY_COUNTER_ATTACK := 7
const ABILITY_ATTACK_PLUS_1 := 8
const ABILITY_REFLECT_ATTACK := 9
const ABILITY_HP_DRAIN := 10
const ABILITY_EXP_UP := 11
const ABILITY_NO_CLASS := 12
const ABILITY_RANDOM := 13
const ABILITY_AI := 14
const ABILITY_RESIST_MAGIC := 15
const RANDOM_ABILITY_POOL: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 15]
const ACTION_MENU: StringName = &"shinbun_menu"
const ACTION_DROP: StringName = &"shinbun_drop"
const ACTION_L1: StringName = &"shinbun_l1"
const ACTION_R1: StringName = &"shinbun_r1"
const ACTION_DEBUG_MENU: StringName = &"shinbun_debug_menu"
const ACTION_DEBUG_NOCLIP: StringName = &"shinbun_debug_noclip"
const ACTION_DEBUG_HUD: StringName = &"shinbun_debug_hud"
const ACTION_DEBUG_INSPECT: StringName = &"shinbun_debug_inspect"
const SAVE_THUMB_SIZE := Vector2i(104, 68)


func get_medicine_cure_mask(sub_type: int) -> int:
	match sub_type:
		2: return STATUS_POISON
		3: return STATUS_SILENCE
		4: return STATUS_CONFUSE
		5: return STATUS_SLEEP
		6: return STATUS_PARALYZE
		7: return STATUS_PETRIFY
		9: return STATUS_ALL
	return 0


func get_magic_cure_mask(effect_id: int) -> int:
	match effect_id:
		3: return STATUS_POISON
		4: return STATUS_SILENCE
		5: return STATUS_CONFUSE
		6: return STATUS_SLEEP
		7: return STATUS_PARALYZE
		8: return STATUS_PETRIFY
		11: return STATUS_ALL
	return 0


func get_medicine_status_label(sub_type: int) -> String:
	match sub_type:
		2: return "Cure Poison"
		3: return "Cure Silence"
		4: return "Cure Confuse"
		5: return "Cure Sleep"
		6: return "Cure Paralyze"
		7: return "Cure Petrify"
		8: return "Revive"
		9: return "Cure All Status"
	return "Cure Status"


func get_magic_status_label(effect_id: int) -> String:
	match effect_id:
		3: return "Cure Poison"
		4: return "Cure Silence"
		5: return "Cure Confuse"
		6: return "Cure Sleep"
		7: return "Cure Paralyze"
		8: return "Cure Petrify"
		9: return "Cure Curse"
		10: return "Revive"
		11: return "Cure All"
		15: return "Poison"
		16: return "Silence"
		17: return "Confuse"
		18: return "Sleep"
		19: return "Paralyze"
		20: return "Petrify"
		21: return "Instant KO"
	return "Status"


func get_magic_stat_buff_label(effect_id: int) -> String:
	match effect_id:
		9: return "Cure Curse"
		12: return "%s Down" % get_term("str", "STR")
		13: return "%s Down" % get_term("def", "DEF")
		14: return "%s Down" % get_term("agi", "AGI")
		22: return "%s Up" % get_term("str", "STR")
		23: return "%s Up" % get_term("def", "DEF")
		24: return "%s Up" % get_term("agi", "AGI")
		26: return "Reflect %s" % get_term("magic", "Magic")
		27: return "Resist %s 100%%" % get_term("magic", "Magic")
		28: return "Resist %s 50%%" % get_term("magic", "Magic")
		29: return "Resist %s 50%%" % get_term("s_atk", "S ATK")
		34: return "Encounter Down"
	return get_magic_status_label(effect_id)


func format_status_flags(flags: int) -> String:
	if (flags & STATUS_PETRIFY) != 0: return "PET"
	if (flags & STATUS_PARALYZE) != 0: return "PAR"
	if (flags & STATUS_POISON) != 0: return "POS"
	if (flags & STATUS_SLEEP) != 0: return "SLP"
	if (flags & STATUS_CONFUSE) != 0: return "CON"
	if (flags & STATUS_SILENCE) != 0: return "SIL"
	return "OK"

@export_group("Unrestricted Engine Settings")
@export var enforce_ps1_party_cap: bool = false
@export var max_party_members: int = 999
@export var max_inventory_stack: int = 9999
@export var max_stat_cap: int = 9999
@export var respect_game_system_flags: bool = true
@export var enforce_ps1_snapshot_cap: bool = false
@export var max_snapshots: int = 20
@export var default_currency_name: String = "Gold"
@export var save_slot_count: int = 3
@export var event_take_item_removes_equipped: bool = true

@export_group("Playtest Debug Mode")
@export var force_playtest_debug_mode: bool = false

@export_group("Database Registries")
@export var game_title: String = ""
@export var engine_source: String = ""
@export var terminology: Dictionary = {}
@export var title_edit: Dictionary = {}
@export var gameplay_edit: Dictionary = {}
@export var engine_formulas: Dictionary = {}
@export var audio_config: Dictionary = {}
@export var startup: Dictionary = {}
@export var credits: Dictionary = {}
@export var config: Dictionary = {}
@export var map_objects: Dictionary = {}
@export var custom_characters: Dictionary = {}
@export var global_l2_coords: Array = []
@export var heroes_by_id: Dictionary = {}
@export var classes_by_id: Dictionary = {}
@export var items_by_id: Dictionary = {}
@export var magics_by_id: Dictionary = {}
@export var monsters_by_id: Dictionary = {}
@export var field_maps_by_id: Dictionary = {}
@export var map_directory: Dictionary = {}
@export var encounter_zones_by_sys: Dictionary = {}

var system_db: Resource = null
var flag_registry: Resource = null
var hero_resources_by_id: Dictionary = {}
var class_resources_by_id: Dictionary = {}
var item_resources_by_id: Dictionary = {}
var magic_resources_by_id: Dictionary = {}
var monster_resources_by_id: Dictionary = {}
var switches: Dictionary = {}
var treasure_switches: Dictionary = {}
var custom_flags: Dictionary = {}
var variables: Dictionary = {}
var party: Array[Dictionary] = []
var hero_roster: Dictionary = {}
var inventory: Dictionary = {}
var currency: int = 0
var current_map_id: int = 1
var last_battle_won: bool = true
var disabled_events: Dictionary = {}
var game_system_flags: Array[bool] = [true, true, true, true, true, true, true, true, true, true, true]
var prohibit_escape: bool = false
var snapshots: Array[Dictionary] = []
var _snapshot_images: Array[Image] = []
var _capturing_snapshot: bool = false
var active_field_id: int = 0
var active_field_town_idx: int = 0
var step_count: int = 0
var steps_since_battle: int = 0
var encounters_enabled: bool = true
var active_save_slot: int = 0
var _tex_cache: Dictionary = {}

# Playtest Debug Mode session state (not persisted in saves except debug_tainted).
var debug_tainted: bool = false
var debug_encounters_override: int = -1 # -1 = game default, 0 = session OFF, 1 = session ON
var debug_noclip_toggle: bool = false
var debug_hud_visible: bool = false
var debug_walk_speed_mult: float = 1.0
var debug_battle_god_mode: bool = false
var debug_battle_instant_win: bool = false
var _debug_mode_override: Variant = null
var _exported_build_override: Variant = null
var _debug_noclip_hold_override: bool = false
var _map_entries_cache: Dictionary = {}
var _map_switches_cache: Dictionary = {}
var _game_ids_const_cache: Dictionary = {}
var _game_ids_cache_loaded: bool = false


func _ready() -> void:
	ensure_default_input_actions()
	load_flag_registry()


func _exit_tree() -> void:
	_tex_cache.clear()


func ensure_default_input_actions() -> void:
	if not InputMap.has_action(ACTION_MENU):
		InputMap.add_action(ACTION_MENU)
		var k_menu := InputEventKey.new()
		k_menu.keycode = KEY_M
		InputMap.action_add_event(ACTION_MENU, k_menu)
		var j_start := InputEventJoypadButton.new()
		j_start.button_index = JOY_BUTTON_START
		InputMap.action_add_event(ACTION_MENU, j_start)
		var j_y := InputEventJoypadButton.new()
		j_y.button_index = JOY_BUTTON_Y
		InputMap.action_add_event(ACTION_MENU, j_y)
	if not InputMap.has_action(ACTION_DROP):
		InputMap.add_action(ACTION_DROP)
		var k_x := InputEventKey.new()
		k_x.keycode = KEY_X
		InputMap.action_add_event(ACTION_DROP, k_x)
		var k_del := InputEventKey.new()
		k_del.keycode = KEY_DELETE
		InputMap.action_add_event(ACTION_DROP, k_del)
		var j_x := InputEventJoypadButton.new()
		j_x.button_index = JOY_BUTTON_X
		InputMap.action_add_event(ACTION_DROP, j_x)
	_ensure_action_bindings(ACTION_L1, [KEY_Q, KEY_PAGEUP, KEY_BRACKETLEFT], [JOY_BUTTON_LEFT_SHOULDER])
	_ensure_action_bindings(ACTION_R1, [KEY_E, KEY_PAGEDOWN, KEY_BRACKETRIGHT], [JOY_BUTTON_RIGHT_SHOULDER])
	_ensure_action_bindings(ACTION_DEBUG_MENU, [KEY_F9], [])
	_ensure_action_bindings(ACTION_DEBUG_NOCLIP, [KEY_CTRL], [JOY_BUTTON_RIGHT_SHOULDER])
	_ensure_action_bindings(ACTION_DEBUG_HUD, [KEY_F10], [])
	_ensure_action_bindings(ACTION_DEBUG_INSPECT, [KEY_F8], [])


func _ensure_action_bindings(action: StringName, keycodes: Array[Key], joy_buttons: Array[JoyButton]) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for kc in keycodes:
		var kev := InputEventKey.new()
		kev.keycode = kc
		InputMap.action_add_event(action, kev)
	for jb in joy_buttons:
		var jev := InputEventJoypadButton.new()
		jev.button_index = jb
		InputMap.action_add_event(action, jev)


func _is_shoulder_pressed(event: InputEvent, action: StringName, keycodes: Array[Key], joy_btn: JoyButton) -> bool:
	if event == null:
		return false
	if InputMap.has_action(action):
		return event.is_action_pressed(action)
	if event is InputEventKey:
		var ek := event as InputEventKey
		return ek.pressed and not ek.echo and (ek.keycode in keycodes)
	if event is InputEventJoypadButton:
		var jb := event as InputEventJoypadButton
		return jb.pressed and jb.button_index == joy_btn
	return false


func is_l1_action_pressed(event: InputEvent) -> bool:
	return _is_shoulder_pressed(event, ACTION_L1, [KEY_Q, KEY_PAGEUP, KEY_BRACKETLEFT], JOY_BUTTON_LEFT_SHOULDER)


func is_r1_action_pressed(event: InputEvent) -> bool:
	return _is_shoulder_pressed(event, ACTION_R1, [KEY_E, KEY_PAGEDOWN, KEY_BRACKETRIGHT], JOY_BUTTON_RIGHT_SHOULDER)


func is_menu_action_pressed(event: InputEvent) -> bool:
	if event == null:
		return false
	if InputMap.has_action(ACTION_MENU):
		return event.is_action_pressed(ACTION_MENU)
	if event is InputEventKey:
		var ek := event as InputEventKey
		return ek.pressed and not ek.echo and ek.keycode == KEY_M
	return false


func is_drop_action_pressed(event: InputEvent) -> bool:
	if event == null:
		return false
	if InputMap.has_action(ACTION_DROP):
		return event.is_action_pressed(ACTION_DROP)
	if event is InputEventKey:
		var ek := event as InputEventKey
		return ek.pressed and not ek.echo and (ek.keycode == KEY_X or ek.keycode == KEY_DELETE)
	return false


func load_system_database(res_path: String = "res://resources/system_database.tres") -> bool:
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded != null:
			system_db = loaded
			game_title = String(loaded.get("game_title"))
			engine_source = String(loaded.get("engine_source"))
			terminology = _dict_or_empty(loaded.get("terminology"))
			title_edit = _dict_or_empty(loaded.get("title_edit"))
			gameplay_edit = _dict_or_empty(loaded.get("gameplay_edit"))
			engine_formulas = _dict_or_empty(loaded.get("engine_formulas"))
			audio_config = _dict_or_empty(loaded.get("audio_config"))
			startup = _dict_or_empty(loaded.get("startup"))
			credits = _dict_or_empty(loaded.get("credits"))
			config = _dict_or_empty(loaded.get("config"))
			map_objects = _dict_or_empty(loaded.get("map_objects"))
			custom_characters = _dict_or_empty(loaded.get("custom_characters"))
			global_l2_coords = _array_or_empty(loaded.get("global_l2_coords"))
			_index_records(heroes_by_id, _array_or_empty(loaded.get("heroes")), hero_resources_by_id)
			_index_records(classes_by_id, _array_or_empty(loaded.get("classes")), class_resources_by_id)
			_index_records(items_by_id, _array_or_empty(loaded.get("items")), item_resources_by_id)
			_index_records(magics_by_id, _array_or_empty(loaded.get("magics")), magic_resources_by_id)
			_index_records(monsters_by_id, _array_or_empty(loaded.get("monsters")), monster_resources_by_id)
			_index_field_maps(_array_or_empty(loaded.get("field_maps")))
			_index_encounter_zones(_array_or_empty(loaded.get("encounter_zones")))
			_index_map_directory(_array_or_empty(loaded.get("map_directory")))
			_map_entries_cache.clear()
			_map_switches_cache.clear()
			load_flag_registry()
			system_loaded.emit()
			return true
	return load_system_json()


func load_system_json(res_path: String = "res://data/system.json") -> bool:
	if not FileAccess.file_exists(res_path):
		return false
	var file := FileAccess.open(res_path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = parsed
	game_title = String(data.get("game_title", ""))
	engine_source = String(data.get("engine", ""))
	terminology = data.get("terminology", {})
	title_edit = data.get("title_edit", {})
	gameplay_edit = data.get("gameplay_edit", {})
	audio_config = _dict_or_empty(data.get("audio_config", {}))
	startup = data.get("startup", {})
	credits = data.get("credits", {})
	config = data.get("config", {})
	map_objects = data.get("map_objects", {})
	custom_characters = _dict_or_empty(data.get("custom_characters", {}))
	global_l2_coords = data.get("global_l2_coords", [])
	_index_records(heroes_by_id, data.get("heroes", []), hero_resources_by_id)
	_index_records(classes_by_id, data.get("classes", []), class_resources_by_id)
	_index_records(items_by_id, data.get("items", []), item_resources_by_id)
	_index_records(magics_by_id, data.get("magics", []), magic_resources_by_id)
	_index_records(monsters_by_id, data.get("monsters", []), monster_resources_by_id)
	_index_field_maps(data.get("field_maps", []))
	_index_encounter_zones(data.get("encounter_zones", []))
	_index_map_directory(data.get("map_directory", []))
	_map_entries_cache.clear()
	_map_switches_cache.clear()
	load_flag_registry()
	system_loaded.emit()
	return true


func load_texture(res_path: String) -> Texture2D:
	if res_path.is_empty():
		return null
	if _tex_cache.has(res_path):
		return _tex_cache[res_path]
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded is Texture2D:
			tex = loaded as Texture2D
	elif FileAccess.file_exists(res_path):
		var bytes := FileAccess.get_file_as_bytes(res_path)
		if not bytes.is_empty():
			var img := Image.new()
			if img.load_png_from_buffer(bytes) == OK:
				tex = ImageTexture.create_from_image(img)
	_tex_cache[res_path] = tex
	return tex


func _dict_or_empty(val: Variant) -> Dictionary:
	return val if typeof(val) == TYPE_DICTIONARY else {}


func _array_or_empty(val: Variant) -> Array:
	return val if typeof(val) == TYPE_ARRAY else []


func _index_records(target: Dictionary, records: Array, res_target: Dictionary = {}) -> void:
	target.clear()
	res_target.clear()
	for rec in records:
		if rec is Resource:
			var res := rec as Resource
			var d: Dictionary = {}
			if res.has_method("to_dict"):
				var raw_d: Variant = res.call("to_dict")
				if typeof(raw_d) == TYPE_DICTIONARY:
					d = raw_d as Dictionary
			if d.has("id"):
				var rid := int(d["id"])
				target[rid] = d
				res_target[rid] = res
		elif typeof(rec) == TYPE_DICTIONARY and rec.has("id"):
			target[int(rec["id"])] = rec


func get_hero_resource(hero_id: int) -> Resource:
	return hero_resources_by_id.get(hero_id, null) as Resource


func get_class_resource(class_id: int) -> Resource:
	return class_resources_by_id.get(class_id, null) as Resource


func get_item_resource(item_id: int) -> Resource:
	return item_resources_by_id.get(item_id, null) as Resource


func get_magic_resource(magic_id: int) -> Resource:
	return magic_resources_by_id.get(magic_id, null) as Resource


func get_monster_resource(monster_id: int) -> Resource:
	return monster_resources_by_id.get(monster_id, null) as Resource


func _index_encounter_zones(zones: Array) -> void:
	encounter_zones_by_sys.clear()
	for z in zones:
		if typeof(z) == TYPE_DICTIONARY and z.has("sys_index"):
			encounter_zones_by_sys[int(z["sys_index"])] = z


func _index_field_maps(fmaps: Array) -> void:
	field_maps_by_id.clear()
	for fm in fmaps:
		if typeof(fm) == TYPE_DICTIONARY and fm.has("field_id"):
			field_maps_by_id[int(fm["field_id"])] = fm


func _index_map_directory(entries: Array) -> void:
	map_directory.clear()
	for entry in entries:
		if typeof(entry) == TYPE_DICTIONARY and entry.has("map_id"):
			map_directory[int(entry["map_id"])] = entry


func get_map_info(map_id: int) -> Dictionary:
	return map_directory.get(map_id, {})


func get_map_scene_path(map_id: int) -> String:
	var info: Dictionary = get_map_info(map_id)
	var explicit := String(info.get("scene_path", ""))
	if explicit != "" and ResourceLoader.exists(explicit):
		return explicit
	var raw_name := String(info.get("name", ""))
	var slug := _safe_slug(raw_name, "Map_%02d" % map_id)
	return "res://scenes/maps/Map_%02d_%s.tscn" % [map_id, slug]


func _safe_slug(raw_name: String, fallback: String) -> String:
	var out := ""
	var prev_us := false
	for i in range(raw_name.length()):
		var ch := raw_name[i]
		var code := raw_name.unicode_at(i)
		var is_alnum := (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122)
		if is_alnum:
			out += ch
			prev_us = false
		elif not prev_us and not out.is_empty():
			out += "_"
			prev_us = true
	out = out.strip_edges()
	while out.ends_with("_"):
		out = out.substr(0, out.length() - 1)
	return out if not out.is_empty() else fallback


func get_term(key: String, fallback: String = "") -> String:
	var value := String(terminology.get(key, "")).strip_edges()
	if not value.is_empty():
		return value
	if key == "currency" and fallback.is_empty():
		return default_currency_name
	return fallback


func get_switch(switch_id: int) -> bool:
	return bool(switches.get(switch_id, false))


func set_switch(switch_id: int, value: bool) -> void:
	if switches.has(switch_id) and bool(switches[switch_id]) == value:
		return
	switches[switch_id] = value
	switch_changed.emit(switch_id, value)
	_emit_registered_flag_changed(switch_id, false, value)


func get_treasure_switch(switch_id: int) -> bool:
	return bool(treasure_switches.get(switch_id, false))


func set_treasure_switch(switch_id: int, value: bool) -> void:
	if treasure_switches.has(switch_id) and bool(treasure_switches[switch_id]) == value:
		return
	treasure_switches[switch_id] = value
	treasure_switch_changed.emit(switch_id, value)
	_emit_registered_flag_changed(switch_id, true, value)


func set_switch_range(start_id: int, end_id: int, value: bool) -> void:
	for sid in range(start_id, end_id + 1):
		if switches.has(sid) and bool(switches[sid]) == value:
			continue
		switches[sid] = value
		switch_changed.emit(sid, value)
		_emit_registered_flag_changed(sid, false, value)


func load_flag_registry(res_path: String = "res://resources/flag_registry.tres") -> bool:
	if not ResourceLoader.exists(res_path):
		return false
	var loaded := ResourceLoader.load(res_path)
	if loaded == null:
		return false
	flag_registry = loaded
	if flag_registry.has_method("invalidate_cache"):
		flag_registry.call("invalidate_cache")
	return true


func get_flag_definition(flag_id: int, is_treasure: bool = false) -> Resource:
	if flag_registry == null or not flag_registry.has_method("get_by_id"):
		return null
	return flag_registry.call("get_by_id", flag_id, is_treasure) as Resource


func get_flag_definition_by_key(key: String) -> Resource:
	if flag_registry == null or not flag_registry.has_method("get_by_key"):
		return null
	return flag_registry.call("get_by_key", key) as Resource


func _emit_registered_flag_changed(flag_id: int, is_treasure: bool, value: bool) -> void:
	if flag_registry == null or not flag_registry.has_method("get_key_for_id"):
		return
	var fkey := String(flag_registry.call("get_key_for_id", flag_id, is_treasure))
	if not fkey.is_empty():
		flag_changed.emit(fkey, value)


func get_flag(key: String) -> bool:
	var def := get_flag_definition_by_key(key)
	if def != null:
		var fid := int(def.get("id"))
		if fid >= 0:
			if String(def.get("flag_namespace")) == "treasure":
				return get_treasure_switch(fid)
			return get_switch(fid)
	return bool(custom_flags.get(key, false))


func set_flag(key: String, value: bool) -> void:
	var def := get_flag_definition_by_key(key)
	if def != null:
		var fid := int(def.get("id"))
		if fid >= 0:
			if String(def.get("flag_namespace")) == "treasure":
				set_treasure_switch(fid, value)
			else:
				set_switch(fid, value)
			return
	if custom_flags.has(key) and bool(custom_flags[key]) == value:
		return
	custom_flags[key] = value
	flag_changed.emit(key, value)


func _ensure_game_ids_cache(force_reload: bool = false) -> void:
	if _game_ids_cache_loaded and not force_reload:
		return
	_game_ids_cache_loaded = true
	_game_ids_const_cache.clear()
	var ids_path := "res://scripts/game_ids.gd"
	if ResourceLoader.exists(ids_path):
		var loaded := ResourceLoader.load(ids_path) as Script
		if loaded != null:
			var cmap: Dictionary = loaded.get_script_constant_map()
			for group_key in cmap.keys():
				var sub: Variant = cmap[group_key]
				if sub is Script:
					var sub_map: Dictionary = (sub as Script).get_script_constant_map()
					var bucket: Dictionary = {}
					for cname in sub_map.keys():
						var cval: Variant = sub_map[cname]
						if typeof(cval) == TYPE_INT:
							bucket[String(cname)] = int(cval)
					_game_ids_const_cache[String(group_key)] = bucket
	if _game_ids_const_cache.is_empty() and FileAccess.file_exists(ids_path):
		var sf := FileAccess.open(ids_path, FileAccess.READ)
		if sf != null:
			var txt := sf.get_as_text()
			sf.close()
			var cur_group := ""
			var rx_cls := RegEx.new()
			rx_cls.compile("^class\\s+([A-Za-z0-9_]+)\\s*:")
			var rx_const := RegEx.new()
			rx_const.compile("^const\\s+([A-Za-z0-9_]+)(?:\\s*:\\s*int)?\\s*=\\s*(-?\\d+)")
			for raw_line in txt.split("\n"):
				var sline := raw_line.strip_edges()
				var mc := rx_cls.search(sline)
				if mc != null:
					cur_group = mc.get_string(1)
					if not _game_ids_const_cache.has(cur_group):
						_game_ids_const_cache[cur_group] = {}
					continue
				if not cur_group.is_empty():
					var mk := rx_const.search(sline)
					if mk != null:
						(_game_ids_const_cache[cur_group] as Dictionary)[mk.get_string(1)] = int(mk.get_string(2))


func resolve_id_expr(expr: String, fallback: int = -1) -> int:
	var s := expr.strip_edges()
	if s.is_valid_int():
		return int(s)
	if s.begins_with("GameIds."):
		var parts := s.split(".")
		if parts.size() == 3:
			_ensure_game_ids_cache()
			var bucket: Variant = _game_ids_const_cache.get(parts[1], null)
			if typeof(bucket) == TYPE_DICTIONARY and (bucket as Dictionary).has(parts[2]):
				return int((bucket as Dictionary)[parts[2]])
	return fallback


func get_item_count(item_id: int) -> int:
	return int(inventory.get(item_id, 0))


func has_item_including_equipped(item_id: int) -> bool:
	if item_id <= 0:
		return false
	if get_item_count(item_id) > 0:
		return true
	for member in party:
		var eq: Variant = member.get("equip", {})
		if typeof(eq) == TYPE_DICTIONARY:
			for slot in (eq as Dictionary).keys():
				if int(eq[slot]) == item_id:
					return true
	return false


func add_item(item_id: int, delta: int = 1, include_equipped: bool = false) -> void:
	if delta < 0 and include_equipped:
		remove_item(item_id, -delta, true)
		return
	var next_count := clampi(get_item_count(item_id) + delta, 0, max_inventory_stack)
	if next_count == 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = next_count
	inventory_changed.emit(item_id, next_count)


func remove_item(item_id: int, count: int = 1, include_equipped: bool = false) -> int:
	if item_id <= 0 or count <= 0:
		return 0
	var bag_count := get_item_count(item_id)
	var from_bag := mini(count, bag_count)
	if from_bag > 0:
		var next_count := clampi(bag_count - from_bag, 0, max_inventory_stack)
		if next_count == 0:
			inventory.erase(item_id)
		else:
			inventory[item_id] = next_count
		inventory_changed.emit(item_id, next_count)
	var remaining := count - from_bag
	var removed := from_bag
	var equip_changed := false
	if include_equipped and remaining > 0:
		for member in party:
			if remaining <= 0:
				break
			var eq_var: Variant = member.get("equip", {})
			if typeof(eq_var) != TYPE_DICTIONARY:
				continue
			var eq := eq_var as Dictionary
			for slot in EQUIP_SLOT_NAMES:
				if int(eq.get(slot, 0)) == item_id:
					eq[slot] = 0
					member["equip"] = eq
					equip_changed = true
					removed += 1
					remaining -= 1
					if remaining <= 0:
						break
	if equip_changed:
		party_changed.emit(party)
		if from_bag == 0:
			inventory_changed.emit(item_id, get_item_count(item_id))
	return removed


func take_item(item_id: int, count: int = 1, include_equipped: Variant = null) -> int:
	var allow_eq: bool = event_take_item_removes_equipped if include_equipped == null else bool(include_equipped)
	return remove_item(item_id, count, allow_eq)


func get_positive_inventory_ids() -> Array[int]:
	var res: Array[int] = []
	for k in inventory.keys():
		var iid := int(k)
		if int(inventory[k]) > 0:
			res.append(iid)
	res.sort()
	return res


func get_inventory_and_equipped_ids() -> Array[int]:
	var seen: Dictionary = {}
	for iid in get_positive_inventory_ids():
		seen[iid] = true
	for iid in get_equipped_item_ids():
		seen[iid] = true
	var res: Array[int] = []
	for k in seen.keys():
		res.append(int(k))
	res.sort()
	return res


func get_item_break_rate_pct(item: Dictionary) -> int:
	if item.is_empty():
		return 0
	if item.has("break_rate_idx"):
		var idx := clampi(int(item["break_rate_idx"]), 0, ITEM_BREAK_RATE_TABLE.size() - 1)
		return ITEM_BREAK_RATE_TABLE[idx]
	return clampi(int(item.get("break_rate_pct", 0)), 0, 100)


func roll_item_break(item_id: int, equipped_hero_idx: int = -1, equipped_slot: String = "") -> Dictionary:
	var item: Dictionary = items_by_id.get(item_id, {})
	var brk := get_item_break_rate_pct(item)
	if brk <= 0:
		return {"consumed": false, "broke": false, "was_once": false, "removed_from_equip": false, "break_rate_pct": 0}
	var hit := (brk >= 100) or ((randi() % 100) < brk)
	var removed := false
	var removed_from_equip := false
	if hit:
		if equipped_hero_idx >= 0 and equipped_hero_idx < party.size() and not equipped_slot.is_empty():
			var eq_var: Variant = party[equipped_hero_idx].get("equip", {})
			if typeof(eq_var) == TYPE_DICTIONARY and int((eq_var as Dictionary).get(equipped_slot, 0)) == item_id:
				(eq_var as Dictionary)[equipped_slot] = 0
				party_changed.emit(party)
				inventory_changed.emit(item_id, get_item_count(item_id))
				removed = true
				removed_from_equip = true
		if not removed and get_item_count(item_id) > 0:
			add_item(item_id, -1)
			removed = true
		if not removed:
			var order: Array[int] = []
			if equipped_hero_idx >= 0 and equipped_hero_idx < party.size():
				order.append(equipped_hero_idx)
			for hi in range(party.size()):
				if hi != equipped_hero_idx:
					order.append(hi)
			for hi in order:
				var eq_var2: Variant = party[hi].get("equip", {})
				if typeof(eq_var2) == TYPE_DICTIONARY:
					var eq2 := eq_var2 as Dictionary
					for slot in EQUIP_SLOT_NAMES:
						if int(eq2.get(slot, 0)) == item_id:
							eq2[slot] = 0
							party_changed.emit(party)
							inventory_changed.emit(item_id, get_item_count(item_id))
							removed = true
							removed_from_equip = true
							break
				if removed:
					break
	return {
		"consumed": removed,
		"broke": removed and brk < 100,
		"was_once": removed and brk >= 100,
		"removed_from_equip": removed_from_equip,
		"break_rate_pct": brk,
	}


func change_currency(delta: int) -> void:
	currency = maxi(0, currency + delta)
	currency_changed.emit(currency)


func create_hero(hero_id: int) -> Dictionary:
	var h: Dictionary = heroes_by_id.get(hero_id, {})
	if h.is_empty() and not heroes_by_id.is_empty():
		var keys := heroes_by_id.keys()
		keys.sort()
		h = heroes_by_id[keys[0]]
	if not h.is_empty():
		var bs: Dictionary = h.get("base_stats", {})
		var slots: Dictionary = h.get("initial_equip_slots", {})
		var init_eq: Array = h.get("initial_equip_ids", [])
		var eq := {
			"head": int(slots.get("head", init_eq[0] if init_eq.size() > 0 else 0)),
			"body": int(slots.get("body", init_eq[1] if init_eq.size() > 1 else 0)),
			"rhand": int(slots.get("rhand", init_eq[2] if init_eq.size() > 2 else 0)),
			"lhand": int(slots.get("lhand", init_eq[3] if init_eq.size() > 3 else 0)),
			"acc1": int(slots.get("acc1", init_eq[4] if init_eq.size() > 4 else 0)),
			"acc2": int(slots.get("acc2", init_eq[5] if init_eq.size() > 5 else 0)),
		}
		var mgs: Array = []
		for mid in h.get("initial_magic_ids", []):
			mgs.append(int(mid))
		var init_cid := int(h.get("class_id", 1))
		var init_lv := int(h.get("initial_level", 1))
		var skill_lvs: Dictionary = {}
		if init_cid > 0:
			skill_lvs[str(init_cid)] = init_lv
		var init_exp := get_exp_for_level(init_lv)
		var hp_val := int(bs.get("hp", 30))
		var mp_val := int(bs.get("mp", 0))
		return {
			"id": int(h.get("id", hero_id)),
			"name": String(h.get("name", "Hero#%d" % hero_id)),
			"class_id": init_cid,
			"class_name": String(h.get("class_name", "Default")),
			"level": init_lv,
			"sprite_file": String(h.get("sprite_file", "")),
			"hp": hp_val,
			"maxHp": hp_val,
			"mp": mp_val,
			"maxMp": mp_val,
			"str": int(bs.get("str", 10)),
			"def": int(bs.get("def", 10)),
			"sta": int(bs.get("sta", hp_val)),
			"int": int(bs.get("int", mp_val)),
			"agi": int(bs.get("agi", 5)),
			"luck": int(bs.get("luck", 5)),
			"mdef": int(bs.get("mdef", 5)),
			"growth": h.get("growth", [2, 2, 4, 1, 1, 1, 1]).duplicate(),
			"learn_table": h.get("learn_table", []).duplicate(true),
			"skill_levels": skill_lvs,
			"exp": init_exp,
			"status_flags": 0,
			"battle_plan": PLAN_ALL_ENABLED_MASK,
			"equip": eq,
			"magics": mgs,
		}
	return {
		"id": hero_id,
		"name": "Hero#%d" % hero_id,
		"class_id": 1,
		"class_name": "Default",
		"level": 1,
		"sprite_file": "",
		"hp": 30,
		"maxHp": 30,
		"mp": 5,
		"maxMp": 5,
		"str": 10,
		"def": 10,
		"sta": 30,
		"int": 5,
		"agi": 5,
		"luck": 5,
		"mdef": 5,
		"growth": [2, 2, 4, 1, 1, 1, 1],
		"learn_table": [],
		"skill_levels": {"1": 1},
		"exp": 0,
		"status_flags": 0,
		"battle_plan": PLAN_ALL_ENABLED_MASK,
		"equip": {"head": 0, "body": 0, "rhand": 0, "lhand": 0, "acc1": 0, "acc2": 0},
		"magics": [],
	}


func _normalize_hero_dict(raw: Dictionary) -> Dictionary:
	var hid := int(raw.get("id", 1))
	var base := create_hero(hid)
	base["id"] = hid
	base["name"] = String(raw.get("name", base.get("name", "Hero#%d" % hid)))
	base["class_id"] = int(raw.get("class_id", base.get("class_id", 1)))
	base["class_name"] = String(raw.get("class_name", base.get("class_name", "Default")))
	base["level"] = int(raw.get("level", base.get("level", 1)))
	base["sprite_file"] = String(raw.get("sprite_file", base.get("sprite_file", "")))
	base["hp"] = int(raw.get("hp", base.get("hp", 30)))
	base["maxHp"] = int(raw.get("maxHp", base.get("maxHp", 30)))
	base["mp"] = int(raw.get("mp", base.get("mp", 0)))
	base["maxMp"] = int(raw.get("maxMp", base.get("maxMp", 0)))
	base["str"] = int(raw.get("str", base.get("str", 10)))
	base["def"] = int(raw.get("def", base.get("def", 10)))
	base["sta"] = int(raw.get("sta", base["maxHp"]))
	base["int"] = int(raw.get("int", base["maxMp"]))
	base["agi"] = int(raw.get("agi", base.get("agi", 5)))
	base["luck"] = int(raw.get("luck", base.get("luck", 5)))
	base["mdef"] = int(raw.get("mdef", base.get("mdef", 5)))
	base["exp"] = int(raw.get("exp", base.get("exp", 0)))
	base["status_flags"] = int(raw.get("status_flags", 0))
	base["battle_plan"] = int(raw.get("battle_plan", PLAN_ALL_ENABLED_MASK)) & PLAN_ALL_ENABLED_MASK

	var eq_out: Dictionary = {}
	var raw_eq: Variant = raw.get("equip", base.get("equip", {}))
	var eq_src: Dictionary = raw_eq if typeof(raw_eq) == TYPE_DICTIONARY else {}
	var base_eq: Dictionary = base.get("equip", {})
	for slot in EQUIP_SLOT_NAMES:
		eq_out[slot] = int(eq_src.get(slot, base_eq.get(slot, 0)))
	base["equip"] = eq_out

	var mgs_out: Array = []
	var raw_mgs: Variant = raw.get("magics", base.get("magics", []))
	if typeof(raw_mgs) == TYPE_ARRAY:
		for raw_mid in (raw_mgs as Array):
			var mid := int(raw_mid)
			if mid > 0 and not mgs_out.has(mid):
				mgs_out.append(mid)
	base["magics"] = mgs_out

	var raw_growth: Variant = raw.get("growth", null)
	if typeof(raw_growth) == TYPE_ARRAY and not (raw_growth as Array).is_empty():
		var gr_out: Array = []
		for gv in (raw_growth as Array):
			gr_out.append(int(gv))
		base["growth"] = gr_out

	var raw_slvs: Variant = raw.get("skill_levels", null)
	if typeof(raw_slvs) == TYPE_DICTIONARY and not (raw_slvs as Dictionary).is_empty():
		var sl_out: Dictionary = {}
		var sl_src := raw_slvs as Dictionary
		for sk in sl_src.keys():
			sl_out[String(sk)] = int(sl_src[sk])
		base["skill_levels"] = sl_out

	var raw_lt: Variant = raw.get("learn_table", null)
	if typeof(raw_lt) == TYPE_ARRAY:
		var lt_out: Array = []
		for raw_entry in (raw_lt as Array):
			if typeof(raw_entry) == TYPE_DICTIONARY:
				var ed := raw_entry as Dictionary
				lt_out.append({
					"magic_id": int(ed.get("magic_id", 0)),
					"magic_name": String(ed.get("magic_name", "")),
					"level": int(ed.get("level", 1)),
				})
		base["learn_table"] = lt_out

	return base


func get_or_create_roster_hero(hero_id: int) -> Dictionary:
	if hero_roster.has(hero_id) and typeof(hero_roster[hero_id]) == TYPE_DICTIONARY:
		return hero_roster[hero_id] as Dictionary
	var h := create_hero(hero_id)
	hero_roster[hero_id] = h
	return h


func _get_hero_targets(hero_id: int) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	if hero_roster.has(hero_id) and typeof(hero_roster[hero_id]) == TYPE_DICTIONARY:
		res.append(hero_roster[hero_id] as Dictionary)
	for p in party:
		if int(p.get("id", -1)) == hero_id:
			var already := false
			for existing in res:
				if is_same(existing, p):
					already = true
					break
			if not already:
				res.append(p)
	return res


func reset_for_new_game() -> void:
	switches.clear()
	treasure_switches.clear()
	custom_flags.clear()
	variables.clear()
	inventory.clear()
	disabled_events.clear()
	party.clear()
	hero_roster.clear()
	snapshots.clear()
	_snapshot_images.clear()
	prohibit_escape = false
	encounters_enabled = true
	active_field_id = 0
	active_field_town_idx = 0
	game_system_flags = [true, true, true, true, true, true, true, true, true, true, true]
	currency = int(startup.get("initial_gold", 0))
	step_count = 0
	steps_since_battle = 0
	last_battle_won = true
	debug_tainted = false
	PartyCaterpillar.restore_persisted_state(true, false, {})
	var hids := heroes_by_id.keys()
	hids.sort()
	for raw_hid in hids:
		get_or_create_roster_hero(int(raw_hid))
	for hid in startup.get("initial_party_hero_ids", [1]):
		add_hero_by_id(int(hid))
	currency_changed.emit(currency)
	party_changed.emit(party)


func is_game_system_enabled(flag_idx: int) -> bool:
	if not respect_game_system_flags:
		return true
	if flag_idx < 0 or flag_idx >= game_system_flags.size():
		return true
	return bool(game_system_flags[flag_idx])


func set_game_system_flag(flag_idx: int, enabled: bool) -> void:
	if flag_idx < 0:
		return
	while game_system_flags.size() <= flag_idx:
		game_system_flags.append(true)
	game_system_flags[flag_idx] = enabled
	system_flag_changed.emit(flag_idx, enabled)
	if not enabled and flag_idx >= 2 and flag_idx <= 7:
		var slot_key := EQUIP_SLOT_NAMES[flag_idx - 2]
		for member in party:
			var eq: Variant = member.get("equip", {})
			if typeof(eq) == TYPE_DICTIONARY:
				var iid := int(eq.get(slot_key, 0))
				if iid > 0:
					add_item(iid, 1)
				eq[slot_key] = 0
		party_changed.emit(party)


func set_prohibit_escape(flag: bool) -> void:
	prohibit_escape = flag


func is_capturing_snapshot() -> bool:
	return _capturing_snapshot


func wait_pending_snapshot_capture() -> void:
	while _capturing_snapshot:
		await snapshot_capture_finished


func get_save_snapshot_path(slot: int, snap_idx: int) -> String:
	return "user://shinbun_save_slot_%d_snap_%02d.png" % [slot, snap_idx]


func resize_snapshot_image(img: Image) -> Image:
	if img == null or img.is_empty():
		return null
	var copy_img := img.duplicate() as Image
	var w := copy_img.get_width()
	var h := copy_img.get_height()
	if w != SNAPSHOT_SIZE.x or h != SNAPSHOT_SIZE.y:
		var interp := Image.INTERPOLATE_NEAREST if (w % SNAPSHOT_SIZE.x == 0 and h % SNAPSHOT_SIZE.y == 0) else Image.INTERPOLATE_BILINEAR
		copy_img.resize(SNAPSHOT_SIZE.x, SNAPSHOT_SIZE.y, interp)
	return copy_img


func _ensure_snapshot_image_slots() -> void:
	while _snapshot_images.size() < snapshots.size():
		_snapshot_images.append(null)
	if _snapshot_images.size() > snapshots.size():
		_snapshot_images.resize(snapshots.size())


func set_snapshot_image(index: int, img: Image) -> void:
	if index < 0 or index >= snapshots.size():
		return
	_ensure_snapshot_image_slots()
	var resized := resize_snapshot_image(img)
	_snapshot_images[index] = resized
	snapshots[index]["has_image"] = (resized != null and not resized.is_empty())


func get_snapshot_image(index: int) -> Image:
	if index < 0 or index >= snapshots.size():
		return null
	if index < _snapshot_images.size() and _snapshot_images[index] != null and not _snapshot_images[index].is_empty():
		return _snapshot_images[index]
	var b64 := String(snapshots[index].get("image_png_b64", ""))
	if not b64.is_empty():
		var bytes := Marshalls.base64_to_raw(b64)
		if not bytes.is_empty():
			var img := Image.new()
			if img.load_png_from_buffer(bytes) == OK and not img.is_empty():
				_ensure_snapshot_image_slots()
				_snapshot_images[index] = resize_snapshot_image(img)
				snapshots[index]["has_image"] = true
				return _snapshot_images[index]
	return null


func get_snapshot_texture(index: int) -> Texture2D:
	var img := get_snapshot_image(index)
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)


func _cleanup_slot_snapshot_files(slot: int, keep_count: int = 0) -> void:
	var da := DirAccess.open("user://")
	if da == null:
		return
	var prefix := "shinbun_save_slot_%d_snap_" % slot
	da.list_dir_begin()
	var fname := da.get_next()
	while fname != "":
		if not da.current_is_dir() and fname.begins_with(prefix) and fname.ends_with(".png"):
			var idx_str := fname.substr(prefix.length(), fname.length() - prefix.length() - 4)
			var idx_val := idx_str.to_int() if idx_str.is_valid_int() else -1
			if keep_count <= 0 or idx_val < 0 or idx_val >= keep_count:
				da.remove(fname)
		fname = da.get_next()
	da.list_dir_end()


func capture_snapshot() -> void:
	var cap := maxi(1, max_snapshots) if enforce_ps1_snapshot_cap else 999
	if snapshots.size() >= cap:
		return
	var minfo := get_map_info(current_map_id)
	var snap_idx := snapshots.size()
	snapshots.append({
		"map_id": current_map_id,
		"map_name": String(minfo.get("name", "Map#%02d" % current_map_id)),
		"tile_x": PartyCaterpillar.leader_tile.x,
		"tile_y": PartyCaterpillar.leader_tile.y,
		"step_count": step_count,
		"has_image": false,
	})
	_ensure_snapshot_image_slots()
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	while _capturing_snapshot:
		await snapshot_capture_finished
	_capturing_snapshot = true
	if MenuStack != null and MenuStack.has_method("set_snapshot_capture_hidden"):
		MenuStack.set_snapshot_capture_hidden(true)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var target_vp := get_viewport()
	if TouchControls != null and TouchControls.is_game_frame_active():
		var gvp := TouchControls.get_game_viewport()
		if gvp != null:
			target_vp = gvp
	if target_vp != null:
		var tex := target_vp.get_texture()
		var raw_img := tex.get_image() if tex != null else null
		if raw_img != null and not raw_img.is_empty():
			set_snapshot_image(snap_idx, raw_img)
	if MenuStack != null and MenuStack.has_method("set_snapshot_capture_hidden"):
		MenuStack.set_snapshot_capture_hidden(false)
	_capturing_snapshot = false
	snapshot_capture_finished.emit()


func remove_hero_equip(hero_id: int) -> void:
	var updated := false
	for member in _get_hero_targets(hero_id):
		var equip_dict: Variant = member.get("equip", {})
		if typeof(equip_dict) == TYPE_DICTIONARY:
			for slot in equip_dict.keys():
				var iid := int(equip_dict[slot])
				if iid > 0:
					add_item(iid, 1)
				equip_dict[slot] = 0
		updated = true
	if updated:
		party_changed.emit(party)


func change_hero_skill(hero_id: int, skill_id: int) -> void:
	var cls_info: Dictionary = classes_by_id.get(skill_id, {})
	var cls_name := String(cls_info.get("name", "Skill#%d" % skill_id))
	var updated := false
	for member in _get_hero_targets(hero_id):
		member["class_id"] = skill_id
		member["class_name"] = cls_name
		var s_lvs: Variant = member.get("skill_levels", {})
		if typeof(s_lvs) != TYPE_DICTIONARY:
			s_lvs = {}
			member["skill_levels"] = s_lvs
		var sk_lv := maxi(1, int((s_lvs as Dictionary).get(str(skill_id), 0)))
		(s_lvs as Dictionary)[str(skill_id)] = sk_lv
		if is_game_system_enabled(SYS_FLAG_SKILL):
			var learns: Array = cls_info.get("s_atk_learns_by_lv", cls_info.get("s_atk_learns", []))
			var mgs: Array = member.get("magics", [])
			for lv_idx in range(mini(sk_lv, learns.size())):
				var smid := int(learns[lv_idx])
				if smid > 0 and not mgs.has(smid):
					mgs.append(smid)
		updated = true
	if updated:
		party_changed.emit(party)


func can_hero_change_skill(hero: Dictionary, skill_id: int) -> bool:
	var cls_info: Dictionary = classes_by_id.get(skill_id, {})
	if hero.is_empty() or cls_info.is_empty():
		return false
	var hid := int(hero.get("id", 0))
	var mask := int(cls_info.get("eligible_hero_mask", 0xFFFF))
	if hid > 0 and (mask & (1 << hid)) == 0 and (mask & (1 << (hid - 1))) == 0:
		if mask != 0 and mask != 0xFFFF:
			return false
	var req_sw := int(cls_info.get("req_switch_id", 0xFFFF))
	if req_sw != 0xFFFF and req_sw > 0 and not get_switch(req_sw):
		return false
	var req_prev := int(cls_info.get("req_prev_skill_id", 0))
	if req_prev > 0 and int(hero.get("class_id", 0)) != req_prev:
		return false
	var req_item := int(cls_info.get("req_item_id", 0))
	if req_item > 0 and not has_item_including_equipped(req_item):
		return false
	var req_lv := int(cls_info.get("req_level", 255))
	if req_lv != 255:
		if not is_game_system_enabled(1):
			return false
		if int(hero.get("level", 1)) < req_lv:
			return false
	var req_stats: Array = cls_info.get("req_stats", [])
	var stat_keys := ["str", "def", "maxHp", "maxMp", "agi", "luck", "mdef"]
	for i in range(mini(req_stats.size(), stat_keys.size())):
		var rv := int(req_stats[i])
		if rv != 0xFFFF and int(hero.get(stat_keys[i], 0)) < rv:
			return false
	return true


func hero_has_ability(hero: Dictionary, ability_id: int) -> bool:
	if hero.is_empty():
		return false
	var cid := int(hero.get("class_id", 0))
	var cls_info: Dictionary = classes_by_id.get(cid, {})
	return int(cls_info.get("ability_id", 0)) == ability_id


func hero_has_satk(hero: Dictionary) -> bool:
	if not is_game_system_enabled(SYS_FLAG_SKILL):
		return false
	for raw_id in hero.get("magics", []):
		var mg: Dictionary = magics_by_id.get(int(raw_id), {})
		if bool(mg.get("is_satk", false)) or bool(mg.get("is_special_attack", false)):
			return true
	return false


func get_hero_plan_mask(hero: Dictionary) -> int:
	if hero.is_empty():
		return PLAN_ALL_ENABLED_MASK
	return int(hero.get("battle_plan", PLAN_ALL_ENABLED_MASK)) & PLAN_ALL_ENABLED_MASK


func is_hero_plan_enabled(hero: Dictionary, bit_idx: int) -> bool:
	var bit := clampi(bit_idx, 0, 9)
	return (get_hero_plan_mask(hero) & (1 << bit)) != 0


func set_hero_plan_enabled(hero: Dictionary, bit_idx: int, enabled: bool) -> void:
	if hero.is_empty():
		return
	var bit := clampi(bit_idx, 0, 9)
	var cur := get_hero_plan_mask(hero)
	var next_mask := (cur | (1 << bit)) if enabled else (cur & ~(1 << bit))
	next_mask &= PLAN_ALL_ENABLED_MASK
	hero["battle_plan"] = next_mask
	var hid := int(hero.get("id", -1))
	if hid > 0:
		for t in _get_hero_targets(hid):
			t["battle_plan"] = next_mask


func toggle_hero_plan_bit(hero: Dictionary, bit_idx: int) -> bool:
	var next_val := not is_hero_plan_enabled(hero, bit_idx)
	set_hero_plan_enabled(hero, bit_idx, next_val)
	return next_val


func has_hero_in_party(hero_id: int) -> bool:
	for member in party:
		if int(member.get("id", -1)) == hero_id:
			return true
	return false


func add_party_member(hero_data: Dictionary) -> void:
	var cap := 4 if enforce_ps1_party_cap else max_party_members
	if party.size() >= cap:
		return
	var hid := int(hero_data.get("id", -1))
	if hid >= 0 and has_hero_in_party(hid):
		return
	if hid > 0:
		if hero_roster.has(hid) and is_same(hero_roster[hid], hero_data):
			party.append(hero_roster[hid] as Dictionary)
		else:
			var entry := hero_data.duplicate(true)
			hero_roster[hid] = entry
			party.append(entry)
	else:
		party.append(hero_data.duplicate(true))
	party_changed.emit(party)


func add_hero_by_id(hero_id: int) -> void:
	add_party_member(get_or_create_roster_hero(hero_id))


func remove_party_member(hero_id: int) -> void:
	if party.size() <= 1:
		return
	for idx in range(party.size() - 1, -1, -1):
		if int(party[idx].get("id", -1)) == hero_id:
			party.remove_at(idx)
	party_changed.emit(party)


func set_party_by_ids(hero_ids: Array) -> void:
	var next_party: Array[Dictionary] = []
	var seen_ids: Dictionary = {}
	var cap := 4 if enforce_ps1_party_cap else max_party_members
	for raw_id in hero_ids:
		var hid := int(raw_id)
		if hid > 0 and not seen_ids.has(hid) and next_party.size() < cap:
			seen_ids[hid] = true
			next_party.append(get_or_create_roster_hero(hid))
	if not next_party.is_empty():
		party = next_party
		party_changed.emit(party)


func set_leader(hero_id: int) -> void:
	for idx in range(party.size()):
		if int(party[idx].get("id", -1)) == hero_id and idx > 0:
			var chosen := party[idx]
			party.remove_at(idx)
			party.push_front(chosen)
			party_changed.emit(party)
			return


func get_item_slot_kind(it: Dictionary) -> String:
	if it.is_empty():
		return "key_item"
	var sk := String(it.get("slot_kind", ""))
	if sk != "" and sk != "misc":
		return sk
	var lo := int(it.get("type", 0)) & 0x0F
	if lo == 1:
		return "rhand"
	if lo == 2:
		return "body"
	if lo == 3:
		return "lhand"
	if lo == 4:
		return "head"
	if lo == 5:
		return "acc"
	if lo == 6 or lo == 7 or lo == 10:
		return "consumable"
	return "consumable" if int(it.get("power", 0)) != 0 else "key_item"


func is_equippable_slot(kind: String) -> bool:
	return kind in ["rhand", "body", "lhand", "head", "acc"]


func get_equipped_count(item_id: int) -> int:
	if item_id <= 0:
		return 0
	var cnt := 0
	for member in party:
		var eq: Variant = member.get("equip", {})
		if typeof(eq) == TYPE_DICTIONARY:
			for slot in (eq as Dictionary).keys():
				if int((eq as Dictionary)[slot]) == item_id:
					cnt += 1
	return cnt


func get_equipped_item_ids() -> Array[int]:
	var seen: Dictionary = {}
	for member in party:
		var eq: Variant = member.get("equip", {})
		if typeof(eq) == TYPE_DICTIONARY:
			for slot in (eq as Dictionary).keys():
				var iid := int((eq as Dictionary)[slot])
				if iid > 0:
					seen[iid] = true
	var res: Array[int] = []
	for k in seen.keys():
		res.append(int(k))
	res.sort()
	return res


func get_valid_equip_slots(item: Dictionary) -> Array[String]:
	if item.is_empty():
		return []
	var itype := int(item.get("item_type", 0))
	var kind := get_item_slot_kind(item)
	var candidates: Array[String] = []
	if itype == 1 or kind == "rhand":
		candidates = ["rhand", "lhand"]
	elif itype == 3 or kind == "lhand":
		candidates = ["rhand", "lhand"]
	elif itype == 2 or kind == "body":
		candidates = ["body"]
	elif itype == 4 or kind == "head":
		candidates = ["head"]
	elif itype == 5 or kind == "acc":
		candidates = ["acc1", "acc2"]
	var valid: Array[String] = []
	for s in candidates:
		if is_game_system_enabled(int(EQUIP_SLOT_SYS_FLAGS.get(s, 4))):
			valid.append(s)
	return valid


func is_slot_cursed(hero: Dictionary, slot: String) -> bool:
	var eq_var: Variant = hero.get("equip", {})
	if typeof(eq_var) != TYPE_DICTIONARY:
		return false
	var old_id := int((eq_var as Dictionary).get(slot, 0))
	if old_id <= 0:
		return false
	return bool(items_by_id.get(old_id, {}).get("cursed", false))


func can_hero_equip(hero: Dictionary, item: Dictionary) -> bool:
	if hero.is_empty() or item.is_empty():
		return false
	if not is_equippable_slot(get_item_slot_kind(item)):
		return false
	var mask := int(item.get("equip_mask", 0))
	if mask == 0 or mask == 0xFFFF:
		return true
	var hid := int(hero.get("id", 1))
	if hid <= 0 or hid >= 16:
		return false
	return (mask & (1 << hid)) != 0


func get_other_hand_slot(slot: String) -> String:
	if slot == "rhand":
		return "lhand"
	if slot == "lhand":
		return "rhand"
	return ""


func can_shift_hand_item_to_other(hero: Dictionary, slot: String) -> bool:
	var other := get_other_hand_slot(slot)
	if other.is_empty() or not is_game_system_enabled(int(EQUIP_SLOT_SYS_FLAGS.get(other, 5))):
		return false
	var eq_var: Variant = hero.get("equip", {})
	if typeof(eq_var) != TYPE_DICTIONARY:
		return false
	var eq := eq_var as Dictionary
	if int(eq.get(other, 0)) != 0:
		return false
	if is_slot_cursed(hero, slot):
		return false
	var old_id := int(eq.get(slot, 0))
	if old_id <= 0:
		return false
	var old_item: Dictionary = items_by_id.get(old_id, {})
	return other in get_valid_equip_slots(old_item)


func equip_item_on_hero(hero_idx: int, item_id: int, target_slot: String = "", allow_hand_shift: bool = true) -> bool:
	if hero_idx < 0 or hero_idx >= party.size():
		return false
	if get_item_count(item_id) <= 0:
		return false
	var hero := party[hero_idx]
	var item: Dictionary = items_by_id.get(item_id, {})
	if not can_hero_equip(hero, item):
		return false
	var valid_slots := get_valid_equip_slots(item)
	if valid_slots.is_empty():
		return false
	var eq: Dictionary = hero.get("equip", {})
	var slot := ""
	if target_slot != "":
		if not (target_slot in valid_slots):
			return false
		slot = target_slot
	elif valid_slots.size() == 1:
		slot = valid_slots[0]
	elif get_item_slot_kind(item) == "acc":
		slot = "acc2" if (int(eq.get("acc1", 0)) > 0 and int(eq.get("acc2", 0)) == 0 and "acc2" in valid_slots) else valid_slots[0]
	elif int(item.get("item_type", 0)) == 3:
		slot = "lhand" if ("lhand" in valid_slots) else valid_slots[0]
	else:
		slot = "rhand" if ("rhand" in valid_slots) else valid_slots[0]
	if is_slot_cursed(hero, slot):
		return false
	var old_id := int(eq.get(slot, 0))
	var shift_to_other := allow_hand_shift and (old_id > 0 and can_shift_hand_item_to_other(hero, slot))
	if old_id == item_id and not shift_to_other:
		return false
	add_item(item_id, -1)
	if shift_to_other:
		var other_slot := get_other_hand_slot(slot)
		eq[other_slot] = old_id
	elif old_id > 0:
		add_item(old_id, 1)
	eq[slot] = item_id
	hero["equip"] = eq
	party_changed.emit(party)
	return true


func unequip_slot_on_hero(hero_idx: int, slot: String) -> bool:
	if hero_idx < 0 or hero_idx >= party.size():
		return false
	if not (slot in EQUIP_SLOT_NAMES):
		return false
	var hero := party[hero_idx]
	var eq: Dictionary = hero.get("equip", {})
	var old_id := int(eq.get(slot, 0))
	if old_id <= 0 or is_slot_cursed(hero, slot):
		return false
	add_item(old_id, 1)
	eq[slot] = 0
	hero["equip"] = eq
	party_changed.emit(party)
	return true


func get_exp_for_level(level: int) -> int:
	if level <= 1:
		return 0
	var tbl: Array = engine_formulas.get("exp_table_0_22", DEFAULT_EXP_TABLE)
	if level < tbl.size():
		return int(tbl[level])
	var last_idx := tbl.size() - 1
	var base_22 := int(tbl[last_idx]) if last_idx >= 0 else 94846
	var step_val := int(engine_formulas.get("exp_step_after_22", 32768))
	return base_22 + (level - last_idx) * step_val


func get_hero_combat_stats(hero: Dictionary) -> Dictionary:
	var eq: Dictionary = hero.get("equip", {})
	var base_str := int(hero.get("str", 10))
	var base_def := int(hero.get("def", 10))
	var agi := int(hero.get("agi", 5))
	var luck := int(hero.get("luck", 5))
	var mdef := int(hero.get("mdef", 5))
	var resist: Array[int] = [0, 0, 0, 0]

	var rhand_id := int(eq.get("rhand", 0))
	var lhand_id := int(eq.get("lhand", 0))
	var rhand_item: Dictionary = items_by_id.get(rhand_id, {}) if (rhand_id > 0 and is_game_system_enabled(4)) else {}
	var lhand_item: Dictionary = items_by_id.get(lhand_id, {}) if (lhand_id > 0 and is_game_system_enabled(5)) else {}

	var atk_r := base_str + (int(rhand_item.get("power", 0)) if int(rhand_item.get("item_type", 0)) == 1 else 0)
	var atk_l := base_str + (int(lhand_item.get("power", 0)) if int(lhand_item.get("item_type", 0)) == 1 else 0)
	var guard := base_def

	if not lhand_item.is_empty() and int(lhand_item.get("item_type", 0)) == 3:
		guard += int(lhand_item.get("power", 0))
	if not rhand_item.is_empty() and int(rhand_item.get("item_type", 0)) == 3:
		guard += int(rhand_item.get("power", 0))

	for slot_pair in [["head", 2], ["body", 3]]:
		if not is_game_system_enabled(int(slot_pair[1])):
			continue
		var iid := int(eq.get(String(slot_pair[0]), 0))
		if iid > 0:
			var it: Dictionary = items_by_id.get(iid, {})
			if not it.is_empty():
				guard += int(it.get("power", 0))

	for acc_pair in [["acc1", 6], ["acc2", 7]]:
		if not is_game_system_enabled(int(acc_pair[1])):
			continue
		var aiid := int(eq.get(String(acc_pair[0]), 0))
		if aiid <= 0:
			continue
		var ait: Dictionary = items_by_id.get(aiid, {})
		if ait.is_empty():
			continue
		var pwr := int(ait.get("power", 0))
		var eff := int(ait.get("sub_type", 0))
		match eff:
			1:
				atk_r = clampi(atk_r + pwr, 0, max_stat_cap)
				atk_l = clampi(atk_l + pwr, 0, max_stat_cap)
			2:
				guard = clampi(guard + pwr, 0, max_stat_cap)
			3:
				agi = clampi(agi + pwr, 0, max_stat_cap)
			4:
				luck = clampi(luck + pwr, 0, max_stat_cap)
			5:
				mdef = clampi(mdef + pwr, 0, max_stat_cap)
			6, 7, 8, 9:
				var r_idx := eff - 6
				resist[r_idx] = clampi(resist[r_idx] + pwr, 0, 100)

	return {
		"atk_r": clampi(atk_r, 0, max_stat_cap),
		"atk_l": clampi(atk_l, 0, max_stat_cap),
		"guard": clampi(guard, 0, max_stat_cap),
		"agi": clampi(agi, 0, max_stat_cap),
		"luck": clampi(luck, 0, max_stat_cap),
		"mdef": clampi(mdef, 0, max_stat_cap),
		"magic_resist": resist,
		"rhand_item": rhand_item,
		"lhand_item": lhand_item,
	}


func preview_hero_equip_stats(hero: Dictionary, slot: String, item_id: int) -> Dictionary:
	if hero.is_empty() or not (slot in EQUIP_SLOT_NAMES):
		return get_hero_combat_stats(hero)
	var sim_hero := hero.duplicate(false)
	var sim_eq: Dictionary = {}
	var orig_eq: Variant = hero.get("equip", {})
	if typeof(orig_eq) == TYPE_DICTIONARY:
		sim_eq = (orig_eq as Dictionary).duplicate()
	sim_eq[slot] = item_id
	sim_hero["equip"] = sim_eq
	return get_hero_combat_stats(sim_hero)


func get_hero_atk(hero: Dictionary) -> int:
	return int(get_hero_combat_stats(hero).get("atk_r", int(hero.get("str", 10))))


func get_hero_def(hero: Dictionary) -> int:
	return int(get_hero_combat_stats(hero).get("guard", int(hero.get("def", 10))))


func apply_hero_level_ups(hero: Dictionary) -> bool:
	if not is_game_system_enabled(1):
		return false
	var leveled := false
	var cid := int(hero.get("class_id", 1))
	var cls_info: Dictionary = classes_by_id.get(cid, {})
	var smods: Array = cls_info.get("stat_mods", [0, 0, 0, 0, 0, 0, 0])
	var gr: Array = hero.get("growth", [2, 2, 4, 1, 1, 1, 1])
	while int(hero.get("level", 1)) < 99 and int(hero.get("exp", 0)) >= get_exp_for_level(int(hero.get("level", 1)) + 1):
		hero["level"] = int(hero.get("level", 1)) + 1
		leveled = true
		var d_str := clampi((int(gr[0]) if gr.size() > 0 else 2) + (int(smods[0]) if smods.size() > 0 else 0), 0, 99)
		var d_def := clampi((int(gr[1]) if gr.size() > 1 else 2) + (int(smods[1]) if smods.size() > 1 else 0), 0, 99)
		var d_hp := clampi((int(gr[2]) if gr.size() > 2 else 4) + (int(smods[2]) if smods.size() > 2 else 0), 0, 99)
		var d_mp := clampi((int(gr[3]) if gr.size() > 3 else 1) + (int(smods[3]) if smods.size() > 3 else 0), 0, 99)
		var d_agi := clampi((int(gr[4]) if gr.size() > 4 else 1) + (int(smods[4]) if smods.size() > 4 else 0), 0, 99)
		var d_luck := clampi((int(gr[5]) if gr.size() > 5 else 1) + (int(smods[5]) if smods.size() > 5 else 0), 0, 99)
		var d_mdef := clampi((int(gr[6]) if gr.size() > 6 else 1) + (int(smods[6]) if smods.size() > 6 else 0), 0, 99)
		hero["str"] = mini(max_stat_cap, int(hero.get("str", 10)) + d_str)
		hero["def"] = mini(max_stat_cap, int(hero.get("def", 10)) + d_def)
		hero["sta"] = mini(max_stat_cap, int(hero.get("sta", hero.get("maxHp", 30))) + d_hp)
		hero["maxHp"] = int(hero["sta"])
		hero["hp"] = mini(int(hero["maxHp"]), int(hero.get("hp", 30)) + d_hp)
		hero["int"] = mini(max_stat_cap, int(hero.get("int", hero.get("maxMp", 0))) + d_mp)
		hero["maxMp"] = int(hero["int"])
		hero["mp"] = mini(int(hero["maxMp"]), int(hero.get("mp", 0)) + d_mp)
		hero["agi"] = mini(max_stat_cap, int(hero.get("agi", 5)) + d_agi)
		hero["luck"] = mini(max_stat_cap, int(hero.get("luck", 0)) + d_luck)
		hero["mdef"] = mini(max_stat_cap, int(hero.get("mdef", 0)) + d_mdef)
		var s_lvs: Variant = hero.get("skill_levels", {})
		if typeof(s_lvs) != TYPE_DICTIONARY:
			s_lvs = {}
			hero["skill_levels"] = s_lvs
		var next_sk_lv := int((s_lvs as Dictionary).get(str(cid), 1)) + 1
		(s_lvs as Dictionary)[str(cid)] = next_sk_lv
		if is_game_system_enabled(SYS_FLAG_SKILL):
			var satks: Array = cls_info.get("s_atk_learns_by_lv", cls_info.get("s_atk_learns", []))
			var mgs_s: Array = hero.get("magics", [])
			for lv_i in range(mini(next_sk_lv, satks.size())):
				var smid := int(satks[lv_i])
				if smid > 0 and not mgs_s.has(smid):
					mgs_s.append(smid)
		for entry in hero.get("learn_table", []):
			var mid := int(entry.get("magic_id", 0))
			if int(entry.get("level", 999)) <= int(hero["level"]) and mid > 0:
				var mgs: Array = hero.get("magics", [])
				if not mgs.has(mid):
					mgs.append(mid)
	if leveled:
		var lu_sfx := int(config.get("level_up_sfx", 0))
		if lu_sfx > 0:
			AudioDirector.play_sfx(lu_sfx, 10)
		party_changed.emit(party)
	return leveled


func change_hero_hp(hero_idx: int, amount: int) -> bool:
	if hero_idx < 0 or hero_idx >= party.size():
		return false
	var p: Dictionary = party[hero_idx]
	var cur_hp := int(p.get("hp", 0))
	if cur_hp <= 0:
		return false
	p["hp"] = clampi(cur_hp + amount, 1, maxi(1, int(p.get("maxHp", 30))))
	party_changed.emit(party)
	return true


func change_hero_mp(hero_idx: int, amount: int) -> bool:
	if hero_idx < 0 or hero_idx >= party.size():
		return false
	var p: Dictionary = party[hero_idx]
	p["mp"] = clampi(int(p.get("mp", 0)) + amount, 0, maxi(0, int(p.get("maxMp", 0))))
	party_changed.emit(party)
	return true


func cure_hero_status(hero_idx: int, status_mask: int = STATUS_ALL) -> bool:
	if hero_idx < 0 or hero_idx >= party.size():
		return false
	var p: Dictionary = party[hero_idx]
	var cur := int(p.get("status_flags", 0))
	var next_flags := cur & ~status_mask
	p["status_flags"] = next_flags
	party_changed.emit(party)
	return next_flags != cur


func revive_hero(hero_idx: int, hp_amount: int = 0) -> bool:
	if hero_idx < 0 or hero_idx >= party.size():
		return false
	var p: Dictionary = party[hero_idx]
	var max_hp := maxi(1, int(p.get("maxHp", 30)))
	p["status_flags"] = 0
	p["hp"] = clampi(hp_amount, 1, max_hp) if hp_amount > 0 else max_hp
	party_changed.emit(party)
	return true


func change_party_hp(amount: int) -> void:
	for p in party:
		p["hp"] = clampi(int(p.get("hp", 1)) + amount, 1, int(p.get("maxHp", 30)))
	party_changed.emit(party)


func change_party_mp(amount: int) -> void:
	for p in party:
		p["mp"] = clampi(int(p.get("mp", 0)) + amount, 0, int(p.get("maxMp", 0)))
	party_changed.emit(party)


func give_party_exp(amount: int) -> void:
	for p in party:
		p["exp"] = int(p.get("exp", 0)) + amount
		apply_hero_level_ups(p)
	party_changed.emit(party)


func change_hero_stat(hero_id: int, stat_name: String, delta: int) -> void:
	for p in _get_hero_targets(hero_id):
		match stat_name:
			"str":
				p["str"] = clampi(int(p.get("str", 10)) + delta, 0, max_stat_cap)
			"def":
				p["def"] = clampi(int(p.get("def", 10)) + delta, 0, max_stat_cap)
			"maxHp", "sta":
				var next_hp_max := clampi(int(p.get("maxHp", 30)) + delta, 1, max_stat_cap)
				p["maxHp"] = next_hp_max
				p["sta"] = next_hp_max
				if delta > 0:
					p["hp"] = mini(next_hp_max, int(p.get("hp", 1)) + delta)
				else:
					p["hp"] = clampi(int(p.get("hp", 1)), 1, next_hp_max)
			"maxMp", "int":
				var next_mp_max := clampi(int(p.get("maxMp", 0)) + delta, 0, max_stat_cap)
				p["maxMp"] = next_mp_max
				p["int"] = next_mp_max
				if delta > 0:
					p["mp"] = mini(next_mp_max, int(p.get("mp", 0)) + delta)
				else:
					p["mp"] = clampi(int(p.get("mp", 0)), 0, next_mp_max)
			"agi":
				p["agi"] = clampi(int(p.get("agi", 5)) + delta, 0, max_stat_cap)
			"luck":
				p["luck"] = clampi(int(p.get("luck", 0)) + delta, 0, max_stat_cap)
			"mdef":
				p["mdef"] = clampi(int(p.get("mdef", 0)) + delta, 0, max_stat_cap)
			"exp":
				var max_exp := get_exp_for_level(99)
				p["exp"] = clampi(int(p.get("exp", 0)) + delta, 0, max_exp)
				if delta > 0:
					apply_hero_level_ups(p)
	party_changed.emit(party)


func revive_and_restore_party() -> void:
	for p in party:
		p["status_flags"] = 0
		p["hp"] = int(p.get("maxHp", 30))
		p["mp"] = int(p.get("maxMp", 0))
	party_changed.emit(party)


func cure_party_status(status_mask: int = STATUS_ALL) -> void:
	for p in party:
		p["status_flags"] = int(p.get("status_flags", 0)) & ~status_mask
	party_changed.emit(party)


func inflict_party_status(status_name: String) -> void:
	for member in party:
		var cur := int(member.get("status_flags", 0))
		match status_name:
			"poison":
				member["status_flags"] = cur | 0x01
			"paralyze":
				member["status_flags"] = cur | 0x02
			"petrify":
				member["status_flags"] = (cur | 0x04) & ~0x02
	party_changed.emit(party)


func get_monster_width(mon_or_id: Variant) -> int:
	var mon: Dictionary = mon_or_id if typeof(mon_or_id) == TYPE_DICTIONARY else monsters_by_id.get(int(mon_or_id), {})
	return int(mon.get("width", 72))


func is_extra_large_monster(mon_or_id: Variant) -> bool:
	return get_monster_width(mon_or_id) >= EXTRA_LARGE_MONSTER_WIDTH_PX


func tick_overworld_poison() -> void:
	var changed := false
	var any_poisoned := false
	for p in party:
		var hp_val := int(p.get("hp", 0))
		if hp_val > 0 and (int(p.get("status_flags", 0)) & STATUS_POISON) != 0:
			any_poisoned = true
			if hp_val > 1:
				p["hp"] = hp_val - 1
				changed = true
	if changed:
		party_changed.emit(party)
	if any_poisoned:
		PartyCaterpillar.flash_poisoned_members()


func learn_magic(hero_id: int, magic_id: int) -> void:
	if magic_id <= 0:
		return
	for p in _get_hero_targets(hero_id):
		var mgs: Array = p.get("magics", [])
		if not mgs.has(magic_id):
			mgs.append(magic_id)
	party_changed.emit(party)


func forget_magic(hero_id: int, magic_id: int) -> void:
	for p in _get_hero_targets(hero_id):
		var mgs: Array = p.get("magics", [])
		mgs.erase(magic_id)
	party_changed.emit(party)


func get_save_slot_count() -> int:
	return maxi(1, save_slot_count)


func get_save_path(slot: int = 0) -> String:
	return "user://save_slot_%d.json" % slot


func get_save_thumbnail_path(slot: int = 0) -> String:
	return "user://save_slot_%d_thumb.png" % slot


func has_save_game(slot: int = 0) -> bool:
	return FileAccess.file_exists(get_save_path(slot))


func has_any_save(slot_count: int = -1) -> bool:
	var count := get_save_slot_count() if slot_count < 0 else maxi(1, slot_count)
	for idx in range(count):
		if has_save_game(idx):
			return true
	return false


func _read_saved_at_unix(path: String) -> float:
	if not FileAccess.file_exists(path):
		return 0.0
	var sf := FileAccess.open(path, FileAccess.READ)
	if sf == null:
		return 0.0
	var raw_text := sf.get_as_text()
	sf.close()
	var parsed: Variant = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return 0.0
	return float((parsed as Dictionary).get("saved_at_unix", 0.0))


func find_most_recent_slot(fallback: int = 0, slot_count: int = -1) -> int:
	var count := get_save_slot_count() if slot_count < 0 else maxi(1, slot_count)
	var clamped_fallback := clampi(fallback, 0, count - 1)
	var best_slot := -1
	var best_mtime := -1
	var best_saved_at := -1.0
	for idx in range(count):
		var path := get_save_path(idx)
		if not FileAccess.file_exists(path):
			continue
		var mtime := int(FileAccess.get_modified_time(path))
		var saved_at := _read_saved_at_unix(path)
		var is_better := false
		if best_slot < 0 or mtime > best_mtime:
			is_better = true
		elif mtime == best_mtime:
			if saved_at > best_saved_at + 0.000001:
				is_better = true
			elif is_equal_approx(saved_at, best_saved_at) and idx == clamped_fallback:
				is_better = true
		if is_better:
			best_slot = idx
			best_mtime = mtime
			best_saved_at = saved_at
	return best_slot if best_slot >= 0 else clamped_fallback


func get_slot_summary(slot: int) -> Dictionary:
	var path := get_save_path(slot)
	var thumb_path := get_save_thumbnail_path(slot)
	var summary := {
		"exists": false,
		"slot": slot,
		"map_id": 0,
		"map_name": "",
		"leader_name": "",
		"leader_level": 0,
		"party_size": 0,
		"gold": 0,
		"step_count": 0,
		"modified_time": 0,
		"has_thumbnail": FileAccess.file_exists(thumb_path),
		"debug_tainted": false,
	}
	if not FileAccess.file_exists(path):
		return summary
	var sf := FileAccess.open(path, FileAccess.READ)
	if sf == null:
		return summary
	var raw_text := sf.get_as_text()
	sf.close()
	var parsed: Variant = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return summary
	var data: Dictionary = parsed
	var map_id := int(data.get("map_id", 1))
	var party_arr: Variant = data.get("party", [])
	if typeof(party_arr) == TYPE_ARRAY:
		var arr := party_arr as Array
		summary["party_size"] = arr.size()
		if not arr.is_empty() and typeof(arr[0]) == TYPE_DICTIONARY:
			var leader := arr[0] as Dictionary
			summary["leader_name"] = String(leader.get("name", "Hero"))
			summary["leader_level"] = int(leader.get("level", 1))
	summary["exists"] = true
	summary["map_id"] = map_id
	summary["map_name"] = String(get_map_info(map_id).get("name", "Map #%02d" % map_id))
	summary["gold"] = int(data.get("gold", 0))
	summary["step_count"] = int(data.get("step_count", 0))
	summary["modified_time"] = int(FileAccess.get_modified_time(path))
	summary["debug_tainted"] = bool(data.get("debug_tainted", false))
	return summary


func delete_save_slot(slot: int) -> bool:
	var deleted_any := false
	var all_ok := true
	for upath in [get_save_path(slot), get_save_thumbnail_path(slot)]:
		if FileAccess.file_exists(upath):
			var err := DirAccess.remove_absolute(ProjectSettings.globalize_path(upath))
			if err == OK:
				deleted_any = true
			else:
				all_ok = false
	_cleanup_slot_snapshot_files(slot, 0)
	if deleted_any and all_ok:
		save_slot_deleted.emit(slot)
		return true
	return false


func resize_save_thumbnail(img: Image) -> Image:
	if img == null or img.is_empty():
		return null
	var copy_img := img.duplicate() as Image
	if copy_img.get_width() != SAVE_THUMB_SIZE.x or copy_img.get_height() != SAVE_THUMB_SIZE.y:
		copy_img.resize(SAVE_THUMB_SIZE.x, SAVE_THUMB_SIZE.y, Image.INTERPOLATE_BILINEAR)
	return copy_img


func save_slot_thumbnail(slot: int, img: Image) -> bool:
	var resized := resize_save_thumbnail(img)
	return resized != null and resized.save_png(get_save_thumbnail_path(slot)) == OK


func load_slot_thumbnail(slot: int) -> Texture2D:
	var tpath := get_save_thumbnail_path(slot)
	if not FileAccess.file_exists(tpath):
		return null
	var bytes := FileAccess.get_file_as_bytes(tpath)
	if bytes.is_empty():
		return null
	var img := Image.new()
	if img.load_png_from_buffer(bytes) != OK or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)


func capture_viewport_thumbnail(vp: Viewport) -> Image:
	if DisplayServer.get_name() == "headless":
		return null
	var target_vp := vp
	if TouchControls != null and TouchControls.is_game_frame_active():
		var gvp := TouchControls.get_game_viewport()
		if gvp != null:
			target_vp = gvp
	if target_vp == null:
		return null
	var tex := target_vp.get_texture()
	return resize_save_thumbnail(tex.get_image() if tex != null else null)


func save_game(slot: int = 0, player_tile: Vector2i = Vector2i.ZERO, facing: int = 2, hero_visible: bool = true, thumbnail: Image = null) -> bool:
	var sf := FileAccess.open(get_save_path(slot), FileAccess.WRITE)
	if sf == null:
		return false
	for member in party:
		var m_hid := int(member.get("id", 0))
		if m_hid > 0 and not hero_roster.has(m_hid):
			hero_roster[m_hid] = member
	var roster_out: Dictionary = {}
	for raw_hid in hero_roster.keys():
		roster_out[str(int(raw_hid))] = hero_roster[raw_hid]
	var party_ids: Array[int] = []
	for member in party:
		party_ids.append(int(member.get("id", 0)))
	_ensure_snapshot_image_slots()
	for si in range(snapshots.size()):
		var simg := _snapshot_images[si]
		snapshots[si]["has_image"] = (simg != null and not simg.is_empty())
	var payload := {
		"save_version": 2,
		"saved_at_unix": Time.get_unix_time_from_system(),
		"map_id": current_map_id,
		"x": player_tile.x,
		"y": player_tile.y,
		"facing": facing,
		"in_field_map": MapDirector.is_in_field_map(),
		"active_field_id": active_field_id,
		"active_field_town_idx": active_field_town_idx,
		"hero_visible": hero_visible,
		"hero_ghost": PartyCaterpillar.hero_ghost,
		"hero_gfx_override": PartyCaterpillar.get_persisted_gfx_overrides(),
		"gold": currency,
		"step_count": step_count,
		"steps_since_battle": steps_since_battle,
		"last_battle_won": last_battle_won,
		"encounters_enabled": encounters_enabled,
		"prohibit_escape": prohibit_escape,
		"game_system_flags": game_system_flags,
		"snapshots": snapshots,
		"switches": switches,
		"treasure_switches": treasure_switches,
		"custom_flags": custom_flags,
		"variables": variables,
		"inventory": inventory,
		"disabled_events": disabled_events,
		"party": party,
		"party_ids": party_ids,
		"hero_roster": roster_out,
		"screen_colors": ScreenFX.get_persisted_color_state(),
		"audio_state": AudioDirector.get_persisted_audio_state(),
		"battle_message_speed": BattleSystem.battle_message_speed,
		"start_battle_auto": BattleSystem.start_battle_auto,
		"debug_tainted": debug_tainted,
	}
	sf.store_string(JSON.stringify(payload))
	sf.close()
	active_save_slot = slot
	if thumbnail != null:
		save_slot_thumbnail(slot, thumbnail)
	for si in range(snapshots.size()):
		var spath := get_save_snapshot_path(slot, si)
		var simg := _snapshot_images[si] if si < _snapshot_images.size() else null
		if simg != null and not simg.is_empty():
			simg.save_png(spath)
		elif FileAccess.file_exists(spath):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(spath))
	_cleanup_slot_snapshot_files(slot, snapshots.size())
	game_saved.emit(slot)
	return true


func load_game(slot: int = 0) -> Dictionary:
	var path := get_save_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var sf := FileAccess.open(path, FileAccess.READ)
	if sf == null:
		return {}
	var raw_text := sf.get_as_text()
	sf.close()
	var parsed: Variant = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var data: Dictionary = parsed
	switches.clear()
	for k in data.get("switches", {}).keys():
		switches[int(k)] = bool(data["switches"][k])
	treasure_switches.clear()
	for k in data.get("treasure_switches", {}).keys():
		treasure_switches[int(k)] = bool(data["treasure_switches"][k])
	custom_flags.clear()
	var saved_custom_flags: Variant = data.get("custom_flags", {})
	if typeof(saved_custom_flags) == TYPE_DICTIONARY:
		var cfd := saved_custom_flags as Dictionary
		for cfk in cfd.keys():
			custom_flags[String(cfk)] = bool(cfd[cfk])
	variables.clear()
	var saved_vars: Variant = data.get("variables", {})
	if typeof(saved_vars) == TYPE_DICTIONARY:
		var vd := saved_vars as Dictionary
		for vk in vd.keys():
			var vv: Variant = vd[vk]
			if typeof(vv) == TYPE_FLOAT and is_equal_approx(float(vv), floor(float(vv))):
				vv = int(vv)
			variables[vk] = vv
	inventory.clear()
	for k in data.get("inventory", {}).keys():
		var cnt := int(data["inventory"][k])
		if cnt > 0:
			inventory[int(k)] = cnt
	disabled_events.clear()
	for k in data.get("disabled_events", {}).keys():
		disabled_events[int(k)] = bool(data["disabled_events"][k])

	hero_roster.clear()
	var db_hids := heroes_by_id.keys()
	db_hids.sort()
	for raw_hid in db_hids:
		get_or_create_roster_hero(int(raw_hid))
	var saved_roster: Variant = data.get("hero_roster", {})
	if typeof(saved_roster) == TYPE_DICTIONARY:
		var sr := saved_roster as Dictionary
		for rk in sr.keys():
			if typeof(sr[rk]) == TYPE_DICTIONARY:
				var norm_r := _normalize_hero_dict(sr[rk] as Dictionary)
				hero_roster[int(norm_r.get("id", int(rk)))] = norm_r

	party.clear()
	for raw_member in data.get("party", []):
		if typeof(raw_member) == TYPE_DICTIONARY:
			var norm_m := _normalize_hero_dict(raw_member as Dictionary)
			var m_hid := int(norm_m.get("id", 0))
			if m_hid > 0:
				hero_roster[m_hid] = norm_m
				party.append(norm_m)
			else:
				party.append(norm_m)

	currency = int(data.get("gold", 0))
	step_count = int(data.get("step_count", 0))
	steps_since_battle = int(data.get("steps_since_battle", 0))
	prohibit_escape = bool(data.get("prohibit_escape", false))
	last_battle_won = bool(data.get("last_battle_won", true))
	encounters_enabled = bool(data.get("encounters_enabled", true))
	active_field_id = int(data.get("active_field_id", 0))
	active_field_town_idx = int(data.get("active_field_town_idx", 0))
	game_system_flags = [true, true, true, true, true, true, true, true, true, true, true]
	var saved_gsf: Variant = data.get("game_system_flags", [])
	if typeof(saved_gsf) == TYPE_ARRAY and not (saved_gsf as Array).is_empty():
		game_system_flags.clear()
		for bval in (saved_gsf as Array):
			game_system_flags.append(bool(bval))
	var saved_snaps: Variant = data.get("snapshots", [])
	snapshots.clear()
	_snapshot_images.clear()
	if typeof(saved_snaps) == TYPE_ARRAY:
		var snap_arr := saved_snaps as Array
		for si in range(snap_arr.size()):
			var sn: Variant = snap_arr[si]
			if typeof(sn) == TYPE_DICTIONARY:
				var sd := sn as Dictionary
				var snap_rec := {
					"map_id": int(sd.get("map_id", 1)),
					"map_name": String(sd.get("map_name", "")),
					"tile_x": int(sd.get("tile_x", 0)),
					"tile_y": int(sd.get("tile_y", 0)),
					"step_count": int(sd.get("step_count", 0)),
					"has_image": false,
				}
				var loaded_img: Image = null
				var spath := get_save_snapshot_path(slot, snapshots.size())
				if FileAccess.file_exists(spath):
					var sbytes := FileAccess.get_file_as_bytes(spath)
					if not sbytes.is_empty():
						var tmp_img := Image.new()
						if tmp_img.load_png_from_buffer(sbytes) == OK and not tmp_img.is_empty():
							loaded_img = resize_snapshot_image(tmp_img)
				if loaded_img == null:
					var b64 := String(sd.get("image_png_b64", ""))
					if not b64.is_empty():
						var bbytes := Marshalls.base64_to_raw(b64)
						if not bbytes.is_empty():
							var tmp_b := Image.new()
							if tmp_b.load_png_from_buffer(bbytes) == OK and not tmp_b.is_empty():
								loaded_img = resize_snapshot_image(tmp_b)
				snap_rec["has_image"] = (loaded_img != null and not loaded_img.is_empty())
				snapshots.append(snap_rec)
				_snapshot_images.append(loaded_img)
	if data.has("battle_message_speed"):
		BattleSystem.battle_message_speed = clampi(int(data["battle_message_speed"]), 0, 4)
	if data.has("start_battle_auto"):
		BattleSystem.start_battle_auto = bool(data["start_battle_auto"])
	debug_tainted = bool(data.get("debug_tainted", false))
	currency_changed.emit(currency)
	party_changed.emit(party)
	active_save_slot = slot
	game_loaded.emit(slot)
	return {
		"map_id": int(data.get("map_id", 1)),
		"tile": Vector2i(int(data.get("x", 0)), int(data.get("y", 0))),
		"facing": int(data.get("facing", 2)),
		"hero_visible": bool(data.get("hero_visible", true)),
		"hero_ghost": bool(data.get("hero_ghost", false)),
		"hero_gfx_override": data.get("hero_gfx_override", {}),
		"in_field_map": bool(data.get("in_field_map", false)),
		"active_field_id": active_field_id,
		"active_field_town_idx": active_field_town_idx,
		"screen_colors": data.get("screen_colors", {}),
		"audio_state": data.get("audio_state", {}),
	}


# ==============================================================================
# PLAYTEST DEBUG MODE HELPERS
# ==============================================================================

func is_exported_build() -> bool:
	if _exported_build_override != null:
		return bool(_exported_build_override)
	return (OS.has_feature("template") or OS.has_feature("standalone")) and not OS.has_feature("editor")


func set_exported_build_test_override(val: Variant) -> void:
	_exported_build_override = val
	debug_state_changed.emit()


func is_playtest_debug_available() -> bool:
	if _debug_mode_override != null:
		return bool(_debug_mode_override)
	if is_exported_build():
		return false
	if force_playtest_debug_mode or OS.has_feature("editor") or EngineDebugger.is_active():
		return true
	if MenuStack != null and bool(MenuStack.show_debug_settings):
		return true
	return false


func set_debug_mode_test_override(val: Variant) -> void:
	_debug_mode_override = val
	debug_state_changed.emit()


func mark_debug_tainted(_reason: String = "") -> void:
	if debug_tainted:
		return
	debug_tainted = true
	debug_state_changed.emit()


func is_debug_noclip_active() -> bool:
	if not is_playtest_debug_available():
		return false
	if debug_noclip_toggle or _debug_noclip_hold_override:
		return true
	var in_ui := (MenuStack != null and MenuStack.has_active_menu()) or (BattleSystem != null and BattleSystem.is_active())
	if in_ui:
		return false
	if InputMap.has_action(ACTION_DEBUG_NOCLIP) and Input.is_action_pressed(ACTION_DEBUG_NOCLIP):
		return true
	if Input.is_key_pressed(KEY_CTRL):
		return true
	if InputMap.has_action(ACTION_R1) and Input.is_action_pressed(ACTION_R1):
		return true
	return false


func set_debug_encounters_override(enabled: bool) -> void:
	debug_encounters_override = 1 if enabled else 0
	mark_debug_tainted("encounters")
	debug_state_changed.emit()


func clear_debug_encounters_override() -> void:
	debug_encounters_override = -1
	debug_state_changed.emit()


func are_encounters_active() -> bool:
	if is_playtest_debug_available() and debug_encounters_override >= 0:
		return debug_encounters_override == 1
	return encounters_enabled and is_game_system_enabled(SYS_FLAG_MONSTER)


func set_debug_walk_speed_mult(mult: float) -> void:
	var clamped := clampf(mult, 1.0, 4.0)
	if is_equal_approx(debug_walk_speed_mult, clamped):
		return
	debug_walk_speed_mult = clamped
	if clamped > 1.0:
		mark_debug_tainted("walk_speed")
	debug_state_changed.emit()


func set_debug_battle_god_mode(enabled: bool) -> void:
	if debug_battle_god_mode == enabled:
		return
	debug_battle_god_mode = enabled
	if enabled:
		mark_debug_tainted("battle_god_mode")
	debug_state_changed.emit()


func set_debug_battle_instant_win(enabled: bool) -> void:
	if debug_battle_instant_win == enabled:
		return
	debug_battle_instant_win = enabled
	if enabled:
		mark_debug_tainted("battle_instant_win")
	debug_state_changed.emit()


func set_debug_noclip_toggle(enabled: bool) -> void:
	if debug_noclip_toggle == enabled:
		return
	debug_noclip_toggle = enabled
	if enabled:
		mark_debug_tainted("noclip")
	debug_state_changed.emit()


func set_debug_hud_visible(visible_flag: bool) -> void:
	if debug_hud_visible == visible_flag:
		return
	debug_hud_visible = visible_flag
	debug_state_changed.emit()


func set_hero_level_debug(hero_id: int, target_level: int) -> Dictionary:
	var lv := clampi(target_level, 1, 99)
	var hero := get_or_create_roster_hero(hero_id)
	var base := create_hero(hero_id)
	var base_lv := clampi(int(base.get("level", 1)), 1, 99)
	var cur_cid := int(hero.get("class_id", base.get("class_id", 1)))
	var cur_cname := String(hero.get("class_name", base.get("class_name", "Default")))
	var cls_info: Dictionary = classes_by_id.get(cur_cid, {})
	var smods: Array = cls_info.get("stat_mods", [0, 0, 0, 0, 0, 0, 0])
	var gr: Array = base.get("growth", [2, 2, 4, 1, 1, 1, 1])

	var d_str := clampi((int(gr[0]) if gr.size() > 0 else 2) + (int(smods[0]) if smods.size() > 0 else 0), 0, 99)
	var d_def := clampi((int(gr[1]) if gr.size() > 1 else 2) + (int(smods[1]) if smods.size() > 1 else 0), 0, 99)
	var d_hp := clampi((int(gr[2]) if gr.size() > 2 else 4) + (int(smods[2]) if smods.size() > 2 else 0), 0, 99)
	var d_mp := clampi((int(gr[3]) if gr.size() > 3 else 1) + (int(smods[3]) if smods.size() > 3 else 0), 0, 99)
	var d_agi := clampi((int(gr[4]) if gr.size() > 4 else 1) + (int(smods[4]) if smods.size() > 4 else 0), 0, 99)
	var d_luck := clampi((int(gr[5]) if gr.size() > 5 else 1) + (int(smods[5]) if smods.size() > 5 else 0), 0, 99)
	var d_mdef := clampi((int(gr[6]) if gr.size() > 6 else 1) + (int(smods[6]) if smods.size() > 6 else 0), 0, 99)

	var steps := lv - base_lv
	var next_str := clampi(int(base.get("str", 10)) + steps * d_str, 1, max_stat_cap)
	var next_def := clampi(int(base.get("def", 10)) + steps * d_def, 1, max_stat_cap)
	var next_hp := clampi(int(base.get("maxHp", 30)) + steps * d_hp, 1, max_stat_cap)
	var next_mp := clampi(int(base.get("maxMp", 0)) + steps * d_mp, 0, max_stat_cap)
	var next_agi := clampi(int(base.get("agi", 5)) + steps * d_agi, 1, max_stat_cap)
	var next_luck := clampi(int(base.get("luck", 5)) + steps * d_luck, 0, max_stat_cap)
	var next_mdef := clampi(int(base.get("mdef", 5)) + steps * d_mdef, 0, max_stat_cap)
	var next_exp := get_exp_for_level(lv)

	var next_mgs: Array = []
	for mid in base.get("magics", []):
		var imid := int(mid)
		if imid > 0 and not next_mgs.has(imid):
			next_mgs.append(imid)
	for entry in base.get("learn_table", []):
		var lmid := int((entry as Dictionary).get("magic_id", 0))
		if int((entry as Dictionary).get("level", 999)) <= lv and lmid > 0 and not next_mgs.has(lmid):
			next_mgs.append(lmid)

	var s_lvs: Dictionary = {}
	var raw_slvs: Variant = hero.get("skill_levels", {})
	if typeof(raw_slvs) == TYPE_DICTIONARY:
		s_lvs = (raw_slvs as Dictionary).duplicate()
	if cur_cid > 0:
		s_lvs[str(cur_cid)] = maxi(1, lv)
	if is_game_system_enabled(SYS_FLAG_SKILL) and cur_cid > 0:
		var sk_lv := maxi(1, int(s_lvs.get(str(cur_cid), 1)))
		var satks: Array = cls_info.get("s_atk_learns_by_lv", cls_info.get("s_atk_learns", []))
		for lv_i in range(mini(sk_lv, satks.size())):
			var smid := int(satks[lv_i])
			if smid > 0 and not next_mgs.has(smid):
				next_mgs.append(smid)

	for target in _get_hero_targets(hero_id):
		target["level"] = lv
		target["exp"] = next_exp
		target["class_id"] = cur_cid
		target["class_name"] = cur_cname
		target["str"] = next_str
		target["def"] = next_def
		target["sta"] = next_hp
		target["maxHp"] = next_hp
		target["hp"] = next_hp
		target["int"] = next_mp
		target["maxMp"] = next_mp
		target["mp"] = next_mp
		target["agi"] = next_agi
		target["luck"] = next_luck
		target["mdef"] = next_mdef
		target["status_flags"] = 0
		target["skill_levels"] = s_lvs.duplicate()
		target["magics"] = next_mgs.duplicate()

	mark_debug_tainted("hero_level")
	party_changed.emit(party)
	return get_or_create_roster_hero(hero_id)


func evaluate_hero_skill_conditions(hero: Dictionary, skill_id: int) -> Dictionary:
	var cls_info: Dictionary = classes_by_id.get(skill_id, {})
	if hero.is_empty() or cls_info.is_empty():
		return {
			"valid": false,
			"hero_eligible": false,
			"req_level": 255,
			"level_ok": false,
			"req_prev_skill_id": 0,
			"prev_skill_ok": false,
			"missing_stats": [],
			"stats_ok": false,
			"req_item_id": 0,
			"item_ok": false,
			"req_switch_id": 0,
			"switch_ok": false,
			"can_learn_now": false,
			"can_learn_with_auto_prereqs": false,
			"summary": "Invalid",
		}
	var hid := int(hero.get("id", 0))
	var mask := int(cls_info.get("eligible_hero_mask", 0xFFFF))
	var hero_eligible := true
	if hid > 0 and mask != 0 and mask != 0xFFFF:
		if (mask & (1 << hid)) == 0 and (mask & (1 << (hid - 1))) == 0:
			hero_eligible = false

	var req_lv := int(cls_info.get("req_level", 255))
	var level_ok := true
	if req_lv != 255:
		if not is_game_system_enabled(1):
			level_ok = false
		elif int(hero.get("level", 1)) < req_lv:
			level_ok = false

	var req_prev := int(cls_info.get("req_prev_skill_id", 0))
	var s_lvs: Dictionary = hero.get("skill_levels", {}) if typeof(hero.get("skill_levels", {})) == TYPE_DICTIONARY else {}
	var prev_skill_ok := (req_prev <= 0) or (int(hero.get("class_id", 0)) == req_prev) or (int(s_lvs.get(str(req_prev), 0)) > 0)

	var req_stats: Array = cls_info.get("req_stats", [])
	var stat_keys := ["str", "def", "maxHp", "maxMp", "agi", "luck", "mdef"]
	var stat_labels := [
		get_term("str", "STR"), get_term("def", "DEF"),
		get_term("hp", "HP"), get_term("mp", "MP"),
		get_term("agi", "AGI"), get_term("luck", "LUK"),
		get_term("m_def", "MDF"),
	]
	var missing_stats: Array[String] = []
	for i in range(mini(req_stats.size(), stat_keys.size())):
		var rv := int(req_stats[i])
		if rv != 0xFFFF and int(hero.get(stat_keys[i], 0)) < rv:
			missing_stats.append("%s %d" % [stat_labels[i], rv])
	var stats_ok := missing_stats.is_empty()

	var req_item := int(cls_info.get("req_item_id", 0))
	var item_ok := (req_item <= 0) or has_item_including_equipped(req_item)

	var raw_sw := int(cls_info.get("req_switch_id", 0xFFFF))
	var req_sw := raw_sw if (raw_sw != 0xFFFF and raw_sw > 0) else 0
	var switch_ok := (req_sw <= 0) or get_switch(req_sw)

	var can_learn_with_auto := hero_eligible and level_ok and prev_skill_ok and stats_ok
	var can_learn_now := can_learn_with_auto and item_ok and switch_ok

	var summary := "OK"
	if not hero_eligible:
		summary = "Ineligible"
	elif not level_ok:
		summary = "Need Lv.%d" % req_lv if req_lv != 255 else "Lv Disabled"
	elif not prev_skill_ok:
		var prev_name := String(classes_by_id.get(req_prev, {}).get("name", "Skill#%d" % req_prev))
		summary = "Need %s" % prev_name
	elif not stats_ok:
		summary = "Need %s" % missing_stats[0]
	elif not can_learn_now:
		var auto_parts: PackedStringArray = PackedStringArray()
		if req_item > 0 and not item_ok:
			var iname := String(items_by_id.get(req_item, {}).get("name", "Item#%d" % req_item))
			auto_parts.append("+%s" % iname)
		if req_sw > 0 and not switch_ok:
			auto_parts.append("+SW#%d" % req_sw)
		summary = "Auto: %s" % ", ".join(auto_parts)

	return {
		"valid": true,
		"hero_eligible": hero_eligible,
		"req_level": req_lv,
		"level_ok": level_ok,
		"req_prev_skill_id": req_prev,
		"prev_skill_ok": prev_skill_ok,
		"missing_stats": missing_stats,
		"stats_ok": stats_ok,
		"req_item_id": req_item,
		"item_ok": item_ok,
		"req_switch_id": req_sw,
		"switch_ok": switch_ok,
		"can_learn_now": can_learn_now,
		"can_learn_with_auto_prereqs": can_learn_with_auto,
		"summary": summary,
	}


func debug_learn_hero_skill(hero_id: int, skill_id: int, auto_satisfy_item_and_switch: bool = true) -> Dictionary:
	var hero := get_or_create_roster_hero(hero_id)
	var cond := evaluate_hero_skill_conditions(hero, skill_id)
	if not bool(cond.get("valid", false)):
		return {"ok": false, "reason": "Invalid skill.", "added_item_id": 0, "activated_switch_id": 0}
	if not bool(cond.get("can_learn_with_auto_prereqs", false)):
		return {"ok": false, "reason": String(cond.get("summary", "Conditions not met")), "added_item_id": 0, "activated_switch_id": 0}
	var req_item := int(cond.get("req_item_id", 0))
	var req_sw := int(cond.get("req_switch_id", 0))
	var item_ok := bool(cond.get("item_ok", true))
	var switch_ok := bool(cond.get("switch_ok", true))
	if not auto_satisfy_item_and_switch and (not item_ok or not switch_ok):
		return {"ok": false, "reason": String(cond.get("summary", "Missing item/switch")), "added_item_id": 0, "activated_switch_id": 0}

	var added_item_id := 0
	var activated_switch_id := 0
	if req_item > 0 and not item_ok:
		add_item(req_item, 1)
		added_item_id = req_item
	if req_sw > 0 and not switch_ok:
		set_switch(req_sw, true)
		activated_switch_id = req_sw

	change_hero_skill(hero_id, skill_id)
	mark_debug_tainted("hero_skill")
	var cls_name := String(classes_by_id.get(skill_id, {}).get("name", "Skill#%d" % skill_id))
	var extras: PackedStringArray = PackedStringArray()
	if added_item_id > 0:
		extras.append("+%s" % String(items_by_id.get(added_item_id, {}).get("name", "Item#%d" % added_item_id)))
	if activated_switch_id > 0:
		extras.append("+SW#%d" % activated_switch_id)
	var msg := "Learned %s" % cls_name
	if not extras.is_empty():
		msg += " (%s)" % ", ".join(extras)
	return {
		"ok": true,
		"reason": msg,
		"added_item_id": added_item_id,
		"activated_switch_id": activated_switch_id,
	}


func debug_set_hero_skill_level(hero_id: int, skill_id: int, skill_level: int) -> void:
	if skill_id <= 0:
		return
	var lv := clampi(skill_level, 1, 99)
	var cls_info: Dictionary = classes_by_id.get(skill_id, {})
	var satks: Array = cls_info.get("s_atk_learns_by_lv", cls_info.get("s_atk_learns", []))
	var updated := false
	for target in _get_hero_targets(hero_id):
		var s_lvs: Variant = target.get("skill_levels", {})
		if typeof(s_lvs) != TYPE_DICTIONARY:
			s_lvs = {}
			target["skill_levels"] = s_lvs
		(s_lvs as Dictionary)[str(skill_id)] = lv
		if is_game_system_enabled(SYS_FLAG_SKILL):
			var mgs: Array = target.get("magics", [])
			for lv_idx in range(mini(lv, satks.size())):
				var smid := int(satks[lv_idx])
				if smid > 0 and not mgs.has(smid):
					mgs.append(smid)
		updated = true
	if updated:
		mark_debug_tainted("hero_skill_level")
		party_changed.emit(party)


func capture_battle_test_snapshot() -> Dictionary:
	var roster_copy: Dictionary = {}
	for k in hero_roster.keys():
		roster_copy[int(k)] = (hero_roster[k] as Dictionary).duplicate(true)
	var party_ids: Array[int] = []
	var party_copy: Array[Dictionary] = []
	for member in party:
		party_ids.append(int(member.get("id", 0)))
		party_copy.append(member.duplicate(true))
	return {
		"hero_roster": roster_copy,
		"party_ids": party_ids,
		"party_copy": party_copy,
		"inventory": inventory.duplicate(true),
		"currency": currency,
		"last_battle_won": last_battle_won,
		"prohibit_escape": prohibit_escape,
	}


func restore_battle_test_snapshot(snap: Dictionary) -> void:
	if snap.is_empty():
		return
	hero_roster.clear()
	var rc: Dictionary = snap.get("hero_roster", {})
	for k in rc.keys():
		hero_roster[int(k)] = (rc[k] as Dictionary).duplicate(true)
	party.clear()
	var pcopy: Array = snap.get("party_copy", [])
	for raw_m in pcopy:
		var m := (raw_m as Dictionary).duplicate(true)
		var hid := int(m.get("id", 0))
		if hid > 0:
			hero_roster[hid] = m
			party.append(hero_roster[hid] as Dictionary)
		else:
			party.append(m)
	inventory = (snap.get("inventory", {}) as Dictionary).duplicate(true)
	currency = int(snap.get("currency", currency))
	last_battle_won = bool(snap.get("last_battle_won", true))
	prohibit_escape = bool(snap.get("prohibit_escape", false))
	currency_changed.emit(currency)
	party_changed.emit(party)


func _ensure_map_entries_index() -> void:
	if not _map_entries_cache.is_empty():
		return
	var by_map: Dictionary = {}
	var add_entry := func(mid: int, tx: int, ty: int, facing: int, label: String) -> void:
		if mid <= 0:
			return
		if not by_map.has(mid):
			by_map[mid] = []
		var arr: Array = by_map[mid]
		for existing in arr:
			var ed := existing as Dictionary
			if int(ed.get("x", -1)) == tx and int(ed.get("y", -1)) == ty:
				return
		arr.append({
			"x": maxi(0, tx),
			"y": maxi(0, ty),
			"facing": facing,
			"label": label,
		})

	if not startup.is_empty():
		add_entry.call(
			int(startup.get("map_id", 1)),
			int(startup.get("x", 0)),
			int(startup.get("y", 0)),
			int(startup.get("facing", 2)),
			"Game Start"
		)

	for raw_fid in field_maps_by_id.keys():
		var fm: Dictionary = field_maps_by_id[raw_fid]
		var fname := String(fm.get("name", "Field#%d" % int(raw_fid)))
		for raw_t in fm.get("towns", []):
			if typeof(raw_t) != TYPE_DICTIONARY:
				continue
			var td := raw_t as Dictionary
			var dmid := int(td.get("dest_map_id", 0))
			if dmid > 0:
				var tname := String(td.get("name", fname))
				add_entry.call(dmid, int(td.get("dest_x", 0)), int(td.get("dest_y", 0)), 2, "Field: %s" % tname)

	var rx := RegEx.new()
	rx.compile("change_map\\(\\s*([A-Za-z0-9_.]+)\\s*,\\s*Vector2i\\(\\s*(-?\\d+)\\s*,\\s*(-?\\d+)\\s*\\)")
	var dir_ids := map_directory.keys()
	dir_ids.sort()
	for raw_mid in dir_ids:
		var mid := int(raw_mid)
		var info: Dictionary = map_directory[raw_mid]
		var ex := int(info.get("escape_x", -1))
		var ey := int(info.get("escape_y", -1))
		if ex >= 0 and ey >= 0:
			add_entry.call(mid, ex, ey, 2, "Escape Point")
		var src_name := String(info.get("name", "Map#%02d" % mid))
		var spath := String(info.get("script_path", ""))
		if not spath.is_empty() and FileAccess.file_exists(spath):
			var sf := FileAccess.open(spath, FileAccess.READ)
			if sf != null:
				var txt := sf.get_as_text()
				sf.close()
				for m in rx.search_all(txt):
					var dst_mid := resolve_id_expr(m.get_string(1), -1)
					if dst_mid <= 0:
						continue
					var dx := int(m.get_string(2))
					var dy := int(m.get_string(3))
					add_entry.call(dst_mid, dx, dy, -1, "From %s" % src_name)
		var sc_path := String(info.get("scene_path", ""))
		if not sc_path.is_empty() and FileAccess.file_exists(sc_path):
			_scan_scene_warp_entries(sc_path, src_name, add_entry)

	_map_entries_cache = by_map


func _flush_warp_entry(in_node: bool, is_warp_node: bool, is_field_warp: bool, target_map_id: int, target_tile: Vector2i, has_target_tile: bool, src_name: String, add_entry: Callable) -> void:
	if in_node and is_warp_node and not is_field_warp and target_map_id > 0:
		add_entry.call(target_map_id, target_tile.x if has_target_tile else 0, target_tile.y if has_target_tile else 0, -1, "From %s" % src_name)


func _scan_scene_warp_entries(scene_path: String, src_name: String, add_entry: Callable) -> void:
	var sf := FileAccess.open(scene_path, FileAccess.READ)
	if sf == null:
		return
	var txt := sf.get_as_text()
	sf.close()
	var warp_ext_ids: Dictionary = {}
	var rx_ext := RegEx.new()
	rx_ext.compile("^\\[ext_resource\\s+.*?path=\"([^\"]+)\".*?id=\"([^\"]+)\"")
	var rx_inst := RegEx.new()
	rx_inst.compile("instance=ExtResource\\(\"([^\"]+)\"\\)")
	var rx_scr := RegEx.new()
	rx_scr.compile("^script\\s*=\\s*ExtResource\\(\"([^\"]+)\"\\)")
	var rx_tmid := RegEx.new()
	rx_tmid.compile("^target_map_id\\s*=\\s*(-?\\d+)")
	var rx_ttile := RegEx.new()
	rx_ttile.compile("^target_tile\\s*=\\s*Vector2i\\(\\s*(-?\\d+)\\s*,\\s*(-?\\d+)\\s*\\)")

	var in_node := false
	var is_warp_node := false
	var is_field_warp := false
	var target_map_id := -1
	var target_tile := Vector2i.ZERO
	var has_target_tile := false

	for raw_line in txt.split("\n"):
		var sline := raw_line.strip_edges()
		if sline.begins_with("[ext_resource"):
			var me := rx_ext.search(sline)
			if me != null:
				var p := me.get_string(1)
				if p.ends_with("/WarpDoor.tscn") or p.ends_with("/WarpDoor.gd"):
					warp_ext_ids[me.get_string(2)] = true
			continue
		if sline.begins_with("[node "):
			_flush_warp_entry(in_node, is_warp_node, is_field_warp, target_map_id, target_tile, has_target_tile, src_name, add_entry)
			in_node = true
			is_warp_node = false
			is_field_warp = false
			target_map_id = -1
			target_tile = Vector2i.ZERO
			has_target_tile = false
			var mi := rx_inst.search(sline)
			if mi != null and warp_ext_ids.has(mi.get_string(1)):
				is_warp_node = true
			continue
		if sline.begins_with("["):
			_flush_warp_entry(in_node, is_warp_node, is_field_warp, target_map_id, target_tile, has_target_tile, src_name, add_entry)
			in_node = false
			is_warp_node = false
			continue
		if not in_node:
			continue
		var ms := rx_scr.search(sline)
		if ms != null and warp_ext_ids.has(ms.get_string(1)):
			is_warp_node = true
		elif is_warp_node:
			if sline.begins_with("is_field_warp") and sline.ends_with("true"):
				is_field_warp = true
			else:
				var mt := rx_tmid.search(sline)
				if mt != null:
					target_map_id = int(mt.get_string(1))
				else:
					var mp := rx_ttile.search(sline)
					if mp != null:
						target_tile = Vector2i(int(mp.get_string(1)), int(mp.get_string(2)))
						has_target_tile = true
	_flush_warp_entry(in_node, is_warp_node, is_field_warp, target_map_id, target_tile, has_target_tile, src_name, add_entry)


func get_map_entry_locations(map_id: int) -> Array[Dictionary]:
	_ensure_map_entries_index()
	var res: Array[Dictionary] = []
	var raw_arr: Variant = _map_entries_cache.get(map_id, [])
	if typeof(raw_arr) == TYPE_ARRAY:
		for item in (raw_arr as Array):
			if typeof(item) == TYPE_DICTIONARY:
				res.append((item as Dictionary).duplicate())
	if res.is_empty():
		res.append({"x": 1, "y": 1, "facing": 2, "label": "Default"})
	return res


func _ensure_map_switches_index() -> void:
	if not _map_switches_cache.is_empty():
		return
	var maps_out: Array[Dictionary] = []
	var fields_out: Array[Dictionary] = []
	var max_sw := 0
	var max_tr := 0

	var rx_sw_call := RegEx.new()
	rx_sw_call.compile("GameRegistry\\.(?:set_switch|get_switch)\\(\\s*([A-Za-z0-9_.]+)")
	var rx_rng_call := RegEx.new()
	rx_rng_call.compile("GameRegistry\\.set_switch_range\\(\\s*([A-Za-z0-9_.]+)\\s*,\\s*([A-Za-z0-9_.]+)")
	var rx_tr_call := RegEx.new()
	rx_tr_call.compile("GameRegistry\\.(?:set_treasure_switch|get_treasure_switch)\\(\\s*([A-Za-z0-9_.]+)")
	var rx_cond_sw := RegEx.new()
	rx_cond_sw.compile("\"switch_id\"\\s*:\\s*(\\d+)")

	var dir_ids := map_directory.keys()
	dir_ids.sort()
	for raw_mid in dir_ids:
		var mid := int(raw_mid)
		var info: Dictionary = map_directory[raw_mid]
		var mname := String(info.get("name", "Map#%02d" % mid))
		var spath := String(info.get("script_path", ""))
		var sw_set: Dictionary = {}
		var tr_set: Dictionary = {}
		if not spath.is_empty() and FileAccess.file_exists(spath):
			var sf := FileAccess.open(spath, FileAccess.READ)
			if sf != null:
				var txt := sf.get_as_text()
				sf.close()
				var parsed_events := false
				for raw_line in txt.split("\n"):
					var sline := raw_line.strip_edges()
					if sline.begins_with("const INTRO_DEFS"):
						var eq_i := sline.find("=")
						if eq_i >= 0:
							var intro_v: Variant = JSON.parse_string(sline.substr(eq_i + 1).strip_edges())
							if typeof(intro_v) == TYPE_ARRAY:
								for raw_ipg in (intro_v as Array):
									if typeof(raw_ipg) != TYPE_DICTIONARY:
										continue
									for raw_ic in (raw_ipg as Dictionary).get("conditions", []):
										if typeof(raw_ic) != TYPE_DICTIONARY:
											continue
										var ic := raw_ic as Dictionary
										var ict := String(ic.get("type", ""))
										if ict in ["switch_on", "switch_off", "switch"]:
											var icid := int(ic.get("switch_id", ic.get("id", 0)))
											if icid > 0:
												sw_set[icid] = true
					elif sline.begins_with("const EVENT_DEFS"):
						var eq_e := sline.find("=")
						if eq_e >= 0:
							var evs_v: Variant = JSON.parse_string(sline.substr(eq_e + 1).strip_edges())
							if typeof(evs_v) == TYPE_ARRAY:
								parsed_events = true
								for raw_ev in (evs_v as Array):
									if typeof(raw_ev) != TYPE_DICTIONARY:
										continue
									var ev_d := raw_ev as Dictionary
									var is_tr := bool(ev_d.get("is_treasure", false))
									for raw_pg in ev_d.get("pages", []):
										if typeof(raw_pg) != TYPE_DICTIONARY:
											continue
										for raw_c in (raw_pg as Dictionary).get("conditions", []):
											if typeof(raw_c) != TYPE_DICTIONARY:
												continue
											var c := raw_c as Dictionary
											var ctype := String(c.get("type", ""))
											if not (ctype in ["switch_on", "switch_off", "switch", "treasure_switch"]):
												continue
											var cid := int(c.get("switch_id", c.get("id", 0)))
											if cid <= 0:
												continue
											if ctype == "treasure_switch" or is_tr:
												tr_set[cid] = true
											else:
												sw_set[cid] = true
				if not parsed_events:
					for mc in rx_cond_sw.search_all(txt):
						var cid2 := int(mc.get_string(1))
						if cid2 > 0:
							sw_set[cid2] = true
				for ms in rx_sw_call.search_all(txt):
					var sid := resolve_id_expr(ms.get_string(1), 0)
					if sid > 0:
						sw_set[sid] = true
				for mr in rx_rng_call.search_all(txt):
					var s_id := resolve_id_expr(mr.get_string(1), 0)
					var e_id := resolve_id_expr(mr.get_string(2), 0)
					if s_id > 0 and e_id >= s_id and (e_id - s_id) <= 256:
						for rid in range(s_id, e_id + 1):
							if rid > 0:
								sw_set[rid] = true
					else:
						if s_id > 0:
							sw_set[s_id] = true
						if e_id > 0:
							sw_set[e_id] = true
				for mt in rx_tr_call.search_all(txt):
					var tid := resolve_id_expr(mt.get_string(1), 0)
					if tid > 0:
						tr_set[tid] = true
		var sc_path := String(info.get("scene_path", ""))
		if not sc_path.is_empty() and FileAccess.file_exists(sc_path):
			_scan_scene_switches(sc_path, sw_set, tr_set)
		var sw_arr: Array[int] = []
		for k in sw_set.keys():
			var ik := int(k)
			sw_arr.append(ik)
			max_sw = maxi(max_sw, ik)
		sw_arr.sort()
		var tr_arr: Array[int] = []
		for k in tr_set.keys():
			var itk := int(k)
			tr_arr.append(itk)
			max_tr = maxi(max_tr, itk)
		tr_arr.sort()
		maps_out.append({
			"map_id": mid,
			"map_name": mname,
			"switches": sw_arr,
			"treasure_switches": tr_arr,
		})

	var fids := field_maps_by_id.keys()
	fids.sort()
	for raw_fid in fids:
		var fid := int(raw_fid)
		var fm: Dictionary = field_maps_by_id[raw_fid]
		var f_sw: Dictionary = {}
		for raw_t in fm.get("towns", []):
			if typeof(raw_t) == TYPE_DICTIONARY:
				var asw := int((raw_t as Dictionary).get("appear_switch", 0))
				if asw > 0:
					f_sw[asw] = true
		for raw_p in fm.get("paths", []):
			if typeof(raw_p) == TYPE_DICTIONARY:
				var pd := raw_p as Dictionary
				var ap := int(pd.get("appear_switch", 0))
				var mp := int(pd.get("move_switch", 0))
				if ap > 0:
					f_sw[ap] = true
				if mp > 0:
					f_sw[mp] = true
		var f_arr: Array[int] = []
		for k in f_sw.keys():
			var ik2 := int(k)
			f_arr.append(ik2)
			max_sw = maxi(max_sw, ik2)
		f_arr.sort()
		if not f_arr.is_empty():
			fields_out.append({
				"field_id": fid,
				"field_name": String(fm.get("name", "Field#%d" % fid)),
				"switches": f_arr,
			})

	_map_switches_cache = {
		"maps": maps_out,
		"fields": fields_out,
		"max_switch_id": max_sw,
		"max_treasure_switch_id": max_tr,
	}


func get_all_map_switches_index() -> Dictionary:
	_ensure_map_switches_index()
	return _map_switches_cache


func _record_cond_array_switches(conds_json: String, is_tr: bool, sw_set: Dictionary, tr_set: Dictionary) -> void:
	var parsed: Variant = JSON.parse_string(conds_json)
	if typeof(parsed) != TYPE_ARRAY:
		return
	for raw_c in (parsed as Array):
		if typeof(raw_c) != TYPE_DICTIONARY:
			continue
		var c := raw_c as Dictionary
		var ctype := String(c.get("type", ""))
		if not (ctype in ["switch_on", "switch_off", "switch", "treasure_switch"]):
			continue
		var cid := int(c.get("switch_id", c.get("id", 0)))
		if cid <= 0:
			continue
		if ctype == "treasure_switch" or is_tr:
			tr_set[cid] = true
		else:
			sw_set[cid] = true


func _flush_scene_switch_section(
	section: String,
	cur_sub_id: String,
	cur_sub_is_page: bool,
	cur_sub_conds: Array[String],
	sub_page_conds: Dictionary,
	cur_node_is_treasure: bool,
	cur_node_conds: Array[String],
	cur_node_page_refs: Array[String],
	cur_node_sw_ids: Array[int],
	cur_node_tr_ids: Array[int],
	sw_set: Dictionary,
	tr_set: Dictionary
) -> void:
	if section == "sub" and cur_sub_is_page and not cur_sub_id.is_empty():
		sub_page_conds[cur_sub_id] = cur_sub_conds.duplicate()
	elif section == "node":
		for tr_id in cur_node_tr_ids:
			if tr_id > 0:
				tr_set[tr_id] = true
		for sw_id in cur_node_sw_ids:
			if sw_id > 0:
				sw_set[sw_id] = true
		for cjson in cur_node_conds:
			_record_cond_array_switches(cjson, cur_node_is_treasure, sw_set, tr_set)
		for pref in cur_node_page_refs:
			var pconds_v: Variant = sub_page_conds.get(pref, [])
			if typeof(pconds_v) == TYPE_ARRAY:
				for pcjson in (pconds_v as Array):
					_record_cond_array_switches(String(pcjson), cur_node_is_treasure, sw_set, tr_set)


func _scan_scene_switches(scene_path: String, sw_set: Dictionary, tr_set: Dictionary) -> void:
	var sf := FileAccess.open(scene_path, FileAccess.READ)
	if sf == null:
		return
	var txt := sf.get_as_text()
	sf.close()
	var treasure_ext_ids: Dictionary = {}
	var page_ext_ids: Dictionary = {}
	var sub_page_conds: Dictionary = {}

	var rx_ext := RegEx.new()
	rx_ext.compile("^\\[ext_resource\\s+.*?path=\"([^\"]+)\".*?id=\"([^\"]+)\"")
	var rx_sub := RegEx.new()
	rx_sub.compile("^\\[sub_resource\\s+.*?id=\"([^\"]+)\"")
	var rx_inst := RegEx.new()
	rx_inst.compile("instance=ExtResource\\(\"([^\"]+)\"\\)")
	var rx_scr := RegEx.new()
	rx_scr.compile("^script\\s*=\\s*ExtResource\\(\"([^\"]+)\"\\)")
	var rx_subref := RegEx.new()
	rx_subref.compile("SubResource\\(\"([^\"]+)\"\\)")
	var rx_int_prop := RegEx.new()
	rx_int_prop.compile("^(treasure_switch_id|set_switch_id|clear_switch_id)\\s*=\\s*(-?\\d+)")

	var section := "" # "" | "sub" | "node"
	var cur_sub_id := ""
	var cur_sub_is_page := false
	var cur_sub_conds: Array[String] = []
	var cur_node_is_treasure := false
	var cur_node_conds: Array[String] = []
	var cur_node_page_refs: Array[String] = []
	var cur_node_sw_ids: Array[int] = []
	var cur_node_tr_ids: Array[int] = []

	for raw_line in txt.split("\n"):
		var sline := raw_line.strip_edges()
		if sline.begins_with("[ext_resource"):
			_flush_scene_switch_section(section, cur_sub_id, cur_sub_is_page, cur_sub_conds, sub_page_conds, cur_node_is_treasure, cur_node_conds, cur_node_page_refs, cur_node_sw_ids, cur_node_tr_ids, sw_set, tr_set)
			section = ""
			var me := rx_ext.search(sline)
			if me != null:
				var p := me.get_string(1)
				var eid := me.get_string(2)
				if p.ends_with("/TreasureChest.tscn") or p.ends_with("/TreasureChest.gd"):
					treasure_ext_ids[eid] = true
				elif p.ends_with("/ShinbunEventPage.gd"):
					page_ext_ids[eid] = true
			continue
		if sline.begins_with("[sub_resource"):
			_flush_scene_switch_section(section, cur_sub_id, cur_sub_is_page, cur_sub_conds, sub_page_conds, cur_node_is_treasure, cur_node_conds, cur_node_page_refs, cur_node_sw_ids, cur_node_tr_ids, sw_set, tr_set)
			section = "sub"
			cur_sub_is_page = false
			cur_sub_conds = []
			var msub := rx_sub.search(sline)
			cur_sub_id = msub.get_string(1) if msub != null else ""
			continue
		if sline.begins_with("[node "):
			_flush_scene_switch_section(section, cur_sub_id, cur_sub_is_page, cur_sub_conds, sub_page_conds, cur_node_is_treasure, cur_node_conds, cur_node_page_refs, cur_node_sw_ids, cur_node_tr_ids, sw_set, tr_set)
			section = "node"
			cur_node_is_treasure = false
			cur_node_conds = []
			cur_node_page_refs = []
			cur_node_sw_ids = []
			cur_node_tr_ids = []
			var mi := rx_inst.search(sline)
			if mi != null and treasure_ext_ids.has(mi.get_string(1)):
				cur_node_is_treasure = true
			continue
		if sline.begins_with("["):
			_flush_scene_switch_section(section, cur_sub_id, cur_sub_is_page, cur_sub_conds, sub_page_conds, cur_node_is_treasure, cur_node_conds, cur_node_page_refs, cur_node_sw_ids, cur_node_tr_ids, sw_set, tr_set)
			section = ""
			continue
		if section == "sub":
			var ms := rx_scr.search(sline)
			if ms != null and page_ext_ids.has(ms.get_string(1)):
				cur_sub_is_page = true
			elif sline.begins_with("conditions ="):
				cur_sub_conds.append(sline.substr(sline.find("=") + 1).strip_edges())
		elif section == "node":
			var ms2 := rx_scr.search(sline)
			if ms2 != null and treasure_ext_ids.has(ms2.get_string(1)):
				cur_node_is_treasure = true
			elif sline == "is_treasure = true":
				cur_node_is_treasure = true
			elif sline.begins_with("conditions =") or sline.begins_with("closed_conditions =") or sline.begins_with("opened_extra_conditions ="):
				cur_node_conds.append(sline.substr(sline.find("=") + 1).strip_edges())
			elif sline.begins_with("pages ="):
				for mref in rx_subref.search_all(sline):
					cur_node_page_refs.append(mref.get_string(1))
			else:
				var mip := rx_int_prop.search(sline)
				if mip != null:
					var prop_name := mip.get_string(1)
					var pval := int(mip.get_string(2))
					if prop_name == "treasure_switch_id":
						cur_node_tr_ids.append(pval)
					else:
						cur_node_sw_ids.append(pval)
	_flush_scene_switch_section(section, cur_sub_id, cur_sub_is_page, cur_sub_conds, sub_page_conds, cur_node_is_treasure, cur_node_conds, cur_node_page_refs, cur_node_sw_ids, cur_node_tr_ids, sw_set, tr_set)
