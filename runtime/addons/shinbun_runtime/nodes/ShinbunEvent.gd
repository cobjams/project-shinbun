@tool
class_name ShinbunEvent
extends Area2D
## Base scene-tree event node for decentralized PS1 RPG Maker map events.

const _ShinbunEventPage := preload("res://addons/shinbun_runtime/resources/ShinbunEventPage.gd")

@export_group("Event Identity")
@export var event_index: int = -1
@export var event_id: int = 0
@export var is_treasure: bool = false
@export var is_overlay: bool = false
@export var is_clone: bool = false
@export var master_index: int = -1

@export_group("Pages")
@export var pages: Array[_ShinbunEventPage] = []


static func resolve_trigger_byte_for(
	kind: String,
	raw_byte: int,
	dir_mask: int = 0,
	ghost: bool = false
) -> int:
	if raw_byte > 0:
		return raw_byte
	var base := 0
	match kind:
		"touch":
			base = 1
		"check":
			base = 2
		"use_item":
			base = 4
	base |= (dir_mask & 0x78)
	if ghost:
		base |= 0x80
	return base


static func _make_page_dict(
	p_index: int,
	p_sprite_type: String,
	p_sprite_id: int,
	p_sprite_file: String,
	p_initial_facing: int,
	p_move_type: int,
	p_fixed_facing: bool,
	p_is_ghost: bool,
	p_trigger_kind: String,
	p_trigger_byte: int,
	p_trigger_dir_mask: int,
	p_required_item_id: int,
	p_conditions: Array,
	p_handler_method: String = ""
) -> Dictionary:
	return {
		"page_index": p_index,
		"sprite_type": p_sprite_type,
		"sprite_id": p_sprite_id,
		"sprite_file": p_sprite_file,
		"initial_facing": p_initial_facing,
		"move_type": p_move_type,
		"fixed_facing": p_fixed_facing,
		"trigger_kind": p_trigger_kind,
		"trigger_byte": resolve_trigger_byte_for(p_trigger_kind, p_trigger_byte, p_trigger_dir_mask, p_is_ghost),
		"trigger_dir_mask": p_trigger_dir_mask,
		"is_ghost": p_is_ghost,
		"required_item_id": p_required_item_id,
		"conditions": p_conditions.duplicate(true),
		"func_name": p_handler_method,
	}


static func _collect_condition_switches(conds: Array, target_is_treasure: bool, sw_set: Dictionary, tr_set: Dictionary) -> void:
	for raw_c in conds:
		if typeof(raw_c) != TYPE_DICTIONARY:
			continue
		var c := raw_c as Dictionary
		var ctype := String(c.get("type", ""))
		if not (ctype in ["switch_on", "switch_off", "switch", "treasure_switch"]):
			continue
		var cid := int(c.get("switch_id", c.get("id", 0)))
		if cid <= 0:
			continue
		if ctype == "treasure_switch" or target_is_treasure:
			tr_set[cid] = true
		else:
			sw_set[cid] = true


static func _sorted_int_keys(bucket: Dictionary) -> Array[int]:
	var out: Array[int] = []
	for k in bucket.keys():
		var ik := int(k)
		if ik > 0:
			out.append(ik)
	out.sort()
	return out


func _ready() -> void:
	if Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var col := get_editor_badge_color()
	var rect := Rect2(Vector2.ZERO, Vector2(24.0, 24.0))
	draw_rect(rect, Color(col.r, col.g, col.b, 0.14), true)
	draw_rect(rect, Color(col.r, col.g, col.b, 0.80), false, 1.0)
	var lbl := get_editor_badge_label()
	var font := ThemeDB.fallback_font
	if font != null and not lbl.is_empty():
		draw_string(font, Vector2(1.0, 8.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 7, Color(1.0, 1.0, 1.0, 0.90))


func get_event_kind() -> String:
	return "generic"


func get_event_display_tag() -> String:
	return ""


func get_editor_badge_color() -> Color:
	return Color(0.55, 0.72, 0.96, 1.0)


func get_editor_badge_label() -> String:
	return ""


func get_grid_pos(tile_size: int = 24) -> Vector2i:
	var ts := float(maxi(1, tile_size))
	return Vector2i(int(floor(position.x / ts)), int(floor(position.y / ts)))


func get_effective_page_dicts() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for pg in pages:
		if pg != null:
			out.append(pg.to_dict())
	return out


func to_event_def(fallback_index: int = 0) -> Dictionary:
	var gpos := get_grid_pos()
	var resolved_idx := event_index if event_index >= 0 else fallback_index
	return {
		"event_index": resolved_idx,
		"event_id": event_id,
		"x": gpos.x,
		"y": gpos.y,
		"is_treasure": is_treasure,
		"is_overlay": is_overlay,
		"is_clone": is_clone,
		"master_index": master_index,
		"event_kind": get_event_kind(),
		"event_tag": get_event_display_tag(),
		"pages": get_effective_page_dicts(),
	}


func has_custom_page_execution(_page_index: int) -> bool:
	return false


func execute_page(_page_index: int, _map_node: Node2D) -> void:
	pass


func get_referenced_switches() -> Dictionary:
	var sw_set: Dictionary = {}
	var tr_set: Dictionary = {}
	for pg in get_effective_page_dicts():
		var raw_conds: Variant = pg.get("conditions", [])
		if typeof(raw_conds) == TYPE_ARRAY:
			_collect_condition_switches(raw_conds as Array, is_treasure, sw_set, tr_set)
	return {
		"switches": _sorted_int_keys(sw_set),
		"treasure_switches": _sorted_int_keys(tr_set),
	}


func get_inspector_summary_lines(_page_index: int) -> Array[String]:
	return []
