@tool
class_name ShinbunFlagBrowserPanel
extends Control
## Project-wide Flag Browser tab for the Shinbun Events bottom dock.
## Lets creators search/filter flags grouped by scope, rename keys, edit descriptions,
## add/remove custom flags (without PS1 integer IDs), and click map/event references.

signal navigate_to_reference_requested(scene_path: String, event_index: int, event_id: int, page_index: int)
signal flag_registry_modified()

const _CreatorHelper := preload("res://addons/shinbun_runtime/editor/CreatorStudioHelper.gd")
const _EditorCacheScript := preload("res://addons/shinbun_runtime/editor/ShinbunEditorCache.gd")
const _FlagRegistryScript := preload("res://addons/shinbun_runtime/resources/FlagRegistryResource.gd")

const SCOPE_ORDER: Array[String] = ["global", "map_local", "event_local", "treasure", "custom"]

var _cache: RefCounted = null
var _flag_registry_path: String = "res://resources/flag_registry.tres"
var _db_path: String = "res://resources/system_database.tres"
var _maps_dir: String = "res://scenes/maps"
var _scripts_dir: String = "res://scripts/maps"

var _flag_registry: Resource = null
var _live_scan: Dictionary = {"by_key": {}, "by_switch_id": {}, "by_treasure_id": {}}
var _maps_by_id: Dictionary = {}
var _selected_flag_key: String = ""
var _selected_flag_def: Resource = null
var _selected_refs: Array[Dictionary] = []

var _search_edit: LineEdit
var _scope_option: OptionButton
var _flag_tree: Tree
var _detail_title: Label
var _key_edit: LineEdit
var _rename_btn: Button
var _desc_edit: TextEdit
var _save_desc_btn: Button
var _delete_btn: Button
var _status_label: Label
var _refs_list: ItemList
var _open_ref_btn: Button
var _new_flag_dialog: ConfirmationDialog
var _new_key_edit: LineEdit
var _new_desc_edit: LineEdit
var _new_dialog_err: Label


func _init() -> void:
	name = "FlagBrowserPanel"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_ui()


func _build_ui() -> void:
	var split := HSplitContainer.new()
	split.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(split)

	# Left pane: filter bar + action buttons + grouped scope tree
	var left_vb := VBoxContainer.new()
	left_vb.custom_minimum_size = Vector2(280.0, 0.0)
	left_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(left_vb)

	var tool_hb := HBoxContainer.new()
	left_vb.add_child(tool_hb)

	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "Search flags (key, ID, desc)..."
	_search_edit.clear_button_enabled = true
	_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_edit.text_changed.connect(func(_t: String): _rebuild_tree())
	tool_hb.add_child(_search_edit)

	_scope_option = OptionButton.new()
	_scope_option.add_item("All", 0)
	for i in range(SCOPE_ORDER.size()):
		_scope_option.add_item(SCOPE_ORDER[i], i + 1)
	_scope_option.item_selected.connect(func(_idx: int): _rebuild_tree())
	tool_hb.add_child(_scope_option)

	var action_hb := HBoxContainer.new()
	left_vb.add_child(action_hb)

	var new_btn := Button.new()
	new_btn.text = "+ New Flag"
	new_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	new_btn.pressed.connect(_open_new_flag_dialog)
	action_hb.add_child(new_btn)

	var rescan_btn := Button.new()
	rescan_btn.text = "↻ Rescan"
	rescan_btn.tooltip_text = "Reload flag_registry.tres and rescan map scenes/scripts for references"
	rescan_btn.pressed.connect(func(): refresh(true))
	action_hb.add_child(rescan_btn)

	_flag_tree = Tree.new()
	_flag_tree.columns = 3
	_flag_tree.hide_root = true
	_flag_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_flag_tree.set_column_title(0, "Flag Key")
	_flag_tree.set_column_title(1, "ID")
	_flag_tree.set_column_title(2, "Refs")
	_flag_tree.set_column_titles_visible(true)
	_flag_tree.set_column_expand(0, true)
	_flag_tree.set_column_expand(1, false)
	_flag_tree.set_column_custom_minimum_width(1, 56)
	_flag_tree.set_column_expand(2, false)
	_flag_tree.set_column_custom_minimum_width(2, 42)
	_flag_tree.item_selected.connect(_on_tree_item_selected)
	left_vb.add_child(_flag_tree)

	# Right pane: editable flag details + references list
	var right_vb := VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(right_vb)

	var hdr_hb := HBoxContainer.new()
	right_vb.add_child(hdr_hb)

	_detail_title = Label.new()
	_detail_title.text = "Select a flag to inspect or edit"
	_detail_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_title.clip_text = true
	hdr_hb.add_child(_detail_title)

	_delete_btn = Button.new()
	_delete_btn.text = "Delete Custom"
	_delete_btn.disabled = true
	_delete_btn.tooltip_text = "Delete custom flag (only available for flags without PS1 integer IDs)"
	_delete_btn.pressed.connect(_on_delete_custom_pressed)
	hdr_hb.add_child(_delete_btn)

	var key_hb := HBoxContainer.new()
	right_vb.add_child(key_hb)

	var key_lbl := Label.new()
	key_lbl.text = "Key:"
	key_lbl.custom_minimum_size = Vector2(44.0, 0.0)
	key_hb.add_child(key_lbl)

	_key_edit = LineEdit.new()
	_key_edit.placeholder_text = "quest.my_flag"
	_key_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_key_edit.editable = false
	_key_edit.text_submitted.connect(func(_t: String): _on_rename_pressed())
	key_hb.add_child(_key_edit)

	_rename_btn = Button.new()
	_rename_btn.text = "Rename"
	_rename_btn.disabled = true
	_rename_btn.pressed.connect(_on_rename_pressed)
	key_hb.add_child(_rename_btn)

	var desc_lbl := Label.new()
	desc_lbl.text = "Description:"
	right_vb.add_child(desc_lbl)

	var desc_hb := HBoxContainer.new()
	right_vb.add_child(desc_hb)

	_desc_edit = TextEdit.new()
	_desc_edit.custom_minimum_size = Vector2(0.0, 56.0)
	_desc_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_desc_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_desc_edit.editable = false
	desc_hb.add_child(_desc_edit)

	_save_desc_btn = Button.new()
	_save_desc_btn.text = "Save"
	_save_desc_btn.disabled = true
	_save_desc_btn.pressed.connect(_on_save_desc_pressed)
	desc_hb.add_child(_save_desc_btn)

	_status_label = Label.new()
	_status_label.text = ""
	_status_label.clip_text = true
	right_vb.add_child(_status_label)

	var refs_hdr := HBoxContainer.new()
	right_vb.add_child(refs_hdr)

	var refs_lbl := Label.new()
	refs_lbl.text = "Map & Event References (double-click to jump):"
	refs_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	refs_hdr.add_child(refs_lbl)

	_open_ref_btn = Button.new()
	_open_ref_btn.text = "Open Reference"
	_open_ref_btn.disabled = true
	_open_ref_btn.pressed.connect(_on_open_ref_pressed)
	refs_hdr.add_child(_open_ref_btn)

	_refs_list = ItemList.new()
	_refs_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_refs_list.item_selected.connect(func(idx: int): _open_ref_btn.disabled = (idx < 0 or idx >= _selected_refs.size()))
	_refs_list.item_activated.connect(func(idx: int): _emit_reference(idx))
	right_vb.add_child(_refs_list)

	# New Custom Flag dialog
	_new_flag_dialog = ConfirmationDialog.new()
	_new_flag_dialog.title = "New Custom Flag"
	_new_flag_dialog.ok_button_text = "Create Flag"
	_new_flag_dialog.confirmed.connect(_on_new_flag_confirmed)
	add_child(_new_flag_dialog)

	var dlg_vb := VBoxContainer.new()
	dlg_vb.custom_minimum_size = Vector2(360.0, 0.0)
	_new_flag_dialog.add_child(dlg_vb)

	var nk_lbl := Label.new()
	nk_lbl.text = "Flag Key (e.g. quest.bridge_repaired):"
	dlg_vb.add_child(nk_lbl)

	_new_key_edit = LineEdit.new()
	_new_key_edit.placeholder_text = "quest.my_new_flag"
	dlg_vb.add_child(_new_key_edit)

	var nd_lbl := Label.new()
	nd_lbl.text = "Description (optional):"
	dlg_vb.add_child(nd_lbl)

	_new_desc_edit = LineEdit.new()
	_new_desc_edit.placeholder_text = "What this flag controls..."
	dlg_vb.add_child(_new_desc_edit)

	_new_dialog_err = Label.new()
	_new_dialog_err.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1.0))
	_new_dialog_err.visible = false
	dlg_vb.add_child(_new_dialog_err)


func configure(cache: RefCounted, paths: Dictionary = {}) -> void:
	_cache = cache
	if paths.has("flag_registry_path"):
		_flag_registry_path = String(paths["flag_registry_path"])
	if paths.has("db_path"):
		_db_path = String(paths["db_path"])
	if paths.has("maps_dir"):
		_maps_dir = String(paths["maps_dir"])
	if paths.has("scripts_dir"):
		_scripts_dir = String(paths["scripts_dir"])


func _set_status(msg: String, is_error: bool = false) -> void:
	if _status_label == null:
		return
	_status_label.text = msg
	if is_error:
		_status_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1.0))
	else:
		_status_label.add_theme_color_override("font_color", Color(0.62, 0.90, 0.62, 1.0))


func _load_registry_and_maps(force_rescan: bool) -> void:
	_maps_by_id.clear()
	if _cache != null:
		for md in _cache.get_maps(force_rescan):
			_maps_by_id[int(md["map_id"])] = md
	elif ResourceLoader.exists(_db_path):
		var db := ResourceLoader.load(_db_path, "", ResourceLoader.CACHE_MODE_IGNORE if force_rescan else ResourceLoader.CACHE_MODE_REUSE)
		if db != null:
			var raw_maps: Variant = db.get("map_directory")
			if typeof(raw_maps) == TYPE_ARRAY:
				for raw_m in raw_maps as Array:
					if typeof(raw_m) == TYPE_DICTIONARY and (raw_m as Dictionary).has("map_id"):
						var md2 := raw_m as Dictionary
						_maps_by_id[int(md2["map_id"])] = md2

	if ResourceLoader.exists(_flag_registry_path):
		var mode := ResourceLoader.CACHE_MODE_IGNORE if force_rescan else ResourceLoader.CACHE_MODE_REUSE
		_flag_registry = ResourceLoader.load(_flag_registry_path, "", mode)
		if _flag_registry != null and _flag_registry.has_method("invalidate_cache"):
			_flag_registry.call("invalidate_cache")
	else:
		_flag_registry = null

	if force_rescan:
		_live_scan = _CreatorHelper.scan_live_flag_references({
			"maps_dir": _maps_dir,
			"scripts_dir": _scripts_dir,
			"db_path": _db_path,
		})


func refresh(force_rescan: bool = true) -> void:
	_load_registry_and_maps(force_rescan)
	_rebuild_tree()


func _active_scope_filter() -> String:
	if _scope_option == null or _scope_option.selected <= 0:
		return ""
	var idx := _scope_option.selected - 1
	if idx >= 0 and idx < SCOPE_ORDER.size():
		return SCOPE_ORDER[idx]
	return ""


func _entry_from_def(def: Resource) -> Dictionary:
	var raw_refs: Variant = def.get("references")
	return {
		"id": int(def.get("id")),
		"flag_namespace": String(def.get("flag_namespace")),
		"key": String(def.get("key")),
		"scope": String(def.get("scope")),
		"owner_map_id": int(def.get("owner_map_id")),
		"owner_event_id": int(def.get("owner_event_id")),
		"description": String(def.get("description")),
		"references": (raw_refs as Array) if typeof(raw_refs) == TYPE_ARRAY else [],
		"def": def,
	}


func _rebuild_tree() -> void:
	if _flag_tree == null:
		return
	_flag_tree.clear()
	var root := _flag_tree.create_item()
	if _flag_registry == null:
		var empty_item := _flag_tree.create_item(root)
		empty_item.set_text(0, "No flag_registry.tres found (click + New Flag to create)")
		_clear_detail()
		return

	var query := _search_edit.text.strip_edges().to_lower() if _search_edit != null else ""
	var scope_filter := _active_scope_filter()
	var grouped: Dictionary = {}
	for sc in SCOPE_ORDER:
		grouped[sc] = []

	var raw_flags: Variant = _flag_registry.get("flags")
	if typeof(raw_flags) == TYPE_ARRAY:
		for raw_def in raw_flags as Array:
			if not (raw_def is Resource):
				continue
			var entry := _entry_from_def(raw_def as Resource)
			var sc := String(entry["scope"])
			if not grouped.has(sc):
				sc = "custom"
			if not scope_filter.is_empty() and sc != scope_filter:
				continue
			if not query.is_empty():
				var hay := "%s %d %s %s %s" % [
					String(entry["key"]),
					int(entry["id"]),
					sc,
					String(entry["flag_namespace"]),
					String(entry["description"]),
				]
				if not hay.to_lower().contains(query):
					continue
			(grouped[sc] as Array).append(entry)

	var item_to_select: TreeItem = null
	for sc in SCOPE_ORDER:
		var entries: Array = grouped[sc]
		if entries.is_empty():
			continue
		var grp_item := _flag_tree.create_item(root)
		grp_item.set_text(0, "%s (%d)" % [sc, entries.size()])
		grp_item.set_selectable(0, false)
		grp_item.set_selectable(1, false)
		grp_item.set_selectable(2, false)
		grp_item.set_custom_color(0, Color(0.85, 0.88, 0.96, 1.0))

		for entry_v in entries:
			var entry: Dictionary = entry_v as Dictionary
			var fid := int(entry["id"])
			var fkey := String(entry["key"])
			var refs := _CreatorHelper.get_combined_references_for_flag(entry, _live_scan, _maps_by_id)
			var row := _flag_tree.create_item(grp_item)
			row.set_text(0, fkey if not fkey.is_empty() else "(unnamed)")
			row.set_text(1, ("#%d" % fid) if fid >= 0 else "custom")
			row.set_text(2, str(refs.size()))
			row.set_metadata(0, entry)
			if not _selected_flag_key.is_empty() and fkey == _selected_flag_key:
				item_to_select = row

	if item_to_select != null:
		item_to_select.select(0)
		_flag_tree.scroll_to_item(item_to_select)
		_show_entry_detail(item_to_select.get_metadata(0) as Dictionary)
	else:
		_clear_detail()


func _clear_detail() -> void:
	_selected_flag_def = null
	_selected_refs.clear()
	if _detail_title != null:
		_detail_title.text = "Select a flag to inspect or edit"
	if _key_edit != null:
		_key_edit.text = ""
		_key_edit.editable = false
	if _rename_btn != null:
		_rename_btn.disabled = true
	if _desc_edit != null:
		_desc_edit.text = ""
		_desc_edit.editable = false
	if _save_desc_btn != null:
		_save_desc_btn.disabled = true
	if _delete_btn != null:
		_delete_btn.disabled = true
	if _refs_list != null:
		_refs_list.clear()
	if _open_ref_btn != null:
		_open_ref_btn.disabled = true


func _show_entry_detail(entry: Dictionary) -> void:
	_selected_flag_def = entry.get("def", null) as Resource
	if _selected_flag_def == null:
		_clear_detail()
		return
	var fid := int(entry["id"])
	var fkey := String(entry["key"])
	var fns := String(entry["flag_namespace"])
	var fscope := String(entry["scope"])
	_selected_flag_key = fkey

	var id_txt := ("#%d" % fid) if fid >= 0 else "custom"
	_detail_title.text = "%s (%s, %s)" % [fkey, fns + " " + id_txt, fscope]
	_key_edit.text = fkey
	_key_edit.editable = true
	_rename_btn.disabled = false
	_desc_edit.text = String(entry["description"])
	_desc_edit.editable = true
	_save_desc_btn.disabled = false
	_delete_btn.disabled = (fid >= 0)

	_refs_list.clear()
	_selected_refs = _CreatorHelper.get_combined_references_for_flag(entry, _live_scan, _maps_by_id)
	for ref in _selected_refs:
		_refs_list.add_item(_CreatorHelper.format_flag_reference(ref, _maps_by_id))
	_open_ref_btn.disabled = true


func select_flag_by_key(key: String) -> void:
	_selected_flag_key = key
	_rebuild_tree()


func _on_tree_item_selected() -> void:
	var sel := _flag_tree.get_selected()
	if sel == null:
		_clear_detail()
		return
	var meta: Variant = sel.get_metadata(0)
	if typeof(meta) == TYPE_DICTIONARY:
		_show_entry_detail(meta as Dictionary)
	else:
		_clear_detail()


func _persist_and_notify(msg: String) -> void:
	var err := _CreatorHelper.save_flag_registry(_flag_registry, _flag_registry_path)
	if err != OK:
		_set_status("Failed to save flag_registry.tres (err %d)" % err, true)
		return
	if _cache != null:
		_cache.invalidate()
	else:
		_EditorCacheScript.invalidate_shared()
	_set_status(msg, false)
	flag_registry_modified.emit()
	refresh(false)


func _on_rename_pressed() -> void:
	if _flag_registry == null or _selected_flag_def == null:
		return
	var res: Dictionary = _flag_registry.call("rename_flag_key", _selected_flag_def, _key_edit.text)
	if not bool(res.get("ok", false)):
		_set_status(String(res.get("error", "Rename failed.")), true)
		return
	_selected_flag_key = String(res["key"])
	_persist_and_notify("Renamed flag to '%s'." % _selected_flag_key)


func _on_save_desc_pressed() -> void:
	if _flag_registry == null or _selected_flag_def == null:
		return
	_flag_registry.call("set_flag_description", _selected_flag_def, _desc_edit.text)
	_persist_and_notify("Saved description for '%s'." % _selected_flag_key)


func _on_delete_custom_pressed() -> void:
	if _flag_registry == null or _selected_flag_def == null:
		return
	if int(_selected_flag_def.get("id")) >= 0:
		_set_status("Only custom flags (without PS1 IDs) can be deleted.", true)
		return
	var old_key := _selected_flag_key
	if bool(_flag_registry.call("remove_custom_flag", old_key)):
		_selected_flag_key = ""
		_persist_and_notify("Deleted custom flag '%s'." % old_key)


func _open_new_flag_dialog() -> void:
	if _new_flag_dialog == null:
		return
	_new_key_edit.text = ""
	_new_desc_edit.text = ""
	_new_dialog_err.visible = false
	_new_flag_dialog.popup_centered(Vector2i(400, 180))
	_new_key_edit.grab_focus()


func _on_new_flag_confirmed() -> void:
	if _flag_registry == null:
		_flag_registry = _FlagRegistryScript.new()
	var res: Dictionary = _flag_registry.call("add_custom_flag", _new_key_edit.text, _new_desc_edit.text, "custom")
	if not bool(res.get("ok", false)):
		_new_dialog_err.text = String(res.get("error", "Invalid flag key."))
		_new_dialog_err.visible = true
		_new_flag_dialog.call_deferred("popup_centered", Vector2i(400, 180))
		return
	_selected_flag_key = _new_key_edit.text.strip_edges()
	_persist_and_notify("Created custom flag '%s'." % _selected_flag_key)


func _on_open_ref_pressed() -> void:
	var sel := _refs_list.get_selected_items()
	if sel.is_empty():
		return
	_emit_reference(int(sel[0]))


func _emit_reference(idx: int) -> void:
	if idx < 0 or idx >= _selected_refs.size():
		return
	var ref := _selected_refs[idx]
	var scene_path := String(ref.get("scene_path", ""))
	if scene_path.is_empty():
		var mid := int(ref.get("map_id", -1))
		if _maps_by_id.has(mid):
			scene_path = String((_maps_by_id[mid] as Dictionary).get("scene_path", ""))
	if scene_path.is_empty():
		_set_status("Scene path not found for selected reference.", true)
		return
	navigate_to_reference_requested.emit(
		scene_path,
		int(ref.get("event_index", -1)),
		int(ref.get("event_id", -1)),
		int(ref.get("page_index", 0))
	)
