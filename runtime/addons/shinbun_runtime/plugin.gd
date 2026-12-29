@tool
extends EditorPlugin
## EditorPlugin entry point for Project Shinbun Runtime.

const EventInspectorDockScript := preload("res://addons/shinbun_runtime/editor/EventInspectorDock.gd")
const EditorDebugBridgeScript := preload("res://addons/shinbun_runtime/editor/EditorDebugBridge.gd")
const INSPECT_IPC_PATH: String = "res://.godot/shinbun_inspect_request.json"

var _dock: Control = null
var _debug_bridge: EditorDebuggerPlugin = null
var _selection: EditorSelection = null
var _syncing_selection: bool = false
var _sync_pending: bool = false
var _pending_inspect: Dictionary = {}
var _last_handled_inspect_nonce: int = 0
var _suppress_sync_until_ms: int = 0
var _ipc_poll_accum: float = 0.0


func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		return
	_dock = EventInspectorDockScript.new()
	_dock.open_script_requested.connect(_on_open_script_requested)
	_dock.select_node_requested.connect(_on_select_node_requested)
	add_control_to_bottom_panel(_dock, "Shinbun Events")

	_debug_bridge = EditorDebugBridgeScript.new()
	_debug_bridge.inspect_event_requested.connect(_on_debug_inspect_event_requested)
	add_debugger_plugin(_debug_bridge)

	var ed := get_editor_interface()
	if ed != null:
		_selection = ed.get_selection()
		if _selection != null and not _selection.selection_changed.is_connected(_on_editor_selection_changed):
			_selection.selection_changed.connect(_on_editor_selection_changed)
	if not scene_changed.is_connected(_on_scene_changed):
		scene_changed.connect(_on_scene_changed)
	_schedule_sync()


func _exit_tree() -> void:
	if scene_changed.is_connected(_on_scene_changed):
		scene_changed.disconnect(_on_scene_changed)
	if _selection != null and _selection.selection_changed.is_connected(_on_editor_selection_changed):
		_selection.selection_changed.disconnect(_on_editor_selection_changed)
	_selection = null
	if _debug_bridge != null:
		remove_debugger_plugin(_debug_bridge)
		_debug_bridge = null
	if _dock != null:
		remove_control_from_bottom_panel(_dock)
		_dock.queue_free()
		_dock = null


func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		return
	_ipc_poll_accum += delta
	if _ipc_poll_accum < 0.35:
		return
	_ipc_poll_accum = 0.0
	if not FileAccess.file_exists(INSPECT_IPC_PATH):
		return
	var sf := FileAccess.open(INSPECT_IPC_PATH, FileAccess.READ)
	var raw_txt := sf.get_as_text() if sf != null else ""
	if sf != null:
		sf.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(INSPECT_IPC_PATH))
	var parsed: Variant = JSON.parse_string(raw_txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var d := parsed as Dictionary
	var nonce := int(d.get("nonce", 0))
	if nonce != 0 and nonce == _last_handled_inspect_nonce:
		return
	_on_debug_inspect_event_requested(
		String(d.get("scene_path", "")),
		String(d.get("script_path", "")),
		int(d.get("event_index", -1)),
		int(d.get("page_index", 0)),
		String(d.get("func_name", "")),
		nonce
	)


func _schedule_sync() -> void:
	if _sync_pending:
		return
	_sync_pending = true
	call_deferred("_sync_from_editor")


func _on_scene_changed(_root: Node) -> void:
	if not _pending_inspect.is_empty():
		call_deferred("_process_pending_inspect")
		return
	_schedule_sync()


func _on_editor_selection_changed() -> void:
	if _syncing_selection:
		return
	_schedule_sync()


func _sync_from_editor() -> void:
	_sync_pending = false
	if _dock == null or not Engine.is_editor_hint():
		return
	if not _pending_inspect.is_empty() or Time.get_ticks_msec() < _suppress_sync_until_ms:
		return
	var ed := get_editor_interface()
	if ed == null:
		return
	var scene_root := ed.get_edited_scene_root()
	var picked_ev_idx := -1
	var map_root: Node = _find_map_root(scene_root)
	var selected_event_node := false

	if _selection != null:
		var nodes := _selection.get_selected_nodes()
		for raw_node in nodes:
			var n := raw_node as Node
			if n == null:
				continue
			var ev_node := _find_event_ancestor(n)
			if ev_node != null:
				var owner_map := _find_map_root(ev_node)
				if owner_map != null:
					map_root = owner_map
				if ev_node.has_method("to_event_def"):
					var raw_ev_idx: Variant = ev_node.get("event_index")
					if raw_ev_idx != null and int(raw_ev_idx) >= 0:
						picked_ev_idx = int(raw_ev_idx)
					elif map_root != null:
						picked_ev_idx = _resolve_scene_event_dense_index(map_root, ev_node)
					selected_event_node = picked_ev_idx >= 0
					break
				elif ev_node.has_meta("event_index"):
					picked_ev_idx = int(ev_node.get_meta("event_index"))
					selected_event_node = true
					break
			var anc_map := _find_map_root(n)
			if anc_map != null:
				map_root = anc_map

	if map_root != null:
		_dock.call("inspect_context", map_root, picked_ev_idx, false)
		if selected_event_node:
			make_bottom_panel_item_visible(_dock)
	else:
		_dock.call("clear_context")


func _find_map_root(start_node: Node) -> Node:
	var cur := start_node
	while cur != null:
		var scr := cur.get_script() as Script
		if scr != null:
			var consts: Dictionary = scr.get_script_constant_map()
			if consts.has("EVENT_DEFS") or consts.has("INTRO_DEFS"):
				return cur
		if cur.get("map_id") != null and cur.get_node_or_null("Events") != null:
			return cur
		cur = cur.get_parent()
	return null


func _find_event_ancestor(start_node: Node) -> Node:
	var cur := start_node
	while cur != null:
		if cur.has_method("to_event_def") or cur.has_meta("event_index"):
			return cur
		cur = cur.get_parent()
	return null


func _resolve_scene_event_dense_index(map_root: Node, target_node: Node) -> int:
	var ev_root := map_root.get_node_or_null("Events")
	var containers: Array[Node] = []
	if ev_root != null:
		containers.append(ev_root)
	containers.append(map_root)
	var seen: Dictionary = {}
	var indexed: Array[Dictionary] = []
	var unindexed: Array[Dictionary] = []
	var order := 0
	for c in containers:
		for ch in c.get_children():
			if ch == null or seen.has(ch.get_instance_id()):
				continue
			if ch is Area2D and ch.has_method("to_event_def"):
				seen[ch.get_instance_id()] = true
				var rval: Variant = ch.get("event_index")
				var ridx := int(rval) if rval != null else -1
				var entry := {"node": ch, "raw_index": ridx, "order": order}
				order += 1
				if ridx >= 0:
					indexed.append(entry)
				else:
					unindexed.append(entry)
	indexed.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["raw_index"]) != int(b["raw_index"]):
			return int(a["raw_index"]) < int(b["raw_index"])
		return int(a["order"]) < int(b["order"])
	)
	var all_entries: Array[Dictionary] = []
	all_entries.append_array(indexed)
	all_entries.append_array(unindexed)
	for i in range(all_entries.size()):
		if all_entries[i]["node"] == target_node:
			return i
	return -1


func _on_open_script_requested(script: Script, line_number: int) -> void:
	var ed := get_editor_interface()
	if ed == null or script == null:
		return
	ed.set_main_screen_editor("Script")
	ed.edit_script(script, maxi(1, line_number), 0, true)


func _on_select_node_requested(node: Node) -> void:
	if _selection == null or node == null or not is_instance_valid(node):
		return
	var cur := _selection.get_selected_nodes()
	if cur.size() == 1 and cur[0] == node:
		return
	_syncing_selection = true
	_selection.clear()
	_selection.add_node(node)
	set_deferred("_syncing_selection", false)


func _on_debug_inspect_event_requested(
	scene_path: String,
	script_path: String,
	event_index: int,
	page_index: int,
	func_name: String,
	nonce: int = 0
) -> void:
	if not Engine.is_editor_hint():
		return
	if nonce != 0:
		_last_handled_inspect_nonce = nonce
	if FileAccess.file_exists(INSPECT_IPC_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(INSPECT_IPC_PATH))
	var ed := get_editor_interface()
	if ed == null:
		return
	_pending_inspect = {
		"scene_path": scene_path,
		"script_path": script_path,
		"event_index": event_index,
		"page_index": page_index,
		"func_name": func_name,
		"retries": 0,
	}
	_suppress_sync_until_ms = Time.get_ticks_msec() + 800
	if not scene_path.is_empty() and ResourceLoader.exists(scene_path):
		var cur_root := ed.get_edited_scene_root()
		if cur_root == null or cur_root.scene_file_path != scene_path:
			ed.open_scene_from_path(scene_path)
	call_deferred("_process_pending_inspect")


func _process_pending_inspect() -> void:
	if _pending_inspect.is_empty() or not Engine.is_editor_hint():
		return
	var ed := get_editor_interface()
	if ed == null:
		return
	var scene_path := String(_pending_inspect.get("scene_path", ""))
	var scene_root := ed.get_edited_scene_root()
	if not scene_path.is_empty() and ResourceLoader.exists(scene_path):
		if scene_root == null or scene_root.scene_file_path != scene_path:
			var retries := int(_pending_inspect.get("retries", 0))
			if retries < 15:
				_pending_inspect["retries"] = retries + 1
				if get_tree() != null:
					get_tree().create_timer(0.05).timeout.connect(_process_pending_inspect, CONNECT_ONE_SHOT)
				return

	var req := _pending_inspect.duplicate()
	_pending_inspect.clear()
	_suppress_sync_until_ms = Time.get_ticks_msec() + 500

	var script_path := String(req.get("script_path", ""))
	var event_index := int(req.get("event_index", -1))
	var page_index := int(req.get("page_index", 0))
	var func_name := String(req.get("func_name", ""))

	var map_root := _find_map_root(scene_root)
	if map_root != null:
		var ev_node := _find_event_node_by_index(map_root, event_index)
		if ev_node != null:
			_on_select_node_requested(ev_node)
		if _dock != null:
			_dock.call("clear_filter")
			_dock.call("inspect_context", map_root, event_index, false)
			_dock.call("select_page_by_index", page_index)
		if script_path.is_empty():
			var mscr := map_root.get_script() as Script
			if mscr != null:
				script_path = mscr.resource_path

	var fallback_line := int(_dock.call("get_current_func_line")) if _dock != null else 1
	if not func_name.is_empty() and not script_path.is_empty() and ResourceLoader.exists(script_path):
		_open_script_by_func(script_path, func_name, fallback_line)

	if _dock != null:
		make_bottom_panel_item_visible(_dock)


func _find_event_node_by_index(root: Node, event_index: int) -> Node:
	if root == null or event_index < 0:
		return null
	var prefix := "Ev_%03d_" % event_index
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur.has_method("to_event_def") and cur.get("event_index") != null and int(cur.get("event_index")) == event_index:
			return cur
		if cur.has_meta("event_index") and int(cur.get_meta("event_index")) == event_index:
			return cur
		if String(cur.name).begins_with(prefix):
			return cur
		for ch in cur.get_children():
			stack.append(ch)
	return null


func _open_script_by_func(script_path: String, func_name: String, fallback_line: int = 1) -> void:
	var ed := get_editor_interface()
	if ed == null:
		return
	var scr := ResourceLoader.load(script_path) as Script
	if scr == null:
		return
	var target_line := maxi(1, fallback_line)
	if not func_name.is_empty():
		var lines := scr.source_code.split("\n")
		var needle := "func %s(" % func_name
		for i in range(lines.size()):
			if lines[i].strip_edges().begins_with(needle):
				target_line = i + 1
				break
	_on_open_script_requested(scr, target_line)
