@tool
class_name ShinbunCreatorStudioHelper
extends RefCounted
## Headless-safe backend helper for Phase 8 Creator Studio workflows:
## - Palette event/metadata/bridge node creation with UndoRedo support
## - Flag registry persistence & live scene/script flag reference scanning
## - Idempotent deterministic database & map auto-sync
## - New Map Wizard scene & script scaffolding
## Intentionally contains no editor-only class names so it runs in headless tests.

const _ShinbunEventPage := preload("res://addons/shinbun_runtime/resources/ShinbunEventPage.gd")
const _HeroData := preload("res://addons/shinbun_runtime/resources/HeroData.gd")
const _ClassData := preload("res://addons/shinbun_runtime/resources/ClassData.gd")
const _ItemData := preload("res://addons/shinbun_runtime/resources/ItemData.gd")
const _MagicData := preload("res://addons/shinbun_runtime/resources/MagicData.gd")
const _MonsterData := preload("res://addons/shinbun_runtime/resources/MonsterData.gd")
const _SystemDatabaseResource := preload("res://addons/shinbun_runtime/resources/SystemDatabaseResource.gd")

const PALETTE_ITEMS: Array[Dictionary] = [
	# Section: Events
	{
		"id": "simple_npc",
		"label": "SimpleNPC",
		"short_name": "SimpleNPC",
		"section": "Events",
		"container": "Events",
		"scene_path": "res://addons/shinbun_runtime/scenes/events/SimpleNPC.tscn",
		"script_path": "",
		"is_event": true,
	},
	{
		"id": "treasure_chest",
		"label": "TreasureChest",
		"short_name": "TreasureChest",
		"section": "Events",
		"container": "Events",
		"scene_path": "res://addons/shinbun_runtime/scenes/events/TreasureChest.tscn",
		"script_path": "",
		"is_event": true,
	},
	{
		"id": "warp_door",
		"label": "WarpDoor",
		"short_name": "WarpDoor",
		"section": "Events",
		"container": "Events",
		"scene_path": "res://addons/shinbun_runtime/scenes/events/WarpDoor.tscn",
		"script_path": "",
		"is_event": true,
	},
	{
		"id": "shop_event",
		"label": "ShopEvent",
		"short_name": "ShopEvent",
		"section": "Events",
		"container": "Events",
		"scene_path": "res://addons/shinbun_runtime/scenes/events/ShopEvent.tscn",
		"script_path": "",
		"is_event": true,
	},
	{
		"id": "inn_event",
		"label": "InnEvent",
		"short_name": "InnEvent",
		"section": "Events",
		"container": "Events",
		"scene_path": "res://addons/shinbun_runtime/scenes/events/InnEvent.tscn",
		"script_path": "",
		"is_event": true,
	},
	{
		"id": "save_point",
		"label": "SavePoint",
		"short_name": "SavePoint",
		"section": "Events",
		"container": "Events",
		"scene_path": "res://addons/shinbun_runtime/scenes/events/SavePoint.tscn",
		"script_path": "",
		"is_event": true,
	},
	{
		"id": "generic_event",
		"label": "Generic Event (ShinbunEvent)",
		"short_name": "ShinbunEvent",
		"section": "Events",
		"container": "Events",
		"scene_path": "res://addons/shinbun_runtime/scenes/events/ShinbunEvent.tscn",
		"script_path": "",
		"is_event": true,
	},
	# Section: Map Metadata
	{
		"id": "encounter_zone",
		"label": "EncounterZone2D",
		"short_name": "EncounterZone2D",
		"section": "Map Metadata",
		"container": "EncounterZones",
		"scene_path": "",
		"script_path": "res://addons/shinbun_runtime/nodes/EncounterZone2D.gd",
		"is_event": false,
	},
	# Section: Composition Bridges
	{
		"id": "flag_listener",
		"label": "FlagListener",
		"short_name": "FlagListener",
		"section": "Composition Bridges",
		"container": "",
		"scene_path": "",
		"script_path": "res://addons/shinbun_runtime/nodes/FlagListener.gd",
		"is_event": false,
	},
	{
		"id": "animation_cutscene_hook",
		"label": "AnimationCutsceneHook",
		"short_name": "AnimationCutsceneHook",
		"section": "Composition Bridges",
		"container": "",
		"scene_path": "",
		"script_path": "res://addons/shinbun_runtime/nodes/AnimationCutsceneHook.gd",
		"is_event": false,
	},
	{
		"id": "physics_trigger_bridge",
		"label": "PhysicsTriggerBridge",
		"short_name": "PhysicsTriggerBridge",
		"section": "Composition Bridges",
		"container": "",
		"scene_path": "",
		"script_path": "res://addons/shinbun_runtime/nodes/PhysicsTriggerBridge.gd",
		"is_event": false,
	},
]

const FLAG_KEY_PROPS: Array[String] = [
	"flag_key",
	"set_flag_key",
	"clear_flag_key",
	"required_flag_key",
	"action_flag_key",
	"skip_if_flag_key",
	"trigger_flag_key",
	"set_flag_on_complete",
]

const SWITCH_ID_PROPS: Array[String] = [
	"switch_id",
	"set_switch_id",
	"clear_switch_id",
	"required_switch_id",
	"action_switch_id",
	"skip_if_switch_id",
	"trigger_switch_id",
	"set_switch_on_complete",
	"treasure_switch_id",
]

const DB_CATEGORIES: Array[Dictionary] = [
	{"prop": "heroes", "subdir": "heroes", "script": _HeroData, "script_path": "res://addons/shinbun_runtime/resources/HeroData.gd"},
	{"prop": "classes", "subdir": "classes", "script": _ClassData, "script_path": "res://addons/shinbun_runtime/resources/ClassData.gd"},
	{"prop": "items", "subdir": "items", "script": _ItemData, "script_path": "res://addons/shinbun_runtime/resources/ItemData.gd"},
	{"prop": "magics", "subdir": "magics", "script": _MagicData, "script_path": "res://addons/shinbun_runtime/resources/MagicData.gd"},
	{"prop": "monsters", "subdir": "monsters", "script": _MonsterData, "script_path": "res://addons/shinbun_runtime/resources/MonsterData.gd"},
]


# ---------------------------------------------------------------------------
# 2.1 Event & Node Palette Creation
# ---------------------------------------------------------------------------

static func get_palette_item(item_id: String) -> Dictionary:
	for item in PALETTE_ITEMS:
		if String(item["id"]) == item_id:
			return item
	return {}


static func compute_next_event_ids(map_root: Node) -> Dictionary:
	var max_idx := -1
	var max_id := 0
	if map_root == null:
		return {"event_index": 0, "event_id": 1}

	var containers: Array[Node] = []
	var ev_node := map_root.get_node_or_null("Events")
	if ev_node != null:
		containers.append(ev_node)
	containers.append(map_root)
	var seen: Dictionary = {}

	for c in containers:
		for ch in c.get_children():
			if ch == null or seen.has(ch.get_instance_id()):
				continue
			var is_ev := ch.has_method("to_event_def") or ch.has_meta("event_index")
			if not is_ev:
				continue
			seen[ch.get_instance_id()] = true
			var r_idx: Variant = ch.get("event_index")
			if r_idx != null and int(r_idx) > max_idx:
				max_idx = int(r_idx)
			elif ch.has_meta("event_index"):
				var m_idx := int(ch.get_meta("event_index"))
				if m_idx > max_idx:
					max_idx = m_idx
			var r_id: Variant = ch.get("event_id")
			if r_id != null and int(r_id) > max_id:
				max_id = int(r_id)
			elif ch.has_meta("event_id"):
				var m_id := int(ch.get_meta("event_id"))
				if m_id > max_id:
					max_id = m_id

	var scr := map_root.get_script() as Script
	if scr != null:
		var consts := scr.get_script_constant_map()
		var raw_defs: Variant = consts.get("EVENT_DEFS", null)
		if typeof(raw_defs) == TYPE_ARRAY:
			for raw_ev in raw_defs as Array:
				if typeof(raw_ev) != TYPE_DICTIONARY:
					continue
				var d := raw_ev as Dictionary
				var d_idx := int(d.get("event_index", -1))
				if d_idx > max_idx:
					max_idx = d_idx
				var d_id := int(d.get("event_id", 0))
				if d_id > max_id:
					max_id = d_id

	return {
		"event_index": max_idx + 1,
		"event_id": max_id + 1,
	}


static func snap_to_map_grid(pos: Vector2, map_root: Node = null) -> Vector2:
	var step := Vector2i(24, 24)
	if map_root != null and map_root.has_meta("shinbun_grid_step"):
		var raw_step: Variant = map_root.get_meta("shinbun_grid_step")
		if typeof(raw_step) == TYPE_VECTOR2I:
			step = raw_step as Vector2i
		elif typeof(raw_step) == TYPE_VECTOR2:
			var sv := raw_step as Vector2
			step = Vector2i(int(round(sv.x)), int(round(sv.y)))
	var sx := float(maxi(1, step.x))
	var sy := float(maxi(1, step.y))
	return Vector2(
		maxf(0.0, round(pos.x / sx) * sx),
		maxf(0.0, round(pos.y / sy) * sy)
	)


static func unique_child_name(parent: Node, base_name: String) -> String:
	var clean := base_name.strip_edges()
	if clean.is_empty():
		clean = "Node"
	if parent == null or parent.get_node_or_null(clean) == null:
		return clean
	var suffix := 2
	while parent.get_node_or_null("%s_%d" % [clean, suffix]) != null:
		suffix += 1
	return "%s_%d" % [clean, suffix]


static func build_palette_node(item_id: String, map_root: Node, spawn_pos: Vector2) -> Dictionary:
	if map_root == null:
		return {"ok": false, "error": "No map root scene is active."}
	var spec := get_palette_item(item_id)
	if spec.is_empty():
		return {"ok": false, "error": "Unknown palette item: %s" % item_id}

	var new_node: Node = null
	var scene_path := String(spec.get("scene_path", ""))
	var script_path := String(spec.get("script_path", ""))
	if not scene_path.is_empty():
		var packed := ResourceLoader.load(scene_path) as PackedScene
		if packed == null:
			return {"ok": false, "error": "Could not load scene: %s" % scene_path}
		new_node = packed.instantiate()
	elif not script_path.is_empty():
		var scr := ResourceLoader.load(script_path) as Script
		if scr == null:
			return {"ok": false, "error": "Could not load script: %s" % script_path}
		var inst: Variant = scr.new()
		if not (inst is Node):
			return {"ok": false, "error": "Script did not instantiate a Node: %s" % script_path}
		new_node = inst as Node
	else:
		return {"ok": false, "error": "Palette item has no scene or script: %s" % item_id}

	var container_name := String(spec.get("container", ""))
	var target_parent: Node = map_root
	var create_container_name := ""
	if not container_name.is_empty():
		var existing_c := map_root.get_node_or_null(container_name)
		if existing_c != null:
			target_parent = existing_c
		else:
			target_parent = null
			create_container_name = container_name

	var snapped := snap_to_map_grid(spawn_pos, map_root)
	var short_name := String(spec.get("short_name", "Node"))
	var assigned_ev_idx := -1
	var is_event := bool(spec.get("is_event", false))

	if is_event:
		var next_ids := compute_next_event_ids(map_root)
		assigned_ev_idx = int(next_ids["event_index"])
		var assigned_ev_id := int(next_ids["event_id"])
		new_node.set("event_index", assigned_ev_idx)
		new_node.set("event_id", assigned_ev_id)
		if new_node is Node2D:
			(new_node as Node2D).position = snapped
		new_node.name = unique_child_name(target_parent, "Ev_%03d_%s" % [assigned_ev_idx, short_name])
		if item_id == "generic_event":
			var default_pg := _ShinbunEventPage.new()
			default_pg.page_index = 0
			default_pg.trigger_kind = "check"
			var pages_arr: Variant = new_node.get("pages")
			if typeof(pages_arr) == TYPE_ARRAY:
				(pages_arr as Array).append(default_pg)
	elif item_id == "encounter_zone":
		if new_node is Node2D:
			(new_node as Node2D).position = snapped
		new_node.set("zone_tiles", Vector2i(4, 4))
		new_node.name = unique_child_name(target_parent, short_name)
	else:
		if new_node is Node2D:
			(new_node as Node2D).position = snapped
		new_node.name = unique_child_name(target_parent, short_name)

	return {
		"ok": true,
		"node": new_node,
		"parent": target_parent,
		"create_container_name": create_container_name,
		"action_name": "Add " + String(spec.get("label", short_name)),
		"event_index": assigned_ev_idx,
		"item_id": item_id,
	}


static func _make_container_node(container_name: String) -> Node2D:
	var c := Node2D.new()
	c.name = container_name
	if container_name == "Events":
		c.z_index = 2
		c.y_sort_enabled = true
	elif container_name == "EncounterZones":
		c.z_index = 15
	return c


static func commit_add_node_with_undo_redo(
	plan: Dictionary,
	map_root: Node,
	undo_redo: Object = null,
	scene_owner: Node = null
) -> Node:
	if not bool(plan.get("ok", false)) or map_root == null:
		return null
	var new_node := plan.get("node", null) as Node
	if new_node == null:
		return null
	var owner_root: Node = scene_owner if scene_owner != null else map_root
	var create_c_name := String(plan.get("create_container_name", ""))
	var parent_node := plan.get("parent", null) as Node
	var created_container: Node2D = null
	if parent_node == null and not create_c_name.is_empty():
		var existing := map_root.get_node_or_null(create_c_name)
		if existing != null:
			parent_node = existing
		else:
			created_container = _make_container_node(create_c_name)
			parent_node = created_container
	if parent_node == null:
		parent_node = map_root

	if undo_redo != null:
		var action_name := String(plan.get("action_name", "Add Shinbun Node"))
		undo_redo.call("create_action", action_name)
		if created_container != null:
			undo_redo.call("add_do_method", Callable(map_root, "add_child").bind(created_container))
			undo_redo.call("add_do_property", created_container, &"owner", owner_root)
			undo_redo.call("add_do_reference", created_container)
		undo_redo.call("add_do_method", Callable(parent_node, "add_child").bind(new_node))
		undo_redo.call("add_do_property", new_node, &"owner", owner_root)
		undo_redo.call("add_do_reference", new_node)
		# Add undo removals child-first so node detaches before container regardless of order.
		undo_redo.call("add_undo_method", Callable(parent_node, "remove_child").bind(new_node))
		if created_container != null:
			undo_redo.call("add_undo_method", Callable(map_root, "remove_child").bind(created_container))
		undo_redo.call("commit_action")
	else:
		if created_container != null:
			map_root.add_child(created_container)
			created_container.owner = owner_root
		parent_node.add_child(new_node)
		new_node.owner = owner_root

	return new_node


# ---------------------------------------------------------------------------
# 2.2 Flag Registry Persistence & Live Reference Scanner
# ---------------------------------------------------------------------------

static func save_flag_registry(
	flag_reg: Resource,
	path: String = "res://resources/flag_registry.tres"
) -> int:
	if flag_reg == null:
		return ERR_INVALID_PARAMETER
	if flag_reg.has_method("sort_flags_deterministically"):
		flag_reg.call("sort_flags_deterministically")
	if flag_reg.has_method("invalidate_cache"):
		flag_reg.call("invalidate_cache")
	var dir_path := path.get_base_dir()
	if not dir_path.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	var err := ResourceSaver.save(flag_reg, path)
	if err == OK:
		flag_reg.take_over_path(path)
	return err


static func _list_files_sorted(dir_path: String, prefix: String, suffix: String) -> Array[String]:
	var out: Array[String] = []
	var d := DirAccess.open(dir_path)
	if d == null:
		return out
	d.list_dir_begin()
	var fn := d.get_next()
	while not fn.is_empty():
		if not d.current_is_dir():
			var ok_p := prefix.is_empty() or fn.begins_with(prefix)
			var ok_s := suffix.is_empty() or fn.ends_with(suffix)
			if ok_p and ok_s and not fn.ends_with(".import"):
				out.append(fn)
		fn = d.get_next()
	d.list_dir_end()
	out.sort()
	return out


static func _parse_leading_map_id_from_filename(filename: String) -> int:
	var stem := filename.get_basename()
	var parts := stem.split("_")
	if parts.size() >= 2 and parts[0].to_lower() == "map" and parts[1].is_valid_int():
		return int(parts[1])
	return -1


static func _unquote_basic_str(raw: String) -> String:
	var s := raw.strip_edges()
	if s.length() >= 2 and s.begins_with("\"") and s.ends_with("\""):
		s = s.substr(1, s.length() - 2)
		s = s.replace("\\\"", "\"").replace("\\\\", "\\")
	return s


static func _append_live_ref(bucket: Dictionary, lookup_key: Variant, ref: Dictionary) -> void:
	if not bucket.has(lookup_key):
		bucket[lookup_key] = []
	(bucket[lookup_key] as Array).append(ref)


static func _flush_tscn_block(
	cur_kind: String,
	cur_id: String,
	cur_props: Dictionary,
	sub_refs: Dictionary,
	node_blocks: Array[Dictionary]
) -> void:
	if cur_kind == "sub" and not cur_id.is_empty():
		sub_refs[cur_id] = cur_props.duplicate(true)
	elif cur_kind == "node" and not cur_id.is_empty():
		node_blocks.append({"name": cur_id, "props": cur_props.duplicate(true)})


static func _scan_tscn_file_for_flags(
	res_path: String,
	map_id: int,
	by_key: Dictionary,
	by_switch_id: Dictionary,
	by_treasure_id: Dictionary
) -> void:
	var f := FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return
	var text := f.get_as_text()
	f.close()

	var sub_refs: Dictionary = {}
	var node_blocks: Array[Dictionary] = []
	var cur_kind := ""
	var cur_id := ""
	var cur_props: Dictionary = {}

	var rx_sub := RegEx.new()
	rx_sub.compile("^\\[sub_resource\\s+.*?id=\"([^\"]+)\"")
	var rx_node := RegEx.new()
	rx_node.compile("^\\[node\\s+name=\"([^\"]+)\"")
	var rx_prop := RegEx.new()
	rx_prop.compile("^([A-Za-z_][A-Za-z0-9_]*)\\s*=\\s*(.+)$")
	var rx_subref := RegEx.new()
	rx_subref.compile("SubResource\\(\"([^\"]+)\"\\)")

	for raw_line in text.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty() or line.begins_with(";"):
			continue
		if line.begins_with("["):
			_flush_tscn_block(cur_kind, cur_id, cur_props, sub_refs, node_blocks)
			cur_props = {}
			var ms := rx_sub.search(line)
			if ms != null:
				cur_kind = "sub"
				cur_id = ms.get_string(1)
				continue
			var mn := rx_node.search(line)
			if mn != null:
				cur_kind = "node"
				cur_id = mn.get_string(1)
				continue
			cur_kind = ""
			cur_id = ""
			continue
		if cur_kind.is_empty():
			continue
		var mp := rx_prop.search(line)
		if mp != null:
			cur_props[mp.get_string(1)] = mp.get_string(2).strip_edges()
	_flush_tscn_block(cur_kind, cur_id, cur_props, sub_refs, node_blocks)

	for nb in node_blocks:
		var node_name := String(nb["name"])
		var props: Dictionary = nb["props"]
		var ev_idx := int(String(props.get("event_index", "-1"))) if String(props.get("event_index", "")).is_valid_int() else -1
		var ev_id := int(String(props.get("event_id", "-1"))) if String(props.get("event_id", "")).is_valid_int() else -1
		var is_tr := String(props.get("is_treasure", "false")) == "true"
		var pg_idx := int(String(props.get("page_index", "0"))) if String(props.get("page_index", "")).is_valid_int() else 0

		# Direct properties on node
		_record_props_flag_refs(
			props, map_id, ev_idx, ev_id, pg_idx, node_name, res_path, is_tr, "scene_node",
			by_key, by_switch_id, by_treasure_id
		)

		# Follow SubResource chains (conditions, closed_conditions, opened_extra_conditions, pages)
		for list_prop in ["conditions", "closed_conditions", "opened_extra_conditions", "pages"]:
			if not props.has(list_prop):
				continue
			var val_str := String(props[list_prop])
			for mref in rx_subref.search_all(val_str):
				var sid := mref.get_string(1)
				if not sub_refs.has(sid):
					continue
				var sp: Dictionary = sub_refs[sid]
				if list_prop == "pages":
					var sp_idx := int(String(sp.get("page_index", str(pg_idx)))) if String(sp.get("page_index", "")).is_valid_int() else pg_idx
					if sp.has("conditions"):
						for cm in rx_subref.search_all(String(sp["conditions"])):
							var cid := cm.get_string(1)
							if sub_refs.has(cid):
								_record_props_flag_refs(
									sub_refs[cid] as Dictionary, map_id, ev_idx, ev_id, sp_idx,
									node_name, res_path, is_tr, "event_condition",
									by_key, by_switch_id, by_treasure_id
								)
				else:
					_record_props_flag_refs(
						sp, map_id, ev_idx, ev_id, pg_idx,
						node_name, res_path, is_tr, "event_condition",
						by_key, by_switch_id, by_treasure_id
					)


static func _record_props_flag_refs(
	props: Dictionary,
	map_id: int,
	ev_idx: int,
	ev_id: int,
	pg_idx: int,
	node_name: String,
	scene_path: String,
	is_treasure_node: bool,
	source_tag: String,
	by_key: Dictionary,
	by_switch_id: Dictionary,
	by_treasure_id: Dictionary
) -> void:
	for fk_prop in FLAG_KEY_PROPS:
		if not props.has(fk_prop):
			continue
		var fk_val := _unquote_basic_str(String(props[fk_prop]))
		if fk_val.is_empty():
			continue
		var access := "write" if (fk_prop.begins_with("set_") or fk_prop.begins_with("clear_")) else "read"
		_append_live_ref(by_key, fk_val, {
			"map_id": map_id,
			"event_index": ev_idx,
			"event_id": ev_id,
			"page_index": pg_idx,
			"node_name": node_name,
			"scene_path": scene_path,
			"access": access,
			"source": source_tag,
			"property": fk_prop,
		})

	for sw_prop in SWITCH_ID_PROPS:
		if not props.has(sw_prop):
			continue
		var raw_s := String(props[sw_prop]).strip_edges()
		if not raw_s.is_valid_int():
			continue
		var sw_id := int(raw_s)
		if sw_id <= 0:
			continue
		var access2 := "write" if (sw_prop.begins_with("set_") or sw_prop.begins_with("clear_")) else "read"
		var is_tr := (sw_prop == "treasure_switch_id") or (is_treasure_node and sw_prop == "switch_id")
		var ref := {
			"map_id": map_id,
			"event_index": ev_idx,
			"event_id": ev_id,
			"page_index": pg_idx,
			"node_name": node_name,
			"scene_path": scene_path,
			"access": access2,
			"source": source_tag,
			"property": sw_prop,
		}
		if is_tr:
			_append_live_ref(by_treasure_id, sw_id, ref)
		else:
			_append_live_ref(by_switch_id, sw_id, ref)


static func _scan_script_file_for_flags(
	res_path: String,
	map_id: int,
	scene_path: String,
	by_key: Dictionary,
	by_switch_id: Dictionary,
	by_treasure_id: Dictionary
) -> void:
	var f := FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return
	var text := f.get_as_text()
	f.close()

	var cur_ev_idx := -1
	var cur_ev_id := -1
	var cur_pg_idx := 0

	var rx_ev_func := RegEx.new()
	rx_ev_func.compile("^func\\s+run_event_(\\d+)_id_(\\d+)_p(\\d+)\\s*\\(")
	var rx_intro_func := RegEx.new()
	rx_intro_func.compile("^func\\s+run_intro_p(\\d+)\\s*\\(")
	var rx_flag_call := RegEx.new()
	rx_flag_call.compile("GameRegistry\\.(set_flag|get_flag)\\s*\\(\\s*\"([^\"]+)\"")
	var rx_sw_call := RegEx.new()
	rx_sw_call.compile("GameRegistry\\.(set_switch|get_switch|set_treasure_switch)\\s*\\(\\s*(\\d+)")

	for raw_line in text.split("\n"):
		var line := raw_line.strip_edges()
		if line.begins_with("func "):
			var me := rx_ev_func.search(line)
			if me != null:
				cur_ev_idx = int(me.get_string(1))
				cur_ev_id = int(me.get_string(2))
				cur_pg_idx = int(me.get_string(3))
			else:
				var mi := rx_intro_func.search(line)
				cur_ev_idx = -1
				cur_ev_id = -1
				cur_pg_idx = int(mi.get_string(1)) if mi != null else 0
			continue

		for mf in rx_flag_call.search_all(line):
			var fn_name := mf.get_string(1)
			var fk := mf.get_string(2)
			_append_live_ref(by_key, fk, {
				"map_id": map_id,
				"event_index": cur_ev_idx,
				"event_id": cur_ev_id,
				"page_index": cur_pg_idx,
				"scene_path": scene_path,
				"access": "write" if fn_name == "set_flag" else "read",
				"source": "script",
				"op": fn_name,
			})

		for ms in rx_sw_call.search_all(line):
			var sw_fn := ms.get_string(1)
			var sw_id := int(ms.get_string(2))
			var ref := {
				"map_id": map_id,
				"event_index": cur_ev_idx,
				"event_id": cur_ev_id,
				"page_index": cur_pg_idx,
				"scene_path": scene_path,
				"access": "read" if sw_fn == "get_switch" else "write",
				"source": "script",
				"op": sw_fn,
			}
			if sw_fn == "set_treasure_switch":
				_append_live_ref(by_treasure_id, sw_id, ref)
			else:
				_append_live_ref(by_switch_id, sw_id, ref)


static func scan_live_flag_references(options: Dictionary = {}) -> Dictionary:
	var maps_dir := String(options.get("maps_dir", "res://scenes/maps")).trim_suffix("/")
	var scripts_dir := String(options.get("scripts_dir", "res://scripts/maps")).trim_suffix("/")
	var by_key: Dictionary = {}
	var by_switch_id: Dictionary = {}
	var by_treasure_id: Dictionary = {}
	var map_scene_by_id: Dictionary = {}

	var tscn_files := _list_files_sorted(maps_dir, "Map_", ".tscn")
	for fn in tscn_files:
		var path := maps_dir + "/" + fn
		var mid := _parse_leading_map_id_from_filename(fn)
		if mid > 0:
			map_scene_by_id[mid] = path
		_scan_tscn_file_for_flags(path, mid, by_key, by_switch_id, by_treasure_id)

	var gd_files := _list_files_sorted(scripts_dir, "map_", ".gd")
	for sfn in gd_files:
		var spath := scripts_dir + "/" + sfn
		var smid := _parse_leading_map_id_from_filename(sfn)
		var scene_p := String(map_scene_by_id.get(smid, ""))
		_scan_script_file_for_flags(spath, smid, scene_p, by_key, by_switch_id, by_treasure_id)

	return {
		"by_key": by_key,
		"by_switch_id": by_switch_id,
		"by_treasure_id": by_treasure_id,
	}


static func get_combined_references_for_flag(
	flag_entry: Dictionary,
	live_scan: Dictionary,
	maps_by_id: Dictionary = {}
) -> Array[Dictionary]:
	var combined: Array[Dictionary] = []
	var seen: Dictionary = {}

	var add_ref := func(raw_ref: Variant) -> void:
		if typeof(raw_ref) != TYPE_DICTIONARY:
			return
		var r := (raw_ref as Dictionary).duplicate(true)
		var mid := int(r.get("map_id", -1))
		if maps_by_id.has(mid):
			var md: Dictionary = maps_by_id[mid]
			if String(r.get("scene_path", "")).is_empty():
				r["scene_path"] = String(md.get("scene_path", ""))
			if String(r.get("map_name", "")).is_empty():
				r["map_name"] = String(md.get("name", ""))
		var dedupe_key := "%d|%d|%d|%d|%s|%s" % [
			mid,
			int(r.get("event_index", -1)),
			int(r.get("event_id", -1)),
			int(r.get("page_index", 0)),
			String(r.get("access", "")),
			String(r.get("source", "")),
		]
		if seen.has(dedupe_key):
			return
		seen[dedupe_key] = true
		combined.append(r)

	var static_refs: Variant = flag_entry.get("references", [])
	if typeof(static_refs) == TYPE_ARRAY:
		for sr in static_refs as Array:
			add_ref.call(sr)

	var fkey := String(flag_entry.get("key", ""))
	var fid := int(flag_entry.get("id", -1))
	var fns := String(flag_entry.get("flag_namespace", "switch"))

	if not fkey.is_empty():
		var by_key: Dictionary = live_scan.get("by_key", {})
		if by_key.has(fkey):
			for lr in by_key[fkey] as Array:
				add_ref.call(lr)
	if fid >= 0:
		var bucket_name := "by_treasure_id" if fns == "treasure" else "by_switch_id"
		var bucket: Dictionary = live_scan.get(bucket_name, {})
		if bucket.has(fid):
			for lr2 in bucket[fid] as Array:
				add_ref.call(lr2)

	combined.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ma := int(a.get("map_id", -1))
		var mb := int(b.get("map_id", -1))
		if ma != mb:
			return ma < mb
		var ea := int(a.get("event_index", -1))
		var eb := int(b.get("event_index", -1))
		if ea != eb:
			return ea < eb
		var pa := int(a.get("page_index", 0))
		var pb := int(b.get("page_index", 0))
		if pa != pb:
			return pa < pb
		var aa := String(a.get("access", ""))
		var ab := String(b.get("access", ""))
		if aa != ab:
			return aa < ab
		return String(a.get("source", "")) < String(b.get("source", ""))
	)
	return combined


static func format_flag_reference(ref: Dictionary, maps_by_id: Dictionary = {}) -> String:
	var access := String(ref.get("access", "read")).to_upper()
	var mid := int(ref.get("map_id", -1))
	var mname := String(ref.get("map_name", ""))
	if mname.is_empty() and maps_by_id.has(mid):
		mname = String((maps_by_id[mid] as Dictionary).get("name", ""))
	var map_lbl := ("Map %02d (%s)" % [mid, mname]) if (mid > 0 and not mname.is_empty()) else (("Map %02d" % mid) if mid > 0 else "Unknown Map")
	var ev_idx := int(ref.get("event_index", -1))
	var ev_id := int(ref.get("event_id", -1))
	var pg_idx := int(ref.get("page_index", 0))
	var ev_lbl := "Intro"
	if ev_id >= 0:
		ev_lbl = "Ev %03d (ID %03d)" % [ev_idx, ev_id] if ev_idx >= 0 else "Ev ID %03d" % ev_id
	elif ev_idx >= 0:
		ev_lbl = "Ev %03d" % ev_idx
	elif not String(ref.get("node_name", "")).is_empty():
		ev_lbl = String(ref.get("node_name", ""))
	return "[%s] %s — %s p%d (%s)" % [access, map_lbl, ev_lbl, pg_idx, String(ref.get("source", ""))]


# ---------------------------------------------------------------------------
# 2.3 Database & Map Auto-Sync
# ---------------------------------------------------------------------------

static func _extract_map_metadata_from_files(scene_path: String, maps_dir: String, scripts_dir: String) -> Dictionary:
	var fname := scene_path.get_file()
	var mid := _parse_leading_map_id_from_filename(fname)
	var stem := fname.get_basename()
	var fallback_name := stem
	var parts := stem.split("_")
	if parts.size() >= 3 and parts[0].to_lower() == "map" and parts[1].is_valid_int():
		var name_parts := PackedStringArray()
		for i in range(2, parts.size()):
			name_parts.append(parts[i])
		fallback_name = " ".join(name_parts)

	var script_path := ""
	var sf := FileAccess.open(scene_path, FileAccess.READ)
	if sf != null:
		var stxt := sf.get_as_text()
		sf.close()
		var rx_scr := RegEx.new()
		rx_scr.compile("\\[ext_resource\\s+type=\"Script\"\\s+path=\"([^\"]+)\"\\s+id=\"1_mapev\"")
		var ms := rx_scr.search(stxt)
		if ms != null:
			script_path = ms.get_string(1)
		else:
			var rx_any := RegEx.new()
			rx_any.compile("\\[ext_resource\\s+type=\"Script\"\\s+path=\"(" + scripts_dir.replace(".", "\\.") + "/[^\"]+)\"")
			var ma := rx_any.search(stxt)
			if ma != null:
				script_path = ma.get_string(1)

	var info := {
		"map_id": mid if mid > 0 else 1,
		"name": fallback_name,
		"width": 24,
		"height": 20,
		"bgm_id": 0,
		"tileset_atlas": "",
		"scene_path": scene_path,
		"script_path": script_path,
	}

	if not script_path.is_empty() and FileAccess.file_exists(script_path):
		var gf := FileAccess.open(script_path, FileAccess.READ)
		if gf != null:
			var gtxt := gf.get_as_text()
			gf.close()
			var rx_int := RegEx.new()
			rx_int.compile("^@export\\s+var\\s+(map_id|map_width|map_height|bgm_id)(?:\\s*:\\s*int)?\\s*=\\s*(-?\\d+)")
			var rx_str := RegEx.new()
			rx_str.compile("^@export\\s+var\\s+(map_name|tileset_atlas)(?:\\s*:\\s*String)?\\s*=\\s*\"([^\"]*)\"")
			for raw_line in gtxt.split("\n"):
				var ln := raw_line.strip_edges()
				var mi := rx_int.search(ln)
				if mi != null:
					var k := mi.get_string(1)
					var v := int(mi.get_string(2))
					if k == "map_id":
						info["map_id"] = v
					elif k == "map_width":
						info["width"] = v
					elif k == "map_height":
						info["height"] = v
					elif k == "bgm_id":
						info["bgm_id"] = v
					continue
				var mstr := rx_str.search(ln)
				if mstr != null:
					var sk := mstr.get_string(1)
					var sv := mstr.get_string(2)
					if sk == "map_name":
						info["name"] = sv
					elif sk == "tileset_atlas":
						info["tileset_atlas"] = sv

	return info


static func _resource_matches_script(res: Resource, expected_script: Script, expected_path: String) -> bool:
	if res == null:
		return false
	var rscr := res.get_script() as Script
	if rscr == null:
		return false
	if rscr == expected_script:
		return true
	return rscr.resource_path == expected_path


static func sync_database_resources(options: Dictionary = {}) -> Dictionary:
	var db_path := String(options.get("db_path", "res://resources/system_database.tres"))
	var resources_dir := String(options.get("resources_dir", "res://resources")).trim_suffix("/")
	var maps_dir := String(options.get("maps_dir", "res://scenes/maps")).trim_suffix("/")
	var scripts_dir := String(options.get("scripts_dir", "res://scripts/maps")).trim_suffix("/")
	var should_save := bool(options.get("save", true))

	if not ResourceLoader.exists(db_path):
		return {"ok": false, "error": "System database not found: %s" % db_path}

	var db := ResourceLoader.load(db_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if db == null or not (db is _SystemDatabaseResource):
		return {"ok": false, "error": "Invalid SystemDatabaseResource: %s" % db_path}

	var before_sig_parts: Array[String] = []
	var after_sig_parts: Array[String] = []
	var added_resources: Array[String] = []
	var assigned_ids: Array[Dictionary] = []
	var added_maps: Array[Dictionary] = []
	var counts: Dictionary = {}

	for cat in DB_CATEGORIES:
		var prop_name := String(cat["prop"])
		var subdir := String(cat["subdir"])
		var cat_script: Script = cat["script"] as Script
		var cat_script_path := String(cat["script_path"])
		var arr: Array = db.get(prop_name) as Array

		var existing_by_path: Dictionary = {}
		var used_ids: Dictionary = {}
		var max_id := 0
		var before_items: Array[String] = []

		for raw_res in arr:
			if raw_res is Resource:
				var r := raw_res as Resource
				var rp := r.resource_path
				var rid := int(r.get("id")) if r.get("id") != null else 0
				before_items.append("%d:%s" % [rid, rp])
				if not rp.is_empty():
					existing_by_path[rp] = r
				if rid > 0:
					used_ids[rid] = rp
					if rid > max_id:
						max_id = rid
		before_sig_parts.append(prop_name + "=" + ",".join(before_items))

		var folder := resources_dir + "/" + subdir
		var tres_files := _list_files_sorted(folder, "", ".tres")
		var merged_by_path: Dictionary = {}

		# First keep all currently registered resources that still exist
		for rp_key in existing_by_path.keys():
			var existing_r := existing_by_path[rp_key] as Resource
			if ResourceLoader.exists(String(rp_key)) or FileAccess.file_exists(String(rp_key)):
				merged_by_path[String(rp_key)] = existing_r

		# Then scan disk deterministically for new resources
		for fn in tres_files:
			var full_path := folder + "/" + fn
			if merged_by_path.has(full_path):
				continue
			var loaded := ResourceLoader.load(full_path, "", ResourceLoader.CACHE_MODE_IGNORE) as Resource
			if not _resource_matches_script(loaded, cat_script, cat_script_path):
				continue
			var rid := int(loaded.get("id")) if loaded.get("id") != null else 0
			var needs_new_id := (rid <= 0) or (used_ids.has(rid) and String(used_ids[rid]) != full_path)
			if needs_new_id:
				var old_id := rid
				max_id += 1
				rid = max_id
				loaded.set("id", rid)
				if should_save:
					var rerr := ResourceSaver.save(loaded, full_path)
					if rerr == OK:
						loaded.take_over_path(full_path)
				assigned_ids.append({
					"category": prop_name,
					"path": full_path,
					"old_id": old_id,
					"new_id": rid,
				})
			elif rid > max_id:
				max_id = rid
			used_ids[rid] = full_path
			merged_by_path[full_path] = loaded
			added_resources.append(full_path)

		var sorted_list: Array[Resource] = []
		for rp_k in merged_by_path.keys():
			sorted_list.append(merged_by_path[rp_k] as Resource)
		sorted_list.sort_custom(func(a: Resource, b: Resource) -> bool:
			var ida := int(a.get("id")) if a.get("id") != null else 0
			var idb := int(b.get("id")) if b.get("id") != null else 0
			if ida != idb:
				return ida < idb
			return a.resource_path < b.resource_path
		)

		arr.clear()
		var after_items: Array[String] = []
		for sr in sorted_list:
			arr.append(sr)
			var s_id := int(sr.get("id")) if sr.get("id") != null else 0
			after_items.append("%d:%s" % [s_id, sr.resource_path])
		after_sig_parts.append(prop_name + "=" + ",".join(after_items))
		counts[prop_name] = sorted_list.size()

	# Sync map_directory
	var raw_map_dir: Variant = db.get("map_directory")
	var map_dir: Array = (raw_map_dir as Array).duplicate(true) if typeof(raw_map_dir) == TYPE_ARRAY else []
	var before_map_items: Array[String] = []
	var maps_by_scene: Dictionary = {}
	var maps_by_id: Dictionary = {}
	for raw_m in map_dir:
		if typeof(raw_m) != TYPE_DICTIONARY:
			continue
		var md := raw_m as Dictionary
		var mid := int(md.get("map_id", 0))
		var sp := String(md.get("scene_path", ""))
		before_map_items.append("%d:%s" % [mid, sp])
		if not sp.is_empty():
			maps_by_scene[sp] = md
		if mid > 0:
			maps_by_id[mid] = md
	before_sig_parts.append("maps=" + ",".join(before_map_items))

	var map_files := _list_files_sorted(maps_dir, "Map_", ".tscn")
	for mfn in map_files:
		var mpath := maps_dir + "/" + mfn
		if maps_by_scene.has(mpath):
			continue
		var meta := _extract_map_metadata_from_files(mpath, maps_dir, scripts_dir)
		var mmid := int(meta["map_id"])
		if maps_by_id.has(mmid) and String((maps_by_id[mmid] as Dictionary).get("scene_path", "")) == mpath:
			continue
		map_dir.append(meta)
		maps_by_scene[mpath] = meta
		if mmid > 0:
			maps_by_id[mmid] = meta
		added_maps.append(meta)

	map_dir.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ida := int(a.get("map_id", 0))
		var idb := int(b.get("map_id", 0))
		if ida != idb:
			return ida < idb
		return String(a.get("scene_path", "")) < String(b.get("scene_path", ""))
	)
	var after_map_items: Array[String] = []
	for md2 in map_dir:
		if typeof(md2) == TYPE_DICTIONARY:
			var mdd := md2 as Dictionary
			after_map_items.append("%d:%s" % [int(mdd.get("map_id", 0)), String(mdd.get("scene_path", ""))])
	after_sig_parts.append("maps=" + ",".join(after_map_items))
	counts["maps"] = map_dir.size()

	db.set("map_directory", map_dir)

	var changed := ("|".join(before_sig_parts) != "|".join(after_sig_parts)) or (not assigned_ids.is_empty())
	if should_save and changed:
		var err := ResourceSaver.save(db, db_path)
		if err != OK:
			return {"ok": false, "error": "Failed to save system_database.tres (err %d)" % err}

	return {
		"ok": true,
		"changed": changed,
		"counts": counts,
		"added_resources": added_resources,
		"assigned_ids": assigned_ids,
		"added_maps": added_maps,
	}


# ---------------------------------------------------------------------------
# 2.4 New Map Wizard Generator
# ---------------------------------------------------------------------------

static func sanitize_map_slug(raw_name: String, fallback_id: int) -> String:
	var out := ""
	var prev_us := false
	for i in range(raw_name.length()):
		var ch := raw_name[i]
		var is_alnum := (ch >= "A" and ch <= "Z") or (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9")
		if is_alnum:
			out += ch
			prev_us = false
		elif ch == " " or ch == "-" or ch == "_":
			if not prev_us and not out.is_empty():
				out += "_"
				prev_us = true
	out = out.trim_prefix("_").trim_suffix("_")
	if out.is_empty():
		return "Map_%02d" % fallback_id
	return out


static func next_free_map_id(
	db_path: String = "res://resources/system_database.tres",
	maps_dir: String = "res://scenes/maps"
) -> int:
	var max_id := 0
	if ResourceLoader.exists(db_path):
		var db := ResourceLoader.load(db_path, "", ResourceLoader.CACHE_MODE_IGNORE)
		if db != null:
			var raw_dir: Variant = db.get("map_directory")
			if typeof(raw_dir) == TYPE_ARRAY:
				for raw_m in raw_dir as Array:
					if typeof(raw_m) == TYPE_DICTIONARY:
						var mid := int((raw_m as Dictionary).get("map_id", 0))
						if mid > max_id:
							max_id = mid
	for fn in _list_files_sorted(maps_dir, "Map_", ".tscn"):
		var fmid := _parse_leading_map_id_from_filename(fn)
		if fmid > max_id:
			max_id = fmid
	return max_id + 1


static func list_available_tilesets(tilesets_dir: String = "res://resources/tilesets") -> Array[String]:
	var clean_dir := tilesets_dir.trim_suffix("/")
	var out: Array[String] = []
	for fn in _list_files_sorted(clean_dir, "", ".tres"):
		out.append(clean_dir + "/" + fn)
	return out


static func _gd_escape_string(text: String) -> String:
	return "\"" + text.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n") + "\""


static func create_new_map(params: Dictionary) -> Dictionary:
	var raw_name := String(params.get("map_name", "")).strip_edges()
	if raw_name.is_empty():
		return {"ok": false, "error": "Map name cannot be empty."}

	var maps_dir := String(params.get("maps_dir", "res://scenes/maps")).trim_suffix("/")
	var scripts_dir := String(params.get("scripts_dir", "res://scripts/maps")).trim_suffix("/")
	var db_path := String(params.get("db_path", "res://resources/system_database.tres"))
	var tileset_path := String(params.get("tileset_path", "")).strip_edges()
	var width := maxi(4, int(params.get("width", 24)))
	var height := maxi(4, int(params.get("height", 20)))
	var bgm_id := maxi(0, int(params.get("bgm_id", 0)))
	var map_id := int(params.get("map_id", 0))
	if map_id <= 0:
		map_id = next_free_map_id(db_path, maps_dir)
	var register_in_db := bool(params.get("register_in_db", true))

	var slug := sanitize_map_slug(raw_name, map_id)
	var scene_name := "Map_%02d_%s" % [map_id, slug]
	var scene_path := "%s/%s.tscn" % [maps_dir, scene_name]
	var script_path := "%s/map_%02d_%s_events.gd" % [scripts_dir, map_id, slug]

	if FileAccess.file_exists(scene_path):
		return {"ok": false, "error": "Map scene already exists: %s" % scene_path}
	if FileAccess.file_exists(script_path):
		return {"ok": false, "error": "Map script already exists: %s" % script_path}

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(maps_dir))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(scripts_dir))

	var tileset_atlas := tileset_path.get_file().get_basename() + ".png" if not tileset_path.is_empty() else ""
	var script_lines := PackedStringArray([
		"extends Node2D",
		"## Shinbun map script for Map %02d: %s" % [map_id, raw_name],
		"",
		"@export var map_id: int = %d" % map_id,
		"@export var map_name: String = %s" % _gd_escape_string(raw_name),
		"@export var map_width: int = %d" % width,
		"@export var map_height: int = %d" % height,
		"@export var bgm_id: int = %d" % bgm_id,
		"@export var tileset_atlas: String = %s" % _gd_escape_string(tileset_atlas),
		"",
		"const INTRO_DEFS: Array = []",
		"",
		"func _ready() -> void:",
		"\tGameRegistry.current_map_id = map_id",
		"",
		"func run_intro() -> void:",
		"\tpass",
		"",
	])
	var sf := FileAccess.open(script_path, FileAccess.WRITE)
	if sf == null:
		return {"ok": false, "error": "Failed to write script: %s" % script_path}
	sf.store_string("\n".join(script_lines))
	sf.close()

	var has_tileset := not tileset_path.is_empty()
	var load_steps := 3 if has_tileset else 2
	var tscn_lines := PackedStringArray([
		"[gd_scene load_steps=%d format=3]" % load_steps,
		"",
		"[ext_resource type=\"Script\" path=\"%s\" id=\"1_mapev\"]" % script_path,
	])
	if has_tileset:
		tscn_lines.append("[ext_resource type=\"TileSet\" path=\"%s\" id=\"2_tileset\"]" % tileset_path)
	tscn_lines.append_array(PackedStringArray([
		"",
		"[node name=\"%s\" type=\"Node2D\"]" % scene_name,
		"y_sort_enabled = true",
		"script = ExtResource(\"1_mapev\")",
		"metadata/shinbun_grid_step = Vector2i(24, 24)",
		"metadata/shinbun_grid_snap = true",
		"",
		"[node name=\"GroundLayer1\" type=\"TileMapLayer\" parent=\".\"]",
		"collision_enabled = false",
	]))
	if has_tileset:
		tscn_lines.append("tile_set = ExtResource(\"2_tileset\")")
	tscn_lines.append_array(PackedStringArray([
		"",
		"[node name=\"ObjectLayer2\" type=\"TileMapLayer\" parent=\".\"]",
		"collision_enabled = false",
	]))
	if has_tileset:
		tscn_lines.append("tile_set = ExtResource(\"2_tileset\")")
	tscn_lines.append_array(PackedStringArray([
		"",
		"[node name=\"YSortLayer2\" type=\"TileMapLayer\" parent=\".\"]",
		"z_index = 2",
		"y_sort_enabled = true",
		"collision_enabled = false",
	]))
	if has_tileset:
		tscn_lines.append("tile_set = ExtResource(\"2_tileset\")")
	tscn_lines.append_array(PackedStringArray([
		"",
		"[node name=\"OverheadLayer2\" type=\"TileMapLayer\" parent=\".\"]",
		"z_index = 10",
		"collision_enabled = false",
	]))
	if has_tileset:
		tscn_lines.append("tile_set = ExtResource(\"2_tileset\")")
	tscn_lines.append_array(PackedStringArray([
		"",
		"[node name=\"EncounterZones\" type=\"Node2D\" parent=\".\"]",
		"z_index = 15",
		"",
		"[node name=\"Events\" type=\"Node2D\" parent=\".\"]",
		"z_index = 2",
		"y_sort_enabled = true",
		"",
	]))

	var tf := FileAccess.open(scene_path, FileAccess.WRITE)
	if tf == null:
		return {"ok": false, "error": "Failed to write scene: %s" % scene_path}
	tf.store_string("\n".join(tscn_lines))
	tf.close()

	if register_in_db and ResourceLoader.exists(db_path):
		sync_database_resources({
			"db_path": db_path,
			"maps_dir": maps_dir,
			"scripts_dir": scripts_dir,
			"save": true,
		})

	return {
		"ok": true,
		"map_id": map_id,
		"map_name": raw_name,
		"scene_path": scene_path,
		"script_path": script_path,
	}
