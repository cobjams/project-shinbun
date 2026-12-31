@tool
class_name ShinbunViewportOverlayHelper
extends RefCounted
## Pure-math geometry, drag-handle hit-testing, EncounterZone2D resize logic,
## and WarpDoor target resolution helper for the 2D viewport editor overlay.
## Contains no Editor* class references so it loads cleanly in headless/runtime builds.

enum HandleId {
	NONE = -1,
	TOP_LEFT = 0,
	TOP = 1,
	TOP_RIGHT = 2,
	RIGHT = 3,
	BOTTOM_RIGHT = 4,
	BOTTOM = 5,
	BOTTOM_LEFT = 6,
	LEFT = 7,
}

const CORNER_HANDLES: Array[int] = [
	HandleId.TOP_LEFT,
	HandleId.TOP_RIGHT,
	HandleId.BOTTOM_RIGHT,
	HandleId.BOTTOM_LEFT,
]
const EDGE_HANDLES: Array[int] = [
	HandleId.TOP,
	HandleId.RIGHT,
	HandleId.BOTTOM,
	HandleId.LEFT,
]
const ALL_HANDLES: Array[int] = [
	HandleId.TOP_LEFT,
	HandleId.TOP_RIGHT,
	HandleId.BOTTOM_RIGHT,
	HandleId.BOTTOM_LEFT,
	HandleId.TOP,
	HandleId.RIGHT,
	HandleId.BOTTOM,
	HandleId.LEFT,
]

static var _db_cache: Dictionary = {}


static func clear_cache() -> void:
	_db_cache.clear()


static func get_zone_handle_local_positions(zone_tiles: Vector2i, tile_size: int = 24) -> Dictionary:
	var ts := float(maxi(1, tile_size))
	var w := float(maxi(1, zone_tiles.x)) * ts
	var h := float(maxi(1, zone_tiles.y)) * ts
	return {
		HandleId.TOP_LEFT: Vector2(0.0, 0.0),
		HandleId.TOP: Vector2(w * 0.5, 0.0),
		HandleId.TOP_RIGHT: Vector2(w, 0.0),
		HandleId.RIGHT: Vector2(w, h * 0.5),
		HandleId.BOTTOM_RIGHT: Vector2(w, h),
		HandleId.BOTTOM: Vector2(w * 0.5, h),
		HandleId.BOTTOM_LEFT: Vector2(0.0, h),
		HandleId.LEFT: Vector2(0.0, h * 0.5),
	}


static func _closest_handle_in_list(
	handles: Dictionary,
	handle_ids: Array[int],
	zone_canvas_xform: Transform2D,
	mouse_pos: Vector2,
	hit_radius: float
) -> int:
	var best_id: int = HandleId.NONE
	var best_dist: float = hit_radius
	for hid in handle_ids:
		if not handles.has(hid):
			continue
		var screen_pt := zone_canvas_xform * (handles[hid] as Vector2)
		var dist := mouse_pos.distance_to(screen_pt)
		if dist <= best_dist:
			best_dist = dist
			best_id = hid
	return best_id


static func hit_test_zone_handles(
	zone_tiles: Vector2i,
	tile_size: int,
	zone_canvas_xform: Transform2D,
	mouse_pos: Vector2,
	hit_radius: float = 9.0
) -> int:
	var handles := get_zone_handle_local_positions(zone_tiles, tile_size)
	var corner_hit := _closest_handle_in_list(handles, CORNER_HANDLES, zone_canvas_xform, mouse_pos, hit_radius)
	if corner_hit != HandleId.NONE:
		return corner_hit
	return _closest_handle_in_list(handles, EDGE_HANDLES, zone_canvas_xform, mouse_pos, hit_radius)


static func compute_resized_zone(
	start_pos: Vector2,
	start_tiles: Vector2i,
	tile_size: int,
	handle_id: int,
	cursor_in_parent: Vector2
) -> Dictionary:
	var ts := float(maxi(1, tile_size))
	var left := int(round(start_pos.x / ts))
	var top := int(round(start_pos.y / ts))
	var right := left + maxi(1, start_tiles.x)
	var bottom := top + maxi(1, start_tiles.y)
	var cur_tx := int(round(cursor_in_parent.x / ts))
	var cur_ty := int(round(cursor_in_parent.y / ts))

	match handle_id:
		HandleId.TOP_LEFT:
			left = mini(cur_tx, right - 1)
			top = mini(cur_ty, bottom - 1)
		HandleId.TOP:
			top = mini(cur_ty, bottom - 1)
		HandleId.TOP_RIGHT:
			right = maxi(cur_tx, left + 1)
			top = mini(cur_ty, bottom - 1)
		HandleId.RIGHT:
			right = maxi(cur_tx, left + 1)
		HandleId.BOTTOM_RIGHT:
			right = maxi(cur_tx, left + 1)
			bottom = maxi(cur_ty, top + 1)
		HandleId.BOTTOM:
			bottom = maxi(cur_ty, top + 1)
		HandleId.BOTTOM_LEFT:
			left = mini(cur_tx, right - 1)
			bottom = maxi(cur_ty, top + 1)
		HandleId.LEFT:
			left = mini(cur_tx, right - 1)

	return {
		"position": Vector2(float(left) * ts, float(top) * ts),
		"zone_tiles": Vector2i(maxi(1, right - left), maxi(1, bottom - top)),
	}


static func load_system_db_lookup(
	db_path: String = "res://resources/system_database.tres",
	force_reload: bool = false
) -> Dictionary:
	if not force_reload and _db_cache.has(db_path):
		return _db_cache[db_path] as Dictionary

	var maps: Dictionary = {}
	var field_maps: Dictionary = {}
	if ResourceLoader.exists(db_path):
		var mode := ResourceLoader.CACHE_MODE_IGNORE if force_reload else ResourceLoader.CACHE_MODE_REUSE
		var db := ResourceLoader.load(db_path, "", mode)
		if db != null:
			var raw_maps: Variant = db.get("map_directory")
			if typeof(raw_maps) == TYPE_ARRAY:
				for raw_m in raw_maps as Array:
					if typeof(raw_m) == TYPE_DICTIONARY:
						var md := raw_m as Dictionary
						if md.has("map_id"):
							maps[int(md["map_id"])] = md
			var raw_fields: Variant = db.get("field_maps")
			if typeof(raw_fields) == TYPE_ARRAY:
				for raw_f in raw_fields as Array:
					if typeof(raw_f) == TYPE_DICTIONARY:
						var fd := raw_f as Dictionary
						if fd.has("field_id"):
							field_maps[int(fd["field_id"])] = fd

	var result := {"maps": maps, "field_maps": field_maps}
	_db_cache[db_path] = result
	return result


static func find_map_scene_path_fallback(map_id: int, maps_dir: String = "res://scenes/maps") -> String:
	if map_id < 0:
		return ""
	var dir := DirAccess.open(maps_dir)
	if dir == null:
		return ""
	var prefix := "Map_%02d_" % map_id
	var exact := "Map_%02d.tscn" % map_id
	var matches: Array[String] = []
	dir.list_dir_begin()
	var fname := dir.get_next()
	while not fname.is_empty():
		if not dir.current_is_dir() and fname.ends_with(".tscn"):
			if fname == exact or fname.begins_with(prefix):
				matches.append(fname)
		fname = dir.get_next()
	dir.list_dir_end()
	if matches.is_empty():
		return ""
	matches.sort()
	return maps_dir.trim_suffix("/") + "/" + matches[0]


static func resolve_warp_target(warp_node: Object, db_lookup: Dictionary = {}) -> Dictionary:
	var is_field := bool(warp_node.get("is_field_warp")) if warp_node != null and warp_node.get("is_field_warp") != null else false
	var target_map_id := int(warp_node.get("target_map_id")) if warp_node != null and warp_node.get("target_map_id") != null else 0
	var raw_tile: Variant = warp_node.get("target_tile") if warp_node != null else Vector2i.ZERO
	var target_tile := (raw_tile as Vector2i) if typeof(raw_tile) == TYPE_VECTOR2I else Vector2i.ZERO
	var field_id := int(warp_node.get("field_id")) if warp_node != null and warp_node.get("field_id") != null else 0
	var town_idx := int(warp_node.get("town_idx")) if warp_node != null and warp_node.get("town_idx") != null else 0

	var lookup := db_lookup if not db_lookup.is_empty() else load_system_db_lookup()
	var maps_dict: Dictionary = lookup.get("maps", {}) if typeof(lookup.get("maps", null)) == TYPE_DICTIONARY else {}
	var fields_dict: Dictionary = lookup.get("field_maps", {}) if typeof(lookup.get("field_maps", null)) == TYPE_DICTIONARY else {}

	var map_name := ""
	var scene_path := ""
	var callout_text := ""
	var can_jump := false

	if is_field:
		var f_entry: Variant = fields_dict.get(field_id, null)
		var f_name := ""
		if typeof(f_entry) == TYPE_DICTIONARY:
			f_name = String((f_entry as Dictionary).get("name", "")).strip_edges()
		elif typeof(f_entry) == TYPE_STRING:
			f_name = String(f_entry).strip_edges()
		if not f_name.is_empty():
			callout_text = "→ Field #%d: %s (Town #%d)" % [field_id, f_name, town_idx]
		else:
			callout_text = "→ Field #%d (Town #%d)" % [field_id, town_idx]
		can_jump = false
		scene_path = ""
	else:
		var m_entry: Variant = maps_dict.get(target_map_id, null)
		if typeof(m_entry) == TYPE_DICTIONARY:
			var md := m_entry as Dictionary
			map_name = String(md.get("name", "")).strip_edges()
			scene_path = String(md.get("scene_path", "")).strip_edges()
		elif typeof(m_entry) == TYPE_STRING:
			map_name = String(m_entry).strip_edges()
		if scene_path.is_empty():
			scene_path = find_map_scene_path_fallback(target_map_id)
		if not map_name.is_empty():
			callout_text = "→ Map %02d: %s (%d, %d)" % [target_map_id, map_name, target_tile.x, target_tile.y]
		else:
			callout_text = "→ Map %02d (%d, %d)" % [target_map_id, target_tile.x, target_tile.y]
		can_jump = not scene_path.is_empty()

	return {
		"is_field_warp": is_field,
		"target_map_id": target_map_id,
		"target_tile": target_tile,
		"field_id": field_id,
		"town_idx": town_idx,
		"map_name": map_name,
		"scene_path": scene_path,
		"callout_text": callout_text,
		"can_jump": can_jump,
	}
