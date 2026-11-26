extends Node
## PS1 RPG Maker EventDirector autoload.
## Binds to Map_*.tscn scene trees, evaluates P0..PN page conditions, executes
## map_*_events.gd async coroutines, handles Area2D/grid Touch & Check triggers,
## queries TileMapLayer passability, and runs autonomous NPC behaviors.

signal event_started(event_id: int, page_index: int)
signal event_finished(event_id: int)
signal unhandled_opcode_encountered(opcode: int, offset: int)

const PS1_DIRS: Array[Vector2i] = [
	Vector2i(0, -1),  # 0: Up
	Vector2i(1, 0),   # 1: Right
	Vector2i(0, 1),   # 2: Down
	Vector2i(-1, 0),  # 3: Left
]

@export_group("Event Runtime Rules")
@export var allow_npc_turn_to_face: bool = true
@export var wide_object_sprite_threshold: int = 0x72
@export var npc_step_duration_sec: float = 0.200
@export var npc_fast_step_duration_sec: float = 0.125
@export var max_page_loops: int = 64

var _active_map: Node2D = null
var _map_size: Vector2i = Vector2i(24, 20)
var _ground_layer: TileMapLayer = null
var _object_layer: TileMapLayer = null
var _ysort_layer: TileMapLayer = null
var _overhead_layer: TileMapLayer = null

var _event_defs: Array = []
var _event_states: Dictionary = {}
var _event_facings: Dictionary = {}
var _active_event_stack: Array[int] = []
var _speaking_event_id: int = -1
var _cutscene_depth: int = 0
var _last_touch_step_token: String = ""
var _map_generation: int = 0
var _page_loop_requested: bool = false


func _ready() -> void:
	GameRegistry.switch_changed.connect(_on_state_changed_2)
	GameRegistry.inventory_changed.connect(_on_state_changed_2)
	GameRegistry.currency_changed.connect(_on_state_changed_1)
	GameRegistry.party_changed.connect(_on_state_changed_1)
	PartyCaterpillar.step_completed.connect(_on_party_step_completed)


func _on_state_changed_1(_arg: Variant) -> void:
	refresh_all_event_sprites()


func _on_state_changed_2(_a: Variant, _b: Variant) -> void:
	refresh_all_event_sprites()


func _on_party_step_completed(tile_pos: Vector2i, facing: int) -> void:
	_last_touch_step_token = ""
	refresh_all_event_sprites()
	if not is_busy() and not MenuStack.has_active_menu():
		trigger_touch_at(tile_pos, facing)


func is_busy() -> bool:
	return _cutscene_depth > 0


func reset_runtime_state() -> void:
	_cutscene_depth = 0
	_active_event_stack.clear()
	_speaking_event_id = -1
	_last_touch_step_token = ""


func get_map_size() -> Vector2i:
	return _map_size if _active_map != null else Vector2i.ZERO


func bind_map(map_node: Node2D) -> void:
	_map_generation += 1
	_active_map = map_node
	_event_states.clear()
	_event_facings.clear()
	_active_event_stack.clear()
	_speaking_event_id = -1
	_last_touch_step_token = ""
	_page_loop_requested = false
	GameRegistry.disabled_events.clear()
	GameRegistry.prohibit_escape = false

	if map_node == null:
		_event_defs = []
		_ground_layer = null
		_object_layer = null
		_ysort_layer = null
		_overhead_layer = null
		return

	_map_size = Vector2i(
		maxi(1, int(map_node.get("map_width"))),
		maxi(1, int(map_node.get("map_height")))
	)
	_ground_layer = map_node.get_node_or_null("GroundLayer1") as TileMapLayer
	_object_layer = map_node.get_node_or_null("ObjectLayer2") as TileMapLayer
	_ysort_layer = map_node.get_node_or_null("YSortLayer2") as TileMapLayer
	_overhead_layer = map_node.get_node_or_null("OverheadLayer2") as TileMapLayer

	if map_node.has_method("get_event_defs"):
		_event_defs = map_node.call("get_event_defs")
	else:
		var raw_defs: Variant = map_node.get("EVENT_DEFS")
		_event_defs = raw_defs if typeof(raw_defs) == TYPE_ARRAY else []

	var events_root := map_node.get_node_or_null("Events")
	for idx in range(_event_defs.size()):
		var ev_def: Dictionary = _event_defs[idx]
		var eid := int(ev_def.get("event_id", idx))
		var node_name := "Ev_%03d_ID%03d" % [idx, eid]
		var ev_area := events_root.get_node_or_null(node_name) as Area2D if events_root != null else null
		var ev_spr := ev_area.get_node_or_null("EventSprite") as Sprite2D if ev_area != null else null
		if ev_area != null and not ev_area.area_entered.is_connected(_on_event_area_entered):
			ev_area.area_entered.connect(_on_event_area_entered.bind(idx))

		var active_pg := get_active_page(ev_def)
		var mt := int(active_pg.get("move_type", 0)) if not active_pg.is_empty() else 0
		var ifc := (int(active_pg.get("initial_facing", 2)) & 3) if not active_pg.is_empty() else 2
		_event_states[idx] = {
			"def": ev_def,
			"node": ev_area,
			"sprite": ev_spr,
			"grid_pos": Vector2i(int(ev_def.get("x", 0)), int(ev_def.get("y", 0))),
			"facing": ifc,
			"walk_phase": 0,
			"walk_frame": 1,
			"hidden": false,
			"flash_timer": 0.0,
			"sprite_type": "",
			"sprite_id": -1,
			"sprite_file": "",
			"move_dir": (1 if mt == 2 else 2),
			"move_timer": 0.45 + float(idx % 7) * 0.14,
			"last_page_idx": int(active_pg.get("page_index", -1)) if not active_pg.is_empty() else -1,
			"is_moving": false,
		}
	refresh_all_event_sprites()


func run_map_intro(map_node: Node2D) -> void:
	if map_node == null or not map_node.has_method("run_intro"):
		return
	_cutscene_depth += 1
	await map_node.call("run_intro")
	_cutscene_depth = maxi(0, _cutscene_depth - 1)
	refresh_all_event_sprites()


func _on_event_area_entered(other_area: Area2D, ev_idx: int) -> void:
	if other_area == null or not other_area.is_in_group("player_hitbox"):
		return
	if is_busy() or MenuStack.has_active_menu() or _active_map == null:
		return
	if PartyCaterpillar.is_stepping:
		return
	if not _event_states.has(ev_idx):
		return
	var st: Dictionary = _event_states[ev_idx]
	var ev_def: Dictionary = st["def"]
	if bool(GameRegistry.disabled_events.get(ev_idx, false)):
		return
	var pg := get_active_page(ev_def)
	if pg.is_empty() or (int(pg.get("trigger_byte", 0)) & 7) != 1:
		return
	var move_dir := PartyCaterpillar.leader_facing
	if not _trigger_dir_allows(pg, move_dir):
		return
	var token := "%d:%d,%d" % [ev_idx, PartyCaterpillar.leader_tile.x, PartyCaterpillar.leader_tile.y]
	if _last_touch_step_token == token:
		return
	_last_touch_step_token = token
	execute_event_index(ev_idx)


func eval_page_conditions(page: Dictionary) -> bool:
	for cond in page.get("conditions", []):
		if typeof(cond) != TYPE_DICTIONARY:
			continue
		var ctype := String(cond.get("type", ""))
		match ctype:
			"switch_on":
				if not GameRegistry.get_switch(int(cond.get("switch_id", 0))):
					return false
			"switch_off":
				if GameRegistry.get_switch(int(cond.get("switch_id", 0))):
					return false
			"has_item":
				if not GameRegistry.has_item_including_equipped(int(cond.get("item_id", 0))):
					return false
			"not_has_item":
				if GameRegistry.has_item_including_equipped(int(cond.get("item_id", 0))):
					return false
			"hero_in_party":
				if not GameRegistry.has_hero_in_party(int(cond.get("hero_id", 0))):
					return false
			"hero_not_in_party":
				if GameRegistry.has_hero_in_party(int(cond.get("hero_id", 0))):
					return false
			"gold_gte":
				if GameRegistry.is_game_system_enabled(9) and GameRegistry.currency < int(cond.get("amount", 0)):
					return false
			"gold_lt":
				if GameRegistry.is_game_system_enabled(9) and GameRegistry.currency >= int(cond.get("amount", 0)):
					return false
			"party_size_eq":
				if GameRegistry.party.size() != int(cond.get("count", cond.get("amount", 1))):
					return false
			"party_size_ne":
				if GameRegistry.party.size() == int(cond.get("count", cond.get("amount", 1))):
					return false
			"system_flag_on":
				if not GameRegistry.is_game_system_enabled(int(cond.get("flag", 0))):
					return false
			"system_flag_off":
				if GameRegistry.is_game_system_enabled(int(cond.get("flag", 0))):
					return false
	return true


func get_active_page(event_data: Dictionary) -> Dictionary:
	var pages: Array = event_data.get("pages", [])
	for i in range(pages.size()):
		var page: Variant = pages[i]
		if typeof(page) != TYPE_DICTIONARY:
			continue
		var pg: Dictionary = page
		# RPG3.EXE 0x8001B56C: higher pages (i < N - 1) with 0 conditions are CALL_EVENT subroutines only.
		var conds: Variant = pg.get("conditions", [])
		if i < pages.size() - 1 and (typeof(conds) != TYPE_ARRAY or (conds as Array).is_empty()):
			continue
		if eval_page_conditions(pg):
			return pg
	return {}


func _sync_event_state_page(ev_idx: int) -> Dictionary:
	if not _event_states.has(ev_idx):
		return {}
	var st: Dictionary = _event_states[ev_idx]
	var ev_def: Dictionary = st["def"]
	var pg := get_active_page(ev_def)
	var pidx := int(pg.get("page_index", -1)) if not pg.is_empty() else -1
	if int(st.get("last_page_idx", -1)) != pidx and not _active_event_stack.has(ev_idx):
		st["last_page_idx"] = pidx
		st["sprite_type"] = ""
		st["sprite_id"] = -1
		st["sprite_file"] = ""
		st["hidden"] = false
		st["ghost_override"] = false
		var eid := int(ev_def.get("event_id", -1))
		if _speaking_event_id != eid and not pg.is_empty() and pg.has("initial_facing"):
			st["facing"] = int(pg["initial_facing"]) & 3
	return pg


func refresh_all_event_sprites() -> void:
	if _active_map == null:
		return
	for ev_idx in _event_states.keys():
		var st: Dictionary = _event_states[ev_idx]
		var pg := _sync_event_state_page(ev_idx)
		var ev_area := st["node"] as Area2D
		var ev_spr := st["sprite"] as Sprite2D
		var gpos: Vector2i = st["grid_pos"]
		var ov_type := String(st.get("sprite_type", ""))
		var is_ghost := bool(st.get("ghost_override", false)) or ((not pg.is_empty()) and bool(pg.get("is_ghost", false)))
		var stype := ov_type if ov_type != "" else (String(pg.get("sprite_type", "none")) if not pg.is_empty() else "none")
		if ev_area != null and not bool(st.get("is_moving", false)):
			ev_area.position = Vector2(gpos * PartyCaterpillar.tile_size)
			ev_area.set_meta("grid_pos", gpos)
			var solid := _is_event_blocking(ev_idx)
			if is_ghost:
				ev_area.z_index = 9
			elif stype == "map_object" and not solid:
				ev_area.z_index = -1
			else:
				ev_area.z_index = 0

		if ev_spr == null:
			continue
		if bool(st.get("hidden", false)) or (pg.is_empty() and ov_type == ""):
			ev_spr.visible = false
			continue

		var sfile := String(st.get("sprite_file", "")) if ov_type != "" else String(pg.get("sprite_file", ""))
		if stype == "none" or sfile == "":
			ev_spr.visible = false
			continue

		var tex := _load_sprite_tex(sfile)
		if tex == null:
			ev_spr.visible = false
			continue

		ev_spr.visible = true
		ev_spr.modulate = Color(1.0, 1.0, 1.0, 0.55 if is_ghost else 1.0)
		if stype == "builtin_char" or stype == "custom_char":
			PartyCaterpillar.apply_char_sprite_frame(
				ev_spr, tex, int(st.get("walk_frame", 1)), int(st.get("facing", 2))
			)
		else:
			ev_spr.texture = tex
			ev_spr.region_enabled = false
			ev_spr.flip_h = false
			ev_spr.offset = Vector2(0.0, -float(tex.get_height() - 24))


func get_event_footprint_tiles(ev_idx: int, page: Dictionary) -> int:
	var st: Dictionary = _event_states.get(ev_idx, {})
	var ov_type := String(st.get("sprite_type", ""))
	var stype := ov_type if ov_type != "" else String(page.get("sprite_type", "none"))
	var sprite_id := int(st.get("sprite_id", 0)) if (ov_type != "" and int(st.get("sprite_id", -1)) >= 0) else int(page.get("sprite_id", 0))
	if stype == "map_object":
		var om := _get_map_object_meta(sprite_id)
		if int(om.get("width", 24)) >= 48 or sprite_id >= wide_object_sprite_threshold:
			return 2
	return 1


func _get_map_object_meta(sprite_id: int) -> Dictionary:
	var v: Variant = GameRegistry.map_objects.get(str(sprite_id), null)
	return v if typeof(v) == TYPE_DICTIONARY else {}


func _is_event_blocking(ev_idx: int, check_x: int = -999) -> bool:
	var st: Dictionary = _event_states.get(ev_idx, {})
	if st.is_empty() or bool(st.get("hidden", false)) or bool(st.get("ghost_override", false)):
		return false
	var ev_def: Dictionary = st["def"]
	var pg := get_active_page(ev_def)
	var ov_type := String(st.get("sprite_type", ""))
	if pg.is_empty() and ov_type == "":
		return false
	if not pg.is_empty() and bool(pg.get("is_ghost", false)):
		return false
	var stype := ov_type if ov_type != "" else String(pg.get("sprite_type", "none"))
	if stype == "" or stype == "none":
		return false
	var sprite_id := int(st.get("sprite_id", 0)) if (ov_type != "" and int(st.get("sprite_id", -1)) >= 0) else int(pg.get("sprite_id", 0))
	if stype == "map_object":
		var om := _get_map_object_meta(sprite_id)
		if om.is_empty():
			return true
		var gpos: Vector2i = st["grid_pos"]
		if check_x != -999 and get_event_footprint_tiles(ev_idx, pg) > 1 and check_x == gpos.x + 1:
			return not bool(om.get("passable_right", false))
		return not bool(om.get("passable", false))
	var tr := int(pg.get("trigger_byte", 0)) & 7
	if tr == 3 or tr == 4:
		return false
	return stype == "builtin_char" or stype == "custom_char"


func _find_events_at(tile_pos: Vector2i) -> Array:
	var hits: Array = []
	for ev_idx in range(_event_defs.size()):
		if not _event_states.has(ev_idx):
			continue
		var pg := _sync_event_state_page(ev_idx)
		var st: Dictionary = _event_states[ev_idx]
		var gpos: Vector2i = st["grid_pos"]
		var w_tiles := get_event_footprint_tiles(ev_idx, pg) if not pg.is_empty() else 1
		var hits_x := (gpos.x == tile_pos.x) or (w_tiles > 1 and gpos.x + 1 == tile_pos.x)
		if hits_x and gpos.y == tile_pos.y:
			hits.append({"idx": ev_idx, "def": st["def"], "pg": pg, "state": st})
	return hits


func is_tile_passable(tile_pos: Vector2i, ignore_event_idx: int = -1) -> bool:
	if _active_map == null:
		return true
	if tile_pos.x < 0 or tile_pos.y < 0 or tile_pos.x >= _map_size.x or tile_pos.y >= _map_size.y:
		return false
	if _ground_layer != null:
		var td1 := _ground_layer.get_cell_tile_data(tile_pos)
		if td1 == null:
			return false
		var p1_ok := bool(td1.get_custom_data("passable"))
		var layer2_ok := true
		var has_bridge := false
		var layers_l2: Array[TileMapLayer] = [_object_layer, _ysort_layer, _overhead_layer]
		for layer2 in layers_l2:
			if layer2 == null:
				continue
			var td2: TileData = layer2.get_cell_tile_data(tile_pos)
			if td2 != null:
				if bool(td2.get_custom_data("bridge_override")):
					has_bridge = true
				elif not bool(td2.get_custom_data("passable")):
					layer2_ok = false
		if not layer2_ok:
			return false
		if not has_bridge and not p1_ok:
			return false
	for h in _find_events_at(tile_pos):
		var eidx := int(h["idx"])
		if eidx == ignore_event_idx:
			continue
		if _is_event_blocking(eidx, tile_pos.x):
			return false
	return true


func _trigger_dir_allows(pg: Dictionary, move_dir: int) -> bool:
	if pg.is_empty() or move_dir < 0 or move_dir > 3:
		return true
	var mask := int(pg.get("trigger_dir_mask", 0))
	if mask == 0:
		return true
	var req_bit := 0x08 << ((move_dir + 2) & 3)
	return (mask & req_bit) != 0


func check_blocking_touch_at(target_tile: Vector2i, move_dir: int) -> bool:
	if is_busy() or _active_map == null:
		return false
	var blocked := not is_tile_passable(target_tile)
	for h in _find_events_at(target_tile):
		var eidx := int(h["idx"])
		var pg: Dictionary = h["pg"]
		if not pg.is_empty() and (int(pg.get("trigger_byte", 0)) & 7) == 1 and _trigger_dir_allows(pg, move_dir):
			if blocked or _is_event_blocking(eidx, target_tile.x):
				execute_event_index(eidx)
				return true
	return false


func trigger_touch_at(tile_pos: Vector2i, move_dir: int) -> bool:
	if is_busy() or _active_map == null:
		return false
	for h in _find_events_at(tile_pos):
		var eidx := int(h["idx"])
		var pg: Dictionary = h["pg"]
		if not pg.is_empty() and (int(pg.get("trigger_byte", 0)) & 7) == 1 and _trigger_dir_allows(pg, move_dir):
			_last_touch_step_token = "%d:%d,%d" % [eidx, tile_pos.x, tile_pos.y]
			execute_event_index(eidx)
			return true
	return false


func trigger_check_at(player_tile: Vector2i, player_facing: int) -> bool:
	if is_busy() or _active_map == null:
		return false
	var target := player_tile + PS1_DIRS[player_facing & 3]
	var picked: Dictionary = {}
	for h in _find_events_at(target):
		var pg: Dictionary = h["pg"]
		if not pg.is_empty() and (int(pg.get("trigger_byte", 0)) & 7) == 2 and _trigger_dir_allows(pg, player_facing):
			picked = h
			break
	if picked.is_empty():
		for h in _find_events_at(player_tile):
			var pg2: Dictionary = h["pg"]
			if not pg2.is_empty() and (int(pg2.get("trigger_byte", 0)) & 7) == 2:
				picked = h
				break
	if picked.is_empty():
		return false

	var eidx := int(picked["idx"])
	var pgp: Dictionary = picked["pg"]
	var st: Dictionary = picked["state"]
	var stype := String(st.get("sprite_type", ""))
	if stype == "":
		stype = String(pgp.get("sprite_type", "none"))
	if allow_npc_turn_to_face and not bool(pgp.get("fixed_facing", false)) and (stype == "builtin_char" or stype == "custom_char"):
		st["facing"] = (player_facing + 2) & 3
		refresh_all_event_sprites()
	execute_event_index(eidx)
	return true


func trigger_use_item_at(player_tile: Vector2i, player_facing: int, item_id: int) -> bool:
	if is_busy() or _active_map == null:
		return false
	var check_coords := [player_tile, player_tile + PS1_DIRS[player_facing & 3]]
	for cp in check_coords:
		for h in _find_events_at(cp):
			var pg: Dictionary = h["pg"]
			var tr := (int(pg.get("trigger_byte", 0)) & 7) if not pg.is_empty() else 0
			if not pg.is_empty() and (tr == 3 or tr == 4) and int(pg.get("required_item_id", -1)) == item_id:
				execute_event_index(int(h["idx"]))
				return true
	return false


func execute_event_index(ev_idx: int) -> void:
	if _active_map == null or not _event_states.has(ev_idx):
		return
	if bool(GameRegistry.disabled_events.get(ev_idx, false)):
		return
	var st: Dictionary = _event_states[ev_idx]
	var ev_def: Dictionary = st["def"]
	var pg := get_active_page(ev_def)
	if pg.is_empty():
		return
	if bool(ev_def.get("is_treasure", false)):
		GameRegistry.disabled_events[ev_idx] = true
		var pages_t: Array = ev_def.get("pages", [])
		if not pages_t.is_empty():
			for cond in pages_t[0].get("conditions", []):
				if typeof(cond) == TYPE_DICTIONARY and String(cond.get("type", "")) == "switch_on":
					GameRegistry.set_switch(int(cond.get("switch_id", 0)), true)
	var fname := String(pg.get("func_name", ""))
	if fname == "" or not _active_map.has_method(fname):
		return
	_run_event_coroutine(ev_idx, int(ev_def.get("event_id", ev_idx)), int(pg.get("page_index", 0)), fname)


func _run_event_coroutine(ev_idx: int, event_id: int, page_index: int, fname: String) -> void:
	var gen := _map_generation
	_cutscene_depth += 1
	_active_event_stack.append(ev_idx)
	_speaking_event_id = event_id
	event_started.emit(event_id, page_index)
	var iter_count := 0
	while _active_map != null and _active_map.has_method(fname) and gen == _map_generation:
		_page_loop_requested = false
		await _active_map.call(fname)
		iter_count += 1
		if not _page_loop_requested or iter_count >= max_page_loops:
			break
		if is_inside_tree():
			await get_tree().process_frame
	_page_loop_requested = false
	_cutscene_depth = maxi(0, _cutscene_depth - 1)
	if gen == _map_generation:
		if not _active_event_stack.is_empty():
			_active_event_stack.pop_back()
		_speaking_event_id = -1
		refresh_all_event_sprites()
		event_finished.emit(event_id)


func request_page_loop() -> void:
	_page_loop_requested = true


func _resolve_event_anchor_local(ev_idx: int) -> Dictionary:
	if not _event_states.has(ev_idx):
		return {"pos": Vector2(12.0, 0.0), "height": 24.0}
	var st: Dictionary = _event_states[ev_idx]
	var ev_def: Dictionary = st["def"]
	var pg := get_active_page(ev_def)
	var ov_type := String(st.get("sprite_type", ""))
	var stype := ov_type if ov_type != "" else String(pg.get("sprite_type", "none"))
	if stype == "builtin_char" or stype == "custom_char":
		return {"pos": Vector2(12.0, -8.0), "height": 32.0}
	if stype == "map_object":
		var sprite_id := int(st.get("sprite_id", 0)) if (ov_type != "" and int(st.get("sprite_id", -1)) >= 0) else int(pg.get("sprite_id", 0))
		var om := _get_map_object_meta(sprite_id)
		var w := int(om.get("width", 24))
		var h := int(om.get("height", 24))
		var cx := 24.0 if w >= 48 else 12.0
		var cy := -24.0 if h >= 48 else 0.0
		return {"pos": Vector2(cx, cy), "height": 48.0 if h >= 48 else 24.0}
	return {"pos": Vector2(12.0, 0.0), "height": 24.0}


func get_active_event_screen_pos() -> Vector2:
	if _active_event_stack.is_empty():
		return Vector2(-1.0, -1.0)
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx):
		return Vector2(-1.0, -1.0)
	var ev_area := _event_states[ev_idx].get("node") as Node2D
	if ev_area == null or not is_instance_valid(ev_area) or not ev_area.is_inside_tree():
		return Vector2(-1.0, -1.0)
	var anchor_info := _resolve_event_anchor_local(ev_idx)
	return ev_area.get_global_transform_with_canvas() * (anchor_info["pos"] as Vector2)


func get_active_event_sprite_height() -> float:
	if _active_event_stack.is_empty():
		return 24.0
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	return float(_resolve_event_anchor_local(ev_idx).get("height", 24.0))


func call_map_event(event_id: int, page_num: int = 1) -> void:
	if _active_map == null:
		return
	for pass_i in range(2):
		var allow_treasure := (pass_i == 1)
		for idx in range(_event_defs.size()):
			var ev_def: Dictionary = _event_defs[idx]
			if int(ev_def.get("event_id", -1)) != event_id:
				continue
			if not allow_treasure and (bool(ev_def.get("is_treasure", false)) or bool(GameRegistry.disabled_events.get(idx, false))):
				continue
			var tpages: Array = ev_def.get("pages", [])
			if tpages.is_empty():
				continue
			var p_idx := (tpages.size() - page_num) if tpages.size() >= page_num else 0
			var tpg: Dictionary = tpages[clampi(p_idx, 0, tpages.size() - 1)]
			var fname := String(tpg.get("func_name", ""))
			if fname != "" and _active_map.has_method(fname):
				if _event_states.has(idx):
					var st: Dictionary = _event_states[idx]
					st["last_page_idx"] = int(tpg.get("page_index", p_idx))
					st["sprite_type"] = String(tpg.get("sprite_type", "none"))
					st["sprite_id"] = int(tpg.get("sprite_id", 0))
					st["sprite_file"] = String(tpg.get("sprite_file", ""))
					st["hidden"] = false
					st["ghost_override"] = bool(tpg.get("is_ghost", false))
					if tpg.has("initial_facing"):
						st["facing"] = int(tpg["initial_facing"]) & 3
				_active_event_stack.append(idx)
				refresh_all_event_sprites()
				if ScreenFX.is_pre_fade_intro():
					await ScreenFX.finish_pre_fade_intro()
				await _active_map.call(fname)
				if not _active_event_stack.is_empty():
					_active_event_stack.pop_back()
				refresh_all_event_sprites()
				return


func disable_current_event() -> void:
	if not _active_event_stack.is_empty():
		var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
		GameRegistry.disabled_events[ev_idx] = true


func set_active_event_dir(dir_val: int) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if _event_states.has(ev_idx) and dir_val >= 0 and dir_val <= 3:
		_event_states[ev_idx]["facing"] = dir_val
		refresh_all_event_sprites()


func turn_active_event(delta_dir: int) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if _event_states.has(ev_idx):
		var cur := int(_event_states[ev_idx].get("facing", 2))
		_event_states[ev_idx]["facing"] = (cur + delta_dir) & 3
		refresh_all_event_sprites()


func move_active_event(dir_val: int, steps: int, speed: int = 0) -> void:
	if _active_event_stack.is_empty() or dir_val < 0 or dir_val > 3:
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx):
		return
	var dur := npc_fast_step_duration_sec if speed >= 16 else npc_step_duration_sec
	for _i in range(maxi(0, steps)):
		await _step_event_one(ev_idx, dir_val, dur)


func move_active_event_to(target_tile: Vector2i, speed: int = 0) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx):
		return
	var dur := npc_fast_step_duration_sec if speed >= 16 else npc_step_duration_sec
	var st: Dictionary = _event_states[ev_idx]
	while st["grid_pos"].x != target_tile.x:
		var dx_dir := 1 if target_tile.x > st["grid_pos"].x else 3
		await _step_event_one(ev_idx, dx_dir, dur)
	while st["grid_pos"].y != target_tile.y:
		var dy_dir := 2 if target_tile.y > st["grid_pos"].y else 0
		await _step_event_one(ev_idx, dy_dir, dur)


func _step_event_one(ev_idx: int, dir_val: int, dur: float) -> void:
	if not _event_states.has(ev_idx):
		return
	var st: Dictionary = _event_states[ev_idx]
	var ov_type := String(st.get("sprite_type", ""))
	if ov_type != "map_object":
		st["facing"] = dir_val & 3
	var next_phase := (int(st.get("walk_phase", 0)) + 1) & 3
	st["walk_phase"] = next_phase
	st["walk_frame"] = PartyCaterpillar.WALK_FRAME_CYCLE[next_phase]
	var next_tile: Vector2i = st["grid_pos"] + PS1_DIRS[dir_val & 3]
	st["grid_pos"] = next_tile
	st["is_moving"] = true
	refresh_all_event_sprites()
	var ev_area := st["node"] as Area2D
	if ev_area != null and is_inside_tree():
		var tw := create_tween()
		tw.tween_property(ev_area, "position", Vector2(next_tile * PartyCaterpillar.tile_size), dur)
		await tw.finished
	elif is_inside_tree():
		await get_tree().create_timer(dur).timeout
	st["is_moving"] = false
	refresh_all_event_sprites()


func flash_active_event(frames: int = 10) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx):
		return
	var ev_spr := _event_states[ev_idx]["sprite"] as Sprite2D
	if ev_spr == null or not is_inside_tree():
		return
	var tw := create_tween()
	var blinks := clampi(frames / 3, 2, 8)
	for _i in range(blinks):
		tw.tween_property(ev_spr, "modulate:a", 0.1, 0.08)
		tw.tween_property(ev_spr, "modulate:a", 1.0, 0.08)


func set_active_event_visible(visible_flag: bool) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if _event_states.has(ev_idx):
		_event_states[ev_idx]["hidden"] = not visible_flag
		refresh_all_event_sprites()


func set_active_event_gfx(sprite_type: String, sprite_id: int, sprite_file: String, facing: int = -1) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx):
		return
	var st: Dictionary = _event_states[ev_idx]
	st["sprite_type"] = sprite_type
	st["sprite_id"] = sprite_id
	st["ghost_override"] = false
	var chosen_file := sprite_file
	if sprite_type == "map_object" and sprite_id >= 0:
		var om := _get_map_object_meta(sprite_id)
		var vfiles: Array = om.get("variant_files", [])
		var pal := (facing & 3) if facing >= 0 else 0
		if pal < vfiles.size() and String(vfiles[pal]) != "":
			chosen_file = String(vfiles[pal])
	st["sprite_file"] = chosen_file
	if sprite_type != "map_object" and facing >= 0 and facing <= 3:
		st["facing"] = facing
	refresh_all_event_sprites()


func reset_camera() -> void:
	var vp := get_viewport()
	if vp != null:
		var cam := vp.get_camera_2d()
		if cam != null:
			cam.offset = Vector2.ZERO


func shift_camera(delta_tiles: Vector2) -> void:
	var vp := get_viewport()
	if vp != null:
		var cam := vp.get_camera_2d()
		if cam != null:
			cam.offset += delta_tiles * float(PartyCaterpillar.tile_size)


func eval_choice_win_loss() -> int:
	return 0 if GameRegistry.last_battle_won else 1


func eval_choice_key() -> int:
	return eval_choice_win_loss()


func trigger_game_over() -> void:
	await MenuStack.show_game_over()


func display_title_screen() -> void:
	await ScreenFX.play_title_sequence()


func transition_next_scenario(scenario_name: String) -> void:
	await ScreenFX.fade_to_black(1.5)
	var label := "Proceeding to next scenario:\n%s" % (scenario_name if not scenario_name.is_empty() else "Chapter Next")
	await MenuStack.show_title_card(label)
	await ScreenFX.restore_screen(0.5)
	MapDirector.return_to_title()


func eval_rand_branch_2(chance: int) -> int:
	return 1 if (randf() * 100.0 < float(chance)) else 0


func eval_rand_branch_3(chance1: int, chance2: int) -> int:
	var r := randf() * 100.0
	var c1 := float(chance1)
	var c2 := float(chance2)
	var c0 := maxf(0.0, 100.0 - c1 - c2)
	if r < c0:
		return 0
	if r < c0 + c1:
		return 1
	return 2


func _process(delta: float) -> void:
	if _active_map == null or is_busy() or MenuStack.has_active_menu() or PartyCaterpillar.is_stepping:
		return
	for ev_idx in _event_states.keys():
		var st: Dictionary = _event_states[ev_idx]
		if bool(st.get("hidden", false)) or bool(st.get("is_moving", false)):
			continue
		var ev_def: Dictionary = st["def"]
		var pg := get_active_page(ev_def)
		if pg.is_empty():
			continue
		var mt := int(pg.get("move_type", 0))
		if mt == 0:
			continue
		st["move_timer"] = float(st.get("move_timer", 0.5)) - delta
		if float(st["move_timer"]) > 0.0:
			continue
		st["move_timer"] = 0.26 if mt == 6 else (0.30 if mt == 7 else 0.65 + randf() * 0.55)
		if mt == 6:
			var next_phase := (int(st.get("walk_phase", 0)) + 1) & 3
			st["walk_phase"] = next_phase
			st["walk_frame"] = PartyCaterpillar.WALK_FRAME_CYCLE[next_phase]
			refresh_all_event_sprites()
			continue
		if mt == 7:
			var spr := st["sprite"] as Sprite2D
			if spr != null:
				spr.visible = not spr.visible
			continue

		var gpos: Vector2i = st["grid_pos"]
		var dir := int(st.get("facing", 2))
		match mt:
			1:
				dir = randi() % 4
			2:
				var md2 := int(st.get("move_dir", 1))
				dir = md2 if (md2 == 1 or md2 == 3) else 1
			3:
				var md3 := int(st.get("move_dir", 2))
				dir = md3 if (md3 == 0 or md3 == 2) else 2
			4, 5:
				var dx := PartyCaterpillar.leader_tile.x - gpos.x
				var dy := PartyCaterpillar.leader_tile.y - gpos.y
				var sgn := 1 if mt == 4 else -1
				if absi(dx) > absi(dy):
					dir = 1 if (dx * sgn) > 0 else 3
				elif dy != 0:
					dir = 2 if (dy * sgn) > 0 else 0
				else:
					continue

		var np := gpos + PS1_DIRS[dir & 3]
		st["facing"] = dir & 3
		if np != PartyCaterpillar.leader_tile and is_tile_passable(np, ev_idx):
			_step_event_one(ev_idx, dir, npc_step_duration_sec)
		elif mt == 2:
			st["move_dir"] = 3 if dir == 1 else 1
			st["facing"] = st["move_dir"]
			refresh_all_event_sprites()
		elif mt == 3:
			st["move_dir"] = 0 if dir == 2 else 2
			st["facing"] = st["move_dir"]
			refresh_all_event_sprites()


func _load_sprite_tex(sprite_file: String) -> Texture2D:
	if sprite_file.is_empty():
		return null
	return GameRegistry.load_texture("res://assets/sprites/" + sprite_file)


# --- LEGACY FALLBACK ALIASES ---

func stub_change_class(hero_id: int, class_id: int) -> void:
	GameRegistry.change_hero_skill(hero_id, class_id)


func stub_inflict_status(status_mask: int) -> void:
	match status_mask:
		0x01:
			GameRegistry.inflict_party_status("poison")
		0x02:
			GameRegistry.inflict_party_status("paralyze")
		_:
			GameRegistry.inflict_party_status("petrify")


func stub_sell_shop(item_ids: Array) -> void:
	await MenuStack.open_shop(item_ids, "trade")


func stub_restore_map_bgm() -> void:
	AudioDirector.restore_map_bgm()


func stub_recall_bgm() -> void:
	AudioDirector.recall_bgm()


func stub_snap_camera_to_hero() -> void:
	reset_camera()


func stub_remove_equip(hero_id: int) -> void:
	GameRegistry.remove_hero_equip(hero_id)


func stub_display_text_card(text: String) -> void:
	await transition_next_scenario(text)
