extends Node
## Central database & unrestricted state registry for PS1 RPG Maker projects.
## Exposes PSX engine settings as editable Godot Inspector properties without
## hardcoded party caps, switch limits, or inventory ceilings.

signal switch_changed(switch_id: int, value: bool)
signal party_changed(party: Array[Dictionary])
signal inventory_changed(item_id: int, count: int)
signal currency_changed(amount: int)
signal system_loaded()

@export_group("Unrestricted Engine Settings")
@export var enforce_ps1_party_cap: bool = false
@export var max_party_members: int = 999
@export var max_inventory_stack: int = 9999
@export var default_currency_name: String = "Change"

@export_group("Database Registries")
@export var terminology: Dictionary = {}
@export var heroes_by_id: Dictionary = {}
@export var classes_by_id: Dictionary = {}
@export var items_by_id: Dictionary = {}
@export var magics_by_id: Dictionary = {}
@export var monsters_by_id: Dictionary = {}
@export var map_directory: Dictionary = {}
@export var title_edit: Dictionary = {}
@export var global_l2_coords: Array = []

var switches: Dictionary = {}
var variables: Dictionary = {}
var party: Array[Dictionary] = []
var inventory: Dictionary = {}
var currency: int = 0
var current_map_id: int = 1
var last_battle_won: bool = true
var disabled_events: Dictionary = {}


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
	terminology = data.get("terminology", {})
	title_edit = data.get("title_edit", {})
	global_l2_coords = data.get("global_l2_coords", [])
	_index_records(heroes_by_id, data.get("heroes", []))
	_index_records(classes_by_id, data.get("classes", []))
	_index_records(items_by_id, data.get("items", []))
	_index_records(magics_by_id, data.get("magics", []))
	_index_records(monsters_by_id, data.get("monsters", []))
	for entry in data.get("map_directory", []):
		if typeof(entry) == TYPE_DICTIONARY and entry.has("map_id"):
			map_directory[int(entry["map_id"])] = entry
	system_loaded.emit()
	return true


func _index_records(target: Dictionary, records: Array) -> void:
	target.clear()
	for rec in records:
		if typeof(rec) == TYPE_DICTIONARY and rec.has("id"):
			target[int(rec["id"])] = rec


func get_term(key: String, fallback: String = "") -> String:
	var value := String(terminology.get(key, "")).strip_edges()
	return value if not value.is_empty() else fallback


func get_switch(switch_id: int) -> bool:
	return bool(switches.get(switch_id, false))


func set_switch(switch_id: int, value: bool) -> void:
	switches[switch_id] = value
	switch_changed.emit(switch_id, value)


func set_switch_range(start_id: int, end_id: int, value: bool) -> void:
	for sid in range(start_id, end_id + 1):
		switches[sid] = value
		switch_changed.emit(sid, value)


func get_item_count(item_id: int) -> int:
	return int(inventory.get(item_id, 0))


func add_item(item_id: int, delta: int = 1) -> void:
	var next_count := clampi(get_item_count(item_id) + delta, 0, max_inventory_stack)
	if next_count == 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = next_count
	inventory_changed.emit(item_id, next_count)


func change_currency(delta: int) -> void:
	currency = maxi(0, currency + delta)
	currency_changed.emit(currency)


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
	party.append(hero_data.duplicate(true))
	party_changed.emit(party)


func remove_party_member(hero_id: int) -> void:
	for idx in range(party.size() - 1, -1, -1):
		if int(party[idx].get("id", -1)) == hero_id:
			party.remove_at(idx)
	party_changed.emit(party)
