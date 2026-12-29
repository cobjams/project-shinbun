extends Node
## Modular Playtest Debug Menu & HUD controller owned by MenuStack.
## Automatically active when launched from the Godot Editor (or via Inspector override)
## and styled natively for the 312x204 PSX viewport.

const FACING_LETTERS: Array[String] = ["U", "R", "D", "L"]
const ITEM_FILTER_NAMES: Array[String] = ["All", "Weapon", "Armor", "Med", "Key"]
const SWITCH_TAB_NAMES: Array[String] = ["Near SW", "By Map", "All SW", "Treasures", "Vars", "Disabled"]
const WALK_SPEED_STEPS: Array[float] = [1.0, 2.0, 4.0]

var _menu: CanvasLayer = null
var _source: String = "pause"

# Navigation state
var _page: String = "root" # root | map_list | map_entries | party_list | hero_edit | skill_list | items | switches | battle_test | inspect_event
var _cursor: int = 0
var _root_cursor: int = 0
var _msg: String = ""

# Sub-page state
var _selected_map_id: int = 1
var _custom_warp_x: int = 1
var _custom_warp_y: int = 1
var _selected_hero_id: int = 1
var _item_filter_idx: int = 0
var _switch_tab_idx: int = 0
var _battle_selected_monsters: Array[int] = []
var _battle_bgm_id: int = 0

# Pending external action to execute after debug menu closes cleanly
var _pending_action: Dictionary = {}

# Compact HUD & toast controls (live inside MenuStack CanvasLayer)
var _hud_panel: PanelContainer = null
var _hud_label: Label = null
var _toast_panel: PanelContainer = null
var _toast_label: Label = null
var _toast_timer: float = 0.0
var _hud_refresh_accum: float = 0.0


func attach(menu_stack: CanvasLayer) -> void:
	_menu = menu_stack
	_build_hud_ui()
	if not GameRegistry.debug_state_changed.is_connected(_on_debug_state_changed):
		GameRegistry.debug_state_changed.connect(_on_debug_state_changed)
	refresh_hud_visibility()


func _build_hud_ui() -> void:
	if _menu == null or _hud_panel != null:
		return
	var hud_style := StyleBoxFlat.new()
	hud_style.bg_color = Color(0.03, 0.05, 0.09, 0.78)
	hud_style.border_color = Color(0.95, 0.78, 0.25, 0.85)
	hud_style.set_border_width_all(1)
	hud_style.content_margin_left = 4.0
	hud_style.content_margin_top = 2.0
	hud_style.content_margin_right = 4.0
	hud_style.content_margin_bottom = 2.0

	_hud_panel = PanelContainer.new()
	_hud_panel.name = "PlaytestDebugHUD"
	_hud_panel.position = Vector2(4.0, 4.0)
	_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.add_theme_stylebox_override("panel", hud_style)
	_hud_panel.visible = false
	_menu.add_child(_hud_panel)

	_hud_label = Label.new()
	_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_label.add_theme_font_size_override("font_size", 8)
	_hud_label.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0, 1.0))
	_hud_panel.add_child(_hud_label)

	var toast_style := hud_style.duplicate() as StyleBoxFlat
	toast_style.bg_color = Color(0.06, 0.08, 0.14, 0.90)
	_toast_panel = PanelContainer.new()
	_toast_panel.name = "PlaytestDebugToast"
	_toast_panel.position = Vector2(4.0, 182.0)
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_theme_stylebox_override("panel", toast_style)
	_toast_panel.visible = false
	_menu.add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_label.add_theme_font_size_override("font_size", 8)
	_toast_label.add_theme_color_override("font_color", Color(0.97, 0.86, 0.36, 1.0))
	_toast_panel.add_child(_toast_label)


func apply_theme() -> void:
	if _menu == null:
		return
	if _hud_label != null:
		_menu.call("apply_ui_font_to_label", _hud_label, 8, true, true)
	if _toast_label != null:
		_menu.call("apply_ui_font_to_label", _toast_label, 8, true, true)


func _on_debug_state_changed() -> void:
	refresh_hud_visibility()
	_refresh_hud_text()


func show_toast(text: String, duration_sec: float = 2.4) -> void:
	if _toast_panel == null or _toast_label == null:
		return
	_toast_label.text = text
	_toast_timer = maxf(0.5, duration_sec)
	_toast_panel.visible = GameRegistry.is_playtest_debug_available()
	var vp := _get_vp()
	_toast_panel.position = Vector2(4.0, maxf(4.0, vp.y - 22.0))


func tick(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_panel != null:
			_toast_panel.visible = false
	refresh_hud_visibility()
	if _hud_panel != null and _hud_panel.visible:
		_hud_refresh_accum += delta
		if _hud_refresh_accum >= 0.12:
			_hud_refresh_accum = 0.0
			_refresh_hud_text()


func refresh_hud_visibility() -> void:
	if _hud_panel == null or _menu == null:
		return
	var show_it: bool = (
		GameRegistry.is_playtest_debug_available()
		and GameRegistry.debug_hud_visible
		and not bool(_menu.call("has_active_menu"))
		and not BattleSystem.is_active()
	)
	_hud_panel.visible = show_it
	if show_it:
		_refresh_hud_text()


func _refresh_hud_text() -> void:
	if _hud_label == null or not _hud_panel.visible:
		return
	var line1 := ""
	if MapDirector.is_on_title():
		line1 = "TITLE | BGM:%02d" % AudioDirector.current_bgm_id
	elif MapDirector.is_in_field_map():
		var fid := GameRegistry.active_field_id
		var fm: Dictionary = GameRegistry.field_maps_by_id.get(fid, {})
		line1 = "FIELD #%d %s | BGM:%02d" % [fid, String(fm.get("name", "")), AudioDirector.current_bgm_id]
	else:
		var mid := GameRegistry.current_map_id
		var mname := String(GameRegistry.get_map_info(mid).get("name", "Map"))
		if mname.length() > 12:
			mname = mname.substr(0, 12)
		var pt := PartyCaterpillar.leader_tile
		var fch := FACING_LETTERS[PartyCaterpillar.leader_facing & 3]
		var enc_str := "OFF" if not GameRegistry.are_encounters_active() else ("S:%d" % GameRegistry.steps_since_battle)
		var host := MapDirector.get("_host") as Node
		if host != null and host.has_method("get_encounter_zone_debug_info") and GameRegistry.are_encounters_active():
			var ez_info: Dictionary = host.call("get_encounter_zone_debug_info", pt)
			var thr := int(ez_info.get("threshold", 0))
			if int(ez_info.get("prob_level", 0)) > 0:
				enc_str = "S:%d (%d/256)" % [GameRegistry.steps_since_battle, thr]
		line1 = "M%02d %s (%d,%d)%s BGM:%02d %s" % [mid, mname, pt.x, pt.y, fch, AudioDirector.current_bgm_id, enc_str]

	var tags: PackedStringArray = PackedStringArray()
	if GameRegistry.is_debug_noclip_active():
		tags.append("NOCLIP")
	if GameRegistry.debug_encounters_override == 0:
		tags.append("NO-ENC")
	elif GameRegistry.debug_encounters_override == 1:
		tags.append("ENC-ON")
	if GameRegistry.debug_walk_speed_mult > 1.01:
		tags.append("%dx" % int(round(GameRegistry.debug_walk_speed_mult)))
	if GameRegistry.debug_battle_god_mode:
		tags.append("GOD")
	if GameRegistry.debug_battle_instant_win:
		tags.append("1HIT")
	if GameRegistry.debug_tainted:
		tags.append("DBG-SAVE")

	if tags.is_empty():
		_hud_label.text = line1
	else:
		_hud_label.text = "%s\n[%s]" % [line1, " ".join(tags)]


func prepare_open(source: String) -> void:
	_source = source
	_page = "root"
	_cursor = _root_cursor
	_msg = ""
	_pending_action.clear()


func consume_pending_action() -> Dictionary:
	var act := _pending_action.duplicate(true)
	_pending_action.clear()
	return act


func _get_vp() -> Vector2:
	if _menu != null and _menu.get_viewport() != null:
		var sz := _menu.get_viewport().get_visible_rect().size
		if sz.x > 0.0 and sz.y > 0.0:
			return sz
	return Vector2(312.0, 204.0)


func _on_map() -> bool:
	return not MapDirector.is_on_title() and not MapDirector.is_in_field_map() and MapDirector.get_current_map_node() != null


func _get_root_rows() -> Array[Dictionary]:
	var enc_lbl := ""
	if GameRegistry.debug_encounters_override < 0:
		enc_lbl = "%s (Game)" % ("ON" if (GameRegistry.encounters_enabled and GameRegistry.is_game_system_enabled(GameRegistry.SYS_FLAG_MONSTER)) else "OFF")
	else:
		enc_lbl = "%s (Session)" % ("ON" if GameRegistry.debug_encounters_override == 1 else "OFF")
	var cur_name := GameRegistry.get_term("currency", "Gold")
	var spd_str := "%dx" % int(round(GameRegistry.debug_walk_speed_mult))
	return [
		{"id": "map_warp", "label": "Map Selection / Warp", "value": ">"},
		{"id": "encounters", "label": "Encounters", "value": enc_lbl},
		{"id": "party", "label": "Party, Level & Skills", "value": ">"},
		{"id": "items", "label": "Add / Remove Items", "value": ">"},
		{"id": "currency", "label": cur_name, "value": str(GameRegistry.currency)},
		{"id": "switches", "label": "Switches & Variables", "value": ">"},
		{"id": "battle_test", "label": "Battle Test", "value": ">"},
		{"id": "inspect_event", "label": "Inspect Event (Editor)", "value": ">" if _on_map() else "--"},
		{"id": "noclip", "label": "Noclip (or Ctrl/R1)", "value": "ON" if GameRegistry.debug_noclip_toggle else "OFF"},
		{"id": "walk_speed", "label": "Walk Speed", "value": spd_str},
		{"id": "god_mode", "label": "Battle God Mode", "value": "ON" if GameRegistry.debug_battle_god_mode else "OFF"},
		{"id": "instant_win", "label": "Battle One-Hit KO", "value": "ON" if GameRegistry.debug_battle_instant_win else "OFF"},
		{"id": "hud", "label": "Debug HUD (F10)", "value": "ON" if GameRegistry.debug_hud_visible else "OFF"},
	]


func _get_map_list_entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var mids := GameRegistry.map_directory.keys()
	mids.sort()
	for raw_mid in mids:
		var mid := int(raw_mid)
		var info: Dictionary = GameRegistry.map_directory[raw_mid]
		out.append({
			"kind": "map",
			"id": mid,
			"name": String(info.get("name", "Map#%02d" % mid)),
			"width": int(info.get("width", 16)),
			"height": int(info.get("height", 16)),
		})
	var fids := GameRegistry.field_maps_by_id.keys()
	fids.sort()
	for raw_fid in fids:
		var fid := int(raw_fid)
		var finfo: Dictionary = GameRegistry.field_maps_by_id[raw_fid]
		out.append({
			"kind": "field",
			"id": fid,
			"name": String(finfo.get("name", "Field#%d" % fid)),
		})
	return out


func _get_hero_ids_sorted() -> Array[int]:
	var ids: Array[int] = []
	for k in GameRegistry.heroes_by_id.keys():
		ids.append(int(k))
	for m in GameRegistry.party:
		var hid := int(m.get("id", 0))
		if hid > 0 and not ids.has(hid):
			ids.append(hid)
	ids.sort()
	return ids


func _get_class_ids_sorted() -> Array[int]:
	var ids: Array[int] = []
	for k in GameRegistry.classes_by_id.keys():
		ids.append(int(k))
	ids.sort()
	return ids


func _get_filtered_item_ids() -> Array[int]:
	var ids: Array[int] = []
	for k in GameRegistry.items_by_id.keys():
		var iid := int(k)
		var it: Dictionary = GameRegistry.items_by_id[k]
		if _item_filter_idx > 0:
			var itype := int(it.get("item_type", 0))
			var kind := GameRegistry.get_item_slot_kind(it)
			match _item_filter_idx:
				1:
					if itype != 1 and kind != "rhand":
						continue
				2:
					if not (itype in [2, 3, 4, 5]) and not (kind in ["body", "lhand", "head", "acc"]):
						continue
				3:
					if not (itype in [6, 7, 10]) and kind != "consumable":
						continue
				4:
					if itype in [1, 2, 3, 4, 5, 6, 7, 10] or kind != "key_item":
						continue
		ids.append(iid)
	ids.sort()
	return ids


func _get_monster_ids_sorted() -> Array[int]:
	var ids: Array[int] = []
	for k in GameRegistry.monsters_by_id.keys():
		ids.append(int(k))
	ids.sort()
	return ids


func _get_flag_meta(flag_id: int, is_treasure: bool) -> Dictionary:
	if GameRegistry.flag_registry == null:
		return {}
	var def := GameRegistry.get_flag_definition(flag_id, is_treasure)
	if def == null:
		return {}
	return {
		"key": String(def.get("key")),
		"scope": String(def.get("scope")),
		"desc": String(def.get("description")).strip_edges(),
	}


func _make_switch_row(kind: String, sid: int, fallback_label: String, val: bool) -> Dictionary:
	var is_tr := (kind == "treasure")
	var meta := _get_flag_meta(sid, is_tr)
	var label := fallback_label
	if not meta.is_empty() and not String(meta["key"]).is_empty():
		var fkey := String(meta["key"])
		var fscope := String(meta["scope"])
		label = "%s [%s]" % [fkey, fscope] if not fscope.is_empty() else fkey
	return {
		"kind": kind,
		"id": sid,
		"label": label,
		"val": val,
		"flag_key": String(meta.get("key", "")),
		"flag_scope": String(meta.get("scope", "")),
		"flag_desc": String(meta.get("desc", "")),
	}


func _get_switch_tab_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	match _switch_tab_idx:
		0: # Near SW (current map sorted by proximity to player)
			var refs := EventDirector.get_current_map_referenced_switches(PartyCaterpillar.leader_tile)
			for raw_e in refs.get("entries", []):
				var e := raw_e as Dictionary
				var kind := String(e.get("kind", "switch"))
				var sid := int(e.get("id", 0))
				var is_intro := bool(e.get("is_intro", false))
				var loc_tag := " [Intro]" if is_intro else " (%dt @%d,%d)" % [
					int(e.get("min_dist", 0)), int(e.get("nearest_x", 0)), int(e.get("nearest_y", 0))
				]
				if kind == "treasure":
					rows.append(_make_switch_row("treasure", sid, "TR #%03d%s" % [sid, loc_tag], GameRegistry.get_treasure_switch(sid)))
				else:
					rows.append(_make_switch_row("switch", sid, "SW #%03d%s" % [sid, loc_tag], GameRegistry.get_switch(sid)))
		1: # By Map (current map first sorted by proximity, then all other maps, then fields)
			var idx_data := GameRegistry.get_all_map_switches_index()
			var maps_list: Array = idx_data.get("maps", [])
			var cur_mid := GameRegistry.current_map_id if _on_map() else -1
			if cur_mid > 0:
				var cur_refs := EventDirector.get_current_map_referenced_switches(PartyCaterpillar.leader_tile)
				for raw_e in cur_refs.get("entries", []):
					var e := raw_e as Dictionary
					var kind := String(e.get("kind", "switch"))
					var sid := int(e.get("id", 0))
					var is_intro := bool(e.get("is_intro", false))
					var tag := "[Intro]" if is_intro else "(%dt)" % int(e.get("min_dist", 0))
					if kind == "treasure":
						rows.append(_make_switch_row("treasure", sid, "M%02d TR#%03d %s" % [cur_mid, sid, tag], GameRegistry.get_treasure_switch(sid)))
					else:
						rows.append(_make_switch_row("switch", sid, "M%02d SW#%03d %s" % [cur_mid, sid, tag], GameRegistry.get_switch(sid)))
			for raw_m in maps_list:
				var m := raw_m as Dictionary
				var mid := int(m.get("map_id", 0))
				if mid == cur_mid:
					continue
				var mname := String(m.get("map_name", "Map"))
				if mname.length() > 11:
					mname = mname.substr(0, 11)
				for raw_sid in m.get("switches", []):
					var sid := int(raw_sid)
					rows.append(_make_switch_row("switch", sid, "M%02d SW#%03d %s" % [mid, sid, mname], GameRegistry.get_switch(sid)))
				for raw_tid in m.get("treasure_switches", []):
					var tid := int(raw_tid)
					rows.append(_make_switch_row("treasure", tid, "M%02d TR#%03d %s" % [mid, tid, mname], GameRegistry.get_treasure_switch(tid)))
			for raw_f in idx_data.get("fields", []):
				var fm := raw_f as Dictionary
				var fid := int(fm.get("field_id", 0))
				var fname := String(fm.get("field_name", "Field"))
				if fname.length() > 11:
					fname = fname.substr(0, 11)
				for raw_fsid in fm.get("switches", []):
					var fsid := int(raw_fsid)
					rows.append(_make_switch_row("switch", fsid, "F%02d SW#%03d %s" % [fid, fsid, fname], GameRegistry.get_switch(fsid)))
		2: # All Switches
			var idx_data2 := GameRegistry.get_all_map_switches_index()
			var max_sw := maxi(128, int(idx_data2.get("max_switch_id", 0)))
			for k in GameRegistry.switches.keys():
				max_sw = maxi(max_sw, int(k))
			var refs2 := EventDirector.get_current_map_referenced_switches()
			for sid in refs2.get("switches", []):
				max_sw = maxi(max_sw, int(sid))
			for sid in range(1, max_sw + 1):
				rows.append(_make_switch_row("switch", sid, "SW #%03d" % sid, GameRegistry.get_switch(sid)))
		3: # Treasure Switches
			var idx_data3 := GameRegistry.get_all_map_switches_index()
			var max_tr := maxi(64, int(idx_data3.get("max_treasure_switch_id", 0)))
			for k in GameRegistry.treasure_switches.keys():
				max_tr = maxi(max_tr, int(k))
			var refs3 := EventDirector.get_current_map_referenced_switches()
			for tid in refs3.get("treasure_switches", []):
				max_tr = maxi(max_tr, int(tid))
			for tid in range(1, max_tr + 1):
				rows.append(_make_switch_row("treasure", tid, "TR #%03d" % tid, GameRegistry.get_treasure_switch(tid)))
		4: # Variables
			var vkeys := GameRegistry.variables.keys()
			vkeys.sort()
			for vk in vkeys:
				rows.append({"kind": "var", "key": vk, "label": "VAR %s" % str(vk), "val": GameRegistry.variables[vk]})
		5: # Disabled Events
			var evs := EventDirector.get_map_events_debug_summary()
			for ev in evs:
				var eidx := int(ev["event_index"])
				var eid := int(ev["event_id"])
				rows.append({
					"kind": "disabled_ev",
					"id": eidx,
					"label": "Ev#%02d ID%03d (%d,%d)" % [eidx, eid, int(ev["x"]), int(ev["y"])],
					"val": bool(GameRegistry.disabled_events.get(eidx, false)),
				})
	return rows


func _get_current_list_len() -> int:
	match _page:
		"root":
			return _get_root_rows().size()
		"map_list":
			return maxi(1, _get_map_list_entries().size())
		"map_entries":
			return GameRegistry.get_map_entry_locations(_selected_map_id).size() + 1
		"party_list":
			return 1 + _get_hero_ids_sorted().size()
		"hero_edit":
			return 6
		"skill_list":
			return maxi(1, _get_class_ids_sorted().size())
		"items":
			return maxi(1, _get_filtered_item_ids().size())
		"switches":
			return maxi(1, _get_switch_tab_rows().size())
		"battle_test":
			return 3 + _get_monster_ids_sorted().size()
		"inspect_event":
			return 1 + EventDirector.get_map_events_debug_summary().size()
	return 1


func render() -> void:
	if _menu == null:
		return
	var vp := _get_vp()
	var panel_box := _menu.get("_panel_box") as Control
	var bg_rect := _menu.get("_menu_bg_rect") as Control
	var win_root := _menu.get("_menu_windows_root") as Control
	if panel_box != null:
		panel_box.visible = false
	if bg_rect != null:
		bg_rect.visible = true
	if win_root != null:
		win_root.visible = true
	_menu.call("_clear_menu_windows")

	var hi_col: Color = _menu.get("highlight_color")
	var def_col: Color = _menu.call("get_default_text_color")
	var muted_col := Color(0.62, 0.66, 0.74, 1.0)
	var ok_col := Color(0.55, 0.96, 0.62, 1.0)
	var warn_col := Color(0.98, 0.74, 0.36, 1.0)

	var title_txt := "PLAYTEST DEBUG"
	var hint_txt := "[U/D:Move  OK:Open  Back:Close]"
	match _page:
		"root":
			title_txt = "PLAYTEST DEBUG" + (" [TAINTED]" if GameRegistry.debug_tainted else "")
			hint_txt = "[OK:Select  L/R:Adjust  Back:Close]"
		"map_list":
			title_txt = "DEBUG: MAP WARP"
			hint_txt = "[U/D:Map  OK:Entries  Back:Return]"
		"map_entries":
			var minfo := GameRegistry.get_map_info(_selected_map_id)
			title_txt = "WARP M%02d: %s" % [_selected_map_id, String(minfo.get("name", ""))]
			hint_txt = "[OK:Warp  Custom L/R:X Q/E:Y  Back]"
		"party_list":
			title_txt = "DEBUG: PARTY (%d)" % GameRegistry.party.size()
			hint_txt = "[OK:Edit Hero  L/R:Toggle In/Out]"
		"hero_edit":
			var h := GameRegistry.get_or_create_roster_hero(_selected_hero_id)
			title_txt = "HERO: %s (Lv.%d)" % [String(h.get("name", "Hero")), int(h.get("level", 1))]
			hint_txt = "[L/R:Adj  Q/E:±5 Lv  OK:Apply]"
		"skill_list":
			var hs := GameRegistry.get_or_create_roster_hero(_selected_hero_id)
			title_txt = "SKILLS: %s" % String(hs.get("name", "Hero"))
			hint_txt = "[OK:Learn (Auto Item/SW)  Back]"
		"items":
			title_txt = "DEBUG ITEMS [%s]" % ITEM_FILTER_NAMES[_item_filter_idx]
			hint_txt = "[L/R:±1  OK:+1  X:+10  Q/E:Filter]"
		"switches":
			title_txt = "DEBUG [%s]" % SWITCH_TAB_NAMES[_switch_tab_idx]
			hint_txt = "[OK/L/R:Toggle  L1/R1:Tab  Back]"
		"battle_test":
			title_txt = "BATTLE TEST (%d/6)" % _battle_selected_monsters.size()
			hint_txt = "[OK/R:+Mon  L/X:-Mon  Row1:Start]"
		"inspect_event":
			title_txt = "INSPECT EVENT (M%02d)" % GameRegistry.current_map_id
			hint_txt = "[OK:Open in Godot Editor  Back]"

	var hdr_win: Control = _menu.call("_create_menu_window", Vector2(10.0, 6.0), Vector2(vp.x - 20.0, 20.0), false, 6.0, 2.0)
	hdr_win.add_child(_menu.call("_make_menu_label", title_txt, 9, hi_col))

	var body_win: Control = _menu.call("_create_menu_window", Vector2(10.0, 29.0), Vector2(vp.x - 20.0, vp.y - 56.0), false, 6.0, 4.0)
	var bvb := VBoxContainer.new()
	bvb.add_theme_constant_override("separation", 1)
	body_win.add_child(bvb)

	var max_rows := 8
	var total := _get_current_list_len()
	_cursor = clampi(_cursor, 0, maxi(0, total - 1))

	match _page:
		"root":
			var rows := _get_root_rows()
			var sl: Vector2i = _menu.call("_windowed_slice_bounds", rows.size(), _cursor, max_rows)
			for i in range(sl.x, sl.y):
				var r := rows[i]
				var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 14.0)
				var hb := HBoxContainer.new()
				row_ctl.add_child(hb)
				var lbl: Label = _menu.call("_make_menu_label", String(r["label"]), 9, def_col)
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hb.add_child(lbl)
				var val_txt := String(r["value"])
				var vcol := hi_col if (val_txt == "ON" or val_txt.begins_with("OFF (") or val_txt == "2x" or val_txt == "4x") else muted_col
				if String(r["id"]) == "currency":
					vcol = hi_col
				hb.add_child(_menu.call("_make_menu_label", val_txt, 9, vcol, HORIZONTAL_ALIGNMENT_RIGHT))
				bvb.add_child(row_ctl)

		"map_list":
			var entries := _get_map_list_entries()
			if entries.is_empty():
				bvb.add_child(_menu.call("_make_menu_label", "(No maps registered)", 9, muted_col))
			else:
				var sl: Vector2i = _menu.call("_windowed_slice_bounds", entries.size(), _cursor, max_rows)
				for i in range(sl.x, sl.y):
					var e := entries[i]
					var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 14.0)
					var hb := HBoxContainer.new()
					row_ctl.add_child(hb)
					var prefix := "F%02d" % int(e["id"]) if String(e["kind"]) == "field" else "M%02d" % int(e["id"])
					var is_cur := (String(e["kind"]) == "map" and int(e["id"]) == GameRegistry.current_map_id and _on_map())
					var lcol := ok_col if is_cur else def_col
					var lbl: Label = _menu.call("_make_menu_label", "%s  %s" % [prefix, String(e["name"])], 9, lcol)
					lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					lbl.clip_text = true
					hb.add_child(lbl)
					var tag := "FIELD" if String(e["kind"]) == "field" else "%dx%d" % [int(e.get("width", 0)), int(e.get("height", 0))]
					hb.add_child(_menu.call("_make_menu_label", tag, 8, muted_col, HORIZONTAL_ALIGNMENT_RIGHT))
					bvb.add_child(row_ctl)

		"map_entries":
			var locs := GameRegistry.get_map_entry_locations(_selected_map_id)
			var tot := locs.size() + 1
			var sl: Vector2i = _menu.call("_windowed_slice_bounds", tot, _cursor, max_rows)
			for i in range(sl.x, sl.y):
				var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 14.0)
				var hb := HBoxContainer.new()
				row_ctl.add_child(hb)
				if i < locs.size():
					var loc := locs[i]
					var lbl: Label = _menu.call("_make_menu_label", String(loc.get("label", "Entry")), 9, def_col)
					lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					lbl.clip_text = true
					hb.add_child(lbl)
					hb.add_child(_menu.call("_make_menu_label", "(%d,%d)" % [int(loc["x"]), int(loc["y"])], 8, hi_col, HORIZONTAL_ALIGNMENT_RIGHT))
				else:
					var lbl2: Label = _menu.call("_make_menu_label", "Custom Tile", 9, hi_col)
					lbl2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					hb.add_child(lbl2)
					hb.add_child(_menu.call("_make_menu_label", "X:%d  Y:%d" % [_custom_warp_x, _custom_warp_y], 8, ok_col, HORIZONTAL_ALIGNMENT_RIGHT))
				bvb.add_child(row_ctl)

		"party_list":
			var hids := _get_hero_ids_sorted()
			var tot := 1 + hids.size()
			var sl: Vector2i = _menu.call("_windowed_slice_bounds", tot, _cursor, max_rows)
			for i in range(sl.x, sl.y):
				var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 14.0)
				var hb := HBoxContainer.new()
				row_ctl.add_child(hb)
				if i == 0:
					var hl: Label = _menu.call("_make_menu_label", "* Full Heal & Revive Party", 9, ok_col)
					hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					hb.add_child(hl)
				else:
					var hid := hids[i - 1]
					var h := GameRegistry.get_or_create_roster_hero(hid)
					var in_p := GameRegistry.has_hero_in_party(hid)
					var mark := "[IN]" if in_p else "[  ]"
					var lbl: Label = _menu.call("_make_menu_label", "%s %s" % [mark, String(h.get("name", "Hero"))], 9, ok_col if in_p else def_col)
					lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					lbl.clip_text = true
					hb.add_child(lbl)
					var info_txt := "Lv.%d %s" % [int(h.get("level", 1)), String(h.get("class_name", ""))]
					hb.add_child(_menu.call("_make_menu_label", info_txt, 8, hi_col if in_p else muted_col, HORIZONTAL_ALIGNMENT_RIGHT))
				bvb.add_child(row_ctl)

		"hero_edit":
			var h := GameRegistry.get_or_create_roster_hero(_selected_hero_id)
			var in_p := GameRegistry.has_hero_in_party(_selected_hero_id)
			var cid := int(h.get("class_id", 0))
			var s_lvs: Dictionary = h.get("skill_levels", {}) if typeof(h.get("skill_levels", {})) == TYPE_DICTIONARY else {}
			var sk_lv := maxi(1, int(s_lvs.get(str(cid), 1)))
			var hrows := [
				{"label": "In Active Party", "value": "YES" if in_p else "NO", "col": ok_col if in_p else muted_col},
				{"label": "Make Party Leader", "value": "APPLY" if in_p else "--", "col": hi_col if in_p else muted_col},
				{"label": "Level (L/R ±1, Q/E ±5)", "value": "Lv.%d" % int(h.get("level", 1)), "col": hi_col},
				{"label": "Learn / Change Skill", "value": "%s >" % String(h.get("class_name", "None")), "col": ok_col},
				{"label": "Current Skill Level", "value": "SLv.%d" % sk_lv, "col": hi_col},
				{"label": "Full Heal Hero", "value": "HP %d/%d" % [int(h.get("hp", 0)), int(h.get("maxHp", 0))], "col": ok_col},
			]
			for i in range(hrows.size()):
				var hr: Dictionary = hrows[i]
				var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 15.0)
				var hb := HBoxContainer.new()
				row_ctl.add_child(hb)
				var lbl: Label = _menu.call("_make_menu_label", String(hr["label"]), 9, def_col)
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hb.add_child(lbl)
				hb.add_child(_menu.call("_make_menu_label", String(hr["value"]), 8, hr["col"], HORIZONTAL_ALIGNMENT_RIGHT))
				bvb.add_child(row_ctl)
			var st_txt := "STR:%d DEF:%d AGI:%d MP:%d/%d" % [
				int(h.get("str", 0)), int(h.get("def", 0)), int(h.get("agi", 0)),
				int(h.get("mp", 0)), int(h.get("maxMp", 0))
			]
			bvb.add_child(_menu.call("_make_menu_label", st_txt, 8, muted_col, HORIZONTAL_ALIGNMENT_CENTER))

		"skill_list":
			var hero := GameRegistry.get_or_create_roster_hero(_selected_hero_id)
			var cids := _get_class_ids_sorted()
			if cids.is_empty():
				bvb.add_child(_menu.call("_make_menu_label", "(No skills in database)", 9, muted_col))
			else:
				var sl: Vector2i = _menu.call("_windowed_slice_bounds", cids.size(), _cursor, max_rows)
				for i in range(sl.x, sl.y):
					var sid := cids[i]
					var cinfo: Dictionary = GameRegistry.classes_by_id.get(sid, {})
					var cond := GameRegistry.evaluate_hero_skill_conditions(hero, sid)
					var is_cur := int(hero.get("class_id", 0)) == sid
					var tag := ""
					var tcol := muted_col
					if is_cur:
						tag = "[CUR]"
						tcol = hi_col
					elif bool(cond.get("can_learn_now", false)):
						tag = "[OK]"
						tcol = ok_col
					elif bool(cond.get("can_learn_with_auto_prereqs", false)):
						tag = "[AUTO]"
						tcol = warn_col
					else:
						tag = "[LOCK]"
						tcol = Color(0.95, 0.45, 0.45, 1.0)
					var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 14.0)
					var hb := HBoxContainer.new()
					row_ctl.add_child(hb)
					var nm: Label = _menu.call("_make_menu_label", "%s %s" % [tag, String(cinfo.get("name", "Skill#%d" % sid))], 9, def_col if (is_cur or bool(cond.get("can_learn_with_auto_prereqs", false))) else muted_col)
					nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					nm.clip_text = true
					hb.add_child(nm)
					hb.add_child(_menu.call("_make_menu_label", String(cond.get("summary", "")), 8, tcol, HORIZONTAL_ALIGNMENT_RIGHT))
					bvb.add_child(row_ctl)

		"items":
			var iids := _get_filtered_item_ids()
			if iids.is_empty():
				bvb.add_child(_menu.call("_make_menu_label", "(No items in filter)", 9, muted_col))
			else:
				var sl: Vector2i = _menu.call("_windowed_slice_bounds", iids.size(), _cursor, max_rows)
				for i in range(sl.x, sl.y):
					var iid := iids[i]
					var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
					var bag := GameRegistry.get_item_count(iid)
					var eqc := GameRegistry.get_equipped_count(iid)
					var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 14.0)
					var hb := HBoxContainer.new()
					row_ctl.add_child(hb)
					var nm: Label = _menu.call("_make_menu_label", "#%03d %s" % [iid, String(it.get("name", "Item"))], 9, def_col)
					nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					nm.clip_text = true
					hb.add_child(nm)
					var cnt_txt := "x%d" % bag + (" [E%d]" % eqc if eqc > 0 else "")
					hb.add_child(_menu.call("_make_menu_label", cnt_txt, 8, ok_col if bag > 0 else muted_col, HORIZONTAL_ALIGNMENT_RIGHT))
					bvb.add_child(row_ctl)

		"switches":
			var srows := _get_switch_tab_rows()
			if srows.is_empty():
				bvb.add_child(_menu.call("_make_menu_label", "(None in %s)" % SWITCH_TAB_NAMES[_switch_tab_idx], 9, muted_col))
			else:
				var sel_sr: Dictionary = srows[clampi(_cursor, 0, srows.size() - 1)]
				var show_detail := (
					GameRegistry.flag_registry != null
					and (not String(sel_sr.get("flag_key", "")).is_empty() or not String(sel_sr.get("flag_desc", "")).is_empty())
				)
				var sw_max_rows := 6 if show_detail else max_rows
				var sl: Vector2i = _menu.call("_windowed_slice_bounds", srows.size(), _cursor, sw_max_rows)
				for i in range(sl.x, sl.y):
					var sr := srows[i]
					var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 14.0)
					var hb := HBoxContainer.new()
					row_ctl.add_child(hb)
					var nm: Label = _menu.call("_make_menu_label", String(sr["label"]), 9, def_col)
					nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					nm.clip_text = true
					hb.add_child(nm)
					var v_str := ""
					var vcol := muted_col
					if String(sr["kind"]) == "var":
						v_str = str(sr["val"])
						vcol = hi_col
					elif String(sr["kind"]) == "disabled_ev":
						var dis := bool(sr["val"])
						v_str = "DISABLED" if dis else "ACTIVE"
						vcol = warn_col if dis else ok_col
					else:
						var on := bool(sr["val"])
						v_str = "ON" if on else "OFF"
						vcol = ok_col if on else muted_col
					hb.add_child(_menu.call("_make_menu_label", v_str, 8, vcol, HORIZONTAL_ALIGNMENT_RIGHT))
					bvb.add_child(row_ctl)
				if show_detail:
					var dkey := String(sel_sr.get("flag_key", ""))
					var dscope := String(sel_sr.get("flag_scope", ""))
					var ddesc := String(sel_sr.get("flag_desc", ""))
					var hdr_line := "%s [%s]" % [dkey, dscope] if not dscope.is_empty() else dkey
					var dlbl_top: Label = _menu.call("_make_menu_label", hdr_line, 8, hi_col)
					dlbl_top.clip_text = true
					bvb.add_child(dlbl_top)
					var dlbl_bot: Label = _menu.call("_make_menu_label", ddesc if not ddesc.is_empty() else "(No description)", 8, muted_col)
					dlbl_bot.clip_text = true
					bvb.add_child(dlbl_bot)

		"battle_test":
			var mids := _get_monster_ids_sorted()
			var tot := 3 + mids.size()
			var sl: Vector2i = _menu.call("_windowed_slice_bounds", tot, _cursor, max_rows)
			var counts: Dictionary = {}
			for smid in _battle_selected_monsters:
				counts[smid] = int(counts.get(smid, 0)) + 1
			for i in range(sl.x, sl.y):
				var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 14.0)
				var hb := HBoxContainer.new()
				row_ctl.add_child(hb)
				if i == 0:
					var can_go := not _battle_selected_monsters.is_empty()
					var lbl: Label = _menu.call("_make_menu_label", "▶ Start Battle Test", 9, ok_col if can_go else muted_col)
					lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					hb.add_child(lbl)
					hb.add_child(_menu.call("_make_menu_label", "%d selected" % _battle_selected_monsters.size(), 8, hi_col if can_go else muted_col, HORIZONTAL_ALIGNMENT_RIGHT))
				elif i == 1:
					var lbl2: Label = _menu.call("_make_menu_label", "Battle BGM (L/R)", 9, def_col)
					lbl2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					hb.add_child(lbl2)
					hb.add_child(_menu.call("_make_menu_label", "Auto" if _battle_bgm_id <= 0 else "BGM #%02d" % _battle_bgm_id, 8, hi_col, HORIZONTAL_ALIGNMENT_RIGHT))
				elif i == 2:
					var lbl3: Label = _menu.call("_make_menu_label", "Clear Selected Monsters", 9, warn_col)
					lbl3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					hb.add_child(lbl3)
				else:
					var mid := mids[i - 3]
					var mon: Dictionary = GameRegistry.monsters_by_id.get(mid, {})
					var is_xl := GameRegistry.is_extra_large_monster(mon)
					var mcnt := int(counts.get(mid, 0))
					var xl_tag := " [XL]" if is_xl else ""
					var lbl4: Label = _menu.call("_make_menu_label", "#%03d %s%s" % [mid, String(mon.get("name", "Monster")), xl_tag], 9, ok_col if mcnt > 0 else def_col)
					lbl4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					lbl4.clip_text = true
					hb.add_child(lbl4)
					var rtxt := "x%d (HP %d)" % [mcnt, int(mon.get("hp", 0))] if mcnt > 0 else "HP %d" % int(mon.get("hp", 0))
					hb.add_child(_menu.call("_make_menu_label", rtxt, 8, hi_col if mcnt > 0 else muted_col, HORIZONTAL_ALIGNMENT_RIGHT))
				bvb.add_child(row_ctl)

		"inspect_event":
			var evs := EventDirector.get_map_events_debug_summary()
			var tot := 1 + evs.size()
			var sl: Vector2i = _menu.call("_windowed_slice_bounds", tot, _cursor, max_rows)
			for i in range(sl.x, sl.y):
				var row_ctl: Control = _menu.call("_create_selectable_row", i == _cursor, 14.0)
				var hb := HBoxContainer.new()
				row_ctl.add_child(hb)
				if i == 0:
					var near_idx := EventDirector.find_inspectable_event_index(PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing)
					var lbl: Label = _menu.call("_make_menu_label", "* Inspect Facing / Under Event", 9, ok_col if near_idx >= 0 else muted_col)
					lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					hb.add_child(lbl)
					hb.add_child(_menu.call("_make_menu_label", "Ev#%02d" % near_idx if near_idx >= 0 else "None", 8, hi_col if near_idx >= 0 else muted_col, HORIZONTAL_ALIGNMENT_RIGHT))
				else:
					var ev := evs[i - 1]
					var pg_i := int(ev["active_page_index"])
					var pg_txt := ("P%d" % pg_i) if pg_i >= 0 else "OFF"
					var lbl2: Label = _menu.call("_make_menu_label", "#%02d ID%03d (%d,%d)" % [int(ev["event_index"]), int(ev["event_id"]), int(ev["x"]), int(ev["y"])], 9, muted_col if bool(ev["disabled"]) else def_col)
					lbl2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					lbl2.clip_text = true
					hb.add_child(lbl2)
					var tag := "%s %s" % [pg_txt, String(ev["trigger_kind"])]
					if bool(ev["disabled"]):
						tag = "DIS " + tag
					hb.add_child(_menu.call("_make_menu_label", tag, 8, warn_col if bool(ev["disabled"]) else hi_col, HORIZONTAL_ALIGNMENT_RIGHT))
				bvb.add_child(row_ctl)

	var foot_win: Control = _menu.call("_create_menu_window", Vector2(10.0, vp.y - 24.0), Vector2(vp.x - 20.0, 18.0), false, 6.0, 2.0)
	var ftxt := _msg if not _msg.is_empty() else hint_txt
	var fcol := hi_col if not _msg.is_empty() else def_col
	var flbl: Label = _menu.call("_make_menu_label", ftxt, 8, fcol, HORIZONTAL_ALIGNMENT_CENTER)
	flbl.clip_text = true
	foot_win.add_child(flbl)


func step_scroll(action: String, is_repeat: bool) -> bool:
	var dy := 1 if action == "ui_down" else (-1 if action == "ui_up" else 0)
	var dx := 1 if action == "ui_right" else (-1 if action == "ui_left" else 0)
	if dy != 0:
		var tot := _get_current_list_len()
		var next_c: int = _menu.call("_step_index", _cursor, dy, tot, is_repeat)
		if is_repeat and next_c == _cursor:
			return false
		_cursor = next_c
		if _page == "root":
			_root_cursor = _cursor
		_msg = ""
		AudioDirector.play_sfx(int(_menu.get("cursor_move_sfx")))
		render()
		return true
	if dx != 0:
		if _handle_horizontal(dx, is_repeat):
			render()
			return true
	return false


func handle_input(event: InputEvent) -> bool:
	var confirm_sfx := int(_menu.get("choice_confirm_sfx"))
	var cancel_sfx := int(_menu.get("cancel_sfx"))
	var move_sfx := int(_menu.get("cursor_move_sfx"))
	var err_sfx := int(_menu.get("error_sfx"))

	if event.is_action_pressed("ui_up"):
		_menu.call("_reset_scroll_hold", "ui_up")
		step_scroll("ui_up", false)
		return false
	if event.is_action_pressed("ui_down"):
		_menu.call("_reset_scroll_hold", "ui_down")
		step_scroll("ui_down", false)
		return false
	if event.is_action_pressed("ui_left"):
		_menu.call("_reset_scroll_hold", "ui_left")
		step_scroll("ui_left", false)
		return false
	if event.is_action_pressed("ui_right"):
		_menu.call("_reset_scroll_hold", "ui_right")
		step_scroll("ui_right", false)
		return false

	if GameRegistry.is_l1_action_pressed(event) or GameRegistry.is_r1_action_pressed(event):
		var step := -1 if GameRegistry.is_l1_action_pressed(event) else 1
		if _handle_shoulder(step):
			AudioDirector.play_sfx(move_sfx)
			render()
		return false

	if GameRegistry.is_drop_action_pressed(event):
		if _handle_drop():
			render()
		return false

	if event.is_action_pressed("ui_cancel") or event.is_action_pressed(GameRegistry.ACTION_DEBUG_MENU):
		AudioDirector.play_sfx(cancel_sfx, 10)
		_msg = ""
		match _page:
			"root":
				return true
			"map_entries":
				_page = "map_list"
				_cursor = 0
			"hero_edit":
				_page = "party_list"
				_cursor = 0
			"skill_list":
				_page = "hero_edit"
				_cursor = 3
			_:
				_page = "root"
				_cursor = _root_cursor
		render()
		return false

	if event.is_action_pressed("ui_accept"):
		var should_close := _handle_accept(confirm_sfx, err_sfx)
		if should_close:
			return true
		render()
	return false


func _handle_shoulder(step: int) -> bool:
	match _page:
		"root":
			var rows := _get_root_rows()
			var rid := String(rows[clampi(_cursor, 0, rows.size() - 1)]["id"])
			if rid == "currency":
				GameRegistry.change_currency(step * 10000)
				GameRegistry.mark_debug_tainted("currency")
				_msg = "%s: %d" % [GameRegistry.get_term("currency", "Gold"), GameRegistry.currency]
				return true
		"map_entries":
			var locs := GameRegistry.get_map_entry_locations(_selected_map_id)
			if _cursor == locs.size():
				var info := GameRegistry.get_map_info(_selected_map_id)
				var max_y := maxi(0, int(info.get("height", 32)) - 1)
				_custom_warp_y = clampi(_custom_warp_y + step, 0, max_y)
				return true
		"hero_edit":
			if _cursor == 2:
				var h := GameRegistry.get_or_create_roster_hero(_selected_hero_id)
				GameRegistry.set_hero_level_debug(_selected_hero_id, int(h.get("level", 1)) + step * 5)
				_msg = "Level set to %d." % int(GameRegistry.get_or_create_roster_hero(_selected_hero_id).get("level", 1))
				return true
		"items":
			_item_filter_idx = posmod(_item_filter_idx + step, ITEM_FILTER_NAMES.size())
			_cursor = 0
			_msg = ""
			return true
		"switches":
			_switch_tab_idx = posmod(_switch_tab_idx + step, SWITCH_TAB_NAMES.size())
			_cursor = 0
			_msg = ""
			return true
	return false


func _handle_drop() -> bool:
	var confirm_sfx := int(_menu.get("choice_confirm_sfx"))
	match _page:
		"root":
			var rows := _get_root_rows()
			var rid := String(rows[clampi(_cursor, 0, rows.size() - 1)]["id"])
			if rid == "currency":
				GameRegistry.change_currency(-1000)
				GameRegistry.mark_debug_tainted("currency")
				AudioDirector.play_sfx(confirm_sfx, 10)
				_msg = "%s: %d" % [GameRegistry.get_term("currency", "Gold"), GameRegistry.currency]
				return true
		"items":
			var iids := _get_filtered_item_ids()
			if not iids.is_empty():
				var iid := iids[clampi(_cursor, 0, iids.size() - 1)]
				GameRegistry.add_item(iid, 10)
				GameRegistry.mark_debug_tainted("item")
				AudioDirector.play_sfx(confirm_sfx, 10)
				var iname := String(GameRegistry.items_by_id.get(iid, {}).get("name", "Item"))
				_msg = "+10 %s (Now %d)" % [iname, GameRegistry.get_item_count(iid)]
				return true
		"switches":
			var srows := _get_switch_tab_rows()
			if not srows.is_empty():
				var sr := srows[clampi(_cursor, 0, srows.size() - 1)]
				if String(sr["kind"]) == "var":
					var vk: Variant = sr["key"]
					GameRegistry.variables[vk] = int(GameRegistry.variables.get(vk, 0)) - 10
					GameRegistry.mark_debug_tainted("variable")
					AudioDirector.play_sfx(confirm_sfx, 10)
					return true
		"battle_test":
			var mids := _get_monster_ids_sorted()
			if _cursor >= 3 and _cursor - 3 < mids.size():
				var mid := mids[_cursor - 3]
				var pos := _battle_selected_monsters.rfind(mid)
				if pos >= 0:
					_battle_selected_monsters.remove_at(pos)
					AudioDirector.play_sfx(int(_menu.get("cursor_move_sfx")))
					return true
	return false


func _handle_horizontal(dx: int, is_repeat: bool) -> bool:
	var confirm_sfx := int(_menu.get("choice_confirm_sfx"))
	var move_sfx := int(_menu.get("cursor_move_sfx"))
	match _page:
		"root":
			var rows := _get_root_rows()
			var rid := String(rows[clampi(_cursor, 0, rows.size() - 1)]["id"])
			match rid:
				"encounters":
					if is_repeat:
						return false
					GameRegistry.set_debug_encounters_override(not GameRegistry.are_encounters_active())
					AudioDirector.play_sfx(confirm_sfx, 10)
					return true
				"currency":
					GameRegistry.change_currency(dx * 100)
					GameRegistry.mark_debug_tainted("currency")
					AudioDirector.play_sfx(move_sfx)
					return true
				"noclip":
					if is_repeat:
						return false
					GameRegistry.set_debug_noclip_toggle(not GameRegistry.debug_noclip_toggle)
					AudioDirector.play_sfx(confirm_sfx, 10)
					return true
				"walk_speed":
					if is_repeat:
						return false
					var cur_i := 0
					for si in range(WALK_SPEED_STEPS.size()):
						if is_equal_approx(GameRegistry.debug_walk_speed_mult, WALK_SPEED_STEPS[si]):
							cur_i = si
					var next_i := posmod(cur_i + dx, WALK_SPEED_STEPS.size())
					GameRegistry.set_debug_walk_speed_mult(WALK_SPEED_STEPS[next_i])
					AudioDirector.play_sfx(confirm_sfx, 10)
					return true
				"god_mode":
					if is_repeat:
						return false
					GameRegistry.set_debug_battle_god_mode(not GameRegistry.debug_battle_god_mode)
					AudioDirector.play_sfx(confirm_sfx, 10)
					return true
				"instant_win":
					if is_repeat:
						return false
					GameRegistry.set_debug_battle_instant_win(not GameRegistry.debug_battle_instant_win)
					AudioDirector.play_sfx(confirm_sfx, 10)
					return true
				"hud":
					if is_repeat:
						return false
					GameRegistry.set_debug_hud_visible(not GameRegistry.debug_hud_visible)
					AudioDirector.play_sfx(confirm_sfx, 10)
					return true
		"map_entries":
			var locs := GameRegistry.get_map_entry_locations(_selected_map_id)
			if _cursor == locs.size():
				var info := GameRegistry.get_map_info(_selected_map_id)
				var max_x := maxi(0, int(info.get("width", 32)) - 1)
				_custom_warp_x = clampi(_custom_warp_x + dx, 0, max_x)
				AudioDirector.play_sfx(move_sfx)
				return true
		"party_list":
			if is_repeat or _cursor == 0:
				return false
			var hids := _get_hero_ids_sorted()
			if _cursor - 1 < hids.size():
				return _toggle_hero_in_party(hids[_cursor - 1])
		"hero_edit":
			var h := GameRegistry.get_or_create_roster_hero(_selected_hero_id)
			match _cursor:
				0:
					if is_repeat:
						return false
					return _toggle_hero_in_party(_selected_hero_id)
				2:
					GameRegistry.set_hero_level_debug(_selected_hero_id, int(h.get("level", 1)) + dx)
					AudioDirector.play_sfx(move_sfx)
					return true
				4:
					var cid := int(h.get("class_id", 0))
					if cid > 0:
						var s_lvs: Dictionary = h.get("skill_levels", {}) if typeof(h.get("skill_levels", {})) == TYPE_DICTIONARY else {}
						var cur_slv := maxi(1, int(s_lvs.get(str(cid), 1)))
						GameRegistry.debug_set_hero_skill_level(_selected_hero_id, cid, cur_slv + dx)
						AudioDirector.play_sfx(move_sfx)
						return true
		"items":
			var iids := _get_filtered_item_ids()
			if not iids.is_empty():
				var iid := iids[clampi(_cursor, 0, iids.size() - 1)]
				GameRegistry.add_item(iid, dx)
				GameRegistry.mark_debug_tainted("item")
				AudioDirector.play_sfx(move_sfx)
				return true
		"switches":
			var srows := _get_switch_tab_rows()
			if not srows.is_empty():
				var sr := srows[clampi(_cursor, 0, srows.size() - 1)]
				if String(sr["kind"]) == "var":
					var vk: Variant = sr["key"]
					GameRegistry.variables[vk] = int(GameRegistry.variables.get(vk, 0)) + dx
					GameRegistry.mark_debug_tainted("variable")
					AudioDirector.play_sfx(move_sfx)
					return true
				if not is_repeat:
					return _toggle_switch_row(sr)
		"battle_test":
			if _cursor == 1:
				_battle_bgm_id = posmod(_battle_bgm_id + dx, 33)
				AudioDirector.play_sfx(move_sfx)
				return true
			var mids := _get_monster_ids_sorted()
			if _cursor >= 3 and _cursor - 3 < mids.size():
				var mid := mids[_cursor - 3]
				if dx > 0:
					return _add_battle_test_monster(mid)
				var pos := _battle_selected_monsters.rfind(mid)
				if pos >= 0:
					_battle_selected_monsters.remove_at(pos)
					AudioDirector.play_sfx(move_sfx)
					return true
	return false


func _handle_accept(confirm_sfx: int, err_sfx: int) -> bool:
	match _page:
		"root":
			var rows := _get_root_rows()
			var rid := String(rows[clampi(_cursor, 0, rows.size() - 1)]["id"])
			match rid:
				"map_warp":
					_page = "map_list"
					_cursor = 0
					_msg = ""
					AudioDirector.play_sfx(confirm_sfx, 10)
				"encounters":
					GameRegistry.set_debug_encounters_override(not GameRegistry.are_encounters_active())
					AudioDirector.play_sfx(confirm_sfx, 10)
				"party":
					_page = "party_list"
					_cursor = 0
					_msg = ""
					AudioDirector.play_sfx(confirm_sfx, 10)
				"items":
					_page = "items"
					_cursor = 0
					_msg = ""
					AudioDirector.play_sfx(confirm_sfx, 10)
				"currency":
					GameRegistry.change_currency(1000)
					GameRegistry.mark_debug_tainted("currency")
					AudioDirector.play_sfx(confirm_sfx, 10)
					_msg = "+1000 %s" % GameRegistry.get_term("currency", "Gold")
				"switches":
					_page = "switches"
					_cursor = 0
					_msg = ""
					AudioDirector.play_sfx(confirm_sfx, 10)
				"battle_test":
					_page = "battle_test"
					_cursor = 0
					_msg = ""
					AudioDirector.play_sfx(confirm_sfx, 10)
				"inspect_event":
					if _on_map():
						_page = "inspect_event"
						_cursor = 0
						_msg = ""
						AudioDirector.play_sfx(confirm_sfx, 10)
					else:
						AudioDirector.play_sfx(err_sfx, 10)
						_msg = "Load a map to inspect events."
				"noclip":
					GameRegistry.set_debug_noclip_toggle(not GameRegistry.debug_noclip_toggle)
					AudioDirector.play_sfx(confirm_sfx, 10)
				"walk_speed":
					var cur_i := 0
					for si in range(WALK_SPEED_STEPS.size()):
						if is_equal_approx(GameRegistry.debug_walk_speed_mult, WALK_SPEED_STEPS[si]):
							cur_i = si
					GameRegistry.set_debug_walk_speed_mult(WALK_SPEED_STEPS[(cur_i + 1) % WALK_SPEED_STEPS.size()])
					AudioDirector.play_sfx(confirm_sfx, 10)
				"god_mode":
					GameRegistry.set_debug_battle_god_mode(not GameRegistry.debug_battle_god_mode)
					AudioDirector.play_sfx(confirm_sfx, 10)
				"instant_win":
					GameRegistry.set_debug_battle_instant_win(not GameRegistry.debug_battle_instant_win)
					AudioDirector.play_sfx(confirm_sfx, 10)
				"hud":
					GameRegistry.set_debug_hud_visible(not GameRegistry.debug_hud_visible)
					AudioDirector.play_sfx(confirm_sfx, 10)
			return false

		"map_list":
			var entries := _get_map_list_entries()
			if entries.is_empty():
				return false
			var e := entries[clampi(_cursor, 0, entries.size() - 1)]
			if String(e["kind"]) == "field":
				GameRegistry.mark_debug_tainted("warp_field")
				AudioDirector.play_sfx(confirm_sfx, 10)
				_pending_action = {"type": "warp_field", "field_id": int(e["id"])}
				return true
			_selected_map_id = int(e["id"])
			var locs := GameRegistry.get_map_entry_locations(_selected_map_id)
			_custom_warp_x = int(locs[0].get("x", 1)) if not locs.is_empty() else 1
			_custom_warp_y = int(locs[0].get("y", 1)) if not locs.is_empty() else 1
			_page = "map_entries"
			_cursor = 0
			_msg = ""
			AudioDirector.play_sfx(confirm_sfx, 10)
			return false

		"map_entries":
			var locs := GameRegistry.get_map_entry_locations(_selected_map_id)
			var tx := _custom_warp_x
			var ty := _custom_warp_y
			var facing := 2
			if _cursor < locs.size():
				var loc := locs[_cursor]
				tx = int(loc.get("x", 1))
				ty = int(loc.get("y", 1))
				facing = int(loc.get("facing", 2))
			GameRegistry.mark_debug_tainted("warp_map")
			AudioDirector.play_sfx(confirm_sfx, 10)
			_pending_action = {
				"type": "warp_map",
				"map_id": _selected_map_id,
				"tile": Vector2i(tx, ty),
				"facing": facing,
			}
			return true

		"party_list":
			if _cursor == 0:
				GameRegistry.revive_and_restore_party()
				GameRegistry.mark_debug_tainted("full_heal")
				AudioDirector.play_sfx(confirm_sfx, 10)
				_msg = "Party fully healed & revived!"
				return false
			var hids := _get_hero_ids_sorted()
			if _cursor - 1 < hids.size():
				_selected_hero_id = hids[_cursor - 1]
				_page = "hero_edit"
				_cursor = 0
				_msg = ""
				AudioDirector.play_sfx(confirm_sfx, 10)
			return false

		"hero_edit":
			match _cursor:
				0:
					_toggle_hero_in_party(_selected_hero_id)
				1:
					if GameRegistry.has_hero_in_party(_selected_hero_id):
						GameRegistry.set_leader(_selected_hero_id)
						GameRegistry.mark_debug_tainted("party_leader")
						AudioDirector.play_sfx(confirm_sfx, 10)
						_msg = "Set as party leader."
					else:
						AudioDirector.play_sfx(err_sfx, 10)
						_msg = "Add hero to party first."
				2:
					var h := GameRegistry.get_or_create_roster_hero(_selected_hero_id)
					GameRegistry.set_hero_level_debug(_selected_hero_id, int(h.get("level", 1)) + 1)
					AudioDirector.play_sfx(confirm_sfx, 10)
				3:
					_page = "skill_list"
					_cursor = 0
					_msg = ""
					AudioDirector.play_sfx(confirm_sfx, 10)
				4:
					var h2 := GameRegistry.get_or_create_roster_hero(_selected_hero_id)
					var cid := int(h2.get("class_id", 0))
					if cid > 0:
						var s_lvs: Dictionary = h2.get("skill_levels", {}) if typeof(h2.get("skill_levels", {})) == TYPE_DICTIONARY else {}
						GameRegistry.debug_set_hero_skill_level(_selected_hero_id, cid, maxi(1, int(s_lvs.get(str(cid), 1))) + 1)
						AudioDirector.play_sfx(confirm_sfx, 10)
				5:
					var h3 := GameRegistry.get_or_create_roster_hero(_selected_hero_id)
					h3["hp"] = int(h3.get("maxHp", 30))
					h3["mp"] = int(h3.get("maxMp", 0))
					h3["status_flags"] = 0
					GameRegistry.mark_debug_tainted("heal_hero")
					GameRegistry.party_changed.emit(GameRegistry.party)
					AudioDirector.play_sfx(confirm_sfx, 10)
					_msg = "Hero healed."
			return false

		"skill_list":
			var cids := _get_class_ids_sorted()
			if cids.is_empty():
				return false
			var sid := cids[clampi(_cursor, 0, cids.size() - 1)]
			var res := GameRegistry.debug_learn_hero_skill(_selected_hero_id, sid, true)
			if bool(res.get("ok", false)):
				AudioDirector.play_sfx(confirm_sfx, 10)
				_msg = String(res.get("reason", "Skill learned."))
			else:
				AudioDirector.play_sfx(err_sfx, 10)
				_msg = String(res.get("reason", "Conditions not met."))
			return false

		"items":
			var iids := _get_filtered_item_ids()
			if not iids.is_empty():
				var iid := iids[clampi(_cursor, 0, iids.size() - 1)]
				GameRegistry.add_item(iid, 1)
				GameRegistry.mark_debug_tainted("item")
				AudioDirector.play_sfx(confirm_sfx, 10)
				var iname := String(GameRegistry.items_by_id.get(iid, {}).get("name", "Item"))
				_msg = "+1 %s (Now %d)" % [iname, GameRegistry.get_item_count(iid)]
			return false

		"switches":
			var srows := _get_switch_tab_rows()
			if not srows.is_empty():
				var sr := srows[clampi(_cursor, 0, srows.size() - 1)]
				if String(sr["kind"]) == "var":
					var vk: Variant = sr["key"]
					GameRegistry.variables[vk] = int(GameRegistry.variables.get(vk, 0)) + 10
					GameRegistry.mark_debug_tainted("variable")
					AudioDirector.play_sfx(confirm_sfx, 10)
				else:
					_toggle_switch_row(sr)
			return false

		"battle_test":
			if _cursor == 0:
				if _battle_selected_monsters.is_empty():
					AudioDirector.play_sfx(err_sfx, 10)
					_msg = "Select at least 1 monster."
					return false
				AudioDirector.play_sfx(confirm_sfx, 10)
				_pending_action = {
					"type": "battle_test",
					"monster_ids": _battle_selected_monsters.duplicate(),
					"bgm_id": _battle_bgm_id,
				}
				return true
			if _cursor == 1:
				_battle_bgm_id = (_battle_bgm_id + 1) % 33
				AudioDirector.play_sfx(confirm_sfx, 10)
				return false
			if _cursor == 2:
				_battle_selected_monsters.clear()
				AudioDirector.play_sfx(confirm_sfx, 10)
				_msg = "Monster group cleared."
				return false
			var mids := _get_monster_ids_sorted()
			if _cursor - 3 < mids.size():
				_add_battle_test_monster(mids[_cursor - 3])
			return false

		"inspect_event":
			var ev_idx := -1
			if _cursor == 0:
				ev_idx = EventDirector.find_inspectable_event_index(PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing)
			else:
				var evs := EventDirector.get_map_events_debug_summary()
				if _cursor - 1 < evs.size():
					ev_idx = int(evs[_cursor - 1]["event_index"])
			if ev_idx < 0:
				AudioDirector.play_sfx(err_sfx, 10)
				_msg = "No event nearby to inspect."
				return false
			var res := EventDirector.request_editor_inspect_event(ev_idx)
			AudioDirector.play_sfx(confirm_sfx, 10)
			_msg = String(res.get("reason", "Inspected event."))
			return false
	return false


func _toggle_hero_in_party(hid: int) -> bool:
	var confirm_sfx := int(_menu.get("choice_confirm_sfx"))
	var err_sfx := int(_menu.get("error_sfx"))
	if GameRegistry.has_hero_in_party(hid):
		if GameRegistry.party.size() <= 1:
			AudioDirector.play_sfx(err_sfx, 10)
			_msg = "Party needs at least 1 hero."
			return false
		GameRegistry.remove_party_member(hid)
		GameRegistry.mark_debug_tainted("party")
		AudioDirector.play_sfx(confirm_sfx, 10)
		_msg = "Removed from active party."
		return true
	GameRegistry.add_hero_by_id(hid)
	GameRegistry.mark_debug_tainted("party")
	AudioDirector.play_sfx(confirm_sfx, 10)
	_msg = "Added to active party."
	return true


func _toggle_switch_row(sr: Dictionary) -> bool:
	var confirm_sfx := int(_menu.get("choice_confirm_sfx"))
	var kind := String(sr["kind"])
	var idx := int(sr.get("id", 0))
	match kind:
		"switch":
			var next_v := not GameRegistry.get_switch(idx)
			GameRegistry.set_switch(idx, next_v)
			GameRegistry.mark_debug_tainted("switch")
			AudioDirector.play_sfx(confirm_sfx, 10)
			_msg = "SW #%03d -> %s" % [idx, "ON" if next_v else "OFF"]
			return true
		"treasure":
			var next_t := not GameRegistry.get_treasure_switch(idx)
			GameRegistry.set_treasure_switch(idx, next_t)
			GameRegistry.mark_debug_tainted("treasure_switch")
			AudioDirector.play_sfx(confirm_sfx, 10)
			_msg = "TR #%03d -> %s" % [idx, "ON" if next_t else "OFF"]
			return true
		"disabled_ev":
			var next_d := not bool(GameRegistry.disabled_events.get(idx, false))
			if next_d:
				GameRegistry.disabled_events[idx] = true
			else:
				GameRegistry.disabled_events.erase(idx)
			GameRegistry.mark_debug_tainted("disabled_event")
			EventDirector.refresh_all_event_sprites()
			AudioDirector.play_sfx(confirm_sfx, 10)
			_msg = "Ev#%02d -> %s" % [idx, "DISABLED" if next_d else "ACTIVE"]
			return true
	return false


func _add_battle_test_monster(mid: int) -> bool:
	var confirm_sfx := int(_menu.get("choice_confirm_sfx"))
	var err_sfx := int(_menu.get("error_sfx"))
	var mon: Dictionary = GameRegistry.monsters_by_id.get(mid, {})
	if mon.is_empty():
		return false
	if GameRegistry.is_extra_large_monster(mon):
		_battle_selected_monsters = [mid]
		AudioDirector.play_sfx(confirm_sfx, 10)
		_msg = "XL monster selected solo."
		return true
	for existing in _battle_selected_monsters:
		if GameRegistry.is_extra_large_monster(existing):
			_battle_selected_monsters.clear()
			break
	if _battle_selected_monsters.size() >= 6:
		AudioDirector.play_sfx(err_sfx, 10)
		_msg = "Max 6 monsters per battle."
		return false
	_battle_selected_monsters.append(mid)
	AudioDirector.play_sfx(confirm_sfx, 10)
	_msg = "Added %s (%d/6)" % [String(mon.get("name", "Monster")), _battle_selected_monsters.size()]
	return true
