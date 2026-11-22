extends CanvasLayer
## PS1 RPG Maker MenuStack autoload.
## Stack-based native Godot 4 Control UI for typewriter dialogue boxes,
## choice prompts, Pause Menu (Item/Magic/Equip/Status/System), Shop, Save,
## Title Card, and Credits. Battle UI is delegated to BattleSystem.

signal message_dismissed()
signal choice_selected(index: int)
signal menu_pushed(menu_name: String)
signal menu_popped(menu_name: String)
signal modal_closed()
signal load_save_requested(slot: int)

@export_group("PSX Window Styling")
@export var window_bg_color: Color = Color(0.06, 0.11, 0.28, 0.94)
@export var window_border_color: Color = Color(0.88, 0.90, 0.96, 1.0)
@export var highlight_color: Color = Color(0.97, 0.82, 0.28, 1.0)
@export var typewriter_cps: float = 55.0
@export var message1_scroll_px_per_sec: float = 52.0
@export var choice_confirm_sfx: int = 1
@export var cursor_move_sfx: int = 2

var _stack: Array[String] = []
var _mode: String = "" # "" | "dialogue" | "message1" | "choice" | "pause" | "shop" | "save" | "modal"

var _dialogue_open: bool = false
var _typewriter_tween: Tween = null
var _scroll_tween: Tween = null
var _waiting_choice: bool = false
var _choice_index: int = 0
var _choice_options: Array[String] = []

var _dialogue_box: PanelContainer
var _dialogue_label: Label
var _dialogue_hint: Label
var _balloon_box: PanelContainer
var _balloon_label: Label
var _scroll_clip: Control
var _scroll_label: Label
var _choice_box: PanelContainer
var _choice_label: Label

var _overlay_root: Control

# Interactive panel states
var _pause_tab: String = "main"
var _pause_main_cur: int = 0
var _pause_sub_cur: int = 0
var _pause_hero_idx: int = 0
var _pause_msg: String = ""

var _shop_items: Array[int] = []
var _shop_is_sell: bool = false
var _shop_cursor: int = 0
var _shop_msg: String = ""

var _panel_box: PanelContainer
var _panel_vbox: VBoxContainer
var _modal_rect: ColorRect
var _modal_label: Label


func _ready() -> void:
	layer = 40
	_build_dialogue_and_choice_ui()
	_build_overlay_panels()


func _make_window_style(gold_border: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = window_bg_color
	style.border_color = highlight_color if gold_border else window_border_color
	style.set_border_width_all(2)
	style.set_content_margin_all(12)
	return style


func _build_dialogue_and_choice_ui() -> void:
	_dialogue_box = PanelContainer.new()
	_dialogue_box.name = "PSXDialogueWindow"
	_dialogue_box.visible = false
	_dialogue_box.add_theme_stylebox_override("panel", _make_window_style())
	add_child(_dialogue_box)

	var dvbox := VBoxContainer.new()
	_dialogue_box.add_child(dvbox)

	_dialogue_label = Label.new()
	_dialogue_label.name = "DialogueText"
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dialogue_label.add_theme_font_size_override("font_size", 20)
	dvbox.add_child(_dialogue_label)

	_dialogue_hint = Label.new()
	_dialogue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dialogue_hint.text = "▼"
	_dialogue_hint.add_theme_color_override("font_color", highlight_color)
	dvbox.add_child(_dialogue_hint)

	_choice_box = PanelContainer.new()
	_choice_box.name = "PSXChoiceWindow"
	_choice_box.visible = false
	_choice_box.add_theme_stylebox_override("panel", _make_window_style(true))
	add_child(_choice_box)

	_choice_label = Label.new()
	_choice_label.name = "ChoiceText"
	_choice_label.add_theme_font_size_override("font_size", 20)
	_choice_box.add_child(_choice_label)

	var balloon_style := _make_window_style(false)
	balloon_style.set_corner_radius_all(6)
	balloon_style.set_content_margin_all(8)
	_balloon_box = PanelContainer.new()
	_balloon_box.name = "PSXSpeechBalloon"
	_balloon_box.visible = false
	_balloon_box.add_theme_stylebox_override("panel", balloon_style)
	add_child(_balloon_box)

	_balloon_label = Label.new()
	_balloon_label.name = "BalloonText"
	_balloon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_balloon_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_balloon_label.add_theme_font_size_override("font_size", 18)
	_balloon_box.add_child(_balloon_label)

	_scroll_clip = Control.new()
	_scroll_clip.name = "Message1ScrollClip"
	_scroll_clip.visible = false
	_scroll_clip.clip_contents = true
	_scroll_clip.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scroll_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_scroll_clip)

	_scroll_label = Label.new()
	_scroll_label.name = "Message1ScrollText"
	_scroll_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_scroll_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_scroll_label.add_theme_font_size_override("font_size", 24)
	_scroll_label.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0, 1.0))
	_scroll_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_scroll_label.add_theme_constant_override("outline_size", 4)
	_scroll_clip.add_child(_scroll_label)


func _build_overlay_panels() -> void:
	_overlay_root = Control.new()
	_overlay_root.name = "MenuOverlayRoot"
	_overlay_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay_root)

	_panel_box = PanelContainer.new()
	_panel_box.name = "MenuPanelBox"
	_panel_box.visible = false
	_panel_box.add_theme_stylebox_override("panel", _make_window_style(true))
	_overlay_root.add_child(_panel_box)

	_panel_vbox = VBoxContainer.new()
	_panel_box.add_child(_panel_vbox)

	_modal_rect = ColorRect.new()
	_modal_rect.name = "ModalScreen"
	_modal_rect.visible = false
	_modal_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_rect.color = Color(0.02, 0.02, 0.05, 0.95)
	_overlay_root.add_child(_modal_rect)

	_modal_label = Label.new()
	_modal_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_modal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_label.add_theme_font_size_override("font_size", 26)
	_modal_rect.add_child(_modal_label)


func push_menu(menu_name: String) -> void:
	_stack.append(menu_name)
	menu_pushed.emit(menu_name)


func pop_menu() -> String:
	if _stack.is_empty():
		return ""
	var popped := String(_stack.pop_back())
	menu_popped.emit(popped)
	return popped


func has_active_menu() -> bool:
	return not _stack.is_empty() or _dialogue_open or _waiting_choice or _mode != "" or BattleSystem.is_in_battle()


func show_message(text: String, style: int = 0) -> void:
	var msg_sfx := int(GameRegistry.config.get("message_sfx", 0))
	if msg_sfx > 0 and style in [0, 1, 2]:
		AudioDirector.play_sfx(msg_sfx, 10)

	if style == 4:
		ScreenFX.show_message_banner(text)
		_dialogue_open = true
		_mode = "dialogue"
		await message_dismissed
		_dialogue_open = false
		_mode = ""
		await ScreenFX.hide_message_banner()
		return

	var vp := get_viewport().get_visible_rect().size
	if style == 3:
		_scroll_label.text = text
		_scroll_label.size = Vector2(maxf(200.0, vp.x - 192.0), 0.0)
		var est_lines := maxi(1, text.split("\n").size())
		var label_h := maxf(float(est_lines) * 32.0 + 16.0, _scroll_label.get_combined_minimum_size().y)
		_scroll_label.size = Vector2(maxf(200.0, vp.x - 192.0), label_h)
		_scroll_label.position = Vector2(96.0, vp.y + 16.0)
		_scroll_clip.visible = true
		_dialogue_open = true
		_mode = "message1"
		if _scroll_tween != null and _scroll_tween.is_valid():
			_scroll_tween.kill()
		if DisplayServer.get_name() != "headless" and is_inside_tree():
			var target_y := -label_h - 24.0
			var travel := (vp.y + 16.0) - target_y
			var dur := maxf(2.0, travel / maxf(12.0, message1_scroll_px_per_sec))
			_scroll_tween = create_tween()
			_scroll_tween.tween_property(_scroll_label, "position:y", target_y, dur)
			_scroll_tween.finished.connect(_on_scroll_finished, CONNECT_ONE_SHOT)
			await message_dismissed
		if _scroll_tween != null and _scroll_tween.is_valid():
			_scroll_tween.kill()
		_scroll_clip.visible = false
		_dialogue_open = false
		_mode = ""
		return

	var anchor := Vector2(-1.0, -1.0)
	if style == 1:
		anchor = PartyCaterpillar.get_leader_screen_pos()
	elif style == 2:
		anchor = EventDirector.get_active_event_screen_pos()

	var use_balloon := (style == 1 or style == 2) and anchor.x >= 0.0 and anchor.y >= 0.0
	var lines := text.split("\n")
	if use_balloon:
		var max_chars := 12
		for ln in lines:
			max_chars = maxi(max_chars, ln.length())
		var bw := clampf(float(max_chars) * 12.0 + 36.0, 140.0, 440.0)
		var bh := clampf(float(mini(3, maxi(1, lines.size()))) * 26.0 + 24.0, 56.0, 140.0)
		var bx := clampf(anchor.x - bw * 0.5, 16.0, maxf(16.0, vp.x - bw - 16.0))
		var by := clampf(anchor.y - bh - 20.0, 16.0, maxf(16.0, vp.y - bh - 16.0))
		_balloon_box.position = Vector2(bx, by)
		_balloon_box.size = Vector2(bw, bh)
		_balloon_box.visible = true
	else:
		_dialogue_box.position = Vector2(64.0, vp.y - 210.0)
		_dialogue_box.size = Vector2(vp.x - 128.0, 176.0)
		_dialogue_box.visible = true

	var target_lbl := _balloon_label if use_balloon else _dialogue_label
	_dialogue_open = true
	_mode = "dialogue"

	var step := 3 if use_balloon else 4
	for i in range(0, maxi(1, lines.size()), step):
		var chunk := "\n".join(lines.slice(i, mini(lines.size(), i + step)))
		target_lbl.text = chunk
		target_lbl.visible_characters = 0
		var total_chars := chunk.length()
		if _typewriter_tween != null and _typewriter_tween.is_valid():
			_typewriter_tween.kill()
		if total_chars > 0 and is_inside_tree():
			var dur := clampf(float(total_chars) / maxf(10.0, typewriter_cps), 0.08, 2.2)
			_typewriter_tween = create_tween()
			_typewriter_tween.tween_property(target_lbl, "visible_characters", total_chars, dur)
		else:
			target_lbl.visible_characters = -1
		await message_dismissed

	if _typewriter_tween != null and _typewriter_tween.is_valid():
		_typewriter_tween.kill()
	_dialogue_box.visible = false
	_balloon_box.visible = false
	_dialogue_open = false
	_mode = ""


func _on_scroll_finished() -> void:
	if _mode == "message1":
		message_dismissed.emit()


func show_choices(options: Array) -> int:
	if options.is_empty():
		return 0
	_choice_options.clear()
	for opt in options:
		_choice_options.append(String(opt))
	_choice_index = 0
	_waiting_choice = true
	_mode = "choice"
	_refresh_choice_label()
	var vp := get_viewport().get_visible_rect().size
	_choice_box.position = Vector2(64.0, vp.y - 240.0)
	_choice_box.size = Vector2(vp.x - 128.0, 200.0)
	_choice_box.visible = true
	var selected: int = await choice_selected
	_choice_box.visible = false
	_waiting_choice = false
	_mode = ""
	return selected


func _refresh_choice_label() -> void:
	var lines := PackedStringArray()
	for idx in range(_choice_options.size()):
		var prefix := "▶ " if idx == _choice_index else "   "
		lines.append(prefix + _choice_options[idx])
	_choice_label.text = "\n".join(lines)


func open_pause_menu() -> void:
	if has_active_menu():
		return
	push_menu("pause_menu")
	_mode = "pause"
	_pause_tab = "main"
	_pause_main_cur = 0
	_pause_sub_cur = 0
	_pause_hero_idx = 0
	_pause_msg = ""
	AudioDirector.play_sfx(choice_confirm_sfx, 10)
	_render_pause_menu()
	await modal_closed
	pop_menu()
	_mode = ""


func _render_pause_menu() -> void:
	var vp := get_viewport().get_visible_rect().size
	_panel_box.position = Vector2(96.0, 72.0)
	_panel_box.size = Vector2(vp.x - 192.0, vp.y - 144.0)
	_panel_box.visible = true
	for ch in _panel_vbox.get_children():
		ch.queue_free()

	var hdr := Label.new()
	var cur_name := GameRegistry.get_term("currency", "Gold")
	hdr.text = "MENU   |   %s: %d   |   Map #%02d   (Esc / M = Close)" % [
		cur_name, GameRegistry.currency, GameRegistry.current_map_id
	]
	hdr.add_theme_font_size_override("font_size", 20)
	hdr.add_theme_color_override("font_color", highlight_color)
	_panel_vbox.add_child(hdr)

	var tabs := [
		["item", GameRegistry.get_term("item", "Item")],
		["magic", GameRegistry.get_term("magic", "Magic")],
		["equip", GameRegistry.get_term("equip", "Equip")],
		["status", "Status"],
		["system", "System"],
	]
	var tab_line := PackedStringArray()
	for i in range(tabs.size()):
		var active: bool = (_pause_tab == String(tabs[i][0])) or (_pause_tab == "main" and _pause_main_cur == i)
		tab_line.append(("[%s]" if active else " %s ") % String(tabs[i][1]))
	var t_lbl := Label.new()
	t_lbl.text = "   ".join(tab_line)
	t_lbl.add_theme_font_size_override("font_size", 18)
	t_lbl.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0))
	_panel_vbox.add_child(t_lbl)

	var body := Label.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 18)
	body.text = _build_pause_body_text()
	_panel_vbox.add_child(body)

	var msg_lbl := Label.new()
	msg_lbl.text = _pause_msg
	msg_lbl.add_theme_font_size_override("font_size", 18)
	msg_lbl.add_theme_color_override("font_color", highlight_color)
	_panel_vbox.add_child(msg_lbl)


func _build_pause_body_text() -> String:
	var lines := PackedStringArray()
	var hp_term := GameRegistry.get_term("hp", "HP")
	var mp_term := GameRegistry.get_term("mp", "MP")
	var lv_term := GameRegistry.get_term("level", "Lv")

	if _pause_tab == "main":
		lines.append("Party (%d members):" % GameRegistry.party.size())
		for p in GameRegistry.party:
			lines.append("  %s (%s)  %s.%d   %s %d/%d   %s %d/%d   ATK %d  DEF %d" % [
				String(p.get("name", "")), String(p.get("class_name", "")),
				lv_term, int(p.get("level", 1)),
				hp_term, int(p.get("hp", 0)), int(p.get("maxHp", 0)),
				mp_term, int(p.get("mp", 0)), int(p.get("maxMp", 0)),
				GameRegistry.get_hero_atk(p), GameRegistry.get_hero_def(p),
			])
	elif _pause_tab == "item":
		var ids := GameRegistry.get_positive_inventory_ids()
		if ids.is_empty():
			lines.append("(Inventory is empty)")
		else:
			for i in range(ids.size()):
				var iid := ids[i]
				var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
				var pre := "▶ " if i == _pause_sub_cur else "   "
				lines.append("%s%s  x%d" % [pre, String(it.get("name", "Item#%d" % iid)), GameRegistry.get_item_count(iid)])
	elif _pause_tab == "magic":
		var hero: Dictionary = _selected_pause_hero()
		lines.append("< %s >" % String(hero.get("name", "Hero")))
		var mgs: Array = hero.get("magics", [])
		if mgs.is_empty():
			lines.append("(No %s learned)" % GameRegistry.get_term("magic", "Magic"))
		else:
			for i in range(mgs.size()):
				var mid := int(mgs[i])
				var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
				var pre := "▶ " if i == _pause_sub_cur else "   "
				lines.append("%s%s  (%s %d)" % [pre, String(mg.get("name", "Magic#%d" % mid)), mp_term, int(mg.get("mp_cost", 0))])
	elif _pause_tab == "equip":
		var hero: Dictionary = _selected_pause_hero()
		lines.append("< %s >" % String(hero.get("name", "Hero")))
		var eq: Dictionary = hero.get("equip", {})
		for slot_k in ["head", "body", "rhand", "lhand", "acc1", "acc2"]:
			var eiid := int(eq.get(slot_k, 0))
			var ename := String(GameRegistry.items_by_id.get(eiid, {}).get("name", "-")) if eiid > 0 else "-"
			lines.append("  %s: %s" % [slot_k.to_upper(), ename])
		lines.append("")
		lines.append("Equippable Gear (Enter to equip):")
		var gears := _get_equippable_inventory_ids()
		if gears.is_empty():
			lines.append("  (None)")
		else:
			for i in range(gears.size()):
				var giid := gears[i]
				var git: Dictionary = GameRegistry.items_by_id.get(giid, {})
				var pre := "▶ " if i == _pause_sub_cur else "   "
				lines.append("%s%s (Pwr %d)" % [pre, String(git.get("name", "Gear#%d" % giid)), int(git.get("power", 0))])
	elif _pause_tab == "status":
		var hero: Dictionary = _selected_pause_hero()
		lines.append("< %s >  (%s %s.%d)" % [
			String(hero.get("name", "")), String(hero.get("class_name", "")),
			lv_term, int(hero.get("level", 1))
		])
		lines.append("  %s: %d/%d   %s: %d/%d" % [
			hp_term, int(hero.get("hp", 0)), int(hero.get("maxHp", 0)),
			mp_term, int(hero.get("mp", 0)), int(hero.get("maxMp", 0))
		])
		lines.append("  %s: %d   %s: %d   %s: %d   %s: %d" % [
			GameRegistry.get_term("str", "STR"), GameRegistry.get_hero_atk(hero),
			GameRegistry.get_term("def", "DEF"), GameRegistry.get_hero_def(hero),
			GameRegistry.get_term("agi", "AGI"), int(hero.get("agi", 0)),
			GameRegistry.get_term("m_def", "M DEF"), int(hero.get("mdef", 0)),
		])
		lines.append("  %s: %d" % [GameRegistry.get_term("exp", "EXP"), int(hero.get("exp", 0))])
	elif _pause_tab == "system":
		var opts := [
			"Save Game (Slot 0)",
			"Load Game (Slot 0)",
			"Audio: %s" % ("ON" if AudioDirector.audio_enabled else "OFF"),
			"Encounters: %s" % ("ON" if GameRegistry.encounters_enabled else "OFF"),
		]
		for i in range(opts.size()):
			lines.append(("▶ " if i == _pause_sub_cur else "   ") + opts[i])
	return "\n".join(lines)


func _selected_pause_hero() -> Dictionary:
	if GameRegistry.party.is_empty():
		return {}
	return GameRegistry.party[clampi(_pause_hero_idx, 0, GameRegistry.party.size() - 1)]


func _get_equippable_inventory_ids() -> Array[int]:
	var res: Array[int] = []
	for iid in GameRegistry.get_positive_inventory_ids():
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		if GameRegistry.is_equippable_slot(GameRegistry.get_item_slot_kind(it)):
			res.append(iid)
	return res


func open_shop(item_ids: Array, _is_equip_shop: bool = false, is_sell_shop: bool = false) -> void:
	push_menu("shop")
	_mode = "shop"
	_shop_items.clear()
	for raw_id in item_ids:
		_shop_items.append(int(raw_id))
	_shop_is_sell = is_sell_shop
	_shop_cursor = 0
	_shop_msg = ""
	_render_shop()
	await modal_closed
	pop_menu()
	_mode = ""


func _render_shop() -> void:
	var vp := get_viewport().get_visible_rect().size
	_panel_box.position = Vector2(140.0, 96.0)
	_panel_box.size = Vector2(vp.x - 280.0, vp.y - 192.0)
	_panel_box.visible = true
	for ch in _panel_vbox.get_children():
		ch.queue_free()

	var hdr := Label.new()
	var title := "PAWN SHOP" if _shop_is_sell else "SHOP"
	hdr.text = "%s   |   %s: %d   (Enter = %s, Esc = Exit)" % [
		title, GameRegistry.get_term("currency", "Gold"), GameRegistry.currency,
		"Sell" if _shop_is_sell else "Buy"
	]
	hdr.add_theme_font_size_override("font_size", 20)
	hdr.add_theme_color_override("font_color", highlight_color)
	_panel_vbox.add_child(hdr)

	var body := Label.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_font_size_override("font_size", 18)
	var lines := PackedStringArray()
	if _shop_items.is_empty():
		lines.append("(No items)")
	else:
		for i in range(_shop_items.size()):
			var iid := _shop_items[i]
			var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
			var price := int(it.get("price", 0)) / 2 if _shop_is_sell else int(it.get("price", 0))
			var pre := "▶ " if i == _shop_cursor else "   "
			var extra := " (x%d)" % GameRegistry.get_item_count(iid) if _shop_is_sell else ""
			lines.append("%s%s%s  —  %d" % [pre, String(it.get("name", "Item#%d" % iid)), extra, price])
	body.text = "\n".join(lines)
	_panel_vbox.add_child(body)

	var m := Label.new()
	m.text = _shop_msg
	m.add_theme_color_override("font_color", highlight_color)
	_panel_vbox.add_child(m)


func open_save_menu() -> void:
	push_menu("save")
	_mode = "save"
	AudioDirector.save_bgm()
	var vp := get_viewport().get_visible_rect().size
	_panel_box.position = Vector2(260.0, 220.0)
	_panel_box.size = Vector2(vp.x - 520.0, 220.0)
	_panel_box.visible = true
	for ch in _panel_vbox.get_children():
		ch.queue_free()

	var lbl := Label.new()
	lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.text = "SAVE PROGRESS?\n\nMap #%02d (%d, %d)   |   %s: %d\n\n[Enter = Save, Esc = Cancel]" % [
		GameRegistry.current_map_id, PartyCaterpillar.leader_tile.x, PartyCaterpillar.leader_tile.y,
		GameRegistry.get_term("currency", "Gold"), GameRegistry.currency
	]
	_panel_vbox.add_child(lbl)
	await modal_closed
	pop_menu()
	_mode = ""


func run_battle(monster_ids: Array, bg_id: int = 1, no_flee: bool = false) -> bool:
	return await BattleSystem.run_battle(monster_ids, bg_id, no_flee)


func show_title_card(text: String) -> void:
	push_menu("title_card")
	_mode = "modal"
	_modal_rect.color = Color(0.0, 0.0, 0.0, 0.85)
	_modal_label.text = text
	_modal_rect.visible = true
	await modal_closed
	_modal_rect.visible = false
	pop_menu()
	_mode = ""


func show_credits(_credits_id: int = 0) -> void:
	push_menu("credits")
	_mode = "modal"
	var cr := GameRegistry.credits
	var lines := PackedStringArray([
		GameRegistry.game_title,
		"",
		String(cr.get("game_design", "")),
		String(cr.get("game_concept", "")),
		String(cr.get("programmer", "")),
		String(cr.get("thanks", "")),
		"",
		"[Press Enter / Space]",
	])
	_modal_rect.color = Color(0.02, 0.02, 0.04, 1.0)
	_modal_label.text = "\n".join(lines)
	_modal_rect.visible = true
	await modal_closed
	_modal_rect.visible = false
	pop_menu()
	_mode = ""
	MapDirector.return_to_title()


func show_game_over() -> void:
	push_menu("gameover")
	_mode = "modal"
	_modal_rect.color = Color(0.09, 0.02, 0.03, 1.0)
	_modal_label.text = "GAME OVER\n\n[Press Enter / Space]"
	_modal_rect.visible = true
	await modal_closed
	_modal_rect.visible = false
	pop_menu()
	_mode = ""
	MapDirector.return_to_title()


func _unhandled_input(event: InputEvent) -> void:
	if _mode == "":
		return

	if _mode == "choice" and _waiting_choice:
		if event.is_action_pressed("ui_up"):
			_choice_index = (_choice_index - 1 + _choice_options.size()) % _choice_options.size()
			_refresh_choice_label()
			AudioDirector.play_sfx(cursor_move_sfx)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_down"):
			_choice_index = (_choice_index + 1) % _choice_options.size()
			_refresh_choice_label()
			AudioDirector.play_sfx(cursor_move_sfx)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_accept") or _is_left_click(event):
			AudioDirector.play_sfx(choice_confirm_sfx)
			choice_selected.emit(_choice_index)
			get_viewport().set_input_as_handled()
		return

	if _mode == "message1" and _dialogue_open:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or _is_left_click(event):
			if _scroll_tween != null and _scroll_tween.is_valid():
				_scroll_tween.kill()
			AudioDirector.play_sfx(choice_confirm_sfx)
			message_dismissed.emit()
			get_viewport().set_input_as_handled()
		return

	if _mode == "dialogue" and _dialogue_open:
		if event.is_action_pressed("ui_accept") or _is_left_click(event):
			if _typewriter_tween != null and _typewriter_tween.is_valid() and _typewriter_tween.is_running():
				_typewriter_tween.kill()
				_dialogue_label.visible_characters = -1
				if _balloon_label != null:
					_balloon_label.visible_characters = -1
			else:
				AudioDirector.play_sfx(choice_confirm_sfx)
				message_dismissed.emit()
			get_viewport().set_input_as_handled()
		return

	if _mode == "pause":
		_handle_pause_input(event)
		get_viewport().set_input_as_handled()
		return

	if _mode == "shop":
		_handle_shop_input(event)
		get_viewport().set_input_as_handled()
		return

	if _mode == "save":
		if event.is_action_pressed("ui_accept"):
			GameRegistry.save_game(0, PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing, PartyCaterpillar.hero_visible)
			AudioDirector.play_sfx(choice_confirm_sfx, 12)
			_panel_box.visible = false
			modal_closed.emit()
		elif event.is_action_pressed("ui_cancel"):
			AudioDirector.play_sfx(cursor_move_sfx)
			_panel_box.visible = false
			modal_closed.emit()
		get_viewport().set_input_as_handled()
		return

	if _mode == "modal":
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or _is_left_click(event):
			modal_closed.emit()
			get_viewport().set_input_as_handled()


func _is_left_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT


func _handle_pause_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M):
		if _pause_tab != "main":
			_pause_tab = "main"
			_pause_msg = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_pause_menu()
		else:
			AudioDirector.play_sfx(cursor_move_sfx)
			_panel_box.visible = false
			modal_closed.emit()
		return

	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		var dx := 1 if event.is_action_pressed("ui_right") else -1
		if _pause_tab in ["magic", "equip", "status"] and not GameRegistry.party.is_empty():
			_pause_hero_idx = (_pause_hero_idx + dx + GameRegistry.party.size()) % GameRegistry.party.size()
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_pause_menu()
		return

	if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		var dy := 1 if event.is_action_pressed("ui_down") else -1
		var max_len := _pause_list_len()
		if _pause_tab == "main":
			_pause_main_cur = (_pause_main_cur + dy + max_len) % max_len
		else:
			_pause_sub_cur = (_pause_sub_cur + dy + max_len) % max_len
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_pause_menu()
		return

	if event.is_action_pressed("ui_accept"):
		await _confirm_pause_action()
		if _mode == "pause":
			_render_pause_menu()


func _pause_list_len() -> int:
	match _pause_tab:
		"main":
			return 5
		"item":
			return maxi(1, GameRegistry.get_positive_inventory_ids().size())
		"magic":
			var h := _selected_pause_hero()
			return maxi(1, h.get("magics", []).size())
		"equip":
			return maxi(1, _get_equippable_inventory_ids().size())
		"system":
			return 4
	return 1


func _confirm_pause_action() -> void:
	if _pause_tab == "main":
		var tabs := ["item", "magic", "equip", "status", "system"]
		_pause_tab = tabs[_pause_main_cur % 5]
		_pause_sub_cur = 0
		_pause_msg = ""
		AudioDirector.play_sfx(choice_confirm_sfx)
		return
	if _pause_tab == "item":
		var ids := GameRegistry.get_positive_inventory_ids()
		if ids.is_empty():
			return
		var iid := ids[clampi(_pause_sub_cur, 0, ids.size() - 1)]
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		if await EventDirector.trigger_use_item_at(PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing, iid):
			_panel_box.visible = false
			modal_closed.emit()
			return
		var kind := GameRegistry.get_item_slot_kind(it)
		if kind == "consumable" or kind == "tool":
			if kind == "consumable":
				GameRegistry.add_item(iid, -1)
			var heal := maxi(15, absi(int(it.get("power", 25))))
			GameRegistry.change_party_hp(heal)
			_pause_msg = "Used %s: +%d HP!" % [String(it.get("name", "")), heal]
			AudioDirector.play_sfx(10, 10)
		else:
			_pause_msg = "Used %s, nothing happened." % String(it.get("name", ""))
	elif _pause_tab == "magic":
		var h := _selected_pause_hero()
		var mgs: Array = h.get("magics", [])
		if mgs.is_empty():
			return
		var mid := int(mgs[clampi(_pause_sub_cur, 0, mgs.size() - 1)])
		var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
		if not mg.is_empty() and String(mg.get("magic_mode", "")) == "heal" and int(h.get("mp", 0)) >= int(mg.get("mp_cost", 0)):
			h["mp"] = int(h["mp"]) - int(mg["mp_cost"])
			GameRegistry.change_party_hp(maxi(10, int(mg.get("power", 25))))
			_pause_msg = "Cast %s!" % String(mg.get("name", ""))
			AudioDirector.play_sfx(10, 10)
		else:
			_pause_msg = "Cannot use out of battle."
			AudioDirector.play_sfx(3, 10)
	elif _pause_tab == "equip":
		var gears := _get_equippable_inventory_ids()
		if gears.is_empty():
			return
		var giid := gears[clampi(_pause_sub_cur, 0, gears.size() - 1)]
		if GameRegistry.equip_item_on_hero(_pause_hero_idx, giid):
			_pause_msg = "Equipped %s!" % String(GameRegistry.items_by_id.get(giid, {}).get("name", ""))
			AudioDirector.play_sfx(1, 12)
		else:
			_pause_msg = "Cannot equip that item!"
			AudioDirector.play_sfx(3, 10)
	elif _pause_tab == "system":
		match _pause_sub_cur:
			0:
				var ok := GameRegistry.save_game(0, PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing, PartyCaterpillar.hero_visible)
				_pause_msg = "Saved to slot 0!" if ok else "Save failed."
			1:
				if GameRegistry.has_save_game(0):
					_panel_box.visible = false
					modal_closed.emit()
					load_save_requested.emit(0)
					await MapDirector.load_saved_game(0)
				else:
					_pause_msg = "No save file found."
			2:
				AudioDirector.set_audio_enabled(not AudioDirector.audio_enabled)
			3:
				GameRegistry.encounters_enabled = not GameRegistry.encounters_enabled


func _handle_shop_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		AudioDirector.play_sfx(cursor_move_sfx)
		_panel_box.visible = false
		modal_closed.emit()
	elif event.is_action_pressed("ui_up") and not _shop_items.is_empty():
		_shop_cursor = (_shop_cursor - 1 + _shop_items.size()) % _shop_items.size()
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_shop()
	elif event.is_action_pressed("ui_down") and not _shop_items.is_empty():
		_shop_cursor = (_shop_cursor + 1) % _shop_items.size()
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_shop()
	elif event.is_action_pressed("ui_accept") and not _shop_items.is_empty():
		var iid := _shop_items[_shop_cursor]
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		var price := int(it.get("price", 0))
		if _shop_is_sell:
			if GameRegistry.get_item_count(iid) > 0:
				GameRegistry.add_item(iid, -1)
				GameRegistry.change_currency(price / 2)
				_shop_msg = "Sold %s!" % String(it.get("name", ""))
				AudioDirector.play_sfx(11, 10)
			else:
				_shop_msg = "None in inventory."
				AudioDirector.play_sfx(3, 8)
		elif GameRegistry.currency >= price:
			GameRegistry.change_currency(-price)
			GameRegistry.add_item(iid, 1)
			_shop_msg = "Bought %s!" % String(it.get("name", ""))
			AudioDirector.play_sfx(11, 10)
		else:
			_shop_msg = "Not enough %s!" % GameRegistry.get_term("currency", "Gold")
			AudioDirector.play_sfx(3, 8)
		_render_shop()
