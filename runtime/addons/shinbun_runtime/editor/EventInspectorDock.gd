@tool
class_name ShinbunEventInspectorDock
extends Control
## Bottom-panel Godot Editor dock for visually browsing PS1 RPG Maker map events,
## conditions, sprite previews, and decoded/GDScript command trees without manual JSON scrolling.

signal open_script_requested(script: Script, line_number: int)
signal select_node_requested(node: Node)
signal open_scene_requested(scene_path: String)
signal cache_refresh_requested()
signal add_palette_item_requested(item_id: String)
signal sync_database_requested()
signal new_map_requested()
signal navigate_flag_reference_requested(scene_path: String, event_index: int, event_id: int, page_index: int)
signal flag_registry_modified()

const _SpritePreviewHelper := preload("res://addons/shinbun_runtime/editor/SpritePreviewHelper.gd")
const _ViewportOverlayHelper := preload("res://addons/shinbun_runtime/editor/ViewportOverlayHelper.gd")
const _EditorCacheScript := preload("res://addons/shinbun_runtime/editor/ShinbunEditorCache.gd")
const _CreatorHelper := preload("res://addons/shinbun_runtime/editor/CreatorStudioHelper.gd")
const _FlagBrowserPanelScript := preload("res://addons/shinbun_runtime/editor/FlagBrowserPanel.gd")

const FACING_NAMES: Array[String] = ["Up", "Right", "Down", "Left"]
const MOVE_TYPE_NAMES: Array[String] = [
	"Still", "Random", "Left/Right", "Up/Down", "Close Up", "Away", "Step Only", "Flashing"
]
const SCREEN_EFFECT_NAMES: Array[String] = [
	"Explosion", "Multi Explosions", "Big Explosion", "Light",
	"Light Ball", "Spotlight", "Skeleton", "Bird",
	"Warp", "Lightning", "Gas", "Dragon",
]
const GAME_SYSTEM_FLAG_NAMES: Array[String] = [
	"Magic", "Level", "Head", "Body", "R Hand", "L Hand",
	"Access1", "Access2", "Skill", "Gold", "Monster",
]
const DEFAULT_BGM_TEMPO_PCT: Array[int] = [
	5, 25, 40, 50, 60, 70, 75, 80, 85, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200
]

var _map_root: Node = null
var _map_script: Script = null
var _map_id: int = 0
var _map_name: String = ""
var _intro_defs: Array = []
var _event_defs: Array = []
var _event_nodes_by_idx: Dictionary = {}
var _filtered_entries: Array[Dictionary] = []

var _selected_is_intro: bool = false
var _selected_event_idx: int = -1
var _selected_page_tab: int = 0
var _readable_mode: bool = true
var _current_func_line: int = 1
var _updating_ui: bool = false
var _last_list_map_root: Node = null
var _last_list_query: String = ""
var _cached_script_id: int = 0
var _cached_source_len: int = -1
var _cached_source_hash: int = 0
var _cached_source_lines: PackedStringArray = PackedStringArray()

var _db_loaded: bool = false
var _items_by_id: Dictionary = {}
var _heroes_by_id: Dictionary = {}
var _monsters_by_id: Dictionary = {}
var _magics_by_id: Dictionary = {}
var _classes_by_id: Dictionary = {}
var _maps_by_id: Dictionary = {}
var _map_entries_by_id: Dictionary = {}
var _field_maps_by_id: Dictionary = {}
var _jump_target_scene_path: String = ""
var _currency_term: String = "Gold"
var _flag_registry: Resource = null
var _game_ids_const_map: Dictionary = {}

var _studio_tabs: TabBar
var _add_event_btn: MenuButton
var _new_map_btn: Button
var _sync_db_btn: Button
var _studio_status_label: Label
var _events_split: HSplitContainer
var _flag_browser: Control
var _palette_id_order: Array[String] = []

var _header_label: Label
var _filter_edit: LineEdit
var _event_list: ItemList
var _detail_title_label: Label
var _page_tabs: TabBar
var _readable_toggle: CheckButton
var _open_script_btn: Button
var _jump_map_btn: Button
var _sprite_preview: TextureRect
var _meta_label: RichTextLabel
var _cmd_tree: Tree


func _init() -> void:
	name = "ShinbunEventsDock"
	custom_minimum_size = Vector2(0.0, 260.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_ui()


func _build_ui() -> void:
	var outer_vb := VBoxContainer.new()
	outer_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_vb.add_theme_constant_override("separation", 4)
	add_child(outer_vb)

	# Studio toolbar: Events / Flags tab switch + palette + New Map + Sync DB
	var studio_bar := HBoxContainer.new()
	studio_bar.add_theme_constant_override("separation", 6)
	outer_vb.add_child(studio_bar)

	_studio_tabs = TabBar.new()
	_studio_tabs.tab_alignment = TabBar.ALIGNMENT_LEFT
	_studio_tabs.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_studio_tabs.add_tab("Events")
	_studio_tabs.add_tab("Flags")
	_studio_tabs.current_tab = 0
	_studio_tabs.tab_changed.connect(_on_studio_tab_changed)
	studio_bar.add_child(_studio_tabs)

	studio_bar.add_child(VSeparator.new())

	_add_event_btn = MenuButton.new()
	_add_event_btn.text = "Add Event ▾"
	_add_event_btn.flat = false
	_add_event_btn.disabled = true
	_add_event_btn.tooltip_text = "Add a Shinbun event, EncounterZone2D, or composition bridge node to the open map."
	_populate_add_event_menu(_add_event_btn.get_popup())
	studio_bar.add_child(_add_event_btn)

	_new_map_btn = Button.new()
	_new_map_btn.text = "New Map..."
	_new_map_btn.tooltip_text = "Create a new ready-to-paint Map_*.tscn scene and register it in system_database.tres."
	_new_map_btn.pressed.connect(func(): new_map_requested.emit())
	studio_bar.add_child(_new_map_btn)

	_sync_db_btn = Button.new()
	_sync_db_btn.text = "Sync DB"
	_sync_db_btn.tooltip_text = "Scan resources/ and scenes/maps/ to register new .tres assets and maps in system_database.tres."
	_sync_db_btn.pressed.connect(func(): sync_database_requested.emit())
	studio_bar.add_child(_sync_db_btn)

	_studio_status_label = Label.new()
	_studio_status_label.text = ""
	_studio_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_studio_status_label.clip_text = true
	studio_bar.add_child(_studio_status_label)

	# Content area switching between Events split and Flag Browser
	var content_area := Control.new()
	content_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer_vb.add_child(content_area)

	var split := HSplitContainer.new()
	split.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_area.add_child(split)
	_events_split = split

	_flag_browser = _FlagBrowserPanelScript.new()
	_flag_browser.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flag_browser.visible = false
	_flag_browser.connect("navigate_to_reference_requested", func(sp: String, eidx: int, eid: int, pidx: int):
		navigate_flag_reference_requested.emit(sp, eidx, eid, pidx)
	)
	_flag_browser.connect("flag_registry_modified", func():
		flag_registry_modified.emit()
	)
	content_area.add_child(_flag_browser)

	# Left pane: map header, filter box, event list
	var left_vbox := VBoxContainer.new()
	left_vbox.custom_minimum_size = Vector2(230.0, 0.0)
	split.add_child(left_vbox)

	var left_hdr := HBoxContainer.new()
	left_vbox.add_child(left_hdr)

	_header_label = Label.new()
	_header_label.text = "Select a Map_* scene"
	_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_label.clip_text = true
	left_hdr.add_child(_header_label)

	var refresh_btn := Button.new()
	refresh_btn.text = "↻"
	refresh_btn.tooltip_text = "Reload SystemDatabase & Script"
	refresh_btn.pressed.connect(_on_refresh_pressed)
	left_hdr.add_child(refresh_btn)

	_filter_edit = LineEdit.new()
	_filter_edit.placeholder_text = "Filter events (id, x,y, trigger, sprite)..."
	_filter_edit.clear_button_enabled = true
	_filter_edit.text_changed.connect(_on_filter_changed)
	left_vbox.add_child(_filter_edit)

	_event_list = ItemList.new()
	_event_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_event_list.item_selected.connect(_on_event_list_selected)
	left_vbox.add_child(_event_list)

	# Right pane: page tabs, sprite + condition summary, command tree
	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(right_vbox)

	var top_bar := HBoxContainer.new()
	right_vbox.add_child(top_bar)

	_detail_title_label = Label.new()
	_detail_title_label.text = "No event selected"
	_detail_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_title_label.clip_text = true
	top_bar.add_child(_detail_title_label)

	_readable_toggle = CheckButton.new()
	_readable_toggle.text = "Readable"
	_readable_toggle.button_pressed = true
	_readable_toggle.toggled.connect(_on_mode_toggled)
	top_bar.add_child(_readable_toggle)

	_open_script_btn = Button.new()
	_open_script_btn.text = "Open Script"
	_open_script_btn.disabled = true
	_open_script_btn.pressed.connect(_on_open_script_pressed)
	top_bar.add_child(_open_script_btn)

	_jump_map_btn = Button.new()
	_jump_map_btn.text = "Jump to Target Map"
	_jump_map_btn.visible = false
	_jump_map_btn.disabled = true
	_jump_map_btn.pressed.connect(_on_jump_map_pressed)
	top_bar.add_child(_jump_map_btn)

	_page_tabs = TabBar.new()
	_page_tabs.tab_alignment = TabBar.ALIGNMENT_LEFT
	_page_tabs.tab_changed.connect(_on_page_tab_changed)
	right_vbox.add_child(_page_tabs)

	var summary_panel := PanelContainer.new()
	right_vbox.add_child(summary_panel)

	var summary_hbox := HBoxContainer.new()
	summary_hbox.add_theme_constant_override("separation", 10)
	summary_panel.add_child(summary_hbox)

	_sprite_preview = TextureRect.new()
	_sprite_preview.custom_minimum_size = Vector2(48.0, 48.0)
	_sprite_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sprite_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	summary_hbox.add_child(_sprite_preview)

	_meta_label = RichTextLabel.new()
	_meta_label.bbcode_enabled = true
	_meta_label.fit_content = true
	_meta_label.scroll_active = false
	_meta_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_hbox.add_child(_meta_label)

	_cmd_tree = Tree.new()
	_cmd_tree.columns = 2
	_cmd_tree.hide_root = true
	_cmd_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cmd_tree.set_column_title(0, "Line")
	_cmd_tree.set_column_title(1, "Command")
	_cmd_tree.set_column_titles_visible(true)
	_cmd_tree.set_column_expand(0, false)
	_cmd_tree.set_column_custom_minimum_width(0, 52)
	_cmd_tree.set_column_expand(1, true)
	_cmd_tree.item_activated.connect(_on_tree_item_activated)
	right_vbox.add_child(_cmd_tree)


func clear_context() -> void:
	_map_root = null
	_map_script = null
	_intro_defs = []
	_event_defs = []
	_event_nodes_by_idx.clear()
	_filtered_entries.clear()
	_selected_is_intro = false
	_selected_event_idx = -1
	_selected_page_tab = 0
	_last_list_map_root = null
	_last_list_query = ""
	_cached_script_id = 0
	_cached_source_len = -1
	_cached_source_hash = 0
	_cached_source_lines = PackedStringArray()
	if _header_label != null:
		_header_label.text = "Select a Map_* scene"
	if _event_list != null:
		_event_list.clear()
	if _add_event_btn != null:
		_add_event_btn.disabled = true
	_clear_page_detail()


func _populate_add_event_menu(popup: PopupMenu) -> void:
	if popup == null:
		return
	popup.clear()
	_palette_id_order.clear()
	var last_section := ""
	for item in _CreatorHelper.PALETTE_ITEMS:
		var section := String(item.get("section", ""))
		if section != last_section:
			if not section.is_empty():
				popup.add_separator(section)
			last_section = section
		var popup_id := _palette_id_order.size()
		_palette_id_order.append(String(item.get("id", "")))
		popup.add_item(String(item.get("label", "")), popup_id)
	if not popup.id_pressed.is_connected(_on_add_event_menu_id_pressed):
		popup.id_pressed.connect(_on_add_event_menu_id_pressed)


func _on_add_event_menu_id_pressed(popup_id: int) -> void:
	if popup_id < 0 or popup_id >= _palette_id_order.size():
		return
	var item_id := _palette_id_order[popup_id]
	if not item_id.is_empty():
		add_palette_item_requested.emit(item_id)


func _on_studio_tab_changed(tab_idx: int) -> void:
	var show_flags := (tab_idx == 1)
	if _events_split != null:
		_events_split.visible = not show_flags
	if _flag_browser != null:
		_flag_browser.visible = show_flags
		if show_flags:
			_flag_browser.call("refresh", true)


func configure_flag_browser(cache: RefCounted, paths: Dictionary = {}) -> void:
	if _flag_browser != null:
		_flag_browser.call("configure", cache, paths)


func show_events_tab() -> void:
	if _studio_tabs != null:
		_studio_tabs.current_tab = 0
	_on_studio_tab_changed(0)


func show_flags_tab() -> void:
	if _studio_tabs != null:
		_studio_tabs.current_tab = 1
	_on_studio_tab_changed(1)


func refresh_flag_browser(force: bool = true) -> void:
	if _flag_browser != null:
		_flag_browser.call("refresh", force)


func set_status_message(text: String, is_error: bool = false) -> void:
	if _studio_status_label == null:
		return
	_studio_status_label.text = text
	if is_error:
		_studio_status_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1.0))
	else:
		_studio_status_label.add_theme_color_override("font_color", Color(0.68, 0.90, 0.68, 1.0))


func get_flag_browser() -> Control:
	return _flag_browser


func get_add_event_menu_button() -> MenuButton:
	return _add_event_btn


func inspect_context(map_root: Node, selected_event_index: int = -1, select_intro: bool = false) -> void:
	_ensure_db_loaded(false)
	if map_root == null:
		clear_context()
		return
	var scr := map_root.get_script() as Script
	if scr == null:
		clear_context()
		return

	var map_changed := (_map_root != map_root or _map_script != scr)
	_map_root = map_root
	_map_script = scr

	var consts: Dictionary = scr.get_script_constant_map()
	var raw_intro: Variant = consts.get("INTRO_DEFS", [])
	_intro_defs = raw_intro if typeof(raw_intro) == TYPE_ARRAY else []

	_event_defs = []
	_event_nodes_by_idx.clear()
	var scene_entries := _collect_scene_event_entries(map_root)
	var raw_legacy: Variant = consts.get("EVENT_DEFS", [])
	var legacy_events: Array = raw_legacy if typeof(raw_legacy) == TYPE_ARRAY else []
	if not scene_entries.is_empty():
		var raw_to_dense: Dictionary = {}
		var covered_names: Dictionary = {}
		for dense_idx in range(scene_entries.size()):
			var entry: Dictionary = scene_entries[dense_idx]
			var ev_node := entry["node"] as Node
			var raw_idx := int(entry["raw_index"])
			if raw_idx >= 0 and not raw_to_dense.has(raw_idx):
				raw_to_dense[raw_idx] = dense_idx
			var ev_def_v: Variant = ev_node.call("to_event_def", dense_idx)
			var ev_def: Dictionary = (ev_def_v as Dictionary).duplicate(true) if typeof(ev_def_v) == TYPE_DICTIONARY else {}
			ev_def["event_index"] = dense_idx
			_event_defs.append(ev_def)
			_event_nodes_by_idx[dense_idx] = ev_node
			covered_names[String(ev_node.name)] = true
		for leg_idx in range(legacy_events.size()):
			var leg_raw: Variant = legacy_events[leg_idx]
			if typeof(leg_raw) != TYPE_DICTIONARY:
				continue
			var leg_def := (leg_raw as Dictionary).duplicate(true)
			var leg_eid := int(leg_def.get("event_id", leg_idx))
			var leg_name := "Ev_%03d_ID%03d" % [leg_idx, leg_eid]
			if covered_names.has(leg_name):
				continue
			var new_idx := _event_defs.size()
			leg_def["event_index"] = new_idx
			_event_defs.append(leg_def)
			var events_node := map_root.get_node_or_null("Events")
			if events_node != null:
				var lnode := events_node.get_node_or_null(leg_name)
				if lnode != null:
					_event_nodes_by_idx[new_idx] = lnode
	else:
		_event_defs = legacy_events
		var events_node_l := map_root.get_node_or_null("Events")
		if events_node_l != null:
			for i in range(_event_defs.size()):
				var ev_l: Variant = _event_defs[i]
				if typeof(ev_l) == TYPE_DICTIONARY:
					var eid_l := int((ev_l as Dictionary).get("event_id", i))
					var ln := events_node_l.get_node_or_null("Ev_%03d_ID%03d" % [i, eid_l])
					if ln != null:
						_event_nodes_by_idx[i] = ln

	_map_id = int(map_root.get("map_id")) if map_root.get("map_id") != null else 0
	_map_name = String(map_root.get("map_name")) if map_root.get("map_name") != null else map_root.name
	_header_label.text = "Map #%02d: %s (%d events)" % [_map_id, _map_name, _event_defs.size()]
	if _add_event_btn != null:
		_add_event_btn.disabled = false

	if select_intro and not _intro_defs.is_empty():
		_selected_is_intro = true
		_selected_event_idx = -1
		_selected_page_tab = 0
	elif selected_event_index >= 0 and selected_event_index < _event_defs.size():
		if map_changed or _selected_is_intro or _selected_event_idx != selected_event_index:
			_selected_page_tab = 0
		_selected_is_intro = false
		_selected_event_idx = selected_event_index
	elif map_changed:
		_selected_page_tab = 0
		if not _event_defs.is_empty():
			_selected_is_intro = false
			_selected_event_idx = 0
		elif not _intro_defs.is_empty():
			_selected_is_intro = true
			_selected_event_idx = -1
		else:
			_selected_is_intro = false
			_selected_event_idx = -1

	_rebuild_event_list()
	_refresh_page_detail()


func clear_filter() -> void:
	if _filter_edit != null and not _filter_edit.text.is_empty():
		_filter_edit.text = ""
	_last_list_query = ""


func get_current_func_line() -> int:
	return _current_func_line


func select_page_by_index(page_index: int) -> void:
	if _selected_is_intro or _selected_event_idx < 0 or _selected_event_idx >= _event_defs.size():
		return
	var ev_def: Dictionary = _event_defs[_selected_event_idx]
	var pages: Array = ev_def.get("pages", [])
	for tab_i in range(pages.size()):
		if int((pages[tab_i] as Dictionary).get("page_index", tab_i)) == page_index:
			_selected_page_tab = tab_i
			_refresh_page_detail(true)
			if _page_tabs != null and tab_i < _page_tabs.tab_count:
				_updating_ui = true
				_page_tabs.current_tab = tab_i
				_updating_ui = false
			return


func _ensure_db_loaded(force_reload: bool) -> void:
	if _db_loaded and not force_reload:
		return
	_items_by_id.clear()
	_heroes_by_id.clear()
	_monsters_by_id.clear()
	_magics_by_id.clear()
	_classes_by_id.clear()
	_maps_by_id.clear()
	_map_entries_by_id.clear()
	_field_maps_by_id.clear()
	_currency_term = "Gold"
	_flag_registry = null
	_game_ids_const_map.clear()
	if force_reload:
		_SpritePreviewHelper.clear_cache()
		_ViewportOverlayHelper.clear_cache()
		_EditorCacheScript.invalidate_shared()

	var mode := ResourceLoader.CACHE_MODE_IGNORE if force_reload else ResourceLoader.CACHE_MODE_REUSE
	var db_path := "res://resources/system_database.tres"
	if ResourceLoader.exists(db_path):
		var res := ResourceLoader.load(db_path, "", mode)
		if res != null:
			_db_loaded = true
			var terms: Variant = res.get("terminology")
			if typeof(terms) == TYPE_DICTIONARY and (terms as Dictionary).has("currency"):
				var cur_str := String((terms as Dictionary)["currency"]).strip_edges()
				if not cur_str.is_empty():
					_currency_term = cur_str

			_index_db_array(res.get("items"), _items_by_id, "id", "name")
			_index_db_array(res.get("heroes"), _heroes_by_id, "id", "name")
			_index_db_array(res.get("monsters"), _monsters_by_id, "id", "name")
			_index_db_array(res.get("magics"), _magics_by_id, "id", "name")
			_index_db_array(res.get("classes"), _classes_by_id, "id", "name")
			var raw_map_dir: Variant = res.get("map_directory")
			_index_db_array(raw_map_dir, _maps_by_id, "map_id", "name")
			if typeof(raw_map_dir) == TYPE_ARRAY:
				for raw_m in raw_map_dir as Array:
					if typeof(raw_m) == TYPE_DICTIONARY and (raw_m as Dictionary).has("map_id"):
						var md := raw_m as Dictionary
						_map_entries_by_id[int(md["map_id"])] = md
			var raw_fields: Variant = res.get("field_maps")
			if typeof(raw_fields) == TYPE_ARRAY:
				for raw_f in raw_fields as Array:
					if typeof(raw_f) == TYPE_DICTIONARY and (raw_f as Dictionary).has("field_id"):
						var fd := raw_f as Dictionary
						_field_maps_by_id[int(fd["field_id"])] = fd

	var flag_path := "res://resources/flag_registry.tres"
	if ResourceLoader.exists(flag_path):
		var freg := ResourceLoader.load(flag_path, "", mode)
		if freg != null:
			_flag_registry = freg
			if _flag_registry.has_method("invalidate_cache"):
				_flag_registry.call("invalidate_cache")
			_db_loaded = true

	_load_game_ids_const_map(force_reload)


func _load_game_ids_const_map(force_reload: bool = false) -> void:
	_game_ids_const_map.clear()
	var ids_path := "res://scripts/game_ids.gd"
	var mode := ResourceLoader.CACHE_MODE_IGNORE if force_reload else ResourceLoader.CACHE_MODE_REUSE
	if ResourceLoader.exists(ids_path):
		var loaded := ResourceLoader.load(ids_path, "", mode) as Script
		if loaded != null:
			var cmap: Dictionary = loaded.get_script_constant_map()
			for group_key in cmap.keys():
				var sub: Variant = cmap[group_key]
				if sub is Script:
					var sub_map: Dictionary = (sub as Script).get_script_constant_map()
					var bucket: Dictionary = {}
					for cname in sub_map.keys():
						var cval: Variant = sub_map[cname]
						if typeof(cval) == TYPE_INT:
							bucket[String(cname)] = int(cval)
					_game_ids_const_map[String(group_key)] = bucket
	if _game_ids_const_map.is_empty() and FileAccess.file_exists(ids_path):
		var sf := FileAccess.open(ids_path, FileAccess.READ)
		if sf != null:
			var txt := sf.get_as_text()
			sf.close()
			var cur_group := ""
			var rx_cls := RegEx.new()
			rx_cls.compile("^class\\s+([A-Za-z0-9_]+)\\s*:")
			var rx_const := RegEx.new()
			rx_const.compile("^const\\s+([A-Za-z0-9_]+)(?:\\s*:\\s*int)?\\s*=\\s*(-?\\d+)")
			for raw_line in txt.split("\n"):
				var sline := raw_line.strip_edges()
				var mc := rx_cls.search(sline)
				if mc != null:
					cur_group = mc.get_string(1)
					if not _game_ids_const_map.has(cur_group):
						_game_ids_const_map[cur_group] = {}
					continue
				if not cur_group.is_empty():
					var mk := rx_const.search(sline)
					if mk != null:
						(_game_ids_const_map[cur_group] as Dictionary)[mk.get_string(1)] = int(mk.get_string(2))


func _resolve_id_arg(expr: String, fallback: int = 0) -> int:
	var s := expr.strip_edges()
	if s.is_valid_int():
		return int(s)
	if s.begins_with("GameIds."):
		var parts := s.split(".")
		if parts.size() == 3:
			var bucket: Variant = _game_ids_const_map.get(parts[1], null)
			if typeof(bucket) == TYPE_DICTIONARY and (bucket as Dictionary).has(parts[2]):
				return int((bucket as Dictionary)[parts[2]])
	return fallback


func _escape_bbcode(text: String) -> String:
	return text.replace("[", "[lb]")


func _format_flag_info(flag_id: int, is_treasure: bool, include_desc: bool = true, bbcode_safe: bool = false) -> String:
	if _flag_registry == null or not _flag_registry.has_method("get_by_id"):
		return ""
	var def := _flag_registry.call("get_by_id", flag_id, is_treasure) as Resource
	if def == null:
		return ""
	var fkey := String(def.get("key"))
	var fscope := String(def.get("scope"))
	var fdesc := String(def.get("description")).strip_edges()
	var out := ""
	if not fkey.is_empty():
		out = "%s [%s]" % [fkey, fscope]
	elif not fscope.is_empty():
		out = "[%s]" % fscope
	if include_desc and not fdesc.is_empty():
		if fdesc.length() > 160:
			fdesc = fdesc.substr(0, 157) + "..."
		out = (out + " — " + fdesc) if not out.is_empty() else fdesc
	if bbcode_safe:
		out = _escape_bbcode(out)
	return out


func _index_db_array(arr_val: Variant, target: Dictionary, id_key: String, name_key: String) -> void:
	if typeof(arr_val) != TYPE_ARRAY:
		return
	for raw_entry in arr_val as Array:
		if raw_entry is Resource:
			var res_entry := raw_entry as Resource
			var raw_id: Variant = res_entry.get(id_key)
			if raw_id != null:
				var rid := int(raw_id)
				var raw_nm: Variant = res_entry.get(name_key)
				var nm := String(raw_nm) if raw_nm != null else ""
				target[rid] = nm if not nm.is_empty() else ("#%d" % rid)
		elif typeof(raw_entry) == TYPE_DICTIONARY:
			var entry: Dictionary = raw_entry
			if entry.has(id_key):
				target[int(entry[id_key])] = String(entry.get(name_key, "#%d" % int(entry[id_key])))


func _rebuild_event_list(force: bool = false) -> void:
	var query := _filter_edit.text.strip_edges().to_lower()
	if not force and _last_list_map_root == _map_root and _last_list_query == query and _event_list.item_count == _filtered_entries.size():
		for row_idx in range(_filtered_entries.size()):
			var entry := _filtered_entries[row_idx]
			var matched := (bool(entry.get("is_intro", false)) and _selected_is_intro) or (
				not bool(entry.get("is_intro", false)) and not _selected_is_intro and int(entry.get("event_index", -1)) == _selected_event_idx
			)
			if matched:
				_event_list.select(row_idx)
				_event_list.ensure_current_is_visible()
				return
		return

	_last_list_map_root = _map_root
	_last_list_query = query
	_event_list.clear()
	_filtered_entries.clear()
	var list_row_to_select := -1

	if not _intro_defs.is_empty():
		var intro_label := "[Intro] Map Init (%d pg)" % _intro_defs.size()
		if query.is_empty() or intro_label.to_lower().contains(query):
			var idx := _event_list.add_item(intro_label)
			_filtered_entries.append({"is_intro": true, "event_index": -1})
			if _selected_is_intro:
				list_row_to_select = idx

	for i in range(_event_defs.size()):
		var raw_ev: Variant = _event_defs[i]
		if typeof(raw_ev) != TYPE_DICTIONARY:
			continue
		var ev: Dictionary = raw_ev
		var eid := int(ev.get("event_id", i))
		var ex := int(ev.get("x", 0))
		var ey := int(ev.get("y", 0))
		var pages: Variant = ev.get("pages", [])
		var pages_arr: Array = pages if typeof(pages) == TYPE_ARRAY else []
		var trigger_tag := "None"
		var spr_hint := ""
		if not pages_arr.is_empty():
			var base_pg: Dictionary = pages_arr[pages_arr.size() - 1]
			trigger_tag = _format_trigger_short(base_pg)
			spr_hint = String(base_pg.get("sprite_file", ""))
		var tag_str := String(ev.get("event_tag", ""))
		var kind_tag := (" [%s]" % tag_str) if not tag_str.is_empty() else ""
		var treasure_tag := " [Treasure]" if (bool(ev.get("is_treasure", false)) and tag_str != "TreasureChest") else ""
		var label := "ID %03d (%d,%d) - %s%s%s" % [eid, ex, ey, trigger_tag, kind_tag, treasure_tag]
		if not query.is_empty():
			var hay := (label + " " + spr_hint).to_lower()
			if not hay.contains(query):
				continue
		var row_idx := _event_list.add_item(label)
		_filtered_entries.append({"is_intro": false, "event_index": i})
		if not _selected_is_intro and _selected_event_idx == i:
			list_row_to_select = row_idx

	if list_row_to_select >= 0:
		_event_list.select(list_row_to_select)
		_event_list.ensure_current_is_visible()


func _format_trigger_short(pg: Dictionary) -> String:
	var tr := String(pg.get("trigger_kind", "none"))
	if tr == "use_item":
		var iid := int(pg.get("required_item_id", 0))
		return "Item#%d" % iid
	return tr.capitalize()


func _clear_page_detail() -> void:
	_detail_title_label.text = "No event selected"
	_page_tabs.set_block_signals(true)
	_page_tabs.clear_tabs()
	_page_tabs.set_block_signals(false)
	_sprite_preview.texture = null
	_sprite_preview.flip_h = false
	_meta_label.text = ""
	_cmd_tree.clear()
	_open_script_btn.disabled = true
	_jump_target_scene_path = ""
	if _jump_map_btn != null:
		_jump_map_btn.visible = false
		_jump_map_btn.disabled = true
		_jump_map_btn.tooltip_text = ""


func _get_active_pages() -> Array:
	if _selected_is_intro:
		return _intro_defs
	if _selected_event_idx >= 0 and _selected_event_idx < _event_defs.size():
		var ev: Dictionary = _event_defs[_selected_event_idx]
		var pages: Variant = ev.get("pages", [])
		return pages if typeof(pages) == TYPE_ARRAY else []
	return []


func _refresh_page_detail(rebuild_tabs: bool = true) -> void:
	if _updating_ui:
		return
	_updating_ui = true
	var pages := _get_active_pages()
	if pages.is_empty():
		_clear_page_detail()
		_updating_ui = false
		return

	if _selected_is_intro:
		_detail_title_label.text = "Map #%02d Intro / Init Event" % _map_id
	else:
		var ev: Dictionary = _event_defs[_selected_event_idx]
		var eid := int(ev.get("event_id", _selected_event_idx))
		var ex := int(ev.get("x", 0))
		var ey := int(ev.get("y", 0))
		var ev_tag_d := String(ev.get("event_tag", ""))
		var kind_suffix := (" [%s]" % ev_tag_d) if not ev_tag_d.is_empty() else ""
		var extra := " [Treasure]" if (bool(ev.get("is_treasure", false)) and ev_tag_d != "TreasureChest") else ""
		_detail_title_label.text = "Event #%03d (idx %d) @ Tile (%d, %d)%s%s" % [eid, _selected_event_idx, ex, ey, kind_suffix, extra]

	var n := pages.size()
	_page_tabs.set_block_signals(true)
	if rebuild_tabs or _page_tabs.tab_count != n:
		_page_tabs.clear_tabs()
		for i in range(n):
			var pg: Dictionary = pages[i]
			var raw_pidx := int(pg.get("page_index", i))
			var conds: Variant = pg.get("conditions", [])
			var no_cond := (typeof(conds) != TYPE_ARRAY or (conds as Array).is_empty())
			var psx_tab_num := n - i
			var tab_title := "P%d (p%d)" % [psx_tab_num, raw_pidx]
			if i < n - 1 and no_cond:
				tab_title += " [CALL]"
			_page_tabs.add_tab(tab_title)

	_selected_page_tab = clampi(_selected_page_tab, 0, n - 1)
	_page_tabs.current_tab = _selected_page_tab
	_page_tabs.set_block_signals(false)

	var active_pg: Dictionary = pages[_selected_page_tab]
	_update_sprite_preview(active_pg)
	_update_page_meta_label(active_pg, _selected_page_tab, n)
	_populate_command_tree(String(active_pg.get("func_name", "")), int(active_pg.get("page_index", _selected_page_tab)))
	_update_jump_map_button()
	_updating_ui = false


func _update_jump_map_button() -> void:
	_jump_target_scene_path = ""
	if _jump_map_btn == null:
		return
	_jump_map_btn.visible = false
	_jump_map_btn.disabled = true
	_jump_map_btn.tooltip_text = ""
	if _selected_is_intro or not _event_nodes_by_idx.has(_selected_event_idx):
		return
	var ev_node := _event_nodes_by_idx[_selected_event_idx] as Node
	if ev_node == null or not is_instance_valid(ev_node):
		return
	if not ev_node.has_method("get_event_kind") or String(ev_node.call("get_event_kind")) != "warp_door":
		return
	var db_lookup: Dictionary = {}
	if not _map_entries_by_id.is_empty() or not _field_maps_by_id.is_empty():
		db_lookup = {"maps": _map_entries_by_id, "field_maps": _field_maps_by_id}
	var target := _ViewportOverlayHelper.resolve_warp_target(ev_node, db_lookup)
	_jump_map_btn.visible = true
	var callout := String(target.get("callout_text", ""))
	if bool(target.get("can_jump", false)):
		var sp := String(target.get("scene_path", ""))
		if not sp.is_empty() and ResourceLoader.exists(sp):
			_jump_target_scene_path = sp
			_jump_map_btn.disabled = false
			_jump_map_btn.tooltip_text = callout + " — " + sp
		else:
			_jump_map_btn.disabled = true
			_jump_map_btn.tooltip_text = "Target scene not found: " + sp
	else:
		_jump_map_btn.disabled = true
		_jump_map_btn.tooltip_text = callout


func _update_sprite_preview(pg: Dictionary) -> void:
	var preview := _SpritePreviewHelper.resolve_preview_data(
		String(pg.get("sprite_type", "none")),
		String(pg.get("sprite_file", "")),
		int(pg.get("initial_facing", 2)),
		int(pg.get("sprite_id", 0)),
		bool(pg.get("is_ghost", false))
	)
	_sprite_preview.texture = _SpritePreviewHelper.make_inspector_texture(preview)
	_sprite_preview.flip_h = bool(preview.get("flip_h", false))


func _update_page_meta_label(pg: Dictionary, tab_idx: int, total_pages: int) -> void:
	if _selected_is_intro:
		var cond_str := _format_conditions_bbcode(pg.get("conditions", []), tab_idx, total_pages)
		_meta_label.text = "[b]Intro Conditions:[/b] %s" % cond_str
		return

	var tr_kind := String(pg.get("trigger_kind", "none"))
	var tr_text := tr_kind.capitalize()
	if tr_kind == "use_item":
		var req_iid := int(pg.get("required_item_id", 0))
		tr_text = "Use Item: %s (#%d)" % [String(_items_by_id.get(req_iid, "Item#%d" % req_iid)), req_iid]

	var mtype := clampi(int(pg.get("move_type", 0)), 0, MOVE_TYPE_NAMES.size() - 1)
	var fdir := int(pg.get("initial_facing", 2)) & 3
	var spr_str := String(pg.get("sprite_file", ""))
	if spr_str.is_empty():
		spr_str = "(None)"
	var flags := PackedStringArray()
	if bool(pg.get("is_ghost", false)):
		flags.append("Ghost")
	if bool(pg.get("fixed_facing", false)):
		flags.append("Fixed Facing")
	var flag_suffix := (" | [b]Flags:[/b] " + ", ".join(flags)) if not flags.is_empty() else ""

	var cond_bb := _format_conditions_bbcode(pg.get("conditions", []), tab_idx, total_pages)
	_meta_label.text = "[b]Trigger:[/b] %s | [b]Move:[/b] %s | [b]Facing:[/b] %s | [b]Sprite:[/b] %s%s\n[b]Conditions:[/b] %s" % [
		tr_text, MOVE_TYPE_NAMES[mtype], FACING_NAMES[fdir], spr_str, flag_suffix, cond_bb
	]


func _format_conditions_bbcode(conds_val: Variant, tab_idx: int, total_pages: int) -> String:
	var conds: Array = conds_val if typeof(conds_val) == TYPE_ARRAY else []
	if conds.is_empty():
		if tab_idx < total_pages - 1:
			return "[color=#ffcb6b]0 conditions (CALL_EVENT subroutine only)[/color]"
		return "[color=#9ccc65]Always active (Base Page)[/color]"
	var ev_is_tr := (not _selected_is_intro and _selected_event_idx >= 0 and _selected_event_idx < _event_defs.size() and bool((_event_defs[_selected_event_idx] as Dictionary).get("is_treasure", false)))
	var parts := PackedStringArray()
	for raw_c in conds:
		var c: Dictionary = {}
		if typeof(raw_c) == TYPE_DICTIONARY:
			c = raw_c as Dictionary
		elif raw_c is Object and (raw_c as Object).has_method("to_dict"):
			var c_res: Variant = (raw_c as Object).call("to_dict")
			if typeof(c_res) == TYPE_DICTIONARY:
				c = c_res as Dictionary
		if c.is_empty():
			continue
		var ct := String(c.get("type", ""))
		match ct:
			"switch_on":
				var sw_on_id := int(c.get("switch_id", 0))
				var sw_on_info := _format_flag_info(sw_on_id, ev_is_tr, true, true)
				var sw_on_lbl := "Treasure" if ev_is_tr else "Switch"
				parts.append("%s #%d == ON%s" % [sw_on_lbl, sw_on_id, (" (" + sw_on_info + ")") if not sw_on_info.is_empty() else ""])
			"switch_off":
				var sw_off_id := int(c.get("switch_id", 0))
				var sw_off_info := _format_flag_info(sw_off_id, ev_is_tr, true, true)
				var sw_off_lbl := "Treasure" if ev_is_tr else "Switch"
				parts.append("%s #%d == OFF%s" % [sw_off_lbl, sw_off_id, (" (" + sw_off_info + ")") if not sw_off_info.is_empty() else ""])
			"flag_on":
				parts.append("Flag \"%s\" == ON" % String(c.get("flag_key", "")))
			"flag_off":
				parts.append("Flag \"%s\" == OFF" % String(c.get("flag_key", "")))
			"has_item":
				var iid := int(c.get("item_id", 0))
				parts.append("Has %s (#%d)" % [String(_items_by_id.get(iid, "Item#%d" % iid)), iid])
			"not_has_item":
				var iid2 := int(c.get("item_id", 0))
				parts.append("No %s (#%d)" % [String(_items_by_id.get(iid2, "Item#%d" % iid2)), iid2])
			"hero_in_party":
				var hid := int(c.get("hero_id", 0))
				parts.append("%s in Party" % String(_heroes_by_id.get(hid, "Hero#%d" % hid)))
			"hero_not_in_party":
				var hid2 := int(c.get("hero_id", 0))
				parts.append("%s not in Party" % String(_heroes_by_id.get(hid2, "Hero#%d" % hid2)))
			"gold_gte":
				parts.append("%s >= %d" % [_currency_term, int(c.get("amount", 0))])
			"gold_lt":
				parts.append("%s < %d" % [_currency_term, int(c.get("amount", 0))])
			"party_size_eq":
				parts.append("Party Size == %d" % int(c.get("count", 1)))
			"party_size_ne":
				parts.append("Party Size != %d" % int(c.get("count", 1)))
			"system_flag_on":
				var sf_on := int(c.get("flag", 0))
				var sf_on_name := GAME_SYSTEM_FLAG_NAMES[sf_on] if (sf_on >= 0 and sf_on < GAME_SYSTEM_FLAG_NAMES.size()) else ""
				var sf_on_suffix := (" (%s)" % sf_on_name) if not sf_on_name.is_empty() else ""
				parts.append("System Flag #%d%s == ON" % [sf_on, sf_on_suffix])
			"system_flag_off":
				var sf_off := int(c.get("flag", 0))
				var sf_off_name := GAME_SYSTEM_FLAG_NAMES[sf_off] if (sf_off >= 0 and sf_off < GAME_SYSTEM_FLAG_NAMES.size()) else ""
				var sf_off_suffix := (" (%s)" % sf_off_name) if not sf_off_name.is_empty() else ""
				parts.append("System Flag #%d%s == OFF" % [sf_off, sf_off_suffix])
			_:
				parts.append(ct)
	return " AND ".join(parts)


func _populate_command_tree(func_name: String, page_index: int = 0) -> void:
	_cmd_tree.clear()
	if func_name.is_empty():
		_open_script_btn.disabled = true
		_open_script_btn.text = "Open Script"
		_current_func_line = 1
		if not _selected_is_intro and _event_nodes_by_idx.has(_selected_event_idx):
			var ev_node := _event_nodes_by_idx[_selected_event_idx] as Node
			if ev_node != null and is_instance_valid(ev_node) and ev_node.has_method("get_inspector_summary_lines"):
				var raw_lines: Variant = ev_node.call("get_inspector_summary_lines", page_index)
				if typeof(raw_lines) == TYPE_ARRAY and not (raw_lines as Array).is_empty():
					var sroot := _cmd_tree.create_item()
					for raw_s in (raw_lines as Array):
						var sitem := _cmd_tree.create_item(sroot)
						sitem.set_text(0, "-")
						sitem.set_text(1, String(raw_s))
						sitem.set_metadata(0, 1)
		return
	var target_script := _map_script
	if not _selected_is_intro and _event_nodes_by_idx.has(_selected_event_idx):
		var ev_node_s := _event_nodes_by_idx[_selected_event_idx] as Node
		if ev_node_s != null and is_instance_valid(ev_node_s) and ev_node_s.has_method(func_name):
			var nscr := ev_node_s.get_script() as Script
			if nscr != null and not nscr.source_code.is_empty():
				target_script = nscr
	_open_script_btn.disabled = (target_script == null)
	if target_script == null:
		return

	var extracted := _extract_func_lines(target_script.source_code, func_name, target_script)
	_current_func_line = int(extracted.get("start_line", 1))
	_open_script_btn.text = "Open Script (Line %d)" % _current_func_line

	var root := _cmd_tree.create_item()
	var lines: Array = extracted.get("lines", [])
	var stack: Array = [{"indent": 0, "item": root}]

	for raw_row in lines:
		var row: Dictionary = raw_row
		var line_num := int(row["line"])
		var indent := maxi(1, int(row["indent"]))
		var code_text := String(row["text"])

		while stack.size() > 1 and int((stack[stack.size() - 1] as Dictionary)["indent"]) >= indent:
			stack.pop_back()
		var parent_item: TreeItem = (stack[stack.size() - 1] as Dictionary)["item"] as TreeItem

		var item := _cmd_tree.create_item(parent_item)
		var display_text := _humanize_line(code_text) if _readable_mode else code_text
		item.set_text(0, str(line_num))
		item.set_text(1, display_text)
		item.set_metadata(0, line_num)
		var tip := _build_flag_tooltip_for_line(code_text)
		if not tip.is_empty():
			item.set_tooltip_text(1, tip)
		if code_text.begins_with("# TODO"):
			item.set_custom_color(1, Color(1.0, 0.45, 0.45, 1.0))
		elif code_text.ends_with(":"):
			item.set_custom_color(1, Color(0.97, 0.82, 0.28, 1.0))

		stack.append({"indent": indent, "item": item})


func _extract_func_lines(source: String, func_name: String, scr_obj: Script = _map_script) -> Dictionary:
	var header := "func %s(" % func_name
	var scr_id := scr_obj.get_instance_id() if scr_obj != null else 0
	var src_len := source.length()
	var src_hash := source.hash()
	if _cached_script_id != scr_id or _cached_source_len != src_len or _cached_source_hash != src_hash:
		_cached_script_id = scr_id
		_cached_source_len = src_len
		_cached_source_hash = src_hash
		_cached_source_lines = source.split("\n")
	var all_lines := _cached_source_lines
	var start_idx := -1
	for i in range(all_lines.size()):
		if all_lines[i].begins_with(header):
			start_idx = i
			break
	if start_idx < 0:
		return {"start_line": 1, "lines": []}

	var collected: Array[Dictionary] = []
	for j in range(start_idx + 1, all_lines.size()):
		var raw_line := all_lines[j]
		if raw_line.begins_with("func ") or raw_line.begins_with("static func "):
			break
		var stripped := raw_line.strip_edges()
		if stripped.is_empty():
			continue
		var tabs := 0
		while tabs < raw_line.length() and raw_line[tabs] == "\t":
			tabs += 1
		collected.append({"line": j + 1, "indent": tabs, "text": stripped})
	return {"start_line": start_idx + 1, "lines": collected}


func _humanize_line(line: String) -> String:
	var clean := line
	if clean.begins_with("await "):
		clean = clean.substr(6)

	if clean.begins_with("match _branch_"):
		return "Branch Switch:"
	if clean == "0:" or clean == "1:" or clean == "2:":
		return "Choice [%s]:" % clean.substr(0, clean.length() - 1)
	if clean == "_:":
		return "Else / Default Branch:"
	if clean.begins_with("var _branch_"):
		var eq_idx := clean.find(" = ")
		if eq_idx >= 0:
			clean = clean.substr(eq_idx + 3)
			if clean.begins_with("await "):
				clean = clean.substr(6)
	if clean.begins_with("var _won: bool = "):
		clean = clean.substr(17)
		if clean.begins_with("await "):
			clean = clean.substr(6)

	var lparen := clean.find("(")
	var rparen := clean.rfind(")")
	if lparen < 0 or rparen < lparen:
		if clean == "return":
			return "End / Return"
		if clean == "pass":
			return "(Empty)"
		return line

	var callee := clean.substr(0, lparen)
	var args := _split_top_level_args(clean.substr(lparen + 1, rparen - lparen - 1))

	match callee:
		"MenuStack.show_message":
			var txt := _unquote_gd(args[0]) if args.size() >= 1 else ""
			var style := int(args[1]) if args.size() >= 2 else 0
			return "Message (style %d): \"%s\"" % [style, txt.replace("\n", " / ")]
		"MenuStack.show_choices":
			var opts := _format_string_array_preview(args[0]) if args.size() >= 1 else ""
			return "Show Choices: %s" % opts
		"MenuStack.open_inn":
			var cost := int(args[0]) if args.size() >= 1 else 0
			return "Inn (%d %s)" % [cost, _currency_term]
		"MenuStack.open_shop":
			var smode := _unquote_gd(args[1]) if args.size() >= 2 else "item"
			var ids := _parse_int_array(args[0]) if args.size() >= 1 else PackedInt32Array()
			var names := _join_id_names(ids, _classes_by_id if smode == "skill" else _items_by_id, "Skill#" if smode == "skill" else "Item#")
			return "%s Shop: [%s]" % [smode.capitalize(), names]
		"MenuStack.open_save_menu":
			return "Open Save Point Menu"
		"MenuStack.show_credits":
			return "Ending Credits (BGM %s)" % (args[0] if args.size() >= 1 else "255")
		"MapDirector.change_map":
			var mid := _resolve_id_arg(args[0], 1) if args.size() >= 1 else 1
			var mname := String(_maps_by_id.get(mid, "Map#%02d" % mid))
			var pos_str := args[1] if args.size() >= 2 else ""
			return "Teleport -> %s (#%02d) %s" % [mname, mid, pos_str]
		"MapDirector.enter_field_map":
			var fid := _resolve_id_arg(args[0], 1) if args.size() >= 1 else 1
			return "Enter World Map #%d (Location #%s)" % [fid, args[1] if args.size() >= 2 else "0"]
		"GameRegistry.set_switch":
			var sw_id := _resolve_id_arg(args[0], 0) if args.size() >= 1 else 0
			var sw_val := "ON" if (args.size() >= 2 and args[1] == "true") else "OFF"
			var sw_info := _format_flag_info(sw_id, false, true, false)
			return "Switch #%d = %s%s" % [sw_id, sw_val, (" — " + sw_info) if not sw_info.is_empty() else ""]
		"GameRegistry.set_switch_range":
			var sr_start := _resolve_id_arg(args[0], 0) if args.size() >= 1 else 0
			var sr_end := _resolve_id_arg(args[1], 0) if args.size() >= 2 else 0
			var sr_val := "ON" if (args.size() >= 3 and args[2] == "true") else "OFF"
			var sr_info := _format_flag_info(sr_start, false, false, false)
			var sr_suffix := (" — " + sr_info) if not sr_info.is_empty() else ""
			return "Switches #%d..#%d = %s%s" % [sr_start, sr_end, sr_val, sr_suffix]
		"GameRegistry.set_flag":
			var fk := _unquote_gd(args[0]) if args.size() >= 1 else ""
			var fv := "ON" if (args.size() >= 2 and args[1] == "true") else "OFF"
			var fextra := ""
			if _flag_registry != null and _flag_registry.has_method("get_by_key"):
				var fdef := _flag_registry.call("get_by_key", fk) as Resource
				if fdef != null:
					fextra = " [%s]" % String(fdef.get("scope"))
					var fd := String(fdef.get("description")).strip_edges()
					if not fd.is_empty():
						fextra += " — " + fd
			return "Flag %s%s = %s" % [fk, fextra, fv]
		"GameRegistry.add_item":
			var iid := _resolve_id_arg(args[0], 0) if args.size() >= 1 else 0
			var delta := int(args[1]) if args.size() >= 2 else 1
			var verb := "Give" if delta >= 0 else "Take"
			return "%s Item: %s (#%d) x%d" % [verb, String(_items_by_id.get(iid, "Item#%d" % iid)), iid, absi(delta)]
		"GameRegistry.take_item":
			var iid := _resolve_id_arg(args[0], 0) if args.size() >= 1 else 0
			var qty := int(args[1]) if args.size() >= 2 else 1
			return "Take Item: %s (#%d) x%d" % [String(_items_by_id.get(iid, "Item#%d" % iid)), iid, absi(qty)]
		"GameRegistry.remove_item":
			var iid := _resolve_id_arg(args[0], 0) if args.size() >= 1 else 0
			var qty := int(args[1]) if args.size() >= 2 else 1
			return "Remove Item: %s (#%d) x%d" % [String(_items_by_id.get(iid, "Item#%d" % iid)), iid, absi(qty)]
		"GameRegistry.change_currency":
			return "Change %s: %+d" % [_currency_term, int(args[0]) if args.size() >= 1 else 0]
		"GameRegistry.change_hero_stat":
			var hid := _resolve_id_arg(args[0], 1) if args.size() >= 1 else 1
			var stat := _unquote_gd(args[1]).to_upper() if args.size() >= 2 else "STAT"
			var amt := int(args[2]) if args.size() >= 3 else 0
			return "Change %s %s: %+d" % [String(_heroes_by_id.get(hid, "Hero#%d" % hid)), stat, amt]
		"GameRegistry.change_party_hp":
			return "Change Party HP: %+d" % (int(args[0]) if args.size() >= 1 else 0)
		"GameRegistry.change_party_mp":
			return "Change Party MP: %+d" % (int(args[0]) if args.size() >= 1 else 0)
		"GameRegistry.give_party_exp":
			return "Give EXP: %d" % (int(args[0]) if args.size() >= 1 else 0)
		"GameRegistry.inflict_party_status":
			return "Inflict Status: %s" % (_unquote_gd(args[0]).capitalize() if args.size() >= 1 else "")
		"GameRegistry.cure_party_status":
			return "Restore Party Status"
		"GameRegistry.learn_magic":
			var hid := _resolve_id_arg(args[0], 1) if args.size() >= 1 else 1
			var mgid := _resolve_id_arg(args[1], 0) if args.size() >= 2 else 0
			return "Learn Magic: %s learns %s (#%d)" % [String(_heroes_by_id.get(hid, "Hero#%d" % hid)), String(_magics_by_id.get(mgid, "Magic#%d" % mgid)), mgid]
		"GameRegistry.change_hero_skill":
			var hid := _resolve_id_arg(args[0], 1) if args.size() >= 1 else 1
			var cid := _resolve_id_arg(args[1], 1) if args.size() >= 2 else 1
			return "Change Class: %s -> %s (#%d)" % [String(_heroes_by_id.get(hid, "Hero#%d" % hid)), String(_classes_by_id.get(cid, "Skill#%d" % cid)), cid]
		"GameRegistry.add_hero_by_id":
			var hid := _resolve_id_arg(args[0], 1) if args.size() >= 1 else 1
			return "Add Party Member: %s (#%d)" % [String(_heroes_by_id.get(hid, "Hero#%d" % hid)), hid]
		"GameRegistry.remove_party_member":
			var hid := _resolve_id_arg(args[0], 1) if args.size() >= 1 else 1
			return "Remove Party Member: %s (#%d)" % [String(_heroes_by_id.get(hid, "Hero#%d" % hid)), hid]
		"GameRegistry.set_party_by_ids":
			var ids := _parse_int_array(args[0]) if args.size() >= 1 else PackedInt32Array()
			return "Set Party: [%s]" % _join_id_names(ids, _heroes_by_id, "Hero#")
		"GameRegistry.set_leader":
			var hid := _resolve_id_arg(args[0], 1) if args.size() >= 1 else 1
			return "Set Leader: %s (#%d)" % [String(_heroes_by_id.get(hid, "Hero#%d" % hid)), hid]
		"GameRegistry.remove_hero_equip":
			var hid := _resolve_id_arg(args[0], 1) if args.size() >= 1 else 1
			return "Remove Equipment: %s (#%d)" % [String(_heroes_by_id.get(hid, "Hero#%d" % hid)), hid]
		"GameRegistry.set_game_system_flag":
			var sf_idx := int(args[0]) if args.size() >= 1 else 0
			var sf_name := GAME_SYSTEM_FLAG_NAMES[sf_idx] if (sf_idx >= 0 and sf_idx < GAME_SYSTEM_FLAG_NAMES.size()) else ""
			var sf_suffix := (" (%s)" % sf_name) if not sf_name.is_empty() else ""
			return "Game System Flag #%d%s = %s" % [sf_idx, sf_suffix, "ON" if (args.size() >= 2 and args[1] == "true") else "OFF"]
		"GameRegistry.set_prohibit_escape":
			return "Prohibit Escape (%s)" % (args[0] if args.size() >= 1 else "true")
		"GameRegistry.capture_snapshot":
			return "Capture Snapshot"
		"BattleSystem.run_battle":
			var mids := _parse_int_array(args[0]) if args.size() >= 1 else PackedInt32Array()
			var bgm := args[1] if args.size() >= 2 else "0"
			var tlim := int(args[3]) if args.size() >= 4 else 0
			var lim_txt := (", turn limit %d" % tlim) if tlim > 0 else ""
			return "Battle: [%s] (BGM %s%s)" % [_join_id_names(mids, _monsters_by_id, "Mon#"), bgm, lim_txt]
		"EventDirector.call_map_event":
			return "Call Event #%s Page %s (Take Over)" % [args[0] if args.size() >= 1 else "0", args[1] if args.size() >= 2 else "1"]
		"EventDirector.eval_choice_win_loss":
			return "Check Battle Outcome (Win / Loss)"
		"EventDirector.eval_rand_branch_2":
			return "Random Branch 2-Way (%s%%)" % (args[0] if args.size() >= 1 else "50")
		"EventDirector.eval_rand_branch_3":
			return "Random Branch 3-Way (%s%% / %s%%)" % [args[0] if args.size() >= 1 else "33", args[1] if args.size() >= 2 else "33"]
		"EventDirector.disable_current_event":
			return "Unable to Execute (Disable Event)"
		"EventDirector.request_page_loop":
			return "Loop Event Page"
		"EventDirector.trigger_game_over":
			return "Game Over"
		"EventDirector.display_title_screen":
			return "Display Title Screen"
		"EventDirector.transition_next_scenario":
			return "Next Scenario: \"%s\"" % (_unquote_gd(args[0]) if args.size() >= 1 else "")
		"EventDirector.set_active_event_dir":
			var f := int(args[0]) & 3 if args.size() >= 1 else 2
			return "Set Event Facing: %s" % FACING_NAMES[f]
		"EventDirector.pace_sfx_command":
			return "Play SFX #%s (pitch %s)" % [args[0] if args.size() >= 1 else "0", args[1] if args.size() >= 2 else "10"]
		"EventDirector.pace_hero_facing":
			var pf := int(args[0]) & 3 if args.size() >= 1 else 2
			return "Set Hero Facing: %s" % FACING_NAMES[pf]
		"EventDirector.pace_party_display_mode":
			var pmode := int(args[0]) if args.size() >= 1 else 0
			var plabel := "Disappear" if pmode == 1 else ("Ghost" if pmode == 2 else "Default")
			return "Party Display: %s" % plabel
		"EventDirector.pace_hero_gfx":
			var phid := int(args[0]) if args.size() >= 1 else 1
			var pgfx := int(args[1]) if args.size() >= 2 else 0
			if pgfx <= 0:
				return "Set Hero Graphic: %s -> Invisible (Sprite #0)" % String(_heroes_by_id.get(phid, "Hero#%d" % phid))
			return "Set Hero Graphic: %s -> Sprite #%d (Pal %s)" % [String(_heroes_by_id.get(phid, "Hero#%d" % phid)), pgfx, args[2] if args.size() >= 3 else "0"]
		"EventDirector.turn_active_event":
			var d := int(args[0]) if args.size() >= 1 else 1
			return "Turn Event %s" % ("Right" if d >= 0 else "Left")
		"EventDirector.move_active_event":
			var f := int(args[0]) & 3 if args.size() >= 1 else 2
			return "Move Event %s x%s (speed %s)" % [FACING_NAMES[f], args[1] if args.size() >= 2 else "1", args[2] if args.size() >= 3 else "0"]
		"EventDirector.move_active_event_to":
			return "Move Event To %s (speed %s)" % [args[0] if args.size() >= 1 else "", args[1] if args.size() >= 2 else "0"]
		"EventDirector.flash_active_event":
			return "Flash Event (%s frames)" % (args[0] if args.size() >= 1 else "10")
		"EventDirector.set_active_event_gfx":
			var st := _unquote_gd(args[0]) if args.size() >= 1 else "none"
			var sid := int(args[1]) if args.size() >= 2 else 0
			var sf := _unquote_gd(args[2]) if args.size() >= 3 else ""
			return "Set Event Graphic: %s #%d (%s)" % [st, sid, sf if not sf.is_empty() else "-"]
		"PartyCaterpillar.set_party_display_mode":
			var mode := int(args[0]) if args.size() >= 1 else 0
			var label := "Disappear" if mode == 1 else ("Ghost" if mode == 2 else "Default")
			return "Party Display: %s" % label
		"PartyCaterpillar.flash_party":
			return "Flash Party (%s/10 s)" % (args[0] if args.size() >= 1 else "10")
		"PartyCaterpillar.set_hero_gfx":
			var hid := int(args[0]) if args.size() >= 1 else 1
			return "Set Hero Graphic: %s -> Sprite #%s (Pal %s)" % [String(_heroes_by_id.get(hid, "Hero#%d" % hid)), args[1] if args.size() >= 2 else "0", args[2] if args.size() >= 3 else "0"]
		"PartyCaterpillar.set_leader_facing":
			var f := int(args[0]) & 3 if args.size() >= 1 else 2
			return "Set Hero Facing: %s" % FACING_NAMES[f]
		"PartyCaterpillar.step_sequence":
			var f := int(args[0]) & 3 if args.size() >= 1 else 2
			return "Step Hero %s x%s" % [FACING_NAMES[f], args[1] if args.size() >= 2 else "1"]
		"PartyCaterpillar.move_party_to":
			return "Move Party To %s" % (args[0] if args.size() >= 1 else "")
		"PartyCaterpillar.gather_party":
			return "Gather Party"
		"ScreenFX.wait_psx_frames":
			var fr := int(args[0]) if args.size() >= 1 else 0
			return "Wait %d tenths (%.1fs)" % [fr, float(fr) * 0.1]
		"ScreenFX.play_screen_effect":
			var sub := int(args[0]) if args.size() >= 1 else 0
			var ename := SCREEN_EFFECT_NAMES[sub] if (sub >= 0 and sub < SCREEN_EFFECT_NAMES.size()) else ("Effect#%d" % sub)
			return "Screen Effect: %s (SFX %s, Target %s)" % [ename, args[1] if args.size() >= 2 else "0", args[2] if args.size() >= 3 else "0"]
		"ScreenFX.fade_to_black":
			return "Fade Screen Out (%ss)" % (args[0] if args.size() >= 1 else "1.0")
		"ScreenFX.flash_screen":
			return "Flash Screen"
		"ScreenFX.swing_screen":
			return "Swing Screen"
		"ScreenFX.shift_camera":
			var d := int(args[0]) & 3 if args.size() >= 1 else 0
			return "Shift Camera %s x%s" % [FACING_NAMES[d], args[1] if args.size() >= 2 else "0"]
		"ScreenFX.reset_camera_shift":
			return "Default Camera Position"
		"ScreenFX.change_color":
			var fade_str := "Fade" if (args.size() >= 5 and args[4] == "true") else "Instant"
			return "Change Color (%s): mask=%s RGB=(%s,%s,%s)" % [fade_str, args[0] if args.size() >= 1 else "7", args[1] if args.size() >= 2 else "128", args[2] if args.size() >= 3 else "128", args[3] if args.size() >= 4 else "128"]
		"ScreenFX.default_color":
			return "Default Color (%s)" % ("Fade" if (args.size() >= 1 and args[0] == "true") else "Instant")
		"AudioDirector.play_bgm":
			var bgm_id := int(args[0]) if args.size() >= 1 else 0
			return "Stop BGM" if bgm_id <= 0 else ("Play BGM #%d" % bgm_id)
		"AudioDirector.play_sfx":
			return "Play SFX #%s (pitch %s)" % [args[0] if args.size() >= 1 else "0", args[1] if args.size() >= 2 else "10"]
		"AudioDirector.restore_map_bgm":
			return "Restore Map BGM"
		"AudioDirector.recall_bgm":
			return "Recall Saved BGM"
		"AudioDirector.set_bgm_volume_level":
			return "Set BGM Volume Level %s" % (args[0] if args.size() >= 1 else "9")
		"AudioDirector.set_bgm_tempo_index":
			var t_count := DEFAULT_BGM_TEMPO_PCT.size()
			var default_idx := t_count >> 1
			var raw_idx := int(args[0]) if args.size() >= 1 else default_idx
			var eff_idx := raw_idx if (raw_idx >= 0 and raw_idx < t_count) else default_idx
			return "Set BGM Tempo %d/%d (%d%%)" % [eff_idx + 1, t_count, DEFAULT_BGM_TEMPO_PCT[eff_idx]]
		"AudioDirector.set_bgm_reverb":
			return "Set BGM Reverb type=%s depth=%s" % [args[0] if args.size() >= 1 else "0", args[1] if args.size() >= 2 else "0"]
	return line


func _build_flag_tooltip_for_line(code_text: String) -> String:
	if _flag_registry == null:
		return ""
	var lp := code_text.find("(")
	var rp := code_text.rfind(")")
	if lp < 0 or rp <= lp:
		return ""
	var callee := code_text.substr(0, lp).strip_edges()
	var args := _split_top_level_args(code_text.substr(lp + 1, rp - lp - 1))
	if args.is_empty():
		return ""
	if callee == "GameRegistry.set_switch" or callee == "GameRegistry.set_switch_range":
		var sid := _resolve_id_arg(args[0], -1)
		return _format_flag_info(sid, false, true, false) if sid > 0 else ""
	if callee == "GameRegistry.set_treasure_switch":
		var tid := _resolve_id_arg(args[0], -1)
		return _format_flag_info(tid, true, true, false) if tid > 0 else ""
	return ""


func _split_top_level_args(args_str: String) -> Array[String]:
	var out: Array[String] = []
	var cur := ""
	var depth := 0
	var in_quote := false
	var escape := false
	for i in range(args_str.length()):
		var ch := args_str[i]
		if escape:
			cur += ch
			escape = false
			continue
		if in_quote:
			cur += ch
			if ch == "\\":
				escape = true
			elif ch == "\"":
				in_quote = false
			continue
		if ch == "\"":
			in_quote = true
			cur += ch
		elif ch == "(" or ch == "[" or ch == "{":
			depth += 1
			cur += ch
		elif ch == ")" or ch == "]" or ch == "}":
			depth = maxi(0, depth - 1)
			cur += ch
		elif ch == "," and depth == 0:
			out.append(cur.strip_edges())
			cur = ""
		else:
			cur += ch
	var tail := cur.strip_edges()
	if not tail.is_empty():
		out.append(tail)
	return out


func _unquote_gd(expr: String) -> String:
	var s := expr.strip_edges()
	if s.length() >= 2 and s.begins_with("\"") and s.ends_with("\""):
		s = s.substr(1, s.length() - 2)
	return s.replace("\\n", "\n").replace("\\\"", "\"").replace("\\\\", "\\")


func _parse_int_array(expr: String) -> PackedInt32Array:
	var res := PackedInt32Array()
	var s := expr.strip_edges()
	if s.begins_with("[") and s.ends_with("]"):
		s = s.substr(1, s.length() - 2)
	for tok in s.split(","):
		var t := tok.strip_edges()
		if not t.is_empty() and t.is_valid_int():
			res.append(int(t))
	return res


func _format_string_array_preview(expr: String) -> String:
	var s := expr.strip_edges()
	if s.begins_with("[") and s.ends_with("]"):
		s = s.substr(1, s.length() - 2)
	var parts := PackedStringArray()
	for raw_tok in _split_top_level_args(s):
		parts.append("\"" + _unquote_gd(raw_tok) + "\"")
	return ", ".join(parts)


func _join_id_names(ids: PackedInt32Array, dict: Dictionary, prefix: String) -> String:
	var names := PackedStringArray()
	for id_val in ids:
		names.append("%s (#%d)" % [String(dict.get(id_val, prefix + str(id_val))), id_val])
	return ", ".join(names)


func _on_filter_changed(_new_text: String) -> void:
	_rebuild_event_list()


func _on_refresh_pressed() -> void:
	_EditorCacheScript.invalidate_shared()
	_ensure_db_loaded(true)
	cache_refresh_requested.emit()
	_last_list_map_root = null
	_cached_source_len = -1
	if _map_script != null:
		_map_script.reload(true)
	if _map_root != null:
		inspect_context(_map_root, _selected_event_idx, _selected_is_intro)


static func _collect_scene_event_entries(map_root: Node) -> Array[Dictionary]:
	var indexed: Array[Dictionary] = []
	var unindexed: Array[Dictionary] = []
	var seen: Dictionary = {}
	var containers: Array[Node] = []
	var ev_root := map_root.get_node_or_null("Events")
	if ev_root != null:
		containers.append(ev_root)
	containers.append(map_root)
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


func _on_event_list_selected(row_idx: int) -> void:
	if _updating_ui:
		return
	if row_idx < 0 or row_idx >= _filtered_entries.size():
		return
	var entry := _filtered_entries[row_idx]
	_selected_is_intro = bool(entry.get("is_intro", false))
	_selected_event_idx = int(entry.get("event_index", -1))
	_selected_page_tab = 0
	_refresh_page_detail(true)
	if not _selected_is_intro and _map_root != null and _selected_event_idx >= 0 and _selected_event_idx < _event_defs.size():
		var target_node: Node = _event_nodes_by_idx.get(_selected_event_idx, null) as Node
		if target_node == null or not is_instance_valid(target_node):
			var ev: Dictionary = _event_defs[_selected_event_idx]
			var eid := int(ev.get("event_id", _selected_event_idx))
			var events_node := _map_root.get_node_or_null("Events")
			if events_node != null:
				target_node = events_node.get_node_or_null("Ev_%03d_ID%03d" % [_selected_event_idx, eid])
		if target_node != null and is_instance_valid(target_node):
			select_node_requested.emit(target_node)


func _on_page_tab_changed(tab_idx: int) -> void:
	if _updating_ui or tab_idx < 0 or tab_idx == _selected_page_tab:
		return
	_selected_page_tab = tab_idx
	_refresh_page_detail(false)


func _on_mode_toggled(pressed: bool) -> void:
	if _updating_ui:
		return
	_readable_mode = pressed
	_refresh_page_detail(false)


func _on_open_script_pressed() -> void:
	if _map_script != null:
		open_script_requested.emit(_map_script, _current_func_line)


func _on_jump_map_pressed() -> void:
	if not _jump_target_scene_path.is_empty():
		open_scene_requested.emit(_jump_target_scene_path)


func _on_tree_item_activated() -> void:
	if _map_script == null:
		return
	var sel := _cmd_tree.get_selected()
	if sel == null:
		return
	var line_meta: Variant = sel.get_metadata(0)
	var line_num := int(line_meta) if line_meta != null else _current_func_line
	open_script_requested.emit(_map_script, line_num)
