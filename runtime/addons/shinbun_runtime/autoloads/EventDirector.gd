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
# RPG3.EXE 0x8002f6ec..0x8002f724, 0x80021b8c..0x80021d44 & 0x8001c6c8..0x8001c748:
# Map objects with (pass_byte & 0x10) != 0 submit to the Y-sort OT band BEFORE YSortLayer2 tiles
# and characters, so AddPrim prepends them in front of YSortLayer2 (row*24 + 1) at the same tile row.
const MAP_OBJECT_YSORT_NUDGE_Y := 2.0

enum ScriptedMoveMode {
	PS1_AUTHENTIC = 0,
	DETOUR_AROUND_PARTY = 1,
}

@export_group("Event Runtime Rules")
@export var allow_npc_turn_to_face: bool = true
## When true, switch/variable/party/item changes made while an event (or a chain of
## nested CALL_EVENT pages) is running do NOT flip other events' active pages or
## graphics mid-sequence; pages re-evaluate once the whole chain completes, or
## immediately for an event page invoked directly via CALL_EVENT.
@export var defer_event_page_refresh_during_events: bool = true
## Controls collision handling for scripted MOVE_SELF (0x4F) and MOVE_EVENT_TO (0x50).
## Autonomous NPCs (move_type 1..5) always avoid impassable tiles, solid events, and the party.
@export_enum("PS1 Authentic (Direct)", "Detour Around Party/NPCs") var scripted_move_mode: int = ScriptedMoveMode.DETOUR_AROUND_PARTY
## Maximum extra steps over Manhattan distance allowed for a DETOUR_AROUND_PARTY detour
## before falling back to the PS1 direct path.
@export var scripted_detour_max_extra_steps: int = 4
@export var wide_object_sprite_threshold: int = 0x72
@export var npc_step_duration_sec: float = 0.200
@export var npc_fast_step_duration_sec: float = 0.125
@export var npc_slow_step_duration_sec: float = 0.400
@export var max_page_loops: int = 64

@export_group("PS1 Event Sequence Timing")
@export var ps1_command_pacing_enabled: bool = true
@export var event_timing_scale: float = 1.0
@export var ps1_tick_rate_hz: float = 60.0
@export var sfx_command_frames: int = 2
@export var facing_command_frames: int = 1
@export var event_dir_command_frames: int = 2
@export var gfx_command_frames: int = 1
@export var turn_spin_step_frames: int = 4

var _active_map: Node2D = null
var _events_root: Node2D = null
var _floor_events_root: Node2D = null
var _ghost_events_root: Node2D = null
var _map_size: Vector2i = Vector2i(24, 20)
var _ground_layer: TileMapLayer = null
var _sub_ground_layer: TileMapLayer = null
var _object_layer: TileMapLayer = null
var _ysort_layer: TileMapLayer = null
var _overhead_layer: TileMapLayer = null

var _event_defs: Array = []
var _event_states: Dictionary = {}
var _event_facings: Dictionary = {}
var _clone_groups: Dictionary = {}
var _active_event_stack: Array[int] = []
var _speaking_event_id: int = -1
var _cutscene_depth: int = 0
var _external_cutscene_tokens: Dictionary = {}
var _next_external_cutscene_token: int = 1
var _last_touch_step_token: String = ""
var _map_generation: int = 0
var _page_loop_requested: bool = false
var _pages_dirty: bool = false
var _refresh_deferred: bool = false
var _events_by_tile: Dictionary = {}
var _moving_event_indices: Array[int] = []
var _visual_anim_event_indices: Array[int] = []
var _animated_obj_indices: Array[int] = []
var _obj_anim_clock: float = 0.0
var _collision_shape_cache: Dictionary = {}


func _ready() -> void:
	GameRegistry.switch_changed.connect(_on_state_changed_2)
	GameRegistry.treasure_switch_changed.connect(_on_state_changed_2)
	GameRegistry.flag_changed.connect(_on_state_changed_2)
	GameRegistry.inventory_changed.connect(_on_state_changed_2)
	GameRegistry.currency_changed.connect(_on_state_changed_1)
	GameRegistry.party_changed.connect(_on_state_changed_1)
	GameRegistry.system_flag_changed.connect(_on_state_changed_2)
	GameRegistry.game_loaded.connect(_on_game_loaded)
	PartyCaterpillar.step_completed.connect(_on_party_step_completed)


func _is_event_chain_active() -> bool:
	return defer_event_page_refresh_during_events and (_cutscene_depth > 0 or not _active_event_stack.is_empty())


func _on_event_chain_finished() -> void:
	if _active_map == null or _is_event_chain_active():
		return
	refresh_all_event_sprites()


func _mark_pages_dirty() -> void:
	_pages_dirty = true
	if _is_event_chain_active():
		return
	if _active_map != null and not _refresh_deferred:
		_refresh_deferred = true
		call_deferred("_flush_dirty_pages")


func _flush_dirty_pages() -> void:
	_refresh_deferred = false
	if _is_event_chain_active():
		return
	if _pages_dirty and _active_map != null:
		refresh_all_event_sprites()


func _ensure_pages_synced() -> void:
	if _is_event_chain_active():
		return
	if _pages_dirty and _active_map != null:
		refresh_all_event_sprites()


func _on_game_loaded(_slot: int) -> void:
	if _active_map != null:
		refresh_all_event_sprites()


func _on_state_changed_1(_arg: Variant) -> void:
	_mark_pages_dirty()


func _on_state_changed_2(_a: Variant, _b: Variant) -> void:
	_mark_pages_dirty()


func _on_party_step_completed(tile_pos: Vector2i, facing: int) -> void:
	_last_touch_step_token = ""
	_ensure_pages_synced()
	if GameRegistry.is_debug_noclip_active():
		return
	if not is_busy() and not MenuStack.has_active_menu():
		trigger_touch_at(tile_pos, facing)


func is_busy() -> bool:
	return _cutscene_depth > 0


func reset_runtime_state() -> void:
	_cutscene_depth = 0
	_external_cutscene_tokens.clear()
	_active_event_stack.clear()
	_clone_groups.clear()
	_speaking_event_id = -1
	_last_touch_step_token = ""


func begin_external_cutscene() -> int:
	var tok := _next_external_cutscene_token
	_next_external_cutscene_token += 1
	_external_cutscene_tokens[tok] = true
	_cutscene_depth += 1
	return tok


func end_external_cutscene(token: int) -> void:
	if not _external_cutscene_tokens.has(token):
		return
	_external_cutscene_tokens.erase(token)
	_cutscene_depth = maxi(0, _cutscene_depth - 1)
	_on_event_chain_finished()


func get_map_size() -> Vector2i:
	return _map_size if _active_map != null else Vector2i.ZERO


func bind_map(map_node: Node2D, preserve_loaded_state: bool = false) -> void:
	_map_generation += 1
	_active_map = map_node
	_event_states.clear()
	_event_facings.clear()
	_clone_groups.clear()
	_events_by_tile.clear()
	_moving_event_indices.clear()
	_visual_anim_event_indices.clear()
	_animated_obj_indices.clear()
	_obj_anim_clock = 0.0
	_active_event_stack.clear()
	_speaking_event_id = -1
	_last_touch_step_token = ""
	_page_loop_requested = false
	_pages_dirty = false
	_refresh_deferred = false
	if not preserve_loaded_state:
		GameRegistry.disabled_events.clear()
		GameRegistry.prohibit_escape = false

	if map_node == null:
		_event_defs = []
		_events_root = null
		_floor_events_root = null
		_ghost_events_root = null
		_ground_layer = null
		_sub_ground_layer = null
		_object_layer = null
		_ysort_layer = null
		_overhead_layer = null
		return

	_map_size = Vector2i(
		maxi(1, int(map_node.get("map_width"))),
		maxi(1, int(map_node.get("map_height")))
	)
	_ground_layer = map_node.get_node_or_null("GroundLayer1") as TileMapLayer
	_sub_ground_layer = map_node.get_node_or_null("SubGroundLayer0") as TileMapLayer
	_object_layer = map_node.get_node_or_null("ObjectLayer2") as TileMapLayer
	_ysort_layer = map_node.get_node_or_null("YSortLayer2") as TileMapLayer
	_overhead_layer = map_node.get_node_or_null("OverheadLayer2") as TileMapLayer

	var scene_entries := _collect_scene_event_entries(map_node)
	var legacy_defs: Array = []
	if map_node.has_method("get_event_defs"):
		var gd_raw: Variant = map_node.call("get_event_defs")
		legacy_defs = gd_raw if typeof(gd_raw) == TYPE_ARRAY else []
	else:
		var raw_defs: Variant = map_node.get("EVENT_DEFS")
		legacy_defs = raw_defs if typeof(raw_defs) == TYPE_ARRAY else []

	_events_root = map_node.get_node_or_null("Events") as Node2D
	_floor_events_root = map_node.get_node_or_null("FloorEvents") as Node2D
	if _floor_events_root == null:
		_floor_events_root = Node2D.new()
		_floor_events_root.name = "FloorEvents"
		_floor_events_root.z_index = 1
		_floor_events_root.z_as_relative = false
		_floor_events_root.y_sort_enabled = true
		map_node.add_child(_floor_events_root)
	_ghost_events_root = map_node.get_node_or_null("GhostEvents") as Node2D
	if _ghost_events_root == null:
		_ghost_events_root = Node2D.new()
		_ghost_events_root.name = "GhostEvents"
		_ghost_events_root.z_index = 11
		_ghost_events_root.z_as_relative = false
		_ghost_events_root.y_sort_enabled = false
		map_node.add_child(_ghost_events_root)

	_event_defs = []
	var bound_nodes: Array = []
	if not scene_entries.is_empty():
		var raw_index_to_dense: Dictionary = {}
		var covered_names: Dictionary = {}
		for dense_idx in range(scene_entries.size()):
			var entry: Dictionary = scene_entries[dense_idx]
			var ev_node := entry["node"] as Area2D
			var raw_idx := int(entry["raw_index"])
			if raw_idx >= 0 and not raw_index_to_dense.has(raw_idx):
				raw_index_to_dense[raw_idx] = dense_idx
			var ev_def_raw: Variant = ev_node.call("to_event_def", dense_idx)
			var ev_def: Dictionary = (ev_def_raw as Dictionary).duplicate(true) if typeof(ev_def_raw) == TYPE_DICTIONARY else {}
			ev_def["event_index"] = dense_idx
			_event_defs.append(ev_def)
			bound_nodes.append(ev_node)
			covered_names[String(ev_node.name)] = true
		# Remap clone master_index onto dense indices in case an editor user deleted an event.
		for ev_d in _event_defs:
			var ed := ev_d as Dictionary
			if bool(ed.get("is_clone", false)):
				var raw_midx := int(ed.get("master_index", -1))
				ed["master_index"] = int(raw_index_to_dense[raw_midx]) if raw_index_to_dense.has(raw_midx) else -1
		# Hybrid compatibility: append any legacy EVENT_DEFS not covered by a scene ShinbunEvent node.
		for leg_idx in range(legacy_defs.size()):
			var leg_raw: Variant = legacy_defs[leg_idx]
			if typeof(leg_raw) != TYPE_DICTIONARY:
				continue
			var leg_def := (leg_raw as Dictionary).duplicate(true)
			var leg_eid := int(leg_def.get("event_id", leg_idx))
			var leg_name := "Ev_%03d_ID%03d" % [leg_idx, leg_eid]
			if covered_names.has(leg_name):
				continue
			var leg_area := _events_root.get_node_or_null(leg_name) as Area2D if _events_root != null else null
			var new_idx := _event_defs.size()
			leg_def["event_index"] = new_idx
			if bool(leg_def.get("is_clone", false)):
				var lmidx := int(leg_def.get("master_index", -1))
				leg_def["master_index"] = int(raw_index_to_dense[lmidx]) if raw_index_to_dense.has(lmidx) else lmidx
			_event_defs.append(leg_def)
			bound_nodes.append(leg_area)
	else:
		for idx in range(legacy_defs.size()):
			var ev_def_l: Dictionary = legacy_defs[idx]
			var eid_l := int(ev_def_l.get("event_id", idx))
			var node_name := "Ev_%03d_ID%03d" % [idx, eid_l]
			var ev_area_l := _events_root.get_node_or_null(node_name) as Area2D if _events_root != null else null
			_event_defs.append(ev_def_l)
			bound_nodes.append(ev_area_l)

	for idx in range(_event_defs.size()):
		var ev_def: Dictionary = _event_defs[idx]
		var ev_area := bound_nodes[idx] as Area2D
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
			"active_page": active_pg,
			"move_type": mt,
			"occupied_tiles": [],
			"occupied_offsets": [],
			"cell_passable": {},
			"cell_pass_override": {},
			"applied_bounds_key": "",
			"visual_initialized": false,
			"applied_pos": Vector2(-999999.0, -999999.0),
			"applied_ysort_nudge": 0.0,
			"applied_z": -999,
			"applied_layer_bucket": "",
			"applied_color_group": "",
			"applied_monitoring": false,
			"applied_visible": false,
			"applied_modulate": Color(1.0, 1.0, 1.0, 1.0),
			"applied_tex_file": "",
			"applied_walk_frame": -1,
			"applied_facing": -1,
			"applied_is_char": false,
			"obj_anim": {},
			"applied_obj_anim_file": "",
			"applied_obj_anim_frame": -1,
		}
	for idx in range(_event_defs.size()):
		var ev_def_c: Dictionary = _event_defs[idx]
		if bool(ev_def_c.get("is_clone", false)):
			var midx := int(ev_def_c.get("master_index", -1))
			if midx >= 0 and _event_states.has(midx):
				if not _clone_groups.has(midx):
					var grp: Array[int] = [midx]
					_clone_groups[midx] = grp
				(_clone_groups[midx] as Array[int]).append(idx)
	refresh_all_event_sprites()


func run_map_intro(map_node: Node2D) -> void:
	if map_node == null or not map_node.has_method("run_intro"):
		return
	_cutscene_depth += 1
	await map_node.call("run_intro")
	_cutscene_depth = maxi(0, _cutscene_depth - 1)
	_on_event_chain_finished()


func _on_event_area_entered(other_area: Area2D, ev_idx: int) -> void:
	if other_area == null or not other_area.is_in_group("player_hitbox"):
		return
	if GameRegistry.is_debug_noclip_active():
		return
	if is_busy() or MenuStack.has_active_menu() or _active_map == null:
		return
	if PartyCaterpillar.is_stepping:
		return
	if not _event_states.has(ev_idx):
		return
	var st: Dictionary = _event_states[ev_idx]
	if bool(st.get("hidden", false)):
		return
	var occ: Array = st.get("occupied_tiles", [])
	if occ.is_empty():
		occ = [st["grid_pos"]]
	if not occ.has(PartyCaterpillar.leader_tile):
		return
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


func _condition_to_dict(raw_cond: Variant) -> Dictionary:
	if typeof(raw_cond) == TYPE_DICTIONARY:
		return raw_cond as Dictionary
	if raw_cond is Object and (raw_cond as Object).has_method("to_dict"):
		var res: Variant = (raw_cond as Object).call("to_dict")
		if typeof(res) == TYPE_DICTIONARY:
			return res as Dictionary
	return {}


func eval_page_conditions(page: Dictionary, is_treasure: bool = false) -> bool:
	for raw_cond in page.get("conditions", []):
		var cond := _condition_to_dict(raw_cond)
		if cond.is_empty():
			continue
		var ctype := String(cond.get("type", ""))
		match ctype:
			"switch_on":
				var sw_id := int(cond.get("switch_id", 0))
				var sw_val := GameRegistry.get_treasure_switch(sw_id) if is_treasure else GameRegistry.get_switch(sw_id)
				if not sw_val:
					return false
			"switch_off":
				var sw_id := int(cond.get("switch_id", 0))
				var sw_val := GameRegistry.get_treasure_switch(sw_id) if is_treasure else GameRegistry.get_switch(sw_id)
				if sw_val:
					return false
			"flag_on":
				var fkey := String(cond.get("flag_key", ""))
				if fkey.is_empty() or not GameRegistry.get_flag(fkey):
					return false
			"flag_off":
				var fkey := String(cond.get("flag_key", ""))
				if fkey.is_empty() or GameRegistry.get_flag(fkey):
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
	var is_treasure := bool(event_data.get("is_treasure", false))
	for i in range(pages.size()):
		var page: Variant = pages[i]
		if typeof(page) != TYPE_DICTIONARY:
			continue
		var pg: Dictionary = page
		# RPG3.EXE 0x8001B56C: higher pages (i < N - 1) with 0 conditions are CALL_EVENT subroutines only.
		var conds: Variant = pg.get("conditions", [])
		if i < pages.size() - 1 and (typeof(conds) != TYPE_ARRAY or (conds as Array).is_empty()):
			continue
		if eval_page_conditions(pg, is_treasure):
			return pg
	return {}


func _get_master_event_index(ev_idx: int) -> int:
	if not _event_states.has(ev_idx):
		return ev_idx
	var ev_def: Dictionary = _event_states[ev_idx]["def"]
	if bool(ev_def.get("is_treasure", false)):
		return ev_idx
	if bool(ev_def.get("is_clone", false)):
		var midx := int(ev_def.get("master_index", -1))
		if midx >= 0 and _event_states.has(midx):
			return midx
	return ev_idx


func _get_linked_event_indices(ev_idx: int) -> Array[int]:
	if not _event_states.has(ev_idx):
		return []
	var ev_def: Dictionary = _event_states[ev_idx]["def"]
	if bool(ev_def.get("is_treasure", false)):
		return [ev_idx]
	var midx := _get_master_event_index(ev_idx)
	if _clone_groups.has(midx):
		var out: Array[int] = []
		for t_idx in (_clone_groups[midx] as Array[int]):
			if _event_states.has(t_idx):
				out.append(t_idx)
		if not out.is_empty():
			return out
	return [ev_idx]


func _is_event_group_active(ev_idx: int) -> bool:
	if _active_event_stack.has(ev_idx):
		return true
	if not _event_states.has(ev_idx):
		return false
	var ev_def: Dictionary = _event_states[ev_idx]["def"]
	if bool(ev_def.get("is_treasure", false)):
		return false
	var midx := _get_master_event_index(ev_idx)
	for active_idx in _active_event_stack:
		if _get_master_event_index(active_idx) == midx:
			return true
	return false


func _sync_event_state_page(ev_idx: int) -> Dictionary:
	if not _event_states.has(ev_idx):
		return {}
	var st: Dictionary = _event_states[ev_idx]
	if _is_event_group_active(ev_idx):
		var cur_pg: Variant = st.get("active_page", {})
		if typeof(cur_pg) == TYPE_DICTIONARY and not (cur_pg as Dictionary).is_empty():
			return cur_pg as Dictionary
	var ev_def: Dictionary = st["def"]
	var pg := get_active_page(ev_def)
	st["active_page"] = pg
	st["move_type"] = int(pg.get("move_type", 0)) if not pg.is_empty() else 0
	var pidx := int(pg.get("page_index", -1)) if not pg.is_empty() else -1
	if int(st.get("last_page_idx", -1)) != pidx and not _is_event_group_active(ev_idx):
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


func _update_event_tile_registration(ev_idx: int, gpos: Vector2i, cells: Array[Dictionary]) -> void:
	if not _event_states.has(ev_idx):
		return
	var st: Dictionary = _event_states[ev_idx]
	var old_tiles: Array = st.get("occupied_tiles", [])
	var new_tiles: Array[Vector2i] = []
	var new_pass: Dictionary = {}
	var new_override: Dictionary = {}
	for cell in cells:
		var tp := gpos + Vector2i(int(cell.get("dx", 0)), int(cell.get("dy", 0)))
		if not new_tiles.has(tp):
			new_tiles.append(tp)
		new_pass[tp] = bool(cell.get("passable", true))
		new_override[tp] = bool(new_override.get(tp, false)) or bool(cell.get("pass_override", false))
	if new_tiles.is_empty():
		new_tiles.append(gpos)
		new_pass[gpos] = true
		new_override[gpos] = false
	st["occupied_offsets"] = cells
	st["cell_passable"] = new_pass
	st["cell_pass_override"] = new_override
	if old_tiles.size() == new_tiles.size():
		var same := true
		for i in range(new_tiles.size()):
			if old_tiles[i] != new_tiles[i]:
				same = false
				break
		if same:
			return
	for old_t in old_tiles:
		if _events_by_tile.has(old_t):
			var arr: Array = _events_by_tile[old_t]
			arr.erase(ev_idx)
			if arr.is_empty():
				_events_by_tile.erase(old_t)
	for new_t in new_tiles:
		if not _events_by_tile.has(new_t):
			_events_by_tile[new_t] = [ev_idx]
		else:
			var arr2: Array = _events_by_tile[new_t]
			if not arr2.has(ev_idx):
				arr2.append(ev_idx)
	st["occupied_tiles"] = new_tiles


func _update_event_collision_bounds(ev_area: Area2D, st: Dictionary, cells: Array[Dictionary], stype: String, ysort_nudge: float = 0.0) -> void:
	if ev_area == null or not is_instance_valid(ev_area):
		return
	var col_shape := ev_area.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col_shape == null:
		return
	var min_dx := 0
	var max_dx := 0
	var min_dy := 0
	var max_dy := 0
	if stype == "map_object" and not cells.is_empty():
		min_dx = int(cells[0].get("dx", 0))
		max_dx = min_dx
		min_dy = int(cells[0].get("dy", 0))
		max_dy = min_dy
		for c in cells:
			var dx := int(c.get("dx", 0))
			var dy := int(c.get("dy", 0))
			min_dx = mini(min_dx, dx)
			max_dx = maxi(max_dx, dx)
			min_dy = mini(min_dy, dy)
			max_dy = maxi(max_dy, dy)
	var span_x := maxi(1, max_dx - min_dx + 1)
	var span_y := maxi(1, max_dy - min_dy + 1)
	var w_px := span_x * PartyCaterpillar.tile_size - 8
	var h_px := span_y * PartyCaterpillar.tile_size - 8
	var cx := float(min_dx + max_dx + 1) * 0.5 * float(PartyCaterpillar.tile_size)
	var cy := float(min_dy + max_dy + 1) * 0.5 * float(PartyCaterpillar.tile_size) - ysort_nudge
	var bkey := "%d,%d,%d,%d" % [w_px, h_px, int(round(cx)), int(round(cy))]
	if String(st.get("applied_bounds_key", "")) == bkey:
		return
	var skey := Vector2i(w_px, h_px)
	var rect_shape: RectangleShape2D = _collision_shape_cache.get(skey, null) as RectangleShape2D
	if rect_shape == null:
		rect_shape = RectangleShape2D.new()
		rect_shape.size = Vector2(float(w_px), float(h_px))
		_collision_shape_cache[skey] = rect_shape
	col_shape.shape = rect_shape
	col_shape.position = Vector2(cx, cy)
	st["applied_bounds_key"] = bkey


func _rebuild_moving_list() -> void:
	_moving_event_indices.clear()
	_visual_anim_event_indices.clear()
	_animated_obj_indices.clear()
	for ev_idx in range(_event_defs.size()):
		if _event_states.has(ev_idx):
			var st: Dictionary = _event_states[ev_idx]
			if bool(st.get("hidden", false)):
				continue
			var mt := int(st.get("move_type", 0))
			if mt >= 1 and mt <= 5:
				_moving_event_indices.append(ev_idx)
			elif mt == 6 or mt == 7:
				_visual_anim_event_indices.append(ev_idx)
			var oanim: Variant = st.get("obj_anim", {})
			if typeof(oanim) == TYPE_DICTIONARY and not (oanim as Dictionary).is_empty():
				_animated_obj_indices.append(ev_idx)


func _resolve_map_object_anim(sprite_id: int, sprite_file: String) -> Dictionary:
	var om := _get_map_object_meta(sprite_id)
	if om.is_empty():
		return {}
	var vanims_var: Variant = om.get("variant_anims", [])
	if typeof(vanims_var) != TYPE_ARRAY or (vanims_var as Array).is_empty():
		return {}
	var vanims := vanims_var as Array
	var vfiles_var: Variant = om.get("variant_files", [])
	var vidx := 0
	if typeof(vfiles_var) == TYPE_ARRAY:
		var found := (vfiles_var as Array).find(sprite_file)
		if found >= 0:
			vidx = found
	if vidx < 0 or vidx >= vanims.size() or typeof(vanims[vidx]) != TYPE_DICTIONARY:
		return {}
	var entry := vanims[vidx] as Dictionary
	var afile := String(entry.get("file", ""))
	var frames := int(entry.get("frames", 0))
	if afile.is_empty() or frames <= 1:
		return {}
	return {
		"file": afile,
		"frames": frames,
		"frame_delay": maxi(1, int(entry.get("frame_delay", 8))),
		"frame_w": int(om.get("width", 24)),
		"frame_h": int(om.get("height", 24)),
	}


func _calc_obj_anim_frame(oanim: Dictionary) -> int:
	var frames := maxi(1, int(oanim.get("frames", 1)))
	var delay := maxi(1, int(oanim.get("frame_delay", 8)))
	return int(floor(_obj_anim_clock * 60.0 / float(delay))) % frames


func get_event_nodes_by_color_group(group: String) -> Array[CanvasItem]:
	var res: Array[CanvasItem] = []
	for ev_idx in _event_states.keys():
		var st: Dictionary = _event_states[ev_idx]
		var ev_area := st.get("node") as CanvasItem
		if ev_area == null or not is_instance_valid(ev_area):
			continue
		var pg: Dictionary = st.get("active_page", {})
		var ov_type := String(st.get("sprite_type", ""))
		var stype := ov_type if ov_type != "" else (String(pg.get("sprite_type", "none")) if not pg.is_empty() else "none")
		if group == "map" and stype == "map_object":
			res.append(ev_area)
		elif group == "char" and (stype == "builtin_char" or stype == "custom_char"):
			res.append(ev_area)
	return res


func refresh_event_sprite(ev_idx: int, resync_page: bool = false) -> void:
	if _active_map == null or not _event_states.has(ev_idx):
		return
	var st: Dictionary = _event_states[ev_idx]
	var pg: Dictionary = _sync_event_state_page(ev_idx) if resync_page else (st.get("active_page", {}) as Dictionary)
	var ev_area := st["node"] as Area2D
	var ev_spr := st["sprite"] as Sprite2D
	var gpos: Vector2i = st["grid_pos"]
	var cells := get_event_occupied_cells(ev_idx, pg)
	_update_event_tile_registration(ev_idx, gpos, cells)

	var vis_init := bool(st.get("visual_initialized", false))
	var ov_type := String(st.get("sprite_type", ""))
	var is_hidden := bool(st.get("hidden", false))
	var is_ghost := bool(st.get("ghost_override", false)) or ((not pg.is_empty()) and bool(pg.get("is_ghost", false)))
	var stype := ov_type if ov_type != "" else (String(pg.get("sprite_type", "none")) if not pg.is_empty() else "none")
	var sprite_id := int(st.get("sprite_id", 0)) if (ov_type != "" and int(st.get("sprite_id", -1)) >= 0) else (int(pg.get("sprite_id", 0)) if not pg.is_empty() else 0)
	var solid := _is_event_blocking(ev_idx)
	var obj_ysort := (stype == "map_object") and _map_object_uses_ysort(sprite_id, solid)
	var bucket := "ghost" if is_ghost else ("floor" if (stype == "map_object" and not obj_ysort) else "normal")
	var ysort_nudge := MAP_OBJECT_YSORT_NUDGE_Y if (bucket == "normal" and stype == "map_object") else 0.0
	var nudge_changed := (not vis_init) or (not is_equal_approx(float(st.get("applied_ysort_nudge", 0.0)), ysort_nudge))
	st["applied_ysort_nudge"] = ysort_nudge
	if ev_area != null and is_instance_valid(ev_area):
		_update_event_collision_bounds(ev_area, st, cells, stype, ysort_nudge)
		if not bool(st.get("is_moving", false)):
			var target_pos := Vector2(gpos * PartyCaterpillar.tile_size) + Vector2(0.0, ysort_nudge)
			if not vis_init or (st["applied_pos"] as Vector2) != target_pos:
				ev_area.position = target_pos
				ev_area.set_meta("grid_pos", gpos)
				st["applied_pos"] = target_pos
		if not vis_init or String(st.get("applied_layer_bucket", "")) != bucket:
			var target_parent: Node2D = _events_root
			if bucket == "ghost" and _ghost_events_root != null:
				target_parent = _ghost_events_root
			elif bucket == "floor" and _floor_events_root != null:
				target_parent = _floor_events_root
			if target_parent != null and ev_area.get_parent() != target_parent:
				var cur_p := ev_area.get_parent()
				if cur_p != null:
					cur_p.remove_child(ev_area)
				target_parent.add_child(ev_area)
			ev_area.z_index = 0
			ev_area.z_as_relative = true
			st["applied_layer_bucket"] = bucket
			st["applied_z"] = 0
		var should_monitor := (not is_hidden) and (not bool(GameRegistry.disabled_events.get(ev_idx, false))) and (not pg.is_empty()) and ((int(pg.get("trigger_byte", 0)) & 7) == 1)
		if not vis_init or bool(st["applied_monitoring"]) != should_monitor:
			ev_area.monitoring = should_monitor
			st["applied_monitoring"] = should_monitor
		if not vis_init and ev_area.monitorable:
			ev_area.monitorable = false
		var color_group := "map" if stype == "map_object" else ("char" if (stype == "builtin_char" or stype == "custom_char") else "")
		if not vis_init or String(st.get("applied_color_group", "")) != color_group:
			if color_group == "map":
				ev_area.modulate = ScreenFX.get_map_color()
			elif color_group == "char":
				ev_area.modulate = ScreenFX.get_char_color()
			else:
				ev_area.modulate = Color.WHITE
			st["applied_color_group"] = color_group

	if ev_spr != null:
		var sfile := String(st.get("sprite_file", "")) if ov_type != "" else String(pg.get("sprite_file", ""))
		var tex: Texture2D = null
		var should_show := not (is_hidden or (pg.is_empty() and ov_type == "") or stype == "none" or sfile == "")
		if should_show:
			tex = _load_sprite_tex(sfile)
			if tex == null:
				should_show = false
		if not should_show:
			st["obj_anim"] = {}
			st["applied_obj_anim_file"] = ""
			st["applied_obj_anim_frame"] = -1
			if not vis_init or bool(st["applied_visible"]) != false:
				ev_spr.visible = false
				st["applied_visible"] = false
		else:
			if not vis_init or bool(st["applied_visible"]) != true:
				ev_spr.visible = true
				st["applied_visible"] = true
			var target_mod := Color(1.0, 1.0, 1.0, 0.55 if is_ghost else 1.0)
			if not vis_init or (st["applied_modulate"] as Color) != target_mod:
				ev_spr.modulate = target_mod
				st["applied_modulate"] = target_mod
			var is_char := (stype == "builtin_char" or stype == "custom_char")
			if is_char:
				st["obj_anim"] = {}
				st["applied_obj_anim_file"] = ""
				st["applied_obj_anim_frame"] = -1
				var wf := int(st.get("walk_frame", 1))
				var fc := int(st.get("facing", 2))
				if not vis_init or not bool(st["applied_is_char"]) or String(st["applied_tex_file"]) != sfile or int(st["applied_walk_frame"]) != wf or int(st["applied_facing"]) != fc:
					PartyCaterpillar.apply_char_sprite_frame(ev_spr, tex, wf, fc)
					st["applied_is_char"] = true
					st["applied_tex_file"] = sfile
					st["applied_walk_frame"] = wf
					st["applied_facing"] = fc
			else:
				var oanim := _resolve_map_object_anim(sprite_id, sfile) if stype == "map_object" else {}
				st["obj_anim"] = oanim
				var anim_tex: Texture2D = _load_sprite_tex(String(oanim["file"])) if not oanim.is_empty() else null
				if anim_tex != null:
					var fidx := _calc_obj_anim_frame(oanim)
					var fw := int(oanim["frame_w"])
					var fh := int(oanim["frame_h"])
					var afile := String(oanim["file"])
					if not vis_init or bool(st["applied_is_char"]) or nudge_changed or String(st.get("applied_obj_anim_file", "")) != afile or int(st.get("applied_obj_anim_frame", -1)) != fidx:
						ev_spr.texture = anim_tex
						ev_spr.region_enabled = true
						ev_spr.region_rect = Rect2(float(fidx * fw), 0.0, float(fw), float(fh))
						ev_spr.flip_h = false
						ev_spr.offset = Vector2(0.0, -float(fh - 24) - ysort_nudge)
						st["applied_is_char"] = false
						st["applied_tex_file"] = sfile
						st["applied_obj_anim_file"] = afile
						st["applied_obj_anim_frame"] = fidx
						st["applied_walk_frame"] = -1
						st["applied_facing"] = -1
				elif not vis_init or bool(st["applied_is_char"]) or nudge_changed or String(st["applied_tex_file"]) != sfile or not String(st.get("applied_obj_anim_file", "")).is_empty():
					ev_spr.texture = tex
					ev_spr.region_enabled = false
					ev_spr.flip_h = false
					ev_spr.offset = Vector2(0.0, -float(tex.get_height() - 24) - ysort_nudge)
					st["applied_is_char"] = false
					st["applied_tex_file"] = sfile
					st["applied_obj_anim_file"] = ""
					st["applied_obj_anim_frame"] = -1
					st["applied_walk_frame"] = -1
					st["applied_facing"] = -1
	st["visual_initialized"] = true


func refresh_all_event_sprites() -> void:
	_pages_dirty = false
	_refresh_deferred = false
	if _active_map == null:
		return
	for ev_idx in range(_event_defs.size()):
		refresh_event_sprite(ev_idx, true)
	_rebuild_moving_list()


func get_event_occupied_cells(ev_idx: int, page: Dictionary) -> Array[Dictionary]:
	var st: Dictionary = _event_states.get(ev_idx, {})
	var ov_type := String(st.get("sprite_type", ""))
	var stype := ov_type if ov_type != "" else (String(page.get("sprite_type", "none")) if not page.is_empty() else "none")
	var sprite_id := int(st.get("sprite_id", 0)) if (ov_type != "" and int(st.get("sprite_id", -1)) >= 0) else (int(page.get("sprite_id", 0)) if not page.is_empty() else 0)
	var tr := (int(page.get("trigger_byte", 0)) & 7) if not page.is_empty() else 0
	var is_interactive := (tr >= 1 and tr <= 4)
	if stype == "map_object":
		var om := _get_map_object_meta(sprite_id)
		if om.is_empty():
			return [{"dx": 0, "dy": 0, "passable": false}]
		var raw_cells: Array = []
		var om_cells: Variant = om.get("cells", [])
		if typeof(om_cells) == TYPE_ARRAY and not (om_cells as Array).is_empty():
			raw_cells = om_cells as Array
		else:
			var w := int(om.get("width", 24))
			var h := int(om.get("height", 24))
			var p_bl := bool(om.get("passable", false))
			var p_br := bool(om.get("passable_right", p_bl))
			var p_tl := bool(om.get("passable_top", true))
			var p_tr := bool(om.get("passable_top_right", p_tl))
			raw_cells.append({"dx": 0, "dy": 0, "passable": p_bl})
			if w >= 48 or sprite_id >= wide_object_sprite_threshold:
				raw_cells.append({"dx": 1, "dy": 0, "passable": p_br})
			if h >= 48:
				raw_cells.append({"dx": 0, "dy": -1, "passable": p_tl})
			if (w >= 48 or sprite_id >= wide_object_sprite_threshold) and h >= 48:
				raw_cells.append({"dx": 1, "dy": -1, "passable": p_tr})
		var res: Array[Dictionary] = []
		for rc in raw_cells:
			if typeof(rc) != TYPE_DICTIONARY:
				continue
			var cd := rc as Dictionary
			var dx := int(cd.get("dx", 0))
			var dy := int(cd.get("dy", 0))
			var cpass := bool(cd.get("passable", true))
			var has_pbyte := cd.has("pass_byte")
			var pbyte := int(cd.get("pass_byte", 0))
			var p_override := cpass and (((pbyte & 0x40) != 0) if has_pbyte else (dx == 0 and dy == 0))
			if (dx == 0 and dy == 0) or (not cpass) or p_override or is_interactive:
				res.append({"dx": dx, "dy": dy, "passable": cpass, "pass_override": p_override})
		if res.is_empty():
			var fb_pass := bool(om.get("passable", false))
			return [{"dx": 0, "dy": 0, "passable": fb_pass, "pass_override": fb_pass}]
		return res
	var is_char := (stype == "builtin_char" or stype == "custom_char")
	return [{"dx": 0, "dy": 0, "passable": not is_char, "pass_override": false}]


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


func _map_object_uses_ysort(sprite_id: int, solid: bool) -> bool:
	var om := _get_map_object_meta(sprite_id)
	if om.is_empty():
		return solid
	var raw_cells: Variant = om.get("cells", [])
	if raw_cells is Array and not (raw_cells as Array).is_empty():
		for cell in (raw_cells as Array):
			if cell is Dictionary and (int(cell.get("pass_byte", 0)) & 0x10) != 0:
				return true
		return false
	if om.has("pass_byte"):
		return (int(om.get("pass_byte", 0)) & 0x10) != 0
	return solid


func _is_event_blocking(ev_idx: int, check_tile: Vector2i = Vector2i(-999, -999)) -> bool:
	var st: Dictionary = _event_states.get(ev_idx, {})
	if st.is_empty() or bool(st.get("hidden", false)) or bool(st.get("ghost_override", false)):
		return false
	var pg: Dictionary = st.get("active_page", {})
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
		var cp_var: Variant = st.get("cell_passable", {})
		var cp: Dictionary = cp_var if typeof(cp_var) == TYPE_DICTIONARY else {}
		if check_tile.x != -999:
			if cp.has(check_tile):
				return not bool(cp[check_tile])
			var om_c := _get_map_object_meta(sprite_id)
			if om_c.is_empty():
				return true
			var gpos: Vector2i = st["grid_pos"]
			if get_event_footprint_tiles(ev_idx, pg) > 1 and check_tile.x == gpos.x + 1:
				return not bool(om_c.get("passable_right", false))
			return not bool(om_c.get("passable", false))
		if not cp.is_empty():
			for v in cp.values():
				if not bool(v):
					return true
			return false
		var om := _get_map_object_meta(sprite_id)
		if om.is_empty():
			return true
		return not bool(om.get("passable", false))
	return stype == "builtin_char" or stype == "custom_char"


func _find_events_at(tile_pos: Vector2i) -> Array:
	_ensure_pages_synced()
	var hits: Array = []
	var idxs: Array = _events_by_tile.get(tile_pos, [])
	for raw_idx in idxs:
		var ev_idx := int(raw_idx)
		if not _event_states.has(ev_idx):
			continue
		var st: Dictionary = _event_states[ev_idx]
		var pg: Dictionary = st.get("active_page", {})
		hits.append({"idx": ev_idx, "def": st["def"], "pg": pg, "state": st})
	return hits


func _does_event_override_tile_passable(ev_idx: int, check_tile: Vector2i) -> bool:
	var st: Dictionary = _event_states.get(ev_idx, {})
	if st.is_empty() or bool(st.get("hidden", false)) or bool(st.get("ghost_override", false)):
		return false
	var pg: Dictionary = st.get("active_page", {})
	var ov_type := String(st.get("sprite_type", ""))
	if pg.is_empty() and ov_type == "":
		return false
	if not pg.is_empty() and bool(pg.get("is_ghost", false)):
		return false
	var stype := ov_type if ov_type != "" else String(pg.get("sprite_type", "none"))
	if stype != "map_object":
		return false
	var co_var: Variant = st.get("cell_pass_override", {})
	if typeof(co_var) == TYPE_DICTIONARY and (co_var as Dictionary).has(check_tile):
		return bool((co_var as Dictionary)[check_tile])
	return false


func is_tile_passable(tile_pos: Vector2i, ignore_event_idx: int = -1, ignore_char_events: bool = false) -> bool:
	if _active_map == null:
		return true
	if tile_pos.x < 0 or tile_pos.y < 0 or tile_pos.x >= _map_size.x or tile_pos.y >= _map_size.y:
		return false
	var event_passable_override := false
	for h in _find_events_at(tile_pos):
		var eidx := int(h["idx"])
		if eidx == ignore_event_idx:
			continue
		if ignore_char_events and _is_char_event(eidx):
			continue
		if _is_event_blocking(eidx, tile_pos):
			return false
		if _does_event_override_tile_passable(eidx, tile_pos):
			event_passable_override = true
	if event_passable_override:
		return true
	if _ground_layer != null:
		var td1 := _ground_layer.get_cell_tile_data(tile_pos)
		if td1 == null and _sub_ground_layer != null:
			td1 = _sub_ground_layer.get_cell_tile_data(tile_pos)
		var p1_ok := td1 != null and bool(td1.get_custom_data("passable"))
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
	if is_busy() or _active_map == null or GameRegistry.is_debug_noclip_active():
		return false
	var blocked := not is_tile_passable(target_tile)
	for h in _find_events_at(target_tile):
		var eidx := int(h["idx"])
		var st: Dictionary = h["state"]
		if bool(GameRegistry.disabled_events.get(eidx, false)) or bool(st.get("hidden", false)):
			continue
		var pg: Dictionary = h["pg"]
		if not pg.is_empty() and (int(pg.get("trigger_byte", 0)) & 7) == 1 and _trigger_dir_allows(pg, move_dir):
			if blocked or _is_event_blocking(eidx, target_tile):
				execute_event_index(eidx)
				return true
	return false


func trigger_touch_at(tile_pos: Vector2i, move_dir: int) -> bool:
	if is_busy() or _active_map == null or GameRegistry.is_debug_noclip_active():
		return false
	for h in _find_events_at(tile_pos):
		var eidx := int(h["idx"])
		var st: Dictionary = h["state"]
		if bool(GameRegistry.disabled_events.get(eidx, false)) or bool(st.get("hidden", false)):
			continue
		var pg: Dictionary = h["pg"]
		if not pg.is_empty() and (int(pg.get("trigger_byte", 0)) & 7) == 1 and _trigger_dir_allows(pg, move_dir):
			_last_touch_step_token = "%d:%d,%d" % [eidx, tile_pos.x, tile_pos.y]
			execute_event_index(eidx)
			return true
	return false


func _face_event_toward_player(ev_idx: int, player_facing: int) -> void:
	if not allow_npc_turn_to_face or not _event_states.has(ev_idx):
		return
	var st: Dictionary = _event_states[ev_idx]
	var pg: Dictionary = st.get("active_page", {})
	if pg.is_empty() or bool(pg.get("fixed_facing", false)):
		return
	var stype := String(st.get("sprite_type", ""))
	if stype == "":
		stype = String(pg.get("sprite_type", "none"))
	if stype == "builtin_char" or stype == "custom_char":
		st["facing"] = (player_facing + 2) & 3
		refresh_event_sprite(ev_idx, false)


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
	_face_event_toward_player(eidx, player_facing)
	execute_event_index(eidx)
	return true


func find_use_item_event_index(player_tile: Vector2i, player_facing: int, item_id: int) -> int:
	if is_busy() or _active_map == null:
		return -1
	var it: Dictionary = GameRegistry.items_by_id.get(item_id, {})
	var check_coords := [player_tile, player_tile + PS1_DIRS[player_facing & 3]]
	for cp in check_coords:
		for h in _find_events_at(cp):
			var eidx := int(h["idx"])
			var st: Dictionary = h["state"]
			if bool(GameRegistry.disabled_events.get(eidx, false)) or bool(st.get("hidden", false)):
				continue
			var pg: Dictionary = h["pg"]
			if pg.is_empty() or not _trigger_dir_allows(pg, player_facing):
				continue
			var tr := int(pg.get("trigger_byte", 0)) & 7
			var req := int(pg.get("required_item_id", -1))
			if tr == 4 and req == item_id:
				return eidx
			if tr == 3 and (req == item_id or (int(it.get("item_type", 0)) == 9 and int(it.get("sub_type", -1)) == req)):
				return eidx
	return -1


func trigger_use_item_event_index(ev_idx: int, player_facing: int, broken_item_name: String = "") -> void:
	if ev_idx < 0:
		return
	_face_event_toward_player(ev_idx, player_facing)
	execute_event_index(ev_idx, broken_item_name)


func trigger_use_item_at(player_tile: Vector2i, player_facing: int, item_id: int, broken_item_name: String = "") -> bool:
	var ev_idx := find_use_item_event_index(player_tile, player_facing, item_id)
	if ev_idx < 0:
		return false
	trigger_use_item_event_index(ev_idx, player_facing, broken_item_name)
	return true


func _mark_treasure_event_opened(ev_idx: int, ev_def: Dictionary) -> void:
	var found_treasure_sw := false
	var pages_t: Array = ev_def.get("pages", [])
	if not pages_t.is_empty():
		for cond in pages_t[0].get("conditions", []):
			if typeof(cond) == TYPE_DICTIONARY and String(cond.get("type", "")) == "switch_on":
				GameRegistry.set_treasure_switch(int(cond.get("switch_id", 0)), true)
				found_treasure_sw = true
	if not found_treasure_sw:
		GameRegistry.disabled_events[ev_idx] = true
		_mark_pages_dirty()


func _collect_scene_event_entries(map_node: Node2D) -> Array[Dictionary]:
	var indexed: Array[Dictionary] = []
	var unindexed: Array[Dictionary] = []
	var seen: Dictionary = {}
	var containers: Array[Node] = []
	var ev_root := map_node.get_node_or_null("Events")
	if ev_root != null:
		containers.append(ev_root)
	containers.append(map_node)
	var order := 0
	for container in containers:
		for ch in container.get_children():
			if ch == null or seen.has(ch.get_instance_id()):
				continue
			if ch is Area2D and ch.has_method("to_event_def"):
				seen[ch.get_instance_id()] = true
				var raw_idx_val: Variant = ch.get("event_index")
				var raw_idx := int(raw_idx_val) if raw_idx_val != null else -1
				var entry := {"node": ch, "raw_index": raw_idx, "order": order}
				order += 1
				if raw_idx >= 0:
					indexed.append(entry)
				else:
					unindexed.append(entry)
	indexed.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := int(a["raw_index"])
		var rb := int(b["raw_index"])
		if ra != rb:
			return ra < rb
		return int(a["order"]) < int(b["order"])
	)
	var out: Array[Dictionary] = []
	out.append_array(indexed)
	out.append_array(unindexed)
	return out


func _get_event_node(ev_idx: int) -> Node:
	if not _event_states.has(ev_idx):
		return null
	var n: Variant = _event_states[ev_idx].get("node")
	return n as Node if (n != null and is_instance_valid(n)) else null


func find_event_index_for_node(ev_node: Node) -> int:
	if ev_node == null or not is_instance_valid(ev_node):
		return -1
	for k in _event_states.keys():
		var st: Dictionary = _event_states[k]
		if st.get("node") == ev_node:
			return int(k)
	return -1


func execute_event_node(ev_node: Node) -> bool:
	if ev_node == null or not is_instance_valid(ev_node):
		return false
	var ev_idx := find_event_index_for_node(ev_node)
	if ev_idx >= 0:
		execute_event_index(ev_idx)
		return true
	if ev_node.has_method("has_custom_page_execution") and ev_node.has_method("execute_page"):
		var target_page := 0
		if ev_node.has_method("to_event_def"):
			var raw_def: Variant = ev_node.call("to_event_def", 0)
			if typeof(raw_def) == TYPE_DICTIONARY:
				var pg := get_active_page(raw_def as Dictionary)
				if not pg.is_empty():
					target_page = int(pg.get("page_index", 0))
		if bool(ev_node.call("has_custom_page_execution", target_page)):
			var tok := begin_external_cutscene()
			if ev_node.has_signal("event_triggered"):
				ev_node.emit_signal("event_triggered", target_page)
			await ev_node.call("execute_page", target_page, _active_map)
			end_external_cutscene(tok)
			if is_instance_valid(ev_node) and ev_node.has_signal("event_finished"):
				ev_node.emit_signal("event_finished", target_page)
			return true
	return false


func find_cutscene_hook(hook_id: String, root_override: Node = null) -> Node:
	if hook_id.is_empty():
		return null
	var root: Node = root_override if root_override != null else _active_map
	if root == null or not is_instance_valid(root):
		return null
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur != null and is_instance_valid(cur):
			if cur.has_method("play_cutscene") and cur.has_method("matches_hook_id"):
				if bool(cur.call("matches_hook_id", hook_id)):
					return cur
			var children := cur.get_children()
			for i in range(children.size() - 1, -1, -1):
				stack.append(children[i])
	return null


func play_cutscene_hook(hook_id: String, anim_override: StringName = &"", root_override: Node = null) -> bool:
	var hook := find_cutscene_hook(hook_id, root_override)
	if hook == null:
		return false
	var res: Variant = await hook.call("play_cutscene", anim_override)
	return bool(res) if typeof(res) == TYPE_BOOL else true


func _has_page_executable(ev_idx: int, pg: Dictionary) -> bool:
	if pg.is_empty():
		return false
	var ev_node := _get_event_node(ev_idx)
	var pidx := int(pg.get("page_index", 0))
	if ev_node != null and ev_node.has_method("has_custom_page_execution") and bool(ev_node.call("has_custom_page_execution", pidx)):
		return true
	var fname := String(pg.get("func_name", ""))
	if fname.is_empty():
		return false
	if ev_node != null and ev_node.has_method(fname):
		return true
	return _active_map != null and _active_map.has_method(fname)


func _invoke_page_executable(ev_idx: int, pg: Dictionary) -> void:
	if pg.is_empty():
		return
	var ev_node := _get_event_node(ev_idx)
	var pidx := int(pg.get("page_index", 0))
	if ev_node != null and ev_node.has_method("has_custom_page_execution") and bool(ev_node.call("has_custom_page_execution", pidx)):
		await ev_node.call("execute_page", pidx, _active_map)
		return
	var fname := String(pg.get("func_name", ""))
	if fname.is_empty():
		return
	if ev_node != null and ev_node.has_method(fname):
		await ev_node.call(fname)
	elif _active_map != null and _active_map.has_method(fname):
		await _active_map.call(fname)


func execute_event_index(ev_idx: int, broken_item_name: String = "") -> void:
	_ensure_pages_synced()
	if _active_map == null or not _event_states.has(ev_idx):
		return
	if bool(GameRegistry.disabled_events.get(ev_idx, false)):
		return
	var st: Dictionary = _event_states[ev_idx]
	var ev_def: Dictionary = st["def"]
	var pg := get_active_page(ev_def)
	if pg.is_empty():
		return
	var is_treasure := bool(ev_def.get("is_treasure", false))
	var has_exec := _has_page_executable(ev_idx, pg)
	if not has_exec and broken_item_name.is_empty():
		if is_treasure:
			_mark_treasure_event_opened(ev_idx, ev_def)
			refresh_event_sprite(ev_idx, true)
			_rebuild_moving_list()
		return
	_run_event_coroutine(ev_idx, int(ev_def.get("event_id", ev_idx)), int(pg.get("page_index", 0)), pg, broken_item_name, is_treasure)


func _run_event_coroutine(ev_idx: int, event_id: int, page_index: int, pg: Dictionary, broken_item_name: String = "", is_treasure: bool = false) -> void:
	var gen := _map_generation
	_cutscene_depth += 1
	_active_event_stack.append(ev_idx)
	_speaking_event_id = event_id
	if is_treasure and _event_states.has(ev_idx):
		_mark_treasure_event_opened(ev_idx, _event_states[ev_idx]["def"])
	var ev_node := _get_event_node(ev_idx)
	event_started.emit(event_id, page_index)
	if ev_node != null and is_instance_valid(ev_node) and ev_node.has_signal("event_triggered"):
		ev_node.emit_signal("event_triggered", page_index)
	var iter_count := 0
	while _active_map != null and _has_page_executable(ev_idx, pg) and gen == _map_generation:
		_page_loop_requested = false
		await _invoke_page_executable(ev_idx, pg)
		iter_count += 1
		if not _page_loop_requested or iter_count >= max_page_loops:
			break
		if is_inside_tree():
			await get_tree().process_frame
	_page_loop_requested = false
	if gen == _map_generation:
		if not _active_event_stack.is_empty():
			_active_event_stack.pop_back()
		_speaking_event_id = -1
	var should_show_break := (not broken_item_name.is_empty()) and MenuStack.show_field_item_break_message and is_inside_tree() and not MapDirector.is_on_title()
	if should_show_break:
		if gen == _map_generation and _pages_dirty and _active_map != null:
			refresh_all_event_sprites()
		var bumped_depth := (gen != _map_generation)
		if bumped_depth:
			_cutscene_depth += 1
		AudioDirector.play_sfx(MenuStack.item_break_sfx, 10)
		await MenuStack.show_message("%s Was Broken!" % broken_item_name)
		if bumped_depth:
			_cutscene_depth = maxi(0, _cutscene_depth - 1)
	_cutscene_depth = maxi(0, _cutscene_depth - 1)
	if gen == _map_generation:
		_on_event_chain_finished()
		if ev_node != null and is_instance_valid(ev_node) and ev_node.has_signal("event_finished"):
			ev_node.emit_signal("event_finished", page_index)
		event_finished.emit(event_id)
	else:
		_on_event_chain_finished()
		if ev_node != null and is_instance_valid(ev_node) and ev_node.has_signal("event_finished"):
			ev_node.emit_signal("event_finished", page_index)


func request_page_loop() -> void:
	_page_loop_requested = true


func _resolve_event_anchor_local(ev_idx: int) -> Dictionary:
	if not _event_states.has(ev_idx):
		return {"pos": Vector2(12.0, 0.0), "height": 24.0}
	var st: Dictionary = _event_states[ev_idx]
	var ev_def: Dictionary = st["def"]
	var cached_pg: Variant = st.get("active_page", {})
	var pg: Dictionary = cached_pg if (typeof(cached_pg) == TYPE_DICTIONARY and not (cached_pg as Dictionary).is_empty()) else get_active_page(ev_def)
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
	await GameRegistry.wait_pending_snapshot_capture()
	if _active_map == null:
		return
	for pass_i in range(2):
		var allow_treasure := (pass_i == 1)
		for idx in range(_event_defs.size()):
			var ev_def: Dictionary = _event_defs[idx]
			if bool(ev_def.get("is_clone", false)):
				continue
			if int(ev_def.get("event_id", -1)) != event_id:
				continue
			if not allow_treasure and (bool(ev_def.get("is_treasure", false)) or bool(GameRegistry.disabled_events.get(idx, false))):
				continue
			var tpages: Array = ev_def.get("pages", [])
			if tpages.is_empty():
				continue
			var p_idx := (tpages.size() - page_num) if tpages.size() >= page_num else 0
			var tpg: Dictionary = tpages[clampi(p_idx, 0, tpages.size() - 1)]
			# PS1 CALL_EVENT applies target page takeover (sprite, move_type, facing) even for 0-command pages.
			var targets := _get_linked_event_indices(idx)
			for t_idx in targets:
				if _event_states.has(t_idx):
					var st: Dictionary = _event_states[t_idx]
					st["last_page_idx"] = int(tpg.get("page_index", p_idx))
					st["active_page"] = tpg
					st["move_type"] = int(tpg.get("move_type", 0))
					st["sprite_type"] = String(tpg.get("sprite_type", "none"))
					st["sprite_id"] = int(tpg.get("sprite_id", 0))
					st["sprite_file"] = String(tpg.get("sprite_file", ""))
					st["hidden"] = false
					st["ghost_override"] = bool(tpg.get("is_ghost", false))
					if tpg.has("initial_facing"):
						st["facing"] = int(tpg["initial_facing"]) & 3
			_active_event_stack.append(idx)
			for t_idx in targets:
				refresh_event_sprite(t_idx, false)
			_rebuild_moving_list()
			if ScreenFX.is_pre_fade_intro():
				await ScreenFX.finish_pre_fade_intro()
			if _has_page_executable(idx, tpg):
				var call_node := _get_event_node(idx)
				var call_page_idx := int(tpg.get("page_index", p_idx))
				if call_node != null and is_instance_valid(call_node) and call_node.has_signal("event_triggered"):
					call_node.emit_signal("event_triggered", call_page_idx)
				await _invoke_page_executable(idx, tpg)
				if call_node != null and is_instance_valid(call_node) and call_node.has_signal("event_finished"):
					call_node.emit_signal("event_finished", call_page_idx)
			if not _active_event_stack.is_empty():
				_active_event_stack.pop_back()
			_rebuild_moving_list()
			_on_event_chain_finished()
			return


func disable_current_event() -> void:
	if not _active_event_stack.is_empty():
		var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
		for t_idx in _get_linked_event_indices(ev_idx):
			GameRegistry.disabled_events[t_idx] = true
			refresh_event_sprite(t_idx, false)
		_rebuild_moving_list()


func pace_event_frames(ps1_frames: int) -> void:
	if not ps1_command_pacing_enabled or ps1_frames <= 0 or event_timing_scale <= 0.0:
		return
	if ScreenFX.is_pre_fade_intro() or DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	if ps1_frames == 1 and is_equal_approx(event_timing_scale, 1.0) and is_equal_approx(ps1_tick_rate_hz, 60.0):
		await get_tree().process_frame
	else:
		var sec := (float(ps1_frames) / maxf(1.0, ps1_tick_rate_hz)) * event_timing_scale
		await get_tree().create_timer(sec).timeout


func pace_sfx_command(sfx_id: int, param: int = 10) -> void:
	await GameRegistry.wait_pending_snapshot_capture()
	if not ScreenFX.is_pre_fade_intro():
		AudioDirector.play_sfx(sfx_id, param)
	await pace_event_frames(sfx_command_frames)


func pace_hero_facing(facing: int) -> void:
	PartyCaterpillar.set_leader_facing(facing)
	await pace_event_frames(facing_command_frames)


func pace_party_display_mode(mode: int) -> void:
	PartyCaterpillar.set_party_display_mode(mode)
	await pace_event_frames(gfx_command_frames)


func pace_hero_gfx(hero_id: int, gfx_id: int, pal_var: int = 0) -> void:
	await GameRegistry.wait_pending_snapshot_capture()
	PartyCaterpillar.set_hero_gfx(hero_id, gfx_id, pal_var)
	await pace_event_frames(gfx_command_frames)


func set_active_event_dir(dir_val: int) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if dir_val >= 0 and dir_val <= 3:
		for t_idx in _get_linked_event_indices(ev_idx):
			if _event_states.has(t_idx):
				_event_states[t_idx]["facing"] = dir_val
				refresh_event_sprite(t_idx, false)
	await pace_event_frames(event_dir_command_frames)


func turn_active_event(delta_dir: int) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx):
		return
	var targets := _get_linked_event_indices(ev_idx)
	var gen := _map_generation
	if ScreenFX.is_pre_fade_intro() or DisplayServer.get_name() == "headless" or not is_inside_tree() or not ps1_command_pacing_enabled or event_timing_scale <= 0.0:
		for t_idx in targets:
			if _event_states.has(t_idx):
				var cur0 := int(_event_states[t_idx].get("facing", 2))
				_event_states[t_idx]["facing"] = (cur0 + delta_dir * 4) & 3
				refresh_event_sprite(t_idx, false)
		return
	for _step in range(4):
		if gen != _map_generation or not _event_states.has(ev_idx):
			return
		for t_idx in targets:
			if _event_states.has(t_idx):
				var cur := int(_event_states[t_idx].get("facing", 2))
				_event_states[t_idx]["facing"] = (cur + delta_dir) & 3
				refresh_event_sprite(t_idx, false)
		await pace_event_frames(turn_spin_step_frames)


func _resolve_event_step_duration(speed: int) -> float:
	var fast := (speed & 0x10) != 0
	var slow := (speed & 0x08) != 0
	var base := npc_fast_step_duration_sec if fast else (npc_slow_step_duration_sec if slow else npc_step_duration_sec)
	if ps1_command_pacing_enabled:
		return base * maxf(0.0, event_timing_scale)
	return base


func _is_event_ghost_or_hidden(ev_idx: int) -> bool:
	var st: Dictionary = _event_states.get(ev_idx, {})
	if st.is_empty() or bool(st.get("hidden", false)) or bool(st.get("ghost_override", false)):
		return true
	var pg: Dictionary = st.get("active_page", {})
	if not pg.is_empty() and bool(pg.get("is_ghost", false)):
		return true
	return false


func _is_char_event(ev_idx: int) -> bool:
	var st: Dictionary = _event_states.get(ev_idx, {})
	if st.is_empty():
		return false
	var pg: Dictionary = st.get("active_page", {})
	var ov_type := String(st.get("sprite_type", ""))
	var stype := ov_type if ov_type != "" else String(pg.get("sprite_type", "none"))
	return stype == "builtin_char" or stype == "custom_char"


## check_party=true: strict avoidance (terrain, solid events, character events, party).
## check_party=false: overlap mode for scripted paths (terrain + solid map objects only;
## may share a tile with the party or another character event).
func _can_event_step_to(ev_idx: int, target_origin: Vector2i, check_party: bool = true) -> bool:
	if _active_map == null or not _event_states.has(ev_idx):
		return false
	if _is_event_ghost_or_hidden(ev_idx):
		return target_origin.x >= 0 and target_origin.y >= 0 and target_origin.x < _map_size.x and target_origin.y < _map_size.y
	var st: Dictionary = _event_states[ev_idx]
	var offsets: Array = st.get("occupied_offsets", [])
	if offsets.is_empty():
		offsets = [{"dx": 0, "dy": 0}]
	for cell in offsets:
		var cp := target_origin + Vector2i(int((cell as Dictionary).get("dx", 0)), int((cell as Dictionary).get("dy", 0)))
		if not is_tile_passable(cp, ev_idx, not check_party):
			return false
		if check_party and PartyCaterpillar.is_tile_occupied_by_party(cp):
			return false
	return true


func _find_event_bfs_path(ev_idx: int, start_tile: Vector2i, target_tile: Vector2i, check_party: bool = true) -> Array[Vector2i]:
	if start_tile == target_tile:
		return []
	var queue: Array[Vector2i] = [start_tile]
	var parent: Dictionary = {start_tile: start_tile}
	var max_nodes := maxi(64, _map_size.x * _map_size.y)
	var best_tile := start_tile
	var best_dist := absi(target_tile.x - start_tile.x) + absi(target_tile.y - start_tile.y)
	var found := false
	var q_idx := 0
	while q_idx < queue.size() and parent.size() < max_nodes:
		var cur := queue[q_idx]
		q_idx += 1
		if cur == target_tile:
			found = true
			best_tile = cur
			break
		for dir_vec in PS1_DIRS:
			var nxt := cur + dir_vec
			if parent.has(nxt):
				continue
			if not _can_event_step_to(ev_idx, nxt, check_party):
				continue
			parent[nxt] = cur
			var d := absi(target_tile.x - nxt.x) + absi(target_tile.y - nxt.y)
			if d < best_dist:
				best_dist = d
				best_tile = nxt
			queue.append(nxt)
	var goal := target_tile if found else best_tile
	if goal == start_tile:
		return []
	var rev_path: Array[Vector2i] = []
	var trace := goal
	while trace != start_tile:
		rev_path.append(trace)
		if not parent.has(trace):
			return []
		trace = parent[trace]
	rev_path.reverse()
	return rev_path


func _is_in_map_bounds(tile_pos: Vector2i) -> bool:
	return tile_pos.x >= 0 and tile_pos.y >= 0 and tile_pos.x < _map_size.x and tile_pos.y < _map_size.y


## Match RPG3.EXE 0x80039E50: walk the shorter non-zero axis first, then the remaining axis
## (ties walk Y first). Used for PS1-faithful scripted MOVE_EVENT_TO Choreography.
func _build_ps1_direct_path(start_tile: Vector2i, target_tile: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var dx := target_tile.x - start_tile.x
	var dy := target_tile.y - start_tile.y
	if dx == 0 and dy == 0:
		return path
	var cur := start_tile
	var x_first := (absi(dx) < absi(dy) and dx != 0) or dy == 0
	if x_first:
		var sx := 1 if dx > 0 else -1
		while cur.x != target_tile.x:
			cur.x += sx
			path.append(cur)
		var sy := 1 if dy > 0 else -1
		while cur.y != target_tile.y:
			cur.y += sy
			path.append(cur)
	else:
		var sy := 1 if dy > 0 else -1
		while cur.y != target_tile.y:
			cur.y += sy
			path.append(cur)
		var sx := 1 if dx > 0 else -1
		while cur.x != target_tile.x:
			cur.x += sx
			path.append(cur)
	return path


func _step_events_parallel(step_list: Array[Dictionary], dur: float, keep_facing: bool = false) -> void:
	if step_list.is_empty():
		return
	var gen := _map_generation
	var active_entries: Array[Dictionary] = []
	for item in step_list:
		var t_idx := int(item.get("idx", -1))
		var dir_val := int(item.get("dir", 2))
		if not _event_states.has(t_idx):
			continue
		var st: Dictionary = _event_states[t_idx]
		var ov_type := String(st.get("sprite_type", ""))
		if ov_type != "map_object" and not keep_facing:
			st["facing"] = dir_val & 3
		var next_phase := (int(st.get("walk_phase", 0)) + 1) & 3
		st["walk_phase"] = next_phase
		st["walk_frame"] = PartyCaterpillar.WALK_FRAME_CYCLE[next_phase]
		var next_tile: Vector2i = st["grid_pos"] + PS1_DIRS[dir_val & 3]
		st["grid_pos"] = next_tile
		st["is_moving"] = true
		refresh_event_sprite(t_idx, false)
		var ev_area := st["node"] as Area2D
		var move_target := Vector2(next_tile * PartyCaterpillar.tile_size) + Vector2(0.0, float(st.get("applied_ysort_nudge", 0.0)))
		active_entries.append({"idx": t_idx, "area": ev_area, "target": move_target})
	if active_entries.is_empty():
		return
	var skip_wait := ScreenFX.is_pre_fade_intro() or DisplayServer.get_name() == "headless" or dur <= 0.001 or not is_inside_tree()
	if skip_wait:
		for entry in active_entries:
			var ev_area := entry["area"] as Area2D
			if ev_area != null and is_instance_valid(ev_area):
				ev_area.position = entry["target"]
	else:
		var tw: Tween = null
		for entry in active_entries:
			var ev_area := entry["area"] as Area2D
			if ev_area != null and is_instance_valid(ev_area):
				if tw == null:
					tw = create_tween().set_parallel(true)
				tw.tween_property(ev_area, "position", entry["target"], dur)
		if tw != null:
			await tw.finished
		else:
			await get_tree().create_timer(dur).timeout
	if gen != _map_generation:
		return
	for entry in active_entries:
		var t_idx := int(entry["idx"])
		if _event_states.has(t_idx):
			_event_states[t_idx]["is_moving"] = false
			refresh_event_sprite(t_idx, false)


func move_active_event(dir_val: int, steps: int, speed: int = 0) -> void:
	if _active_event_stack.is_empty() or dir_val < 0 or dir_val > 3:
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx):
		return
	var dur := _resolve_event_step_duration(speed)
	var keep_facing := (speed & 0x02) != 0
	var targets := _get_linked_event_indices(ev_idx)
	var stopped: Dictionary = {}
	var gen := _map_generation
	for _i in range(maxi(0, steps)):
		if gen != _map_generation or not _event_states.has(ev_idx):
			return
		var step_list: Array[Dictionary] = []
		for t_idx in targets:
			if stopped.has(t_idx) or not _event_states.has(t_idx):
				continue
			var st: Dictionary = _event_states[t_idx]
			var next_tile: Vector2i = st["grid_pos"] + PS1_DIRS[dir_val & 3]
			# RPG3.EXE 0x80039718 -> 0x8002AE1C stops MOVE_SELF only on return 2 (out of bounds),
			# ignoring impassable tiles, objects, NPCs, and the party so scripted jumps/falls work.
			if not _is_in_map_bounds(next_tile):
				var ov_type := String(st.get("sprite_type", ""))
				if ov_type != "map_object" and not keep_facing:
					st["facing"] = dir_val & 3
					refresh_event_sprite(t_idx, false)
				stopped[t_idx] = true
				continue
			step_list.append({"idx": t_idx, "dir": dir_val})
		if step_list.is_empty():
			break
		await _step_events_parallel(step_list, dur, keep_facing)


func move_active_event_to(target_tile: Vector2i, speed: int = 0) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx):
		return
	var dur := _resolve_event_step_duration(speed)
	var keep_facing := (speed & 0x02) != 0
	var clamped_target := Vector2i(
		clampi(target_tile.x, 0, maxi(0, _map_size.x - 1)),
		clampi(target_tile.y, 0, maxi(0, _map_size.y - 1))
	)
	var gen := _map_generation
	var targets := _get_linked_event_indices(ev_idx)
	var paths: Dictionary = {}
	var max_steps := 0
	for t_idx in targets:
		if not _event_states.has(t_idx):
			continue
		var st_t: Dictionary = _event_states[t_idx]
		var path_t := _plan_scripted_event_path(t_idx, st_t["grid_pos"], clamped_target)
		paths[t_idx] = path_t
		if path_t.size() > max_steps:
			max_steps = path_t.size()
	for step_i in range(max_steps):
		if gen != _map_generation or not _event_states.has(ev_idx):
			return
		var step_list: Array[Dictionary] = []
		for t_idx in targets:
			if not _event_states.has(t_idx) or not paths.has(t_idx):
				continue
			var path_t: Array[Vector2i] = paths[t_idx]
			if step_i >= path_t.size():
				continue
			var st_t: Dictionary = _event_states[t_idx]
			var step_dir := PS1_DIRS.find(path_t[step_i] - st_t["grid_pos"])
			if step_dir >= 0:
				step_list.append({"idx": t_idx, "dir": step_dir})
		if step_list.is_empty():
			break
		await _step_events_parallel(step_list, dur, keep_facing)


## In DETOUR_AROUND_PARTY mode: check the PS1 direct path first. If it crosses impassable
## terrain or a solid map object (e.g. falling over a wall), run the direct path verbatim.
## Only when the direct path is walkable terrain blocked solely by the party/NPCs, take a
## short walkable BFS detour (<= manhattan + scripted_detour_max_extra_steps) if available.
func _plan_scripted_event_path(ev_idx: int, start_tile: Vector2i, target_tile: Vector2i) -> Array[Vector2i]:
	var direct := _build_ps1_direct_path(start_tile, target_tile)
	if direct.is_empty():
		return direct
	if scripted_move_mode == ScriptedMoveMode.PS1_AUTHENTIC or _is_event_ghost_or_hidden(ev_idx):
		return direct
	var has_actor_blocker := false
	for tile in direct:
		if not _can_event_step_to(ev_idx, tile, false):
			return direct
		if not _can_event_step_to(ev_idx, tile, true):
			has_actor_blocker = true
	if not has_actor_blocker:
		return direct
	var detour := _find_event_bfs_path(ev_idx, start_tile, target_tile, true)
	var max_len := direct.size() + maxi(0, scripted_detour_max_extra_steps)
	if not detour.is_empty() and detour[detour.size() - 1] == target_tile and detour.size() <= max_len:
		return detour
	return direct


func _step_event_one(ev_idx: int, dir_val: int, dur: float, keep_facing: bool = false) -> void:
	if not _event_states.has(ev_idx):
		return
	var gen := _map_generation
	var st: Dictionary = _event_states[ev_idx]
	var ov_type := String(st.get("sprite_type", ""))
	if ov_type != "map_object" and not keep_facing:
		st["facing"] = dir_val & 3
	var next_phase := (int(st.get("walk_phase", 0)) + 1) & 3
	st["walk_phase"] = next_phase
	st["walk_frame"] = PartyCaterpillar.WALK_FRAME_CYCLE[next_phase]
	var next_tile: Vector2i = st["grid_pos"] + PS1_DIRS[dir_val & 3]
	st["grid_pos"] = next_tile
	st["is_moving"] = true
	refresh_event_sprite(ev_idx, false)
	var ev_area := st["node"] as Area2D
	var move_target := Vector2(next_tile * PartyCaterpillar.tile_size) + Vector2(0.0, float(st.get("applied_ysort_nudge", 0.0)))
	var skip_wait := ScreenFX.is_pre_fade_intro() or DisplayServer.get_name() == "headless" or dur <= 0.001 or not is_inside_tree()
	if skip_wait:
		if ev_area != null and is_instance_valid(ev_area):
			ev_area.position = move_target
	elif ev_area != null:
		var tw := create_tween()
		tw.tween_property(ev_area, "position", move_target, dur)
		await tw.finished
	else:
		await get_tree().create_timer(dur).timeout
	if gen != _map_generation or not _event_states.has(ev_idx):
		return
	st["is_moving"] = false
	refresh_event_sprite(ev_idx, false)


func flash_active_event(frames: int = 10) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx) or frames <= 0:
		return
	if ScreenFX.is_pre_fade_intro() or DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	if ps1_command_pacing_enabled and event_timing_scale <= 0.0:
		return
	var flash_entries: Array[Dictionary] = []
	for t_idx in _get_linked_event_indices(ev_idx):
		if not _event_states.has(t_idx):
			continue
		var ev_spr := _event_states[t_idx]["sprite"] as Sprite2D
		if ev_spr != null and is_instance_valid(ev_spr):
			flash_entries.append({"idx": t_idx, "spr": ev_spr, "prev_vis": ev_spr.visible})
	if flash_entries.is_empty():
		return
	var gen := _map_generation
	var scale := event_timing_scale if ps1_command_pacing_enabled else 1.0
	var half_step_sec := maxf(0.016, ScreenFX.frame_duration_sec * 0.5 * scale)
	var half_steps := maxi(2, frames * 2)
	for i in range(half_steps):
		if gen != _map_generation:
			return
		var vis_now := (i % 2) == 1
		for entry in flash_entries:
			var spr := entry["spr"] as Sprite2D
			if is_instance_valid(spr):
				spr.visible = vis_now
		await get_tree().create_timer(half_step_sec).timeout
	if gen == _map_generation:
		for entry in flash_entries:
			var t_idx := int(entry["idx"])
			var spr := entry["spr"] as Sprite2D
			var prev_vis := bool(entry["prev_vis"])
			if is_instance_valid(spr):
				spr.visible = prev_vis
				if _event_states.has(t_idx):
					_event_states[t_idx]["applied_visible"] = prev_vis


func set_active_event_visible(visible_flag: bool) -> void:
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	for t_idx in _get_linked_event_indices(ev_idx):
		if _event_states.has(t_idx):
			_event_states[t_idx]["hidden"] = not visible_flag
			refresh_event_sprite(t_idx, false)
	_rebuild_moving_list()


func set_active_event_gfx(sprite_type: String, sprite_id: int, sprite_file: String, pal_var: int = -1) -> void:
	await GameRegistry.wait_pending_snapshot_capture()
	if _active_event_stack.is_empty():
		return
	var ev_idx := _active_event_stack[_active_event_stack.size() - 1]
	if not _event_states.has(ev_idx):
		return
	var chosen_file := sprite_file
	var pal := (pal_var & 3) if pal_var >= 0 else 0
	if sprite_type == "map_object" and sprite_id >= 0:
		var om := _get_map_object_meta(sprite_id)
		var vfiles: Array = om.get("variant_files", [])
		if pal < vfiles.size() and String(vfiles[pal]) != "":
			chosen_file = String(vfiles[pal])
	elif sprite_type == "builtin_char" and sprite_id > 0 and pal_var >= 0:
		var resolved := PartyCaterpillar.resolve_hero_gfx_file(sprite_id, pal)
		var resolved_exists := (not resolved.is_empty()) and (
			ResourceLoader.exists("res://assets/sprites/" + resolved)
			or FileAccess.file_exists("res://assets/sprites/" + resolved)
		)
		if resolved_exists:
			chosen_file = resolved
		elif chosen_file.is_empty() or (pal > 0 and chosen_file == ("char_builtin_%02X.png" % sprite_id)):
			chosen_file = ("char_builtin_%02X_p%d.png" % [sprite_id, pal]) if pal > 0 else ("char_builtin_%02X.png" % sprite_id)
	var ghost_flag := (pal_var >= 0) and ((pal_var & 0x80) != 0)
	for t_idx in _get_linked_event_indices(ev_idx):
		if not _event_states.has(t_idx):
			continue
		var st: Dictionary = _event_states[t_idx]
		st["sprite_type"] = sprite_type
		st["sprite_id"] = sprite_id
		st["ghost_override"] = ghost_flag
		st["sprite_file"] = chosen_file
		refresh_event_sprite(t_idx, false)
	_rebuild_moving_list()
	await pace_event_frames(gfx_command_frames)


func reset_camera() -> void:
	ScreenFX.clear_camera_shift_state()
	MapDirector.apply_camera_limits(true, true)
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


func _append_unique_dir(arr: Array[int], d: int) -> void:
	if d >= 0 and d <= 3 and not arr.has(d):
		arr.append(d)


func _choose_follow_dir(ev_idx: int, gpos: Vector2i, target_pos: Vector2i, st: Dictionary, is_touch: bool = false) -> int:
	var dx := target_pos.x - gpos.x
	var dy := target_pos.y - gpos.y
	var dist := absi(dx) + absi(dy)
	var last_dir := int(st.get("last_move_dir", -1))
	var rev_last := ((last_dir + 2) & 3) if last_dir >= 0 else -1

	if dist <= 1:
		if is_touch and dist == 1:
			if dx > 0: return 1
			if dx < 0: return 3
			if dy > 0: return 2
			if dy < 0: return 0
		var pref := int(st.get("follow_lat_pref", 0)) & 1
		st["follow_lat_pref"] = 1 - pref
		st["follow_yield_ticks"] = 1
		var cands_adj: Array[int] = []
		if absi(dy) >= absi(dx):
			var lat_pair := [1, 3] if pref == 0 else [3, 1]
			for ld in lat_pair:
				_append_unique_dir(cands_adj, ld)
			_append_unique_dir(cands_adj, 0 if dy > 0 else 2)
		else:
			var lat_pair2 := [0, 2] if pref == 0 else [2, 0]
			for ld in lat_pair2:
				_append_unique_dir(cands_adj, ld)
			_append_unique_dir(cands_adj, 3 if dx > 0 else 1)
		for d in cands_adj:
			var np := gpos + PS1_DIRS[d]
			if _can_event_step_to(ev_idx, np):
				return d
		return -1

	var yield_ticks := int(st.get("follow_yield_ticks", 0))
	if yield_ticks > 0:
		st["follow_yield_ticks"] = yield_ticks - 1
		if dist <= 2:
			var away_x := 3 if dx > 0 else (1 if dx < 0 else -1)
			var away_y := 0 if dy > 0 else (2 if dy < 0 else -1)
			var cands_yield: Array[int] = []
			_append_unique_dir(cands_yield, away_x)
			_append_unique_dir(cands_yield, away_y)
			for d in range(4):
				if d != rev_last:
					_append_unique_dir(cands_yield, d)
			for d in cands_yield:
				var np := gpos + PS1_DIRS[d]
				if _can_event_step_to(ev_idx, np) and (absi(target_pos.x - np.x) + absi(target_pos.y - np.y)) >= dist:
					return d

	var x_dir := 1 if dx > 0 else (3 if dx < 0 else -1)
	var y_dir := 2 if dy > 0 else (0 if dy < 0 else -1)
	var cands: Array[int] = []
	if absi(dx) >= absi(dy):
		_append_unique_dir(cands, x_dir)
		_append_unique_dir(cands, y_dir)
	else:
		_append_unique_dir(cands, y_dir)
		_append_unique_dir(cands, x_dir)
	for side in range(4):
		if side != rev_last:
			_append_unique_dir(cands, side)
	_append_unique_dir(cands, rev_last)

	for d in cands:
		var np := gpos + PS1_DIRS[d]
		if _can_event_step_to(ev_idx, np):
			return d
	return -1


func _choose_flee_dir(ev_idx: int, gpos: Vector2i, target_pos: Vector2i, st: Dictionary = {}) -> int:
	var dx := target_pos.x - gpos.x
	var dy := target_pos.y - gpos.y
	var dist := absi(dx) + absi(dy)
	var last_dir := int(st.get("last_move_dir", -1))
	var rev_last := ((last_dir + 2) & 3) if last_dir >= 0 else -1
	var x_dir := 3 if dx > 0 else (1 if dx < 0 else -1)
	var y_dir := 0 if dy > 0 else (2 if dy < 0 else -1)
	var cands: Array[int] = []
	if absi(dx) >= absi(dy):
		_append_unique_dir(cands, x_dir)
		_append_unique_dir(cands, y_dir)
	else:
		_append_unique_dir(cands, y_dir)
		_append_unique_dir(cands, x_dir)

	var pref := int(st.get("flee_lat_pref", 0)) & 1
	var perp_dirs: Array[int] = []
	if dx == 0 and dy == 0:
		perp_dirs = [0, 1, 2, 3]
	elif dx == 0:
		if pref == 0:
			perp_dirs = [1, 3]
		else:
			perp_dirs = [3, 1]
	elif dy == 0:
		if pref == 0:
			perp_dirs = [0, 2]
		else:
			perp_dirs = [2, 0]

	if not perp_dirs.is_empty():
		var rev_only: Array[int] = []
		for pd in perp_dirs:
			if pd == rev_last:
				rev_only.append(pd)
			else:
				_append_unique_dir(cands, pd)
		for pd in rev_only:
			_append_unique_dir(cands, pd)

	for d in cands:
		var np := gpos + PS1_DIRS[d]
		if _can_event_step_to(ev_idx, np):
			if perp_dirs.has(d) and dist <= 1:
				st["flee_lat_pref"] = 1 - pref
			return d
	return -1


func _process(delta: float) -> void:
	if _active_map == null:
		return
	_obj_anim_clock += delta
	for a_idx in _animated_obj_indices:
		if not _event_states.has(a_idx):
			continue
		var ast: Dictionary = _event_states[a_idx]
		if bool(ast.get("hidden", false)):
			continue
		var oanim: Dictionary = ast.get("obj_anim", {})
		if oanim.is_empty():
			continue
		var spr := ast.get("sprite") as Sprite2D
		if spr == null or not is_instance_valid(spr) or not spr.visible:
			continue
		var fidx := _calc_obj_anim_frame(oanim)
		if fidx != int(ast.get("applied_obj_anim_frame", -1)):
			var fw := int(oanim.get("frame_w", 24))
			var fh := int(oanim.get("frame_h", 24))
			spr.region_rect = Rect2(float(fidx * fw), 0.0, float(fw), float(fh))
			ast["applied_obj_anim_frame"] = fidx

	if not MenuStack.has_active_menu():
		for v_idx in _visual_anim_event_indices:
			if not _event_states.has(v_idx):
				continue
			var vst: Dictionary = _event_states[v_idx]
			if bool(vst.get("hidden", false)) or bool(vst.get("is_moving", false)):
				continue
			var vmt := int(vst.get("move_type", 0))
			if vmt == 7 and is_busy():
				continue
			vst["move_timer"] = float(vst.get("move_timer", 0.26)) - delta
			if float(vst["move_timer"]) > 0.0:
				continue
			vst["move_timer"] = 0.26 if vmt == 6 else 0.30
			if vmt == 6:
				var next_phase := (int(vst.get("walk_phase", 0)) + 1) & 3
				vst["walk_phase"] = next_phase
				vst["walk_frame"] = PartyCaterpillar.WALK_FRAME_CYCLE[next_phase]
				refresh_event_sprite(v_idx, false)
			elif vmt == 7:
				var vspr := vst["sprite"] as Sprite2D
				if vspr != null and is_instance_valid(vspr):
					vspr.visible = not vspr.visible
					vst["applied_visible"] = vspr.visible

	if is_busy() or MenuStack.has_active_menu() or PartyCaterpillar.is_stepping:
		return
	_ensure_pages_synced()
	if _moving_event_indices.is_empty():
		return
	for ev_idx in _moving_event_indices:
		if not _event_states.has(ev_idx):
			continue
		var st: Dictionary = _event_states[ev_idx]
		if bool(st.get("hidden", false)) or bool(st.get("is_moving", false)):
			continue
		var mt := int(st.get("move_type", 0))
		if mt == 0:
			continue
		st["move_timer"] = float(st.get("move_timer", 0.5)) - delta
		if float(st["move_timer"]) > 0.0:
			continue
		st["move_timer"] = 0.48 + randf() * 0.28 if (mt == 4 or mt == 5) else 0.65 + randf() * 0.55

		var gpos: Vector2i = st["grid_pos"]
		var pg_m: Dictionary = st.get("active_page", {})
		var is_touch_ev := (not pg_m.is_empty()) and ((int(pg_m.get("trigger_byte", 0)) & 7) == 1)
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
			4:
				dir = _choose_follow_dir(ev_idx, gpos, PartyCaterpillar.leader_tile, st, is_touch_ev)
				if dir < 0:
					continue
			5:
				dir = _choose_flee_dir(ev_idx, gpos, PartyCaterpillar.leader_tile, st)
				if dir < 0:
					continue

		var np := gpos + PS1_DIRS[dir & 3]
		st["facing"] = dir & 3
		var offsets: Array = st.get("occupied_offsets", [])
		if offsets.is_empty():
			offsets = [{"dx": 0, "dy": 0}]
		var hits_player := false
		var path_clear := true
		for cell in offsets:
			var cp := np + Vector2i(int((cell as Dictionary).get("dx", 0)), int((cell as Dictionary).get("dy", 0)))
			if cp == PartyCaterpillar.leader_tile:
				hits_player = true
			elif PartyCaterpillar.is_tile_occupied_by_party(cp):
				path_clear = false
			if not is_tile_passable(cp, ev_idx):
				path_clear = false
		if hits_player:
			if GameRegistry.is_debug_noclip_active():
				continue
			if is_touch_ev and not bool(GameRegistry.disabled_events.get(ev_idx, false)) and _trigger_dir_allows(pg_m, (dir + 2) & 3):
				_last_touch_step_token = "%d:%d,%d" % [ev_idx, PartyCaterpillar.leader_tile.x, PartyCaterpillar.leader_tile.y]
				execute_event_index(ev_idx)
				break
			elif mt == 2:
				st["move_dir"] = 3 if dir == 1 else 1
				st["facing"] = st["move_dir"]
				refresh_event_sprite(ev_idx, false)
			elif mt == 3:
				st["move_dir"] = 0 if dir == 2 else 2
				st["facing"] = st["move_dir"]
				refresh_event_sprite(ev_idx, false)
		elif path_clear:
			st["last_move_dir"] = dir & 3
			_step_event_one(ev_idx, dir, npc_step_duration_sec)
		elif mt == 2:
			st["move_dir"] = 3 if dir == 1 else 1
			st["facing"] = st["move_dir"]
			refresh_event_sprite(ev_idx, false)
		elif mt == 3:
			st["move_dir"] = 0 if dir == 2 else 2
			st["facing"] = st["move_dir"]
			refresh_event_sprite(ev_idx, false)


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


# --- PLAYTEST DEBUG INSPECTION HELPERS ---

const INSPECT_IPC_PATH: String = "res://.godot/shinbun_inspect_request.json"


func get_current_map_debug_paths() -> Dictionary:
	var mid := GameRegistry.current_map_id
	var info := GameRegistry.get_map_info(mid)
	var scene_path := String(info.get("scene_path", ""))
	var script_path := String(info.get("script_path", ""))
	if _active_map != null:
		if not _active_map.scene_file_path.is_empty():
			scene_path = _active_map.scene_file_path
		var scr := _active_map.get_script() as Script
		if scr != null and not scr.resource_path.is_empty():
			script_path = scr.resource_path
	if scene_path.is_empty() and mid > 0:
		scene_path = GameRegistry.get_map_scene_path(mid)
	return {
		"map_id": mid,
		"map_name": String(info.get("name", "Map#%02d" % mid)),
		"scene_path": scene_path,
		"script_path": script_path,
	}


func get_map_events_debug_summary() -> Array[Dictionary]:
	_ensure_pages_synced()
	var out: Array[Dictionary] = []
	for idx in range(_event_defs.size()):
		var ev_def: Dictionary = _event_defs[idx]
		var st: Dictionary = _event_states.get(idx, {})
		var gpos: Vector2i = st.get("grid_pos", Vector2i(int(ev_def.get("x", 0)), int(ev_def.get("y", 0))))
		var pg: Dictionary = st.get("active_page", {})
		var pg_idx := int(pg.get("page_index", -1)) if not pg.is_empty() else -1
		var trig := String(pg.get("trigger_kind", "none")) if not pg.is_empty() else "inactive"
		var fname := String(pg.get("func_name", "")) if not pg.is_empty() else ""
		out.append({
			"event_index": idx,
			"event_id": int(ev_def.get("event_id", idx)),
			"x": gpos.x,
			"y": gpos.y,
			"page_count": (ev_def.get("pages", []) as Array).size(),
			"active_page_index": pg_idx,
			"trigger_kind": trig,
			"func_name": fname,
			"is_treasure": bool(ev_def.get("is_treasure", false)),
			"disabled": bool(GameRegistry.disabled_events.get(idx, false)),
			"hidden": bool(st.get("hidden", false)),
		})
	return out


func find_inspectable_event_index(player_tile: Vector2i, player_facing: int) -> int:
	_ensure_pages_synced()
	if _active_map == null or _event_defs.is_empty():
		return -1
	var target := player_tile + PS1_DIRS[player_facing & 3]
	for check_tile in [target, player_tile]:
		var hits := _find_events_at(check_tile)
		if not hits.is_empty():
			return int(hits[0]["idx"])
		for idx in range(_event_defs.size()):
			var st: Dictionary = _event_states.get(idx, {})
			var gpos: Vector2i = st.get("grid_pos", Vector2i(int(_event_defs[idx].get("x", -1)), int(_event_defs[idx].get("y", -1))))
			if gpos == check_tile:
				return idx
	var best_idx := -1
	var best_dist := 999999
	for idx in range(_event_defs.size()):
		var st: Dictionary = _event_states.get(idx, {})
		var gpos: Vector2i = st.get("grid_pos", Vector2i(int(_event_defs[idx].get("x", -1)), int(_event_defs[idx].get("y", -1))))
		var d := absi(gpos.x - target.x) + absi(gpos.y - target.y)
		if d <= 1 and d < best_dist:
			best_dist = d
			best_idx = idx
	return best_idx


func _record_switch_ref(
	bucket: Dictionary,
	kind: String,
	sid: int,
	dist: int,
	ex: int,
	ey: int,
	eid: int,
	is_intro: bool
) -> void:
	if sid <= 0:
		return
	var map_id := GameRegistry.current_map_id
	if not bucket.has(sid):
		bucket[sid] = {
			"kind": kind,
			"id": sid,
			"min_dist": dist,
			"nearest_x": ex,
			"nearest_y": ey,
			"nearest_event_id": eid,
			"is_intro": is_intro,
			"map_id": map_id,
		}
		return
	var prev: Dictionary = bucket[sid]
	if not is_intro and (bool(prev.get("is_intro", false)) or dist < int(prev.get("min_dist", 999999))):
		prev["min_dist"] = dist
		prev["nearest_x"] = ex
		prev["nearest_y"] = ey
		prev["nearest_event_id"] = eid
		prev["is_intro"] = false


func _record_flag_key_ref(
	fk_set: Dictionary,
	sw_info: Dictionary,
	tr_info: Dictionary,
	flag_key: String,
	dist: int,
	x: int,
	y: int,
	eid: int,
	is_intro: bool
) -> void:
	if flag_key.is_empty():
		return
	fk_set[flag_key] = true
	var def := GameRegistry.get_flag_definition_by_key(flag_key)
	if def != null:
		var fid := int(def.get("id"))
		if fid > 0:
			if String(def.get("flag_namespace")) == "treasure":
				_record_switch_ref(tr_info, "treasure", fid, dist, x, y, eid, is_intro)
			else:
				_record_switch_ref(sw_info, "switch", fid, dist, x, y, eid, is_intro)


func get_current_map_referenced_switches(player_tile: Vector2i = Vector2i(-9999, -9999)) -> Dictionary:
	var pt := PartyCaterpillar.leader_tile if player_tile.x == -9999 else player_tile
	var sw_info: Dictionary = {}
	var tr_info: Dictionary = {}
	var fk_set: Dictionary = {}
	var func_to_ev: Dictionary = {}
	var scanned_nodes: Dictionary = {}

	for idx in range(_event_defs.size()):
		var raw_ev: Variant = _event_defs[idx]
		if typeof(raw_ev) != TYPE_DICTIONARY:
			continue
		var ev_def := raw_ev as Dictionary
		var is_tr := bool(ev_def.get("is_treasure", false))
		var eid := int(ev_def.get("event_id", idx))
		var st: Dictionary = _event_states.get(idx, {})
		var gpos: Vector2i = st.get("grid_pos", Vector2i(int(ev_def.get("x", 0)), int(ev_def.get("y", 0))))
		var dist := absi(gpos.x - pt.x) + absi(gpos.y - pt.y)
		var ev_node_r := _get_event_node(idx)
		if ev_node_r != null:
			scanned_nodes[ev_node_r.get_instance_id()] = true
			if ev_node_r.has_method("get_referenced_switches"):
				var node_sw_raw: Variant = ev_node_r.call("get_referenced_switches")
				if typeof(node_sw_raw) == TYPE_DICTIONARY:
					var node_sw := node_sw_raw as Dictionary
					for raw_ns in node_sw.get("switches", []):
						_record_switch_ref(sw_info, "switch", int(raw_ns), dist, gpos.x, gpos.y, eid, false)
					for raw_nt in node_sw.get("treasure_switches", []):
						_record_switch_ref(tr_info, "treasure", int(raw_nt), dist, gpos.x, gpos.y, eid, false)
					for raw_fk in node_sw.get("flag_keys", []):
						_record_flag_key_ref(fk_set, sw_info, tr_info, String(raw_fk), dist, gpos.x, gpos.y, eid, false)
		for raw_pg in ev_def.get("pages", []):
			if typeof(raw_pg) != TYPE_DICTIONARY:
				continue
			var pg := raw_pg as Dictionary
			var fname := String(pg.get("func_name", ""))
			if not fname.is_empty():
				if not func_to_ev.has(fname):
					func_to_ev[fname] = []
				(func_to_ev[fname] as Array).append({
					"dist": dist,
					"x": gpos.x,
					"y": gpos.y,
					"eid": eid,
					"is_treasure": is_tr,
				})
			for raw_c in pg.get("conditions", []):
				var c := _condition_to_dict(raw_c)
				if c.is_empty():
					continue
				var ctype := String(c.get("type", ""))
				if ctype == "flag_on" or ctype == "flag_off":
					_record_flag_key_ref(fk_set, sw_info, tr_info, String(c.get("flag_key", "")), dist, gpos.x, gpos.y, eid, false)
					continue
				if not (ctype in ["switch_on", "switch_off", "switch", "treasure_switch"]):
					continue
				var cid := int(c.get("switch_id", c.get("id", 0)))
				if cid <= 0:
					continue
				if ctype == "treasure_switch" or is_tr:
					_record_switch_ref(tr_info, "treasure", cid, dist, gpos.x, gpos.y, eid, false)
				else:
					_record_switch_ref(sw_info, "switch", cid, dist, gpos.x, gpos.y, eid, false)

	if _active_map != null:
		var scr := _active_map.get_script() as Script
		if scr != null:
			var consts: Dictionary = scr.get_script_constant_map()
			var raw_intro: Variant = consts.get("INTRO_DEFS", [])
			if typeof(raw_intro) == TYPE_ARRAY:
				for raw_ipg in (raw_intro as Array):
					if typeof(raw_ipg) != TYPE_DICTIONARY:
						continue
					for raw_ic in (raw_ipg as Dictionary).get("conditions", []):
						var ic := _condition_to_dict(raw_ic)
						if ic.is_empty():
							continue
						var ictype := String(ic.get("type", ""))
						if ictype == "flag_on" or ictype == "flag_off":
							_record_flag_key_ref(fk_set, sw_info, tr_info, String(ic.get("flag_key", "")), 999999, 0, 0, -1, true)
							continue
						if not (ictype in ["switch_on", "switch_off", "switch"]):
							continue
						var icid := int(ic.get("switch_id", ic.get("id", 0)))
						_record_switch_ref(sw_info, "switch", icid, 999999, 0, 0, -1, true)
			var src := scr.source_code
			if not src.is_empty():
				var rx_sw := RegEx.new()
				rx_sw.compile("GameRegistry\\.(?:set_switch|get_switch)\\(\\s*([A-Za-z0-9_.]+)")
				var rx_rng := RegEx.new()
				rx_rng.compile("GameRegistry\\.set_switch_range\\(\\s*([A-Za-z0-9_.]+)\\s*,\\s*([A-Za-z0-9_.]+)")
				var rx_tr := RegEx.new()
				rx_tr.compile("GameRegistry\\.(?:set_treasure_switch|get_treasure_switch)\\(\\s*([A-Za-z0-9_.]+)")
				var rx_fk := RegEx.new()
				rx_fk.compile("GameRegistry\\.(?:set_flag|get_flag)\\(\\s*\"([^\"]+)\"")
				var cur_func := ""
				for raw_line in src.split("\n"):
					var sline := raw_line.strip_edges()
					if sline.begins_with("func "):
						var lp := sline.find("(")
						cur_func = sline.substr(5, lp - 5).strip_edges() if lp > 5 else ""
						continue
					if cur_func.is_empty():
						continue
					var ev_metas: Array = func_to_ev.get(cur_func, [])
					var is_intro_fn := cur_func.begins_with("run_intro")
					if ev_metas.is_empty() and not is_intro_fn:
						continue
					var targets_meta: Array = ev_metas if not ev_metas.is_empty() else [{"dist": 999999, "x": 0, "y": 0, "eid": -1, "intro": true}]
					for raw_em in targets_meta:
						var em := raw_em as Dictionary
						var f_intro := bool(em.get("intro", is_intro_fn))
						var f_dist := 999999 if f_intro else int(em.get("dist", 999999))
						var f_x := 0 if f_intro else int(em.get("x", 0))
						var f_y := 0 if f_intro else int(em.get("y", 0))
						var f_eid := -1 if f_intro else int(em.get("eid", -1))
						for m in rx_sw.search_all(sline):
							var sw_id := GameRegistry.resolve_id_expr(m.get_string(1), 0)
							if sw_id > 0:
								_record_switch_ref(sw_info, "switch", sw_id, f_dist, f_x, f_y, f_eid, f_intro)
						for m_r in rx_rng.search_all(sline):
							var s_id := GameRegistry.resolve_id_expr(m_r.get_string(1), 0)
							var e_id := GameRegistry.resolve_id_expr(m_r.get_string(2), 0)
							if s_id > 0 and e_id >= s_id and (e_id - s_id) <= 256:
								for rid in range(s_id, e_id + 1):
									_record_switch_ref(sw_info, "switch", rid, f_dist, f_x, f_y, f_eid, f_intro)
							else:
								if s_id > 0:
									_record_switch_ref(sw_info, "switch", s_id, f_dist, f_x, f_y, f_eid, f_intro)
								if e_id > 0:
									_record_switch_ref(sw_info, "switch", e_id, f_dist, f_x, f_y, f_eid, f_intro)
						for m_t in rx_tr.search_all(sline):
							var tr_id := GameRegistry.resolve_id_expr(m_t.get_string(1), 0)
							if tr_id > 0:
								_record_switch_ref(tr_info, "treasure", tr_id, f_dist, f_x, f_y, f_eid, f_intro)
						for m_f in rx_fk.search_all(sline):
							_record_flag_key_ref(fk_set, sw_info, tr_info, m_f.get_string(1), f_dist, f_x, f_y, f_eid, f_intro)

		# Also collect switch references from Phase 4 bridge nodes (FlagListener,
		# AnimationCutsceneHook, PhysicsTriggerBridge) attached under the active map.
		var bridge_stack: Array[Node] = [_active_map]
		while not bridge_stack.is_empty():
			var bnode: Node = bridge_stack.pop_back()
			if bnode == null or not is_instance_valid(bnode):
				continue
			var bid := bnode.get_instance_id()
			if not scanned_nodes.has(bid) and bnode.has_method("get_referenced_switches"):
				scanned_nodes[bid] = true
				var b_sw_raw: Variant = bnode.call("get_referenced_switches")
				if typeof(b_sw_raw) == TYPE_DICTIONARY:
					var b_sw := b_sw_raw as Dictionary
					var b_pos := Vector2i.ZERO
					if bnode is Node2D:
						var ts := float(maxi(1, PartyCaterpillar.tile_size))
						var p2 := (bnode as Node2D).position
						b_pos = Vector2i(int(floor(p2.x / ts)), int(floor(p2.y / ts)))
					var b_dist := absi(b_pos.x - pt.x) + absi(b_pos.y - pt.y)
					for raw_bs in b_sw.get("switches", []):
						_record_switch_ref(sw_info, "switch", int(raw_bs), b_dist, b_pos.x, b_pos.y, -1, false)
					for raw_bt in b_sw.get("treasure_switches", []):
						_record_switch_ref(tr_info, "treasure", int(raw_bt), b_dist, b_pos.x, b_pos.y, -1, false)
					for raw_bfk in b_sw.get("flag_keys", []):
						_record_flag_key_ref(fk_set, sw_info, tr_info, String(raw_bfk), b_dist, b_pos.x, b_pos.y, -1, false)
			for ch in bnode.get_children():
				bridge_stack.append(ch)

	var entries: Array[Dictionary] = []
	var sw_list: Array[int] = []
	for k in sw_info.keys():
		sw_list.append(int(k))
		entries.append(sw_info[k])
	sw_list.sort()
	var tr_list: Array[int] = []
	for k in tr_info.keys():
		tr_list.append(int(k))
		entries.append(tr_info[k])
	tr_list.sort()
	var fk_list: Array[String] = []
	for k in fk_set.keys():
		var sk := String(k)
		if not sk.is_empty():
			fk_list.append(sk)
	fk_list.sort()
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da := int(a.get("min_dist", 999999))
		var db := int(b.get("min_dist", 999999))
		if da != db:
			return da < db
		var ka := String(a.get("kind", "switch"))
		var kb := String(b.get("kind", "switch"))
		if ka != kb:
			return ka == "switch"
		return int(a.get("id", 0)) < int(b.get("id", 0))
	)
	return {"switches": sw_list, "treasure_switches": tr_list, "flag_keys": fk_list, "entries": entries}


func request_editor_inspect_event(event_index: int) -> Dictionary:
	_ensure_pages_synced()
	var paths := get_current_map_debug_paths()
	if _active_map == null or event_index < 0 or event_index >= _event_defs.size():
		return {"sent": false, "reason": "No event selected."}
	var st: Dictionary = _event_states.get(event_index, {})
	var pg: Dictionary = st.get("active_page", {})
	var ev_def: Dictionary = _event_defs[event_index]
	if pg.is_empty():
		var raw_pages: Variant = ev_def.get("pages", [])
		if typeof(raw_pages) == TYPE_ARRAY and not (raw_pages as Array).is_empty():
			var pages_arr := raw_pages as Array
			if typeof(pages_arr[pages_arr.size() - 1]) == TYPE_DICTIONARY:
				pg = pages_arr[pages_arr.size() - 1] as Dictionary
	var pg_idx := int(pg.get("page_index", 0)) if not pg.is_empty() else 0
	var fname := String(pg.get("func_name", "")) if not pg.is_empty() else ""
	var eid := int(ev_def.get("event_id", event_index))
	var mid := int(paths.get("map_id", GameRegistry.current_map_id))
	var scene_path := String(paths.get("scene_path", ""))
	var script_path := String(paths.get("script_path", ""))
	var nonce := Time.get_ticks_usec()
	var payload: Array = [
		scene_path,
		script_path,
		event_index,
		pg_idx,
		fname,
		nonce,
	]
	var sent_debugger := false
	if EngineDebugger.is_active():
		EngineDebugger.send_message("shinbun:inspect_event", payload)
		sent_debugger = true
	var wrote_ipc := false
	if not GameRegistry.is_exported_build() and DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://.godot")):
		var ipc_file := FileAccess.open(INSPECT_IPC_PATH, FileAccess.WRITE)
		if ipc_file != null:
			ipc_file.store_string(JSON.stringify({
				"nonce": nonce,
				"scene_path": scene_path,
				"script_path": script_path,
				"event_index": event_index,
				"page_index": pg_idx,
				"func_name": fname,
			}))
			ipc_file.close()
			wrote_ipc = true
	if sent_debugger or wrote_ipc:
		return {
			"sent": true,
			"event_index": event_index,
			"event_id": eid,
			"page_index": pg_idx,
			"reason": "Sent M%02d Ev#%02d (ID%03d P%d) to Editor." % [mid, event_index, eid, pg_idx],
		}
	return {
		"sent": false,
		"event_index": event_index,
		"event_id": eid,
		"page_index": pg_idx,
		"reason": "Ev#%02d ID%03d P%d @ (%d,%d) %s" % [
			event_index, eid, pg_idx, int(ev_def.get("x", 0)), int(ev_def.get("y", 0)),
			fname if not fname.is_empty() else script_path.get_file()
		],
	}
