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
