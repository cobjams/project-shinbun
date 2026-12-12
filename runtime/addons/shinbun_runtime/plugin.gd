@tool
extends EditorPlugin
## EditorPlugin entry point for Project Shinbun Runtime.

const EventInspectorDockScript := preload("res://addons/shinbun_runtime/editor/EventInspectorDock.gd")
const EditorDebugBridgeScript := preload("res://addons/shinbun_runtime/editor/EditorDebugBridge.gd")

var _dock: Control = null
var _debug_bridge: EditorDebuggerPlugin = null
var _selection: EditorSelection = null
var _syncing_selection: bool = false
var _sync_pending: bool = false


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


func _schedule_sync() -> void:
	if _sync_pending:
		return
	_sync_pending = true
	call_deferred("_sync_from_editor")


func _on_scene_changed(_root: Node) -> void:
	_schedule_sync()


func _on_editor_selection_changed() -> void:
	if _syncing_selection:
		return
	_schedule_sync()


func _sync_from_editor() -> void:
	_sync_pending = false
	if _dock == null or not Engine.is_editor_hint():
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
			if ev_node != null and ev_node.has_meta("event_index"):
				picked_ev_idx = int(ev_node.get_meta("event_index"))
				selected_event_node = true
				var owner_map := _find_map_root(ev_node)
				if owner_map != null:
					map_root = owner_map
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
		cur = cur.get_parent()
	return null


func _find_event_ancestor(start_node: Node) -> Node:
	var cur := start_node
	while cur != null:
		if cur.has_meta("event_index"):
			return cur
		cur = cur.get_parent()
	return null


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


func _on_debug_inspect_event_requested(scene_path: String, script_path: String, event_index: int, page_index: int, func_name: String) -> void:
	if not Engine.is_editor_hint():
		return
	var ed := get_editor_interface()
	if ed == null:
		return
	if not scene_path.is_empty() and ResourceLoader.exists(scene_path):
		ed.open_scene_from_path(scene_path)
		call_deferred("_focus_inspected_event_in_scene", event_index, page_index, script_path, func_name)
	elif not script_path.is_empty() and ResourceLoader.exists(script_path):
		_open_script_by_func(script_path, func_name)


func _focus_inspected_event_in_scene(event_index: int, page_index: int, script_path: String, func_name: String) -> void:
	var ed := get_editor_interface()
	if ed == null:
		return
	var scene_root := ed.get_edited_scene_root()
	var map_root := _find_map_root(scene_root)
	if map_root != null:
		var ev_node := _find_event_node_by_index(map_root, event_index)
		if ev_node != null:
			_on_select_node_requested(ev_node)
		if _dock != null:
			_dock.call("inspect_context", map_root, event_index, false)
			_dock.call("select_page_by_index", page_index)
			make_bottom_panel_item_visible(_dock)
		return
	if not script_path.is_empty() and ResourceLoader.exists(script_path):
		_open_script_by_func(script_path, func_name)


func _find_event_node_by_index(root: Node, event_index: int) -> Node:
	if root == null or event_index < 0:
		return null
	var prefix := "Ev_%03d_" % event_index
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur.has_meta("event_index") and int(cur.get_meta("event_index")) == event_index:
			return cur
		if String(cur.name).begins_with(prefix):
			return cur
		for ch in cur.get_children():
			stack.append(ch)
	return null


func _open_script_by_func(script_path: String, func_name: String) -> void:
	var ed := get_editor_interface()
	if ed == null:
		return
	var scr := ResourceLoader.load(script_path) as Script
	if scr == null:
		return
	var target_line := 1
	if not func_name.is_empty():
		var lines := scr.source_code.split("\n")
		var needle := "func %s(" % func_name
		for i in range(lines.size()):
			if lines[i].strip_edges().begins_with(needle):
				target_line = i + 1
				break
	_on_open_script_requested(scr, target_line)
