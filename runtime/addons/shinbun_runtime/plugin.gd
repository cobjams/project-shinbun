@tool
extends EditorPlugin
## EditorPlugin entry point for Project Shinbun Runtime.

const EventInspectorDockScript := preload("res://addons/shinbun_runtime/editor/EventInspectorDock.gd")
const EditorDebugBridgeScript := preload("res://addons/shinbun_runtime/editor/EditorDebugBridge.gd")
const EncounterZone2DScript := preload("res://addons/shinbun_runtime/nodes/EncounterZone2D.gd")
const WarpDoorScript := preload("res://addons/shinbun_runtime/scenes/events/WarpDoor.gd")
const ViewportOverlayHelperScript := preload("res://addons/shinbun_runtime/editor/ViewportOverlayHelper.gd")
const ShinbunEditorCacheScript := preload("res://addons/shinbun_runtime/editor/ShinbunEditorCache.gd")
const EditorAudioPreviewerScript := preload("res://addons/shinbun_runtime/editor/EditorAudioPreviewer.gd")
const ShinbunInspectorPluginScript := preload("res://addons/shinbun_runtime/editor/ShinbunInspectorPlugin.gd")
const CreatorStudioHelperScript := preload("res://addons/shinbun_runtime/editor/CreatorStudioHelper.gd")
const NewMapDialogScript := preload("res://addons/shinbun_runtime/editor/NewMapDialog.gd")
const INSPECT_IPC_PATH: String = "res://.godot/shinbun_inspect_request.json"

var _dock: Control = null
var _new_map_dialog: ConfirmationDialog = null
var _debug_bridge: EditorDebuggerPlugin = null
var _editor_cache: RefCounted = null
var _audio_previewer: Node = null
var _inspector_plugin: EditorInspectorPlugin = null
var _resource_fs: EditorFileSystem = null
var _selection: EditorSelection = null
var _inspector: EditorInspector = null
var _syncing_selection: bool = false
var _sync_pending: bool = false
var _pending_inspect: Dictionary = {}
var _last_handled_inspect_nonce: int = 0
var _suppress_sync_until_ms: int = 0
var _ipc_poll_accum: float = 0.0

var _edited_encounter_zone: Node2D = null
var _edited_warp_door: Node2D = null
var _canvas_overlay_visible: bool = false
var _hover_handle: int = ViewportOverlayHelperScript.HandleId.NONE
var _drag_handle: int = ViewportOverlayHelperScript.HandleId.NONE
var _drag_start_pos: Vector2 = Vector2.ZERO
var _drag_start_tiles: Vector2i = Vector2i(1, 1)


func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		return
	_editor_cache = ShinbunEditorCacheScript.get_shared()
	_audio_previewer = EditorAudioPreviewerScript.new()
	_audio_previewer.name = "ShinbunEditorAudioPreviewer"
	add_child(_audio_previewer)

	_dock = EventInspectorDockScript.new()
	_dock.call("configure_flag_browser", _editor_cache)
	_dock.open_script_requested.connect(_on_open_script_requested)
	_dock.select_node_requested.connect(_on_select_node_requested)
	_dock.open_scene_requested.connect(_on_open_scene_requested)
	_dock.cache_refresh_requested.connect(_on_dock_cache_refresh_requested)
	_dock.add_palette_item_requested.connect(_on_add_palette_item_requested)
	_dock.sync_database_requested.connect(_on_sync_database_requested)
	_dock.new_map_requested.connect(_on_new_map_requested)
	_dock.navigate_flag_reference_requested.connect(_on_navigate_flag_reference_requested)
	_dock.flag_registry_modified.connect(_on_flag_registry_modified)
	add_control_to_bottom_panel(_dock, "Shinbun Events")

	_inspector_plugin = ShinbunInspectorPluginScript.new()
	_inspector_plugin.call("configure", _editor_cache, _audio_previewer)
	_inspector_plugin.connect("open_scene_requested", _on_open_scene_requested)
	_inspector_plugin.connect("sync_database_requested", _on_sync_database_requested)
	add_inspector_plugin(_inspector_plugin)

	_debug_bridge = EditorDebugBridgeScript.new()
	_debug_bridge.inspect_event_requested.connect(_on_debug_inspect_event_requested)
	add_debugger_plugin(_debug_bridge)

	var ed := get_editor_interface()
	if ed != null:
		_selection = ed.get_selection()
		if _selection != null and not _selection.selection_changed.is_connected(_on_editor_selection_changed):
			_selection.selection_changed.connect(_on_editor_selection_changed)
		_inspector = ed.get_inspector()
		if _inspector != null and not _inspector.property_edited.is_connected(_on_inspector_property_edited):
			_inspector.property_edited.connect(_on_inspector_property_edited)
		_resource_fs = ed.get_resource_filesystem()
		if _resource_fs != null and not _resource_fs.resources_reimported.is_connected(_on_resources_reimported):
			_resource_fs.resources_reimported.connect(_on_resources_reimported)
	if not scene_changed.is_connected(_on_scene_changed):
		scene_changed.connect(_on_scene_changed)
	_schedule_sync()


func _exit_tree() -> void:
	_cancel_zone_drag()
	_stop_audio_preview()
	_edited_encounter_zone = null
	_edited_warp_door = null
	_canvas_overlay_visible = false
	_hover_handle = ViewportOverlayHelperScript.HandleId.NONE
	if scene_changed.is_connected(_on_scene_changed):
		scene_changed.disconnect(_on_scene_changed)
	if _resource_fs != null and _resource_fs.resources_reimported.is_connected(_on_resources_reimported):
		_resource_fs.resources_reimported.disconnect(_on_resources_reimported)
	_resource_fs = null
	if _inspector != null and _inspector.property_edited.is_connected(_on_inspector_property_edited):
		_inspector.property_edited.disconnect(_on_inspector_property_edited)
	_inspector = null
	if _selection != null and _selection.selection_changed.is_connected(_on_editor_selection_changed):
		_selection.selection_changed.disconnect(_on_editor_selection_changed)
	_selection = null
	if _inspector_plugin != null:
		if _inspector_plugin.is_connected("open_scene_requested", _on_open_scene_requested):
			_inspector_plugin.disconnect("open_scene_requested", _on_open_scene_requested)
		if _inspector_plugin.is_connected("sync_database_requested", _on_sync_database_requested):
			_inspector_plugin.disconnect("sync_database_requested", _on_sync_database_requested)
		remove_inspector_plugin(_inspector_plugin)
		_inspector_plugin = null
	if _new_map_dialog != null:
		if is_instance_valid(_new_map_dialog):
			if _new_map_dialog.is_connected("map_created", _on_new_map_created):
				_new_map_dialog.disconnect("map_created", _on_new_map_created)
			if _new_map_dialog.get_parent() == self:
				remove_child(_new_map_dialog)
			_new_map_dialog.queue_free()
		_new_map_dialog = null
	if _audio_previewer != null:
		if is_instance_valid(_audio_previewer):
			_audio_previewer.call("stop")
			if _audio_previewer.get_parent() == self:
				remove_child(_audio_previewer)
			_audio_previewer.queue_free()
		_audio_previewer = null
	ShinbunEditorCacheScript.clear_shared()
	_editor_cache = null
	if _debug_bridge != null:
		remove_debugger_plugin(_debug_bridge)
		_debug_bridge = null
	if _dock != null:
		if _dock.open_scene_requested.is_connected(_on_open_scene_requested):
			_dock.open_scene_requested.disconnect(_on_open_scene_requested)
		if _dock.cache_refresh_requested.is_connected(_on_dock_cache_refresh_requested):
			_dock.cache_refresh_requested.disconnect(_on_dock_cache_refresh_requested)
		if _dock.add_palette_item_requested.is_connected(_on_add_palette_item_requested):
			_dock.add_palette_item_requested.disconnect(_on_add_palette_item_requested)
		if _dock.sync_database_requested.is_connected(_on_sync_database_requested):
			_dock.sync_database_requested.disconnect(_on_sync_database_requested)
		if _dock.new_map_requested.is_connected(_on_new_map_requested):
			_dock.new_map_requested.disconnect(_on_new_map_requested)
		if _dock.navigate_flag_reference_requested.is_connected(_on_navigate_flag_reference_requested):
			_dock.navigate_flag_reference_requested.disconnect(_on_navigate_flag_reference_requested)
		if _dock.flag_registry_modified.is_connected(_on_flag_registry_modified):
			_dock.flag_registry_modified.disconnect(_on_flag_registry_modified)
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


func _stop_audio_preview() -> void:
	if _audio_previewer != null and is_instance_valid(_audio_previewer):
		_audio_previewer.call("stop")


func _redraw_open_scene_events() -> void:
	if not Engine.is_editor_hint():
		return
	var ed := get_editor_interface()
	if ed == null:
		return
	var scene_root := ed.get_edited_scene_root()
	if scene_root == null:
		return
	var stack: Array[Node] = [scene_root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is CanvasItem and cur.has_method("resolve_editor_sprite_preview"):
			(cur as CanvasItem).queue_redraw()
		for ch in cur.get_children():
			stack.append(ch)


func _on_dock_cache_refresh_requested() -> void:
	if _editor_cache != null:
		_editor_cache.invalidate()
	_redraw_open_scene_events()


func _compute_viewport_center_in_map(map_root: Node) -> Vector2:
	var fallback := Vector2(96.0, 72.0)
	if not (map_root is Node2D):
		return fallback
	var ed := get_editor_interface()
	if ed == null:
		return fallback
	var vp := ed.get_editor_viewport_2d()
	if vp == null:
		return fallback
	var vrect := vp.get_visible_rect()
	var center_screen := vrect.size * 0.5
	var xform := vp.get_final_transform() * (map_root as Node2D).get_global_transform()
	var world_pt := xform.affine_inverse() * center_screen
	return CreatorStudioHelperScript.snap_to_map_grid(world_pt, map_root)


func _on_add_palette_item_requested(item_id: String) -> void:
	if not Engine.is_editor_hint():
		return
	var ed := get_editor_interface()
	if ed == null:
		return
	var scene_root := ed.get_edited_scene_root()
	var map_root := _find_map_root(scene_root)
	if map_root == null:
		if _dock != null:
			_dock.call("set_status_message", "Open a Map_* scene before adding nodes.", true)
		return
	var spawn_pos := _compute_viewport_center_in_map(map_root)
	var plan := CreatorStudioHelperScript.build_palette_node(item_id, map_root, spawn_pos)
	if not bool(plan.get("ok", false)):
		if _dock != null:
			_dock.call("set_status_message", String(plan.get("error", "Failed to create node.")), true)
		return
	var added := CreatorStudioHelperScript.commit_add_node_with_undo_redo(
		plan,
		map_root,
		get_undo_redo(),
		scene_root
	)
	if added == null:
		return
	_on_select_node_requested(added)
	if _dock != null:
		_dock.call("set_status_message", "Added %s." % String(added.name), false)
		if int(plan.get("event_index", -1)) >= 0:
			_dock.call("inspect_context", map_root, int(plan["event_index"]), false)
	_schedule_sync()


func _on_sync_database_requested() -> void:
	if not Engine.is_editor_hint():
		return
	var res := CreatorStudioHelperScript.sync_database_resources({"save": true})
	if not bool(res.get("ok", false)):
		if _dock != null:
			_dock.call("set_status_message", String(res.get("error", "Sync DB failed.")), true)
		return
	if _editor_cache != null:
		_editor_cache.invalidate()
	if _resource_fs != null:
		_resource_fs.scan()
	var added_res_n := (res.get("added_resources", []) as Array).size()
	var assigned_n := (res.get("assigned_ids", []) as Array).size()
	var added_maps_n := (res.get("added_maps", []) as Array).size()
	var msg := "DB already in sync."
	if bool(res.get("changed", false)):
		msg = "Synced DB: +%d resources (%d IDs assigned), +%d maps." % [added_res_n, assigned_n, added_maps_n]
	if _dock != null:
		_dock.call("set_status_message", msg, false)
		_dock.call("refresh_flag_browser", false)


func _on_new_map_requested() -> void:
	if not Engine.is_editor_hint():
		return
	if _new_map_dialog == null or not is_instance_valid(_new_map_dialog):
		_new_map_dialog = NewMapDialogScript.new()
		_new_map_dialog.connect("map_created", _on_new_map_created)
		add_child(_new_map_dialog)
	_new_map_dialog.call("prepare_for_open")
	_new_map_dialog.popup_centered(Vector2i(400, 270))


func _on_new_map_created(result: Dictionary) -> void:
	if _editor_cache != null:
		_editor_cache.invalidate()
	if _resource_fs != null:
		_resource_fs.scan()
	var scene_path := String(result.get("scene_path", ""))
	if _dock != null:
		_dock.call("set_status_message", "Created %s." % scene_path.get_file(), false)
	if not scene_path.is_empty():
		_on_open_scene_requested(scene_path)


func _on_navigate_flag_reference_requested(
	scene_path: String,
	event_index: int,
	event_id: int,
	page_index: int
) -> void:
	if not Engine.is_editor_hint():
		return
	if _dock != null:
		_dock.call("show_events_tab")
	var ed := get_editor_interface()
	if ed == null:
		return
	_pending_inspect = {
		"scene_path": scene_path,
		"script_path": "",
		"event_index": event_index,
		"event_id": event_id,
		"page_index": page_index,
		"func_name": "",
		"retries": 0,
	}
	_suppress_sync_until_ms = Time.get_ticks_msec() + 800
	if not scene_path.is_empty() and ResourceLoader.exists(scene_path):
		var cur_root := ed.get_edited_scene_root()
		if cur_root == null or cur_root.scene_file_path != scene_path:
			ed.set_main_screen_editor("2D")
			ed.open_scene_from_path(scene_path)
	call_deferred("_process_pending_inspect")


func _on_flag_registry_modified() -> void:
	if _editor_cache != null:
		_editor_cache.invalidate()
	if _resource_fs != null:
		_resource_fs.scan()
	_schedule_sync()


func _on_resources_reimported(_resources: PackedStringArray) -> void:
	if _editor_cache != null:
		_editor_cache.invalidate()
	_redraw_open_scene_events()


func _on_scene_changed(_root: Node) -> void:
	_stop_audio_preview()
	_redraw_open_scene_events()
	if not _pending_inspect.is_empty():
		call_deferred("_process_pending_inspect")
		return
	_schedule_sync()


func _on_editor_selection_changed() -> void:
	_stop_audio_preview()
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


func _on_open_scene_requested(scene_path: String) -> void:
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return
	var ed := get_editor_interface()
	if ed == null:
		return
	ed.set_main_screen_editor("2D")
	ed.open_scene_from_path(scene_path)


func _on_inspector_property_edited(_property: String) -> void:
	if not Engine.is_editor_hint():
		return
	if _edited_encounter_zone != null or _edited_warp_door != null:
		update_overlays()


func _handles(object: Object) -> bool:
	if not Engine.is_editor_hint():
		return false
	return object is EncounterZone2DScript or object is WarpDoorScript


func _edit(object: Object) -> void:
	if not Engine.is_editor_hint():
		return
	var next_zone: Node2D = object as Node2D if object is EncounterZone2DScript else null
	var next_warp: Node2D = object as Node2D if object is WarpDoorScript else null
	if next_zone != _edited_encounter_zone:
		_cancel_zone_drag()
		_hover_handle = ViewportOverlayHelperScript.HandleId.NONE
	_edited_encounter_zone = next_zone
	_edited_warp_door = next_warp
	update_overlays()


func _make_visible(visible: bool) -> void:
	if not Engine.is_editor_hint():
		return
	_canvas_overlay_visible = visible
	if not visible:
		_cancel_zone_drag()
		_hover_handle = ViewportOverlayHelperScript.HandleId.NONE
	update_overlays()


func _cancel_zone_drag() -> void:
	if _drag_handle != ViewportOverlayHelperScript.HandleId.NONE:
		if _edited_encounter_zone != null and is_instance_valid(_edited_encounter_zone):
			_edited_encounter_zone.position = _drag_start_pos
			_edited_encounter_zone.set("zone_tiles", _drag_start_tiles)
			_edited_encounter_zone.queue_redraw()
		_drag_handle = ViewportOverlayHelperScript.HandleId.NONE


func _forward_canvas_draw_over_viewport(overlay: Control) -> void:
	if not Engine.is_editor_hint() or not _canvas_overlay_visible or overlay == null:
		return
	var font := ThemeDB.fallback_font
	if _edited_encounter_zone != null and is_instance_valid(_edited_encounter_zone) and _edited_encounter_zone.is_inside_tree():
		_draw_encounter_zone_overlay(overlay, _edited_encounter_zone, font)
	if _edited_warp_door != null and is_instance_valid(_edited_warp_door) and _edited_warp_door.is_inside_tree():
		_draw_warp_door_overlay(overlay, _edited_warp_door, font)


func _draw_encounter_zone_overlay(overlay: Control, zone: Node2D, font: Font) -> void:
	var ts := maxi(1, int(zone.get("tile_size")))
	var ztiles := zone.get("zone_tiles") as Vector2i
	var px_size := Vector2(float(maxi(1, ztiles.x) * ts), float(maxi(1, ztiles.y) * ts))
	var xform := zone.get_viewport_transform() * zone.get_global_transform()
	var p0 := xform * Vector2.ZERO
	var p1 := xform * Vector2(px_size.x, 0.0)
	var p2 := xform * px_size
	var p3 := xform * Vector2(0.0, px_size.y)
	var outline_col := Color(1.0, 0.72, 0.28, 0.95)
	overlay.draw_polyline(PackedVector2Array([p0, p1, p2, p3, p0]), outline_col, 2.0)

	var handles := ViewportOverlayHelperScript.get_zone_handle_local_positions(ztiles, ts)
	for hid in ViewportOverlayHelperScript.ALL_HANDLES:
		var pt := xform * (handles[hid] as Vector2)
		var is_active := (hid == _drag_handle or hid == _hover_handle)
		var half := 5.5 if is_active else 4.0
		var hrect := Rect2(pt - Vector2(half, half), Vector2(half * 2.0, half * 2.0))
		var fill_col := Color(1.0, 0.92, 0.45, 1.0) if is_active else Color(1.0, 1.0, 1.0, 0.95)
		overlay.draw_rect(hrect, fill_col, true)
		overlay.draw_rect(hrect, Color(0.10, 0.12, 0.16, 0.95), false, 1.5)

	if _drag_handle != ViewportOverlayHelperScript.HandleId.NONE and font != null:
		var origin_t := Vector2i(int(round(zone.position.x / float(ts))), int(round(zone.position.y / float(ts))))
		var pill_text := "%dx%d tiles @ (%d, %d)" % [ztiles.x, ztiles.y, origin_t.x, origin_t.y]
		var fsize := 12
		var tsize := font.get_string_size(pill_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize)
		var pill_pos := p0 + Vector2(0.0, -tsize.y - 10.0)
		if pill_pos.y < 6.0:
			pill_pos.y = p3.y + 8.0
		var pill_rect := Rect2(pill_pos, tsize + Vector2(12.0, 6.0))
		overlay.draw_rect(pill_rect, Color(0.08, 0.10, 0.15, 0.92), true)
		overlay.draw_rect(pill_rect, outline_col, false, 1.0)
		overlay.draw_string(font, pill_pos + Vector2(6.0, tsize.y + 1.0), pill_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize, Color(1.0, 0.96, 0.85, 1.0))


func _draw_warp_door_overlay(overlay: Control, warp: Node2D, font: Font) -> void:
	if font == null:
		return
	var target := ViewportOverlayHelperScript.resolve_warp_target(warp)
	var callout := String(target.get("callout_text", ""))
	if callout.is_empty():
		return
	var xform := warp.get_viewport_transform() * warp.get_global_transform()
	var top_mid := xform * Vector2(12.0, 0.0)
	var bot_mid := xform * Vector2(12.0, 24.0)
	var fsize := 12
	var tsize := font.get_string_size(callout, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize)
	var pad := Vector2(8.0, 4.0)
	var box_size := tsize + pad * 2.0
	var box_pos := Vector2(top_mid.x - box_size.x * 0.5, top_mid.y - box_size.y - 10.0)
	var anchor_from := top_mid
	var anchor_to := Vector2(top_mid.x, box_pos.y + box_size.y)
	if box_pos.y < 6.0:
		box_pos.y = bot_mid.y + 10.0
		anchor_from = bot_mid
		anchor_to = Vector2(bot_mid.x, box_pos.y)
	var border_col := Color(0.32, 0.72, 1.0, 0.95)
	var bg_col := Color(0.06, 0.11, 0.18, 0.92)
	overlay.draw_line(anchor_from, anchor_to, border_col, 1.5)
	var box_rect := Rect2(box_pos, box_size)
	overlay.draw_rect(box_rect, bg_col, true)
	overlay.draw_rect(box_rect, border_col, false, 1.5)
	overlay.draw_string(font, box_pos + Vector2(pad.x, pad.y + tsize.y - 2.0), callout, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize, Color(0.92, 0.97, 1.0, 1.0))


func _forward_canvas_gui_input(event: InputEvent) -> bool:
	if not Engine.is_editor_hint() or not _canvas_overlay_visible:
		return false
	if _edited_encounter_zone == null or not is_instance_valid(_edited_encounter_zone) or not _edited_encounter_zone.is_inside_tree():
		return false

	var zone := _edited_encounter_zone
	var ts := maxi(1, int(zone.get("tile_size")))
	var ztiles := zone.get("zone_tiles") as Vector2i
	var vp_xform := zone.get_viewport_transform()
	var zone_xform := vp_xform * zone.get_global_transform()
	var parent_node := zone.get_parent()
	var parent_global := (parent_node as CanvasItem).get_global_transform() if parent_node is CanvasItem else Transform2D.IDENTITY
	var parent_xform := vp_xform * parent_global

	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and ke.keycode == KEY_ESCAPE and _drag_handle != ViewportOverlayHelperScript.HandleId.NONE:
			_cancel_zone_drag()
			update_overlays()
			return true
		return false

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed and _drag_handle != ViewportOverlayHelperScript.HandleId.NONE:
			_cancel_zone_drag()
			update_overlays()
			return true
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var hit := ViewportOverlayHelperScript.hit_test_zone_handles(ztiles, ts, zone_xform, mb.position)
				if hit != ViewportOverlayHelperScript.HandleId.NONE:
					_drag_handle = hit
					_hover_handle = hit
					_drag_start_pos = zone.position
					_drag_start_tiles = ztiles
					update_overlays()
					return true
			elif _drag_handle != ViewportOverlayHelperScript.HandleId.NONE:
				var final_pos := zone.position
				var final_tiles := zone.get("zone_tiles") as Vector2i
				var start_pos := _drag_start_pos
				var start_tiles := _drag_start_tiles
				_drag_handle = ViewportOverlayHelperScript.HandleId.NONE
				if final_pos != start_pos or final_tiles != start_tiles:
					var ur := get_undo_redo()
					if ur != null:
						ur.create_action("Resize EncounterZone2D")
						ur.add_do_property(zone, "position", final_pos)
						ur.add_do_property(zone, "zone_tiles", final_tiles)
						ur.add_undo_property(zone, "position", start_pos)
						ur.add_undo_property(zone, "zone_tiles", start_tiles)
						ur.commit_action()
				update_overlays()
				return true
		return false

	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _drag_handle != ViewportOverlayHelperScript.HandleId.NONE:
			var cursor_in_parent := parent_xform.affine_inverse() * mm.position
			var resized := ViewportOverlayHelperScript.compute_resized_zone(
				_drag_start_pos,
				_drag_start_tiles,
				ts,
				_drag_handle,
				cursor_in_parent
			)
			zone.position = resized["position"] as Vector2
			zone.set("zone_tiles", resized["zone_tiles"] as Vector2i)
			zone.queue_redraw()
			update_overlays()
			return true
		var new_hover := ViewportOverlayHelperScript.hit_test_zone_handles(ztiles, ts, zone_xform, mm.position)
		if new_hover != _hover_handle:
			_hover_handle = new_hover
			update_overlays()
		return false

	return false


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
	var event_id := int(req.get("event_id", -1))
	var page_index := int(req.get("page_index", 0))
	var func_name := String(req.get("func_name", ""))

	var map_root := _find_map_root(scene_root)
	if map_root != null:
		var ev_node := _find_event_node_by_index(map_root, event_index, event_id)
		var resolved_ev_idx := event_index
		if ev_node != null:
			if resolved_ev_idx < 0 and ev_node.get("event_index") != null:
				resolved_ev_idx = int(ev_node.get("event_index"))
			_on_select_node_requested(ev_node)
		if _dock != null:
			_dock.call("clear_filter")
			_dock.call("inspect_context", map_root, resolved_ev_idx, false)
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


func _find_event_node_by_index(root: Node, event_index: int, event_id: int = -1) -> Node:
	if root == null or (event_index < 0 and event_id < 0):
		return null
	var prefix := ("Ev_%03d_" % event_index) if event_index >= 0 else ""
	var id_fallback: Node = null
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if event_index >= 0:
			if cur.has_method("to_event_def") and cur.get("event_index") != null and int(cur.get("event_index")) == event_index:
				return cur
			if cur.has_meta("event_index") and int(cur.get_meta("event_index")) == event_index:
				return cur
			if String(cur.name).begins_with(prefix):
				return cur
		if id_fallback == null and event_id >= 0:
			if cur.has_method("to_event_def") and cur.get("event_id") != null and int(cur.get("event_id")) == event_id:
				id_fallback = cur
			elif cur.has_meta("event_id") and int(cur.get_meta("event_id")) == event_id:
				id_fallback = cur
		for ch in cur.get_children():
			stack.append(ch)
	return id_fallback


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
