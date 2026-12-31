@tool
class_name FlagRegistryResource
extends Resource
## Editable Godot Inspector registry mapping legacy switch IDs to semantic keys and scopes.

const _FlagDef := preload("res://addons/shinbun_runtime/resources/FlagDefinition.gd")

@export var flags: Array[_FlagDef] = []:
	set(val):
		flags = val
		invalidate_cache()

var _by_key: Dictionary = {}
var _by_switch_id: Dictionary = {}
var _by_treasure_id: Dictionary = {}
var _cache_valid: bool = false


func invalidate_cache() -> void:
	_cache_valid = false
	_by_key.clear()
	_by_switch_id.clear()
	_by_treasure_id.clear()


func _ensure_cache() -> void:
	if _cache_valid:
		return
	_by_key.clear()
	_by_switch_id.clear()
	_by_treasure_id.clear()
	for entry in flags:
		if entry == null:
			continue
		var k := String(entry.key)
		if not k.is_empty():
			_by_key[k] = entry
		var fid := int(entry.id)
		if fid >= 0:
			if String(entry.flag_namespace) == "treasure":
				_by_treasure_id[fid] = entry
			else:
				_by_switch_id[fid] = entry
	_cache_valid = true


func get_by_key(key: String) -> Resource:
	if key.is_empty():
		return null
	_ensure_cache()
	return _by_key.get(key, null) as Resource


func get_by_id(flag_id: int, is_treasure: bool = false) -> Resource:
	_ensure_cache()
	var table: Dictionary = _by_treasure_id if is_treasure else _by_switch_id
	return table.get(flag_id, null) as Resource


func get_key_for_id(flag_id: int, is_treasure: bool = false) -> String:
	var def := get_by_id(flag_id, is_treasure)
	return String(def.key) if def != null else ""


func has_key(key: String) -> bool:
	return get_by_key(key) != null


func get_flags_by_scope(scope: String) -> Array:
	_ensure_cache()
	var out: Array = []
	for entry in flags:
		if entry != null and String(entry.scope) == scope:
			out.append(entry)
	return out


static func _namespace_rank(ns: String) -> int:
	match ns:
		"switch":
			return 0
		"treasure":
			return 1
		"custom":
			return 2
	return 3


func sort_flags_deterministically() -> void:
	flags.sort_custom(func(a: _FlagDef, b: _FlagDef) -> bool:
		if a == null and b == null:
			return false
		if a == null:
			return false
		if b == null:
			return true
		var ra := _namespace_rank(String(a.flag_namespace))
		var rb := _namespace_rank(String(b.flag_namespace))
		if ra != rb:
			return ra < rb
		if int(a.id) != int(b.id):
			return int(a.id) < int(b.id)
		return String(a.key) < String(b.key)
	)
	invalidate_cache()


func rename_flag_key(def: Resource, new_key: String) -> Dictionary:
	if def == null:
		return {"ok": false, "error": "No flag selected."}
	var trimmed := new_key.strip_edges()
	if trimmed.is_empty():
		return {"ok": false, "error": "Flag key cannot be empty."}
	for entry in flags:
		if entry != null and entry != def and String(entry.key) == trimmed:
			return {"ok": false, "error": "Flag key '%s' already exists." % trimmed}
	def.set("key", trimmed)
	invalidate_cache()
	return {"ok": true, "key": trimmed}


func set_flag_description(def: Resource, new_description: String) -> bool:
	if def == null:
		return false
	def.set("description", new_description)
	invalidate_cache()
	return true


func add_custom_flag(key: String, description: String = "", scope: String = "custom") -> Dictionary:
	var trimmed := key.strip_edges()
	if trimmed.is_empty():
		return {"ok": false, "error": "Flag key cannot be empty."}
	for entry in flags:
		if entry != null and String(entry.key) == trimmed:
			return {"ok": false, "error": "Flag key '%s' already exists." % trimmed}
	var def := _FlagDef.new()
	def.id = -1
	def.flag_namespace = "custom"
	def.key = trimmed
	def.scope = scope if not scope.strip_edges().is_empty() else "custom"
	def.owner_map_id = -1
	def.owner_event_id = -1
	def.description = description
	def.references = []
	flags.append(def)
	sort_flags_deterministically()
	return {"ok": true, "flag": def}


func remove_custom_flag(key: String) -> bool:
	var trimmed := key.strip_edges()
	if trimmed.is_empty():
		return false
	for i in range(flags.size()):
		var entry := flags[i]
		if entry != null and String(entry.key) == trimmed:
			if int(entry.id) >= 0:
				return false
			flags.remove_at(i)
			invalidate_cache()
			return true
	return false
