@tool
extends EditorInspectorPlugin
## Custom EditorInspectorPlugin providing smart pickers for flags/switches, maps,
## SFX/BGM (with inline editor audio auditioning), and visual sprite thumbnails.
## Intentionally has no global class_name so non-editor export builds never register it.

signal open_scene_requested(scene_path: String)
signal sync_database_requested()

const _ShinbunEvent := preload("res://addons/shinbun_runtime/nodes/ShinbunEvent.gd")
const _ShinbunEventPage := preload("res://addons/shinbun_runtime/resources/ShinbunEventPage.gd")
const _EventCondition := preload("res://addons/shinbun_runtime/resources/EventCondition.gd")
const _EncounterZone2D := preload("res://addons/shinbun_runtime/nodes/EncounterZone2D.gd")
const _FlagListener := preload("res://addons/shinbun_runtime/nodes/FlagListener.gd")
const _PhysicsTriggerBridge := preload("res://addons/shinbun_runtime/nodes/PhysicsTriggerBridge.gd")
const _AnimationCutsceneHook := preload("res://addons/shinbun_runtime/nodes/AnimationCutsceneHook.gd")
const _SystemDatabaseResource := preload("res://addons/shinbun_runtime/resources/SystemDatabaseResource.gd")
const _SpritePreviewHelper := preload("res://addons/shinbun_runtime/editor/SpritePreviewHelper.gd")
const _EditorCacheScript := preload("res://addons/shinbun_runtime/editor/ShinbunEditorCache.gd")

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
]

const SFX_PITCH_PROPS: Dictionary = {
	"warp_sfx_id": "warp_sfx_pitch",
	"open_sfx_id": "open_sfx_pitch",
	"save_sfx_id": "save_sfx_pitch",
}

const BGM_ALLOW_NEGATIVE: Dictionary = {
	"battle_bgm_id": false,
	"exit_bgm_id": false,
	"shop_bgm_id": true,
	"inn_bgm_id": true,
}

const SPRITE_TRIPLETS: Dictionary = {
	"sprite_file": {
		"type_property": "sprite_type",
		"id_property": "sprite_id",
		"file_property": "sprite_file",
		"facing_property": "initial_facing",
	},
	"closed_sprite_file": {
		"type_property": "closed_sprite_type",
		"id_property": "closed_sprite_id",
		"file_property": "closed_sprite_file",
		"facing_property": "closed_facing",
	},
	"opened_sprite_file": {
		"type_property": "opened_sprite_type",
		"id_property": "opened_sprite_id",
		"file_property": "opened_sprite_file",
		"facing_property": "opened_facing",
	},
}

var _cache: RefCounted = null
var _audio_previewer: Node = null


func configure(cache: RefCounted, audio_previewer: Node) -> void:
	_cache = cache
	_audio_previewer = audio_previewer


static func is_supported_object(object: Object) -> bool:
	if object == null:
		return false
	return (
		object is _ShinbunEvent
		or object is _ShinbunEventPage
		or object is _EventCondition
		or object is _EncounterZone2D
		or object is _FlagListener
		or object is _PhysicsTriggerBridge
		or object is _AnimationCutsceneHook
	)


static func classify_property(object: Object, type: Variant.Type, name: String) -> Dictionary:
	if not is_supported_object(object):
		return {}

	if type == TYPE_STRING and FLAG_KEY_PROPS.has(name):
		return {"kind": "flag_key", "namespace": ""}

	if type == TYPE_INT:
		if name == "treasure_switch_id":
			return {"kind": "switch_id", "namespace": "treasure"}
		if SWITCH_ID_PROPS.has(name):
			var ns := "switch"
			if object is _FlagListener and int(object.get("source_mode")) == 2:
				ns = "treasure"
			return {"kind": "switch_id", "namespace": ns}
		if name == "target_map_id":
			return {"kind": "map_id"}
		if name == "field_id":
			return {"kind": "field_id"}
		if SFX_PITCH_PROPS.has(name):
			return {"kind": "sfx_id", "pitch_property": String(SFX_PITCH_PROPS[name])}
		if BGM_ALLOW_NEGATIVE.has(name):
			return {"kind": "bgm_id", "allow_negative_none": bool(BGM_ALLOW_NEGATIVE[name])}

	if type == TYPE_STRING and SPRITE_TRIPLETS.has(name):
		if object is _ShinbunEvent or object is _ShinbunEventPage:
			var spec := (SPRITE_TRIPLETS[name] as Dictionary).duplicate()
			spec["kind"] = "sprite"
			return spec

	return {}


func _can_handle(object: Object) -> bool:
	return is_supported_object(object) or (object is _SystemDatabaseResource)


func _parse_begin(object: Object) -> void:
	if not (object is _SystemDatabaseResource):
		return
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	var hb := HBoxContainer.new()
	margin.add_child(hb)
	var lbl := Label.new()
	lbl.text = "Shinbun Database"
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(lbl)
	var sync_btn := Button.new()
	sync_btn.text = "Sync Database Resources"
	sync_btn.tooltip_text = "Scan resources/{heroes,classes,items,magics,monsters}/ and scenes/maps/ to register new .tres assets and maps."
	sync_btn.pressed.connect(func(): sync_database_requested.emit())
	hb.add_child(sync_btn)
	add_custom_control(margin)


func _parse_property(
	object: Object,
	type: Variant.Type,
	name: String,
	_hint_type: PropertyHint,
	_hint_string: String,
	_usage_flags: int,
	_wide: bool
) -> bool:
	var info := classify_property(object, type, name)
	if info.is_empty():
		return false
	var active_cache: RefCounted = _cache if _cache != null else _EditorCacheScript.get_shared()
	var kind := String(info.get("kind", ""))
	match kind:
		"flag_key", "switch_id":
			var fp := FlagPickerProperty.new()
			fp.setup(active_cache, kind, String(info.get("namespace", "")))
			add_property_editor(name, fp)
			return true
		"map_id", "field_id":
			var mp := MapPickerProperty.new()
			mp.setup(active_cache, kind, Callable(self, "_emit_open_scene_requested"))
			add_property_editor(name, mp)
			return true
		"sfx_id", "bgm_id":
			var ap := AudioPickerProperty.new()
			ap.setup(active_cache, _audio_previewer, kind, info)
			add_property_editor(name, ap)
			return true
		"sprite":
			var sp := SpritePickerProperty.new()
			sp.setup(active_cache, info)
			add_property_editor(name, sp)
			return true
	return false


func _emit_open_scene_requested(scene_path: String) -> void:
	if not scene_path.is_empty():
		open_scene_requested.emit(scene_path)


# ---------------------------------------------------------------------------
# 1. Flag & Switch Picker
# ---------------------------------------------------------------------------

class FlagPickerProperty extends EditorProperty:
	var _cache: RefCounted = null
	var _mode: String = "flag_key"
	var _namespace_filter: String = ""
	var _updating: bool = false

	var _row: HBoxContainer = null
	var _pick_btn: Button = null
	var _clear_btn: Button = null
	var _popup: PopupPanel = null
	var _search_edit: LineEdit = null
	var _ns_option: OptionButton = null
	var _list: ItemList = null
	var _custom_edit: LineEdit = null
	var _id_spin: SpinBox = null
	var _filtered_flags: Array[Dictionary] = []

	func setup(cache: RefCounted, mode: String, namespace_filter: String) -> void:
		_cache = cache
		_mode = mode
		_namespace_filter = namespace_filter
		_build_ui()

	func _build_ui() -> void:
		_row = HBoxContainer.new()
		_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(_row)

		_pick_btn = Button.new()
		_pick_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_pick_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_pick_btn.clip_text = true
		_pick_btn.pressed.connect(_open_popup)
		_row.add_child(_pick_btn)
		add_focusable(_pick_btn)

		_clear_btn = Button.new()
		_clear_btn.text = "×"
		_clear_btn.tooltip_text = "Clear"
		_clear_btn.pressed.connect(_on_clear_pressed)
		_row.add_child(_clear_btn)

		_popup = PopupPanel.new()
		_popup.size = Vector2i(420, 340)
		add_child(_popup)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_popup.add_child(vb)

		var filter_hb := HBoxContainer.new()
		vb.add_child(filter_hb)

		_search_edit = LineEdit.new()
		_search_edit.placeholder_text = "Search flag key, ID, scope, description..."
		_search_edit.clear_button_enabled = true
		_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_search_edit.text_changed.connect(func(_t: String): _rebuild_list())
		filter_hb.add_child(_search_edit)

		_ns_option = OptionButton.new()
		_ns_option.add_item("All", 0)
		_ns_option.add_item("Switch", 1)
		_ns_option.add_item("Treasure", 2)
		_ns_option.add_item("Custom", 3)
		if _namespace_filter == "treasure":
			_ns_option.selected = 2
		elif _namespace_filter == "switch":
			_ns_option.selected = 1
		elif _namespace_filter == "custom":
			_ns_option.selected = 3
		else:
			_ns_option.selected = 0
		_ns_option.item_selected.connect(func(_i: int): _rebuild_list())
		filter_hb.add_child(_ns_option)

		_list = ItemList.new()
		_list.custom_minimum_size = Vector2(396.0, 220.0)
		_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_list.item_activated.connect(_on_item_chosen)
		_list.item_selected.connect(_on_item_selected)
		vb.add_child(_list)

		var bottom_hb := HBoxContainer.new()
		vb.add_child(bottom_hb)

		if _mode == "flag_key":
			var lbl := Label.new()
			lbl.text = "Custom:"
			bottom_hb.add_child(lbl)
			_custom_edit = LineEdit.new()
			_custom_edit.placeholder_text = "quest.my_new_flag"
			_custom_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_custom_edit.text_submitted.connect(func(txt: String): _commit_value(txt.strip_edges()); _popup.hide())
			bottom_hb.add_child(_custom_edit)
			var set_btn := Button.new()
			set_btn.text = "Set"
			set_btn.pressed.connect(func():
				_commit_value(_custom_edit.text.strip_edges())
				_popup.hide()
			)
			bottom_hb.add_child(set_btn)
		else:
			var lbl_id := Label.new()
			lbl_id.text = "ID:"
			bottom_hb.add_child(lbl_id)
			_id_spin = SpinBox.new()
			_id_spin.min_value = 0
			_id_spin.max_value = 99999
			_id_spin.step = 1
			_id_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bottom_hb.add_child(_id_spin)
			var apply_btn := Button.new()
			apply_btn.text = "Set ID"
			apply_btn.pressed.connect(func():
				_commit_value(int(_id_spin.value))
				_popup.hide()
			)
			bottom_hb.add_child(apply_btn)

	func _exit_tree() -> void:
		if _popup != null and is_instance_valid(_popup):
			_popup.hide()

	func _update_property() -> void:
		var obj := get_edited_object()
		if obj == null or _pick_btn == null:
			return
		_updating = true
		var val: Variant = obj.get(get_edited_property())
		if _mode == "flag_key":
			var fkey := String(val) if val != null else ""
			if fkey.is_empty():
				_pick_btn.text = "(none)"
				_pick_btn.tooltip_text = "Click to pick a registered flag or enter a custom flag key."
				_clear_btn.disabled = true
			else:
				var entry: Dictionary = _cache.get_flag_by_key(fkey) if _cache != null else {}
				if not entry.is_empty():
					var scope := String(entry.get("scope", ""))
					var desc := String(entry.get("description", "")).strip_edges()
					_pick_btn.text = "[%s] %s" % [scope, fkey] if not scope.is_empty() else fkey
					_pick_btn.tooltip_text = ("%s (#%d) — %s" % [fkey, int(entry.get("id", -1)), desc]) if not desc.is_empty() else ("%s (#%d)" % [fkey, int(entry.get("id", -1))])
				else:
					_pick_btn.text = "[custom] %s" % fkey
					_pick_btn.tooltip_text = "Custom flag key (not in flag_registry.tres)"
				_clear_btn.disabled = false
		else:
			var fid := int(val) if val != null else 0
			var is_tr := (_namespace_filter == "treasure")
			if fid <= 0:
				_pick_btn.text = "0 — (none)"
				_pick_btn.tooltip_text = "Click to pick a switch or treasure flag."
				_clear_btn.disabled = true
			else:
				var entry2: Dictionary = _cache.get_flag_by_id(fid, is_tr) if _cache != null else {}
				if not entry2.is_empty():
					var key2 := String(entry2.get("key", ""))
					var scope2 := String(entry2.get("scope", ""))
					var desc2 := String(entry2.get("description", "")).strip_edges()
					_pick_btn.text = "#%d [%s] %s" % [fid, scope2, key2]
					_pick_btn.tooltip_text = desc2 if not desc2.is_empty() else key2
				else:
					_pick_btn.text = ("Treasure #%d" % fid) if is_tr else ("Switch #%d" % fid)
					_pick_btn.tooltip_text = "Unregistered %s ID" % ("treasure" if is_tr else "switch")
				_clear_btn.disabled = false
		_updating = false

	func _open_popup() -> void:
		var obj := get_edited_object()
		if obj == null or _popup == null:
			return
		if _custom_edit != null:
			var cur_s: Variant = obj.get(get_edited_property())
			_custom_edit.text = String(cur_s) if cur_s != null else ""
		if _id_spin != null:
			var cur_i: Variant = obj.get(get_edited_property())
			_id_spin.value = float(int(cur_i) if cur_i != null else 0)
		_rebuild_list()
		ShinbunInspectorPopupUtil.popup_below(_pick_btn, _popup, Vector2i(420, 340))
		if _search_edit != null:
			_search_edit.grab_focus()

	func _active_ns_filter() -> String:
		if _ns_option == null:
			return ""
		match _ns_option.selected:
			1:
				return "switch"
			2:
				return "treasure"
			3:
				return "custom"
		return ""

	func _rebuild_list() -> void:
		if _list == null:
			return
		_list.clear()
		_filtered_flags = _cache.filter_flags(_search_edit.text if _search_edit != null else "", _active_ns_filter()) if _cache != null else []
		for i in range(_filtered_flags.size()):
			var e := _filtered_flags[i]
			var fid := int(e.get("id", -1))
			var fkey := String(e.get("key", ""))
			var fscope := String(e.get("scope", ""))
			var fns := String(e.get("flag_namespace", "switch"))
			var desc := String(e.get("description", "")).strip_edges()
			var prefix := "T#" if fns == "treasure" else "S#"
			var label := "%s%d [%s] %s" % [prefix, fid, fscope, fkey]
			if not desc.is_empty():
				label += " — %s" % desc
			_list.add_item(label)
			if not desc.is_empty():
				_list.set_item_tooltip(i, desc)

	func _on_item_selected(index: int) -> void:
		if index < 0 or index >= _filtered_flags.size():
			return
		var e := _filtered_flags[index]
		if _custom_edit != null:
			_custom_edit.text = String(e.get("key", ""))
		if _id_spin != null:
			_id_spin.value = float(int(e.get("id", 0)))

	func _on_item_chosen(index: int) -> void:
		if index < 0 or index >= _filtered_flags.size():
			return
		var e := _filtered_flags[index]
		if _mode == "flag_key":
			_commit_value(String(e.get("key", "")))
		else:
			_commit_value(int(e.get("id", 0)))
		_popup.hide()

	func _on_clear_pressed() -> void:
		if _mode == "flag_key":
			_commit_value("")
		else:
			_commit_value(0)

	func _commit_value(new_val: Variant) -> void:
		if _updating:
			return
		emit_changed(get_edited_property(), new_val)
		_update_property()


# ---------------------------------------------------------------------------
# 2. Map & Field Map Picker
# ---------------------------------------------------------------------------

class MapPickerProperty extends EditorProperty:
	var _cache: RefCounted = null
	var _mode: String = "map_id"
	var _open_scene_cb: Callable
	var _updating: bool = false

	var _pick_btn: Button = null
	var _open_btn: Button = null
	var _popup: PopupPanel = null
	var _search_edit: LineEdit = null
	var _list: ItemList = null
	var _id_spin: SpinBox = null
	var _filtered_entries: Array[Dictionary] = []
	var _current_scene_path: String = ""

	func setup(cache: RefCounted, mode: String, open_scene_cb: Callable) -> void:
		_cache = cache
		_mode = mode
		_open_scene_cb = open_scene_cb
		_build_ui()

	func _build_ui() -> void:
		var hb := HBoxContainer.new()
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(hb)

		_pick_btn = Button.new()
		_pick_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_pick_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_pick_btn.clip_text = true
		_pick_btn.pressed.connect(_open_popup)
		hb.add_child(_pick_btn)
		add_focusable(_pick_btn)

		if _mode == "map_id":
			_open_btn = Button.new()
			_open_btn.text = "↗"
			_open_btn.tooltip_text = "Open target Map scene"
			_open_btn.disabled = true
			_open_btn.pressed.connect(_on_open_map_pressed)
			hb.add_child(_open_btn)

		_popup = PopupPanel.new()
		_popup.size = Vector2i(360, 320)
		add_child(_popup)

		var vb := VBoxContainer.new()
		_popup.add_child(vb)

		_search_edit = LineEdit.new()
		_search_edit.placeholder_text = "Search maps..." if _mode == "map_id" else "Search field maps..."
		_search_edit.clear_button_enabled = true
		_search_edit.text_changed.connect(func(_t: String): _rebuild_list())
		vb.add_child(_search_edit)

		_list = ItemList.new()
		_list.custom_minimum_size = Vector2(336.0, 210.0)
		_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_list.item_activated.connect(_on_item_chosen)
		_list.item_selected.connect(func(idx: int):
			if idx >= 0 and idx < _filtered_entries.size() and _id_spin != null:
				var id_key := "map_id" if _mode == "map_id" else "field_id"
				_id_spin.value = float(int(_filtered_entries[idx].get(id_key, 0)))
		)
		vb.add_child(_list)

		var bot := HBoxContainer.new()
		vb.add_child(bot)
		var lbl := Label.new()
		lbl.text = "ID:"
		bot.add_child(lbl)
		_id_spin = SpinBox.new()
		_id_spin.min_value = 0
		_id_spin.max_value = 999
		_id_spin.step = 1
		_id_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bot.add_child(_id_spin)
		var set_btn := Button.new()
		set_btn.text = "Set"
		set_btn.pressed.connect(func():
			_commit_id(int(_id_spin.value))
			_popup.hide()
		)
		bot.add_child(set_btn)

	func _exit_tree() -> void:
		if _popup != null and is_instance_valid(_popup):
			_popup.hide()

	func _update_property() -> void:
		var obj := get_edited_object()
		if obj == null or _pick_btn == null:
			return
		_updating = true
		var cur_id := int(obj.get(get_edited_property())) if obj.get(get_edited_property()) != null else 0
		if _mode == "map_id":
			var entry: Dictionary = _cache.get_map_by_id(cur_id) if _cache != null else {}
			_pick_btn.text = String(entry.get("display_label", "#%02d" % cur_id)) if not entry.is_empty() else ("#%02d" % cur_id)
			_current_scene_path = String(entry.get("scene_path", ""))
			_pick_btn.tooltip_text = _current_scene_path if not _current_scene_path.is_empty() else "Map scene not found"
			if _open_btn != null:
				_open_btn.disabled = _current_scene_path.is_empty()
		else:
			var fentry: Dictionary = _cache.get_field_map_by_id(cur_id) if _cache != null else {}
			_pick_btn.text = String(fentry.get("display_label", "#%02d" % cur_id)) if not fentry.is_empty() else ("#%02d" % cur_id)
			_pick_btn.tooltip_text = "Field map #%d" % cur_id
		_updating = false

	func _open_popup() -> void:
		var obj := get_edited_object()
		if obj == null or _popup == null:
			return
		if _id_spin != null:
			_id_spin.value = float(int(obj.get(get_edited_property())) if obj.get(get_edited_property()) != null else 0)
		_rebuild_list()
		ShinbunInspectorPopupUtil.popup_below(_pick_btn, _popup, Vector2i(360, 320))
		if _search_edit != null:
			_search_edit.grab_focus()

	func _rebuild_list() -> void:
		if _list == null:
			return
		_list.clear()
		_filtered_entries.clear()
		var q := _search_edit.text.strip_edges().to_lower() if _search_edit != null else ""
		var source: Array[Dictionary] = []
		if _cache != null:
			source = _cache.get_maps() if _mode == "map_id" else _cache.get_field_maps()
		for e in source:
			var disp := String(e.get("display_label", ""))
			if q.is_empty() or disp.to_lower().contains(q):
				_filtered_entries.append(e)
				_list.add_item(disp)

	func _on_item_chosen(index: int) -> void:
		if index < 0 or index >= _filtered_entries.size():
			return
		var id_key := "map_id" if _mode == "map_id" else "field_id"
		_commit_id(int(_filtered_entries[index].get(id_key, 0)))
		_popup.hide()

	func _on_open_map_pressed() -> void:
		if not _current_scene_path.is_empty() and _open_scene_cb.is_valid():
			_open_scene_cb.call(_current_scene_path)

	func _commit_id(new_id: int) -> void:
		if _updating:
			return
		emit_changed(get_edited_property(), new_id)
		_update_property()


# ---------------------------------------------------------------------------
# 3. SFX & BGM Picker with Inline Auditioning
# ---------------------------------------------------------------------------

class AudioPickerProperty extends EditorProperty:
	var _cache: RefCounted = null
	var _previewer: Node = null
	var _mode: String = "sfx_id"
	var _pitch_property: String = ""
	var _allow_negative_none: bool = false
	var _updating: bool = false

	var _pick_btn: Button = null
	var _play_btn: Button = null
	var _popup: PopupPanel = null
	var _search_edit: LineEdit = null
	var _list: ItemList = null
	var _popup_play_btn: Button = null
	var _id_spin: SpinBox = null
	var _filtered_entries: Array[Dictionary] = []

	func setup(cache: RefCounted, previewer: Node, mode: String, info: Dictionary) -> void:
		_cache = cache
		_previewer = previewer
		_mode = mode
		_pitch_property = String(info.get("pitch_property", ""))
		_allow_negative_none = bool(info.get("allow_negative_none", false))
		_build_ui()
		if _previewer != null and _previewer.has_signal("playback_state_changed"):
			if not _previewer.is_connected("playback_state_changed", _on_playback_state_changed):
				_previewer.connect("playback_state_changed", _on_playback_state_changed)

	func _exit_tree() -> void:
		if _previewer != null and is_instance_valid(_previewer) and _previewer.has_signal("playback_state_changed"):
			if _previewer.is_connected("playback_state_changed", _on_playback_state_changed):
				_previewer.disconnect("playback_state_changed", _on_playback_state_changed)
		if _popup != null and is_instance_valid(_popup):
			_popup.hide()

	func _build_ui() -> void:
		var hb := HBoxContainer.new()
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(hb)

		_pick_btn = Button.new()
		_pick_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_pick_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_pick_btn.clip_text = true
		_pick_btn.pressed.connect(_open_popup)
		hb.add_child(_pick_btn)
		add_focusable(_pick_btn)

		_play_btn = Button.new()
		_play_btn.text = "▶"
		_play_btn.tooltip_text = "Preview audio"
		_play_btn.pressed.connect(_on_toggle_preview)
		hb.add_child(_play_btn)

		_popup = PopupPanel.new()
		_popup.size = Vector2i(390, 320)
		add_child(_popup)

		var vb := VBoxContainer.new()
		_popup.add_child(vb)

		_search_edit = LineEdit.new()
		_search_edit.placeholder_text = "Search SFX..." if _mode == "sfx_id" else "Search BGM..."
		_search_edit.clear_button_enabled = true
		_search_edit.text_changed.connect(func(_t: String): _rebuild_list())
		vb.add_child(_search_edit)

		_list = ItemList.new()
		_list.custom_minimum_size = Vector2(366.0, 210.0)
		_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_list.item_activated.connect(_on_item_chosen)
		_list.item_selected.connect(func(idx: int):
			if idx >= 0 and idx < _filtered_entries.size() and _id_spin != null:
				_id_spin.value = float(int(_filtered_entries[idx].get("id", 0)))
		)
		vb.add_child(_list)

		var bot := HBoxContainer.new()
		vb.add_child(bot)

		_popup_play_btn = Button.new()
		_popup_play_btn.text = "▶"
		_popup_play_btn.tooltip_text = "Audition selected entry"
		_popup_play_btn.pressed.connect(_on_popup_preview_pressed)
		bot.add_child(_popup_play_btn)

		_id_spin = SpinBox.new()
		_id_spin.min_value = -1 if _allow_negative_none else 0
		_id_spin.max_value = 999
		_id_spin.step = 1
		_id_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bot.add_child(_id_spin)

		var set_btn := Button.new()
		set_btn.text = "Set"
		set_btn.pressed.connect(func():
			_commit_id(int(_id_spin.value))
			_popup.hide()
		)
		bot.add_child(set_btn)

	func _audio_kind() -> String:
		return "sfx" if _mode == "sfx_id" else "bgm"

	func _current_id() -> int:
		var obj := get_edited_object()
		if obj == null:
			return -1 if _allow_negative_none else 0
		var v: Variant = obj.get(get_edited_property())
		return int(v) if v != null else 0

	func _current_pitch_index() -> int:
		if _pitch_property.is_empty():
			return 10
		var obj := get_edited_object()
		if obj == null:
			return 10
		var v: Variant = obj.get(_pitch_property)
		return int(v) if v != null else 10

	func _update_play_button_state() -> void:
		if _play_btn == null:
			return
		var cur_id := _current_id()
		var playing_mine := false
		if _previewer != null and is_instance_valid(_previewer) and _previewer.has_method("is_auditioning"):
			playing_mine = bool(_previewer.call("is_auditioning", _audio_kind(), cur_id))
		_play_btn.text = "■" if playing_mine else "▶"
		var has_playable := false
		if cur_id > 0 and _cache != null:
			var entry: Dictionary = _cache.get_sfx_by_id(cur_id) if _mode == "sfx_id" else _cache.get_bgm_by_id(cur_id)
			has_playable = bool(entry.get("has_playable", false))
		_play_btn.disabled = (not playing_mine) and (cur_id <= 0 or not has_playable or _previewer == null)

	func _on_playback_state_changed(_kind: String, _audio_id: int, _playing: bool) -> void:
		_update_play_button_state()

	func _update_property() -> void:
		var obj := get_edited_object()
		if obj == null or _pick_btn == null:
			return
		_updating = true
		var cur_id := _current_id()
		if (_allow_negative_none and cur_id < 0) or (not _allow_negative_none and cur_id <= 0):
			_pick_btn.text = "%d — (none)" % cur_id
			_pick_btn.tooltip_text = "No audio selected"
		elif cur_id == 0:
			_pick_btn.text = "0 — (stop / default)"
			_pick_btn.tooltip_text = "Stop or default audio"
		else:
			var entry: Dictionary = (_cache.get_sfx_by_id(cur_id) if _mode == "sfx_id" else _cache.get_bgm_by_id(cur_id)) if _cache != null else {}
			if not entry.is_empty():
				_pick_btn.text = String(entry.get("display_label", "#%d" % cur_id))
				var tip := String(entry.get("wav_path", "")) if _mode == "sfx_id" else (String(entry.get("ogg_path", "")) if not String(entry.get("ogg_path", "")).is_empty() else String(entry.get("spu_path", "")))
				_pick_btn.tooltip_text = tip
			else:
				_pick_btn.text = ("SFX #%03d" % cur_id) if _mode == "sfx_id" else ("BGM #%02d" % cur_id)
				_pick_btn.tooltip_text = "Not found in audio manifest"
		_update_play_button_state()
		_updating = false

	func _on_toggle_preview() -> void:
		if _previewer == null or not is_instance_valid(_previewer):
			return
		var cur_id := _current_id()
		if bool(_previewer.call("is_auditioning", _audio_kind(), cur_id)):
			_previewer.call("stop")
		elif _mode == "sfx_id":
			_previewer.call("play_sfx", cur_id, _current_pitch_index(), _cache)
		else:
			_previewer.call("play_bgm", cur_id, _cache)
		_update_play_button_state()

	func _on_popup_preview_pressed() -> void:
		if _previewer == null or not is_instance_valid(_previewer) or _id_spin == null:
			return
		var target_id := int(_id_spin.value)
		if target_id <= 0 or bool(_previewer.call("is_auditioning", _audio_kind(), target_id)):
			_previewer.call("stop")
		elif _mode == "sfx_id":
			_previewer.call("play_sfx", target_id, _current_pitch_index(), _cache)
		else:
			_previewer.call("play_bgm", target_id, _cache)
		_update_play_button_state()

	func _open_popup() -> void:
		if _popup == null:
			return
		if _id_spin != null:
			_id_spin.value = float(_current_id())
		_rebuild_list()
		ShinbunInspectorPopupUtil.popup_below(_pick_btn, _popup, Vector2i(390, 320))
		if _search_edit != null:
			_search_edit.grab_focus()

	func _rebuild_list() -> void:
		if _list == null:
			return
		_list.clear()
		_filtered_entries.clear()
		var q := _search_edit.text.strip_edges().to_lower() if _search_edit != null else ""
		var none_val := -1 if _allow_negative_none else 0
		if q.is_empty() or "none".contains(q):
			_filtered_entries.append({"id": none_val, "display_label": "%d — (none)" % none_val})
			_list.add_item("%d — (none)" % none_val)
		if _cache == null:
			return
		var src: Array[Dictionary] = _cache.get_sfx_entries() if _mode == "sfx_id" else _cache.get_bgm_entries()
		for e in src:
			var disp := String(e.get("display_label", ""))
			if q.is_empty() or disp.to_lower().contains(q):
				_filtered_entries.append(e)
				_list.add_item(disp)

	func _on_item_chosen(index: int) -> void:
		if index < 0 or index >= _filtered_entries.size():
			return
		_commit_id(int(_filtered_entries[index].get("id", 0)))
		_popup.hide()

	func _commit_id(new_id: int) -> void:
		if _updating:
			return
		if _previewer != null and is_instance_valid(_previewer) and bool(_previewer.call("is_playing")):
			_previewer.call("stop")
		emit_changed(get_edited_property(), new_id)
		_update_property()


# ---------------------------------------------------------------------------
# 4. Visual Sprite Thumbnail Grid Picker
# ---------------------------------------------------------------------------

class SpritePickerProperty extends EditorProperty:
	var _cache: RefCounted = null
	var _type_prop: String = "sprite_type"
	var _id_prop: String = "sprite_id"
	var _file_prop: String = "sprite_file"
	var _facing_prop: String = "initial_facing"
	var _updating: bool = false

	var _thumb_rect: TextureRect = null
	var _pick_btn: Button = null
	var _clear_btn: Button = null
	var _popup: PopupPanel = null
	var _cat_tabs: TabBar = null
	var _search_edit: LineEdit = null
	var _variants_check: CheckBox = null
	var _grid: GridContainer = null
	var _manual_edit: LineEdit = null

	func setup(cache: RefCounted, info: Dictionary) -> void:
		_cache = cache
		_type_prop = String(info.get("type_property", "sprite_type"))
		_id_prop = String(info.get("id_property", "sprite_id"))
		_file_prop = String(info.get("file_property", "sprite_file"))
		_facing_prop = String(info.get("facing_property", "initial_facing"))
		_build_ui()

	func _build_ui() -> void:
		var hb := HBoxContainer.new()
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(hb)

		_thumb_rect = TextureRect.new()
		_thumb_rect.custom_minimum_size = Vector2(24.0, 24.0)
		_thumb_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_thumb_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_thumb_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hb.add_child(_thumb_rect)

		_pick_btn = Button.new()
		_pick_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_pick_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_pick_btn.clip_text = true
		_pick_btn.pressed.connect(_open_popup)
		hb.add_child(_pick_btn)
		add_focusable(_pick_btn)

		_clear_btn = Button.new()
		_clear_btn.text = "×"
		_clear_btn.tooltip_text = "Clear sprite (set to none)"
		_clear_btn.pressed.connect(_on_clear_pressed)
		hb.add_child(_clear_btn)

		_popup = PopupPanel.new()
		_popup.size = Vector2i(460, 380)
		add_child(_popup)

		var vb := VBoxContainer.new()
		_popup.add_child(vb)

		_cat_tabs = TabBar.new()
		_cat_tabs.add_tab("All")
		_cat_tabs.add_tab("Builtin")
		_cat_tabs.add_tab("Custom")
		_cat_tabs.add_tab("Objects")
		_cat_tabs.tab_changed.connect(func(_i: int): _rebuild_grid())
		vb.add_child(_cat_tabs)

		var filter_hb := HBoxContainer.new()
		vb.add_child(filter_hb)

		_search_edit = LineEdit.new()
		_search_edit.placeholder_text = "Search sprites (name, id, file)..."
		_search_edit.clear_button_enabled = true
		_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_search_edit.text_changed.connect(func(_t: String): _rebuild_grid())
		filter_hb.add_child(_search_edit)

		_variants_check = CheckBox.new()
		_variants_check.text = "Variants"
		_variants_check.toggled.connect(func(_on: bool): _rebuild_grid())
		filter_hb.add_child(_variants_check)

		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(440.0, 250.0)
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vb.add_child(scroll)

		_grid = GridContainer.new()
		_grid.columns = 5
		_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(_grid)

		var bot := HBoxContainer.new()
		vb.add_child(bot)

		var none_btn := Button.new()
		none_btn.text = "None"
		none_btn.pressed.connect(func():
			_commit_sprite("none", 0, "")
			_popup.hide()
		)
		bot.add_child(none_btn)

		_manual_edit = LineEdit.new()
		_manual_edit.placeholder_text = "Manual sprite filename..."
		_manual_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_manual_edit.text_submitted.connect(func(txt: String):
			_apply_manual_filename(txt)
			_popup.hide()
		)
		bot.add_child(_manual_edit)

		var set_btn := Button.new()
		set_btn.text = "Set"
		set_btn.pressed.connect(func():
			_apply_manual_filename(_manual_edit.text)
			_popup.hide()
		)
		bot.add_child(set_btn)

	func _exit_tree() -> void:
		if _popup != null and is_instance_valid(_popup):
			_popup.hide()

	func _active_category() -> String:
		if _cat_tabs == null:
			return ""
		match _cat_tabs.current_tab:
			1:
				return "builtin_char"
			2:
				return "custom_char"
			3:
				return "map_object"
		return ""

	func _update_property() -> void:
		var obj := get_edited_object()
		if obj == null or _pick_btn == null:
			return
		_updating = true
		var sfile := String(obj.get(_file_prop)) if obj.get(_file_prop) != null else ""
		var stype := String(obj.get(_type_prop)) if obj.get(_type_prop) != null else "none"
		var sid := int(obj.get(_id_prop)) if obj.get(_id_prop) != null else 0
		var facing := int(obj.get(_facing_prop)) if obj.get(_facing_prop) != null else 2

		if sfile.strip_edges().is_empty() or stype == "none":
			_pick_btn.text = "(none)"
			_pick_btn.tooltip_text = "Click to browse sprites."
			_thumb_rect.texture = null
			_thumb_rect.flip_h = false
			_clear_btn.disabled = true
		else:
			var entry: Dictionary = _cache.find_sprite_entry(sfile, stype, sid) if _cache != null else {}
			if not entry.is_empty():
				_pick_btn.text = "%s (%s)" % [String(entry.get("display_label", sfile)), sfile]
			else:
				_pick_btn.text = sfile
			_pick_btn.tooltip_text = "%s #%d — %s" % [stype, sid, sfile]
			var prev := _SpritePreviewHelper.resolve_preview_data(stype, sfile, facing, sid, false)
			_thumb_rect.texture = _SpritePreviewHelper.make_inspector_texture(prev)
			_thumb_rect.flip_h = bool(prev.get("flip_h", false))
			_clear_btn.disabled = false
		_updating = false

	func _open_popup() -> void:
		var obj := get_edited_object()
		if obj == null or _popup == null:
			return
		if _manual_edit != null:
			var sf: Variant = obj.get(_file_prop)
			_manual_edit.text = String(sf) if sf != null else ""
		_rebuild_grid()
		ShinbunInspectorPopupUtil.popup_below(_pick_btn, _popup, Vector2i(460, 380))
		if _search_edit != null:
			_search_edit.grab_focus()

	func _rebuild_grid() -> void:
		if _grid == null:
			return
		for ch in _grid.get_children():
			ch.queue_free()
		if _cache == null:
			return
		var q := _search_edit.text if _search_edit != null else ""
		var include_vars := _variants_check.button_pressed if _variants_check != null else false
		var entries: Array[Dictionary] = _cache.filter_sprites(q, _active_category(), include_vars)
		for entry in entries:
			var stype := String(entry.get("sprite_type", "none"))
			var sid := int(entry.get("sprite_id", 0))
			var sfile := String(entry.get("file", ""))
			var disp := String(entry.get("display_label", sfile))

			var tile_btn := Button.new()
			tile_btn.custom_minimum_size = Vector2(78.0, 62.0)
			tile_btn.tooltip_text = "%s\n%s (%s #%d)" % [disp, sfile, stype, sid]
			tile_btn.pressed.connect(func():
				_commit_sprite(stype, sid, sfile)
				_popup.hide()
			)

			var cell_vb := VBoxContainer.new()
			cell_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
			cell_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cell_vb.alignment = BoxContainer.ALIGNMENT_CENTER
			tile_btn.add_child(cell_vb)

			var prev := _SpritePreviewHelper.resolve_preview_data(stype, sfile, 2, sid, false)
			var icon_rect := TextureRect.new()
			icon_rect.custom_minimum_size = Vector2(32.0, 32.0)
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon_rect.texture = _SpritePreviewHelper.make_inspector_texture(prev)
			cell_vb.add_child(icon_rect)

			var cap := Label.new()
			cap.text = disp
			cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cap.clip_text = true
			cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cap.add_theme_font_size_override("font_size", 9)
			cell_vb.add_child(cap)

			_grid.add_child(tile_btn)

	func _apply_manual_filename(raw_text: String) -> void:
		var fname := raw_text.strip_edges()
		if fname.is_empty():
			_commit_sprite("none", 0, "")
			return
		var obj := get_edited_object()
		var cur_type := String(obj.get(_type_prop)) if obj != null and obj.get(_type_prop) != null else "map_object"
		var cur_id := int(obj.get(_id_prop)) if obj != null and obj.get(_id_prop) != null else 0
		var entry: Dictionary = _cache.find_sprite_entry(fname) if _cache != null else {}
		if not entry.is_empty():
			_commit_sprite(String(entry["sprite_type"]), int(entry["sprite_id"]), String(entry["file"]))
		else:
			if cur_type == "none":
				cur_type = "map_object"
			_commit_sprite(cur_type, cur_id, fname)

	func _on_clear_pressed() -> void:
		_commit_sprite("none", 0, "")

	func _commit_sprite(new_type: String, new_id: int, new_file: String) -> void:
		if _updating:
			return
		emit_changed(_type_prop, new_type)
		emit_changed(_id_prop, new_id)
		emit_changed(_file_prop, new_file)
		_update_property()


class ShinbunInspectorPopupUtil extends RefCounted:
	static func popup_below(control: Control, popup: PopupPanel, popup_size: Vector2i) -> void:
		if control == null or popup == null:
			return
		var rect: Rect2 = control.get_global_rect()
		var win := control.get_window()
		var win_pos := win.position if win != null else Vector2i.ZERO
		var pos := Vector2i(win_pos.x + int(rect.position.x), win_pos.y + int(rect.end.y) + 2)
		if win != null:
			var screen_rect: Rect2i = DisplayServer.screen_get_usable_rect(win.current_screen)
			if screen_rect.size.x > 0 and screen_rect.size.y > 0:
				if pos.x + popup_size.x > screen_rect.end.x:
					pos.x = maxi(screen_rect.position.x, screen_rect.end.x - popup_size.x)
				if pos.y + popup_size.y > screen_rect.end.y:
					var above_y := win_pos.y + int(rect.position.y) - popup_size.y - 2
					pos.y = above_y if above_y >= screen_rect.position.y else maxi(screen_rect.position.y, screen_rect.end.y - popup_size.y)
		popup.popup(Rect2i(pos, popup_size))
