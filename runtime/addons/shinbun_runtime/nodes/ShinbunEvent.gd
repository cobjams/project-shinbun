@tool
@icon("res://addons/shinbun_runtime/icons/shinbun_event.svg")
class_name ShinbunEvent
extends Area2D
## Base scene-tree event node for decentralized PS1 RPG Maker map events.

signal event_triggered(page_index: int)
signal event_finished(page_index: int)

const _ShinbunEventPage := preload("res://addons/shinbun_runtime/resources/ShinbunEventPage.gd")
const _EventCondition := preload("res://addons/shinbun_runtime/resources/EventCondition.gd")
const _SpritePreviewHelper := preload("res://addons/shinbun_runtime/editor/SpritePreviewHelper.gd")

@export_group("Event Identity")
@export var event_index: int = -1
@export var event_id: int = 0
@export var is_treasure: bool = false
@export var is_overlay: bool = false
@export var is_clone: bool = false
@export var master_index: int = -1

@export_group("Pages")
@export var pages: Array[_ShinbunEventPage] = []:
	set(val):
		if Engine.is_editor_hint():
			_disconnect_page_signals()
		pages = val
		if Engine.is_editor_hint():
			_connect_page_signals()
			queue_redraw()

@export_group("Editor")
@export var snap_to_grid_in_editor: bool = true

var _snapping_position: bool = false
var _connected_pages: Array[_ShinbunEventPage] = []
var _editor_preview_texture: Texture2D = null


static func snap_position_to_grid(pos: Vector2, step: Vector2i = Vector2i(24, 24)) -> Vector2:
	var sx := float(maxi(1, step.x))
	var sy := float(maxi(1, step.y))
	return Vector2(round(pos.x / sx) * sx, round(pos.y / sy) * sy)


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


static func condition_to_dict(raw_c: Variant) -> Dictionary:
	if typeof(raw_c) == TYPE_DICTIONARY:
		return (raw_c as Dictionary).duplicate(true)
	if raw_c is Object and (raw_c as Object).has_method("to_dict"):
		var res: Variant = (raw_c as Object).call("to_dict")
		if typeof(res) == TYPE_DICTIONARY:
			return res as Dictionary
	return {}


static func conditions_to_dicts(conds: Array) -> Array:
	var out: Array = []
	for raw_c in conds:
		var d := condition_to_dict(raw_c)
		if not d.is_empty():
			out.append(d)
	return out


static func dicts_to_conditions(raw_list: Array) -> Array[_EventCondition]:
	var out: Array[_EventCondition] = []
	for raw_c in raw_list:
		if raw_c is _EventCondition:
			out.append(raw_c as _EventCondition)
		elif typeof(raw_c) == TYPE_DICTIONARY:
			out.append(_EventCondition.from_dict(raw_c as Dictionary))
	return out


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
		"conditions": conditions_to_dicts(p_conditions),
		"func_name": p_handler_method,
	}


static func _collect_condition_switches(
	conds: Array,
	target_is_treasure: bool,
	sw_set: Dictionary,
	tr_set: Dictionary,
	fk_set: Dictionary = {}
) -> void:
	for raw_c in conds:
		var c := condition_to_dict(raw_c)
		if c.is_empty():
			continue
		var ctype := String(c.get("type", ""))
		if ctype == "flag_on" or ctype == "flag_off":
			var fkey := String(c.get("flag_key", ""))
			if not fkey.is_empty():
				fk_set[fkey] = true
			continue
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


static func _sorted_string_keys(bucket: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for k in bucket.keys():
		var sk := String(k)
		if not sk.is_empty():
			out.append(sk)
	out.sort()
	return out


func _get_game_registry() -> Node:
	var tree := get_tree()
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("GameRegistry")


func _collect_flag_key_ref(flag_key: String, sw_set: Dictionary, tr_set: Dictionary, fk_set: Dictionary) -> void:
	if flag_key.is_empty():
		return
	fk_set[flag_key] = true
	var reg := _get_game_registry()
	if reg != null and reg.has_method("get_flag_definition_by_key"):
		var def: Variant = reg.call("get_flag_definition_by_key", flag_key)
		if def is Resource:
			var fid := int((def as Resource).get("id"))
			if fid > 0:
				if String((def as Resource).get("flag_namespace")) == "treasure":
					tr_set[fid] = true
				else:
					sw_set[fid] = true


func _build_referenced_switches(
	extra_switches: Array[int] = [],
	extra_treasures: Array[int] = [],
	extra_flag_keys: Array[String] = []
) -> Dictionary:
	var sw_set: Dictionary = {}
	var tr_set: Dictionary = {}
	var fk_set: Dictionary = {}
	for sid in extra_switches:
		if sid > 0:
			sw_set[sid] = true
	for tid in extra_treasures:
		if tid > 0:
			tr_set[tid] = true
	for pg in get_effective_page_dicts():
		var raw_conds: Variant = pg.get("conditions", [])
		if typeof(raw_conds) == TYPE_ARRAY:
			_collect_condition_switches(raw_conds as Array, is_treasure, sw_set, tr_set, fk_set)
	for efk in extra_flag_keys:
		if not efk.is_empty():
			fk_set[efk] = true
	for fk in fk_set.keys():
		_collect_flag_key_ref(String(fk), sw_set, tr_set, fk_set)
	return {
		"switches": _sorted_int_keys(sw_set),
		"treasure_switches": _sorted_int_keys(tr_set),
		"flag_keys": _sorted_string_keys(fk_set),
	}


func get_editor_grid_step() -> Vector2i:
	var cur: Node = get_parent()
	while cur != null:
		if cur.has_meta("shinbun_grid_step"):
			var raw_step: Variant = cur.get_meta("shinbun_grid_step")
			if typeof(raw_step) == TYPE_VECTOR2I:
				var sv := raw_step as Vector2i
				return Vector2i(maxi(1, sv.x), maxi(1, sv.y))
		cur = cur.get_parent()
	return Vector2i(24, 24)


func _is_map_grid_snap_enabled() -> bool:
	var cur: Node = get_parent()
	while cur != null:
		if cur.has_meta("shinbun_grid_snap"):
			return bool(cur.get_meta("shinbun_grid_snap"))
		cur = cur.get_parent()
	return true


func _connect_page_signals() -> void:
	_disconnect_page_signals()
	for pg in pages:
		if pg != null:
			if not pg.changed.is_connected(_on_page_resource_changed):
				pg.changed.connect(_on_page_resource_changed)
			_connected_pages.append(pg)


func _disconnect_page_signals() -> void:
	for pg in _connected_pages:
		if pg != null and is_instance_valid(pg) and pg.changed.is_connected(_on_page_resource_changed):
			pg.changed.disconnect(_on_page_resource_changed)
	_connected_pages.clear()


func _on_page_resource_changed() -> void:
	if Engine.is_editor_hint():
		queue_redraw()


func _enter_tree() -> void:
	if Engine.is_editor_hint():
		queue_redraw()


func _ready() -> void:
	if Engine.is_editor_hint():
		_connect_page_signals()
		set_notify_local_transform(true)
		queue_redraw()


func _exit_tree() -> void:
	_editor_preview_texture = null
	_disconnect_page_signals()


func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED and Engine.is_editor_hint():
		if snap_to_grid_in_editor and not _snapping_position and _is_map_grid_snap_enabled():
			var snapped := snap_position_to_grid(position, get_editor_grid_step())
			if snapped != position:
				_snapping_position = true
				position = snapped
				_snapping_position = false


func get_editor_preview_page_dict() -> Dictionary:
	var pgs := get_effective_page_dicts()
	if pgs.is_empty():
		return {}
	var base_pg: Dictionary = pgs[pgs.size() - 1]
	if String(base_pg.get("sprite_type", "none")) != "none" and not String(base_pg.get("sprite_file", "")).strip_edges().is_empty():
		return base_pg
	for i in range(pgs.size() - 2, -1, -1):
		var pg: Dictionary = pgs[i]
		if String(pg.get("sprite_type", "none")) != "none" and not String(pg.get("sprite_file", "")).strip_edges().is_empty():
			return pg
	return base_pg


func resolve_editor_sprite_preview(texture_override: Texture2D = null) -> Dictionary:
	var pg := get_editor_preview_page_dict()
	if pg.is_empty():
		return _SpritePreviewHelper.resolve_preview_data("none", "", 2, 0, false, texture_override)
	return _SpritePreviewHelper.resolve_preview_data(
		String(pg.get("sprite_type", "none")),
		String(pg.get("sprite_file", "")),
		int(pg.get("initial_facing", 2)),
		int(pg.get("sprite_id", 0)),
		bool(pg.get("is_ghost", false)),
		texture_override
	)


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var col := get_editor_badge_color()
	var rect := Rect2(Vector2.ZERO, Vector2(24.0, 24.0))
	var lbl := get_editor_badge_label()
	var font := ThemeDB.fallback_font
	var preview := resolve_editor_sprite_preview()
	if bool(preview.get("valid", false)):
		_editor_preview_texture = preview.get("texture", null) as Texture2D
		_SpritePreviewHelper.draw_preview_on_canvas(self, preview)
		draw_rect(rect, Color(col.r, col.g, col.b, 0.40), false, 1.0)
		if font != null and not lbl.is_empty():
			var badge_rect := Rect2(Vector2.ZERO, Vector2(9.0, 9.0))
			draw_rect(badge_rect, Color(0.08, 0.10, 0.14, 0.80), true)
			draw_rect(badge_rect, Color(col.r, col.g, col.b, 0.90), false, 1.0)
			draw_string(font, Vector2(2.0, 8.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 7, Color(1.0, 1.0, 1.0, 0.95))
		return
	_editor_preview_texture = null
	draw_rect(rect, Color(col.r, col.g, col.b, 0.14), true)
	draw_rect(rect, Color(col.r, col.g, col.b, 0.80), false, 1.0)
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
	return _build_referenced_switches()


func get_inspector_summary_lines(_page_index: int) -> Array[String]:
	return []
