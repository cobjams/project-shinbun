extends CanvasLayer
## PS1 RPG Maker MenuStack autoload.
## Stack-based native Godot 4 Control UI for typewriter dialogue boxes,
## choice prompts, Pause Menu (Stuff/Moves/Equip/Status/System), Shop, Save,
## front-view Battle UI, Title Card, and Credits.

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
@export var choice_confirm_sfx: int = 1
@export var cursor_move_sfx: int = 2

var _stack: Array[String] = []
var _mode: String = "" # "" | "dialogue" | "choice" | "pause" | "shop" | "save" | "battle" | "modal"

var _dialogue_open: bool = false
var _typewriter_tween: Tween = null
var _waiting_choice: bool = false
var _choice_index: int = 0
var _choice_options: Array[String] = []

var _dialogue_box: PanelContainer
var _dialogue_label: Label
var _dialogue_hint: Label
var _choice_box: PanelContainer
var _choice_label: Label

var _overlay_root: Control
var _tex_cache: Dictionary = {}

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

var _battle_state: Dictionary = {}
var _battle_finished_won: bool = true

var _panel_box: PanelContainer
var _panel_vbox: VBoxContainer
var _battle_root: Control
var _battle_bg: TextureRect
var _battle_enemies_hbox: HBoxContainer
var _battle_info_label: Label
var _battle_log_label: Label
var _battle_cmd_label: Label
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

	_battle_root = Control.new()
	_battle_root.name = "BattleUI"
	_battle_root.visible = false
	_battle_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_root.add_child(_battle_root)

	var b_dim := ColorRect.new()
	b_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	b_dim.color = Color(0.03, 0.04, 0.08, 0.92)
	_battle_root.add_child(b_dim)

	_battle_bg = TextureRect.new()
	_battle_bg.name = "BattleBG"
	_battle_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_battle_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_battle_root.add_child(_battle_bg)

	_battle_enemies_hbox = HBoxContainer.new()
	_battle_enemies_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_battle_enemies_hbox.add_theme_constant_override("separation", 28)
	_battle_root.add_child(_battle_enemies_hbox)

	var b_win := PanelContainer.new()
	b_win.name = "BattleWindow"
	b_win.add_theme_stylebox_override("panel", _make_window_style())
	b_win.position = Vector2(80, 440)
	b_win.size = Vector2(1120, 280)
	_battle_root.add_child(b_win)

	var b_vbox := VBoxContainer.new()
	b_vbox.add_theme_constant_override("separation", 8)
	b_win.add_child(b_vbox)

	_battle_info_label = Label.new()
	_battle_info_label.add_theme_font_size_override("font_size", 18)
	_battle_info_label.add_theme_color_override("font_color", highlight_color)
	b_vbox.add_child(_battle_info_label)

	_battle_log_label = Label.new()
	_battle_log_label.add_theme_font_size_override("font_size", 18)
	_battle_log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_vbox.add_child(_battle_log_label)

	_battle_cmd_label = Label.new()
	_battle_cmd_label.add_theme_font_size_override("font_size", 20)
	_battle_cmd_label.add_theme_color_override("font_color", Color(0.62, 0.91, 0.98))
	b_vbox.add_child(_battle_cmd_label)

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
	return not _stack.is_empty() or _dialogue_open or _waiting_choice or _mode != ""


func show_message(text: String, style: int = 0) -> void:
	if style == 4:
		ScreenFX.show_message_banner(text)
		_dialogue_open = true
		_mode = "dialogue"
		await message_dismissed
		_dialogue_open = false
		_mode = ""
		await ScreenFX.hide_message_banner()
		return

	var lines := text.split("\n")
	var vp := get_viewport().get_visible_rect().size
	if style == 3:
		_dialogue_box.position = Vector2(96.0, 72.0)
		_dialogue_box.size = Vector2(vp.x - 192.0, vp.y - 144.0)
	else:
		_dialogue_box.position = Vector2(64.0, vp.y - 210.0)
		_dialogue_box.size = Vector2(vp.x - 128.0, 176.0)

	_dialogue_box.visible = true
	_dialogue_open = true
	_mode = "dialogue"

	var step := 10 if style == 3 else 4
	for i in range(0, maxi(1, lines.size()), step):
		var chunk := "\n".join(lines.slice(i, mini(lines.size(), i + step)))
		_dialogue_label.text = chunk
		_dialogue_label.visible_characters = 0
		var total_chars := chunk.length()
		if _typewriter_tween != null and _typewriter_tween.is_valid():
			_typewriter_tween.kill()
		if total_chars > 0 and is_inside_tree():
			var dur := clampf(float(total_chars) / maxf(10.0, typewriter_cps), 0.08, 2.2)
			_typewriter_tween = create_tween()
			_typewriter_tween.tween_property(_dialogue_label, "visible_characters", total_chars, dur)
		else:
			_dialogue_label.visible_characters = -1
		await message_dismissed

	if _typewriter_tween != null and _typewriter_tween.is_valid():
		_typewriter_tween.kill()
	_dialogue_box.visible = false
	_dialogue_open = false
	_mode = ""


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
	var cur_name := GameRegistry.get_term("currency", "Change")
	hdr.text = "MENU   |   %s: %d   |   Map #%02d   (Esc / M = Close)" % [
		cur_name, GameRegistry.currency, GameRegistry.current_map_id
	]
	hdr.add_theme_font_size_override("font_size", 20)
	hdr.add_theme_color_override("font_color", highlight_color)
	_panel_vbox.add_child(hdr)

	var tabs := [
		["stuff", GameRegistry.get_term("stuff", "Stuff")],
		["moves", GameRegistry.get_term("moves", "Moves")],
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
	elif _pause_tab == "stuff":
		var ids := GameRegistry.get_positive_inventory_ids()
		if ids.is_empty():
			lines.append("(Inventory is empty)")
		else:
			for i in range(ids.size()):
				var iid := ids[i]
				var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
				var pre := "▶ " if i == _pause_sub_cur else "   "
				lines.append("%s%s  x%d" % [pre, String(it.get("name", "Item#%d" % iid)), GameRegistry.get_item_count(iid)])
	elif _pause_tab == "moves":
		var hero: Dictionary = _selected_pause_hero()
		lines.append("< %s >" % String(hero.get("name", "Hero")))
		var mgs: Array = hero.get("magics", [])
		if mgs.is_empty():
			lines.append("(No %s learned)" % GameRegistry.get_term("moves", "Moves"))
		else:
			for i in range(mgs.size()):
				var mid := int(mgs[i])
				var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
				var pre := "▶ " if i == _pause_sub_cur else "   "
				lines.append("%s%s  (%s %d)" % [pre, String(mg.get("name", "Move#%d" % mid)), mp_term, int(mg.get("mp_cost", 0))])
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
		lines.append("  EXP: %d" % int(hero.get("exp", 0)))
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
		title, GameRegistry.get_term("currency", "Change"), GameRegistry.currency,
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
		GameRegistry.get_term("currency", "Change"), GameRegistry.currency
	]
	_panel_vbox.add_child(lbl)
	await modal_closed
	pop_menu()
	_mode = ""


func run_battle(monster_ids: Array, bg_id: int = 1, no_flee: bool = false) -> bool:
	var enemies: Array = []
	for raw_id in monster_ids:
		var mid := int(raw_id)
		var mon: Dictionary = GameRegistry.monsters_by_id.get(mid, {})
		if not mon.is_empty():
			enemies.append({"mon": mon, "hp": int(mon.get("hp", 20)), "maxHp": int(mon.get("hp", 20))})
	if enemies.is_empty():
		GameRegistry.last_battle_won = true
		return true

	push_menu("battle")
	_mode = "battle"
	_battle_finished_won = false
	var names := PackedStringArray()
	for en in enemies:
		names.append(String(en["mon"].get("name", "Monster")))
	_battle_state = {
		"enemies": enemies,
		"bg_id": bg_id,
		"no_flee": no_flee,
		"cmd_cursor": 0,
		"sub_menu": "",
		"sub_cursor": 0,
		"guarding": false,
		"victory": false,
		"log": "%s appear!" % ", ".join(names),
	}
	AudioDirector.play_sfx(21, 10)
	_render_battle()
	await modal_closed
	_battle_root.visible = false
	pop_menu()
	_mode = ""
	GameRegistry.last_battle_won = _battle_finished_won
	return _battle_finished_won


func _render_battle() -> void:
	_battle_root.visible = true
	var vp := get_viewport().get_visible_rect().size
	_battle_bg.position = Vector2((vp.x - 576.0) * 0.5, 24.0)
	_battle_bg.size = Vector2(576.0, 416.0)
	var bg_file := "res://assets/backgrounds/background_%02d.png" % clampi(int(_battle_state.get("bg_id", 1)), 1, 10)
	_battle_bg.texture = _load_tex(bg_file)

	_battle_enemies_hbox.position = Vector2(120.0, 80.0)
	_battle_enemies_hbox.size = Vector2(vp.x - 240.0, 320.0)
	for ch in _battle_enemies_hbox.get_children():
		ch.queue_free()

	var enemies: Array = _battle_state.get("enemies", [])
	var alive_names := PackedStringArray()
	for en in enemies:
		if int(en["hp"]) <= 0:
			continue
		var mon: Dictionary = en["mon"]
		alive_names.append("%s (%d/%d)" % [String(mon.get("name", "")), int(en["hp"]), int(en["maxHp"])])
		var tr := TextureRect.new()
		tr.custom_minimum_size = Vector2(140.0, 180.0)
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture = _load_tex("res://assets/monsters/" + String(mon.get("sprite_file", "")))
		_battle_enemies_hbox.add_child(tr)

	var lead_txt := ""
	if not GameRegistry.party.is_empty():
		var lead := GameRegistry.party[0]
		lead_txt = "   |   %s %s:%d/%d %s:%d/%d" % [
			String(lead.get("name", "")),
			GameRegistry.get_term("hp", "HP"), int(lead.get("hp", 0)), int(lead.get("maxHp", 0)),
			GameRegistry.get_term("mp", "MP"), int(lead.get("mp", 0)), int(lead.get("maxMp", 0)),
		]
	_battle_info_label.text = (", ".join(alive_names) if not alive_names.is_empty() else "Victory!") + lead_txt
	_battle_log_label.text = String(_battle_state.get("log", ""))

	var subm := String(_battle_state.get("sub_menu", ""))
	if bool(_battle_state.get("victory", false)):
		_battle_cmd_label.text = "[Enter / Space: Continue]"
	elif subm == "moves":
		var mgs: Array = GameRegistry.party[0].get("magics", []) if not GameRegistry.party.is_empty() else []
		var sc := int(_battle_state.get("sub_cursor", 0))
		if mgs.is_empty():
			_battle_cmd_label.text = "(No %s — Esc Back)" % GameRegistry.get_term("moves", "Moves")
		else:
			var mid := int(mgs[clampi(sc, 0, mgs.size() - 1)])
			var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
			_battle_cmd_label.text = "▶ %s (MP %d)   [Up/Down, Enter Cast, Esc Back]" % [
				String(mg.get("name", "Move")), int(mg.get("mp_cost", 0))
			]
	elif subm == "stuff":
		var usable := _get_usable_inventory_ids()
		var sc := int(_battle_state.get("sub_cursor", 0))
		if usable.is_empty():
			_battle_cmd_label.text = "(No usable %s — Esc Back)" % GameRegistry.get_term("stuff", "Stuff")
		else:
			var iid := usable[clampi(sc, 0, usable.size() - 1)]
			var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
			_battle_cmd_label.text = "▶ %s x%d   [Up/Down, Enter Use, Esc Back]" % [
				String(it.get("name", "Item")), GameRegistry.get_item_count(iid)
			]
	else:
		var cmds := [
			GameRegistry.get_term("attack", "Attack"),
			GameRegistry.get_term("moves", "Moves"),
			GameRegistry.get_term("juke", "Juke"),
			GameRegistry.get_term("stuff", "Stuff"),
			"Flee",
		]
		var cur := int(_battle_state.get("cmd_cursor", 0))
		var out := PackedStringArray()
		for i in range(cmds.size()):
			out.append(("▶ %s" if i == cur else "  %s") % cmds[i])
		_battle_cmd_label.text = "   ".join(out)


func _get_usable_inventory_ids() -> Array[int]:
	var res: Array[int] = []
	for iid in GameRegistry.get_positive_inventory_ids():
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		var kind := GameRegistry.get_item_slot_kind(it)
		if kind == "consumable" or kind == "tool":
			res.append(iid)
	return res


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
	var cur := get_tree().current_scene
	if cur != null and cur.has_method("return_to_title"):
		cur.return_to_title()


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
	var cur := get_tree().current_scene
	if cur != null and cur.has_method("return_to_title"):
		cur.return_to_title()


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

	if _mode == "dialogue" and _dialogue_open:
		if event.is_action_pressed("ui_accept") or _is_left_click(event):
			if _typewriter_tween != null and _typewriter_tween.is_valid() and _typewriter_tween.is_running():
				_typewriter_tween.kill()
				_dialogue_label.visible_characters = -1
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

	if _mode == "battle":
		_handle_battle_input(event)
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
		if _pause_tab in ["moves", "equip", "status"] and not GameRegistry.party.is_empty():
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
		"stuff":
			return maxi(1, GameRegistry.get_positive_inventory_ids().size())
		"moves":
			var h := _selected_pause_hero()
			return maxi(1, h.get("magics", []).size())
		"equip":
			return maxi(1, _get_equippable_inventory_ids().size())
		"system":
			return 4
	return 1


func _confirm_pause_action() -> void:
	if _pause_tab == "main":
		var tabs := ["stuff", "moves", "equip", "status", "system"]
		_pause_tab = tabs[_pause_main_cur % 5]
		_pause_sub_cur = 0
		_pause_msg = ""
		AudioDirector.play_sfx(choice_confirm_sfx)
		return
	if _pause_tab == "stuff":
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
	elif _pause_tab == "moves":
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
					var cur := get_tree().current_scene
					if cur != null and cur.has_method("load_saved_game"):
						cur.load_saved_game(0)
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
			_shop_msg = "Not enough %s!" % GameRegistry.get_term("currency", "Change")
			AudioDirector.play_sfx(3, 8)
		_render_shop()


func _handle_battle_input(event: InputEvent) -> void:
	if bool(_battle_state.get("victory", false)):
		if event.is_action_pressed("ui_accept") or _is_left_click(event):
			_battle_finished_won = true
			modal_closed.emit()
		return

	var subm := String(_battle_state.get("sub_menu", ""))
	if event.is_action_pressed("ui_cancel"):
		if subm != "":
			_battle_state["sub_menu"] = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		else:
			_execute_battle_turn("flee")
		return

	if subm != "":
		var list_sz := 1
		if subm == "moves" and not GameRegistry.party.is_empty():
			list_sz = maxi(1, GameRegistry.party[0].get("magics", []).size())
		elif subm == "stuff":
			list_sz = maxi(1, _get_usable_inventory_ids().size())
		if event.is_action_pressed("ui_up"):
			_battle_state["sub_cursor"] = (int(_battle_state.get("sub_cursor", 0)) - 1 + list_sz) % list_sz
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif event.is_action_pressed("ui_down"):
			_battle_state["sub_cursor"] = (int(_battle_state.get("sub_cursor", 0)) + 1) % list_sz
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif event.is_action_pressed("ui_accept"):
			if subm == "moves" and not GameRegistry.party.is_empty():
				var mgs: Array = GameRegistry.party[0].get("magics", [])
				if not mgs.is_empty():
					_execute_battle_turn("cast_magic", int(mgs[mini(int(_battle_state.get("sub_cursor", 0)), mgs.size() - 1)]))
			elif subm == "stuff":
				var usable := _get_usable_inventory_ids()
				if not usable.is_empty():
					_execute_battle_turn("use_item", usable[mini(int(_battle_state.get("sub_cursor", 0)), usable.size() - 1)])
		return

	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
		_battle_state["cmd_cursor"] = (int(_battle_state.get("cmd_cursor", 0)) + 4) % 5
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_battle()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
		_battle_state["cmd_cursor"] = (int(_battle_state.get("cmd_cursor", 0)) + 1) % 5
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_battle()
	elif event.is_action_pressed("ui_accept"):
		var acts := ["attack", "moves_menu", "juke", "stuff_menu", "flee"]
		_execute_battle_turn(acts[int(_battle_state.get("cmd_cursor", 0)) % 5])


func _execute_battle_turn(kind: String, param_id: int = 0) -> void:
	if kind == "moves_menu":
		_battle_state["sub_menu"] = "moves"
		_battle_state["sub_cursor"] = 0
		_render_battle()
		return
	if kind == "stuff_menu":
		_battle_state["sub_menu"] = "stuff"
		_battle_state["sub_cursor"] = 0
		_render_battle()
		return
	if kind == "flee":
		if bool(_battle_state.get("no_flee", false)):
			_battle_state["log"] = "Can't flee from this battle!"
			AudioDirector.play_sfx(3, 10)
			_render_battle()
			return
		_battle_finished_won = false
		AudioDirector.play_sfx(18, 10)
		modal_closed.emit()
		return

	var enemies: Array = _battle_state.get("enemies", [])
	var target: Dictionary = {}
	for e in enemies:
		if int(e["hp"]) > 0:
			target = e
			break
	if target.is_empty():
		return

	var leader: Dictionary = GameRegistry.party[0] if not GameRegistry.party.is_empty() else GameRegistry.create_hero(1)
	_battle_state["guarding"] = false
	_battle_state["sub_menu"] = ""

	if kind == "cast_magic":
		var mg: Dictionary = GameRegistry.magics_by_id.get(param_id, {})
		if mg.is_empty() or int(leader.get("mp", 0)) < int(mg.get("mp_cost", 0)):
			_battle_state["log"] = "Not enough %s!" % GameRegistry.get_term("mp", "MP")
			AudioDirector.play_sfx(3, 10)
			_render_battle()
			return
		leader["mp"] = int(leader["mp"]) - int(mg["mp_cost"])
		if String(mg.get("magic_mode", "")) == "heal" or int(mg.get("effect_type", 0)) == 8:
			var heal_p := maxi(20, int(mg.get("power", 30)))
			GameRegistry.change_party_hp(heal_p)
			_battle_state["log"] = "%s casts %s! +%d HP!" % [String(leader["name"]), String(mg["name"]), heal_p]
			AudioDirector.play_sfx(10, 11)
		else:
			var bpwr := int(mg["power"]) if int(mg.get("power", 0)) > 0 else 22
			var dmg_m := maxi(8, int(float(bpwr) * 1.15 + float(leader.get("int", 6)) * 1.1 - float(target["mon"].get("mdef", 0)) * 0.25))
			target["hp"] = maxi(0, int(target["hp"]) - dmg_m)
			_battle_state["log"] = "%s casts %s! %d damage!" % [String(leader["name"]), String(mg["name"]), dmg_m]
			AudioDirector.play_sfx(33, 10)
	elif kind == "use_item":
		var it: Dictionary = GameRegistry.items_by_id.get(param_id, {})
		if it.is_empty() or GameRegistry.get_item_count(param_id) <= 0:
			return
		if GameRegistry.get_item_slot_kind(it) == "consumable":
			GameRegistry.add_item(param_id, -1)
		var heal_i := maxi(20, absi(int(it.get("power", 25))))
		GameRegistry.change_party_hp(heal_i)
		_battle_state["log"] = "Used %s! +%d HP!" % [String(it["name"]), heal_i]
		AudioDirector.play_sfx(10, 11)
	elif kind == "juke":
		_battle_state["guarding"] = true
		_battle_state["log"] = "Party defends!"
		AudioDirector.play_sfx(1, 8)
	elif kind == "attack":
		var total_dmg := 0
		for p in GameRegistry.party:
			total_dmg += maxi(4, int(float(GameRegistry.get_hero_atk(p)) * 1.5 - float(target["mon"].get("def", 0)) * 0.35 + randf() * 7.0))
		target["hp"] = maxi(0, int(target["hp"]) - total_dmg)
		_battle_state["log"] = "Party hits %s for %d!" % [String(target["mon"].get("name", "")), total_dmg]
		AudioDirector.play_sfx(25, 10)

	var alive: Array = []
	for e in enemies:
		if int(e["hp"]) > 0:
			alive.append(e)
	if alive.is_empty():
		_battle_state["victory"] = true
		var tot_exp := 0
		var tot_gold := 0
		for e in enemies:
			tot_exp += int(e["mon"].get("exp", 0))
			tot_gold += int(e["mon"].get("gold", 0))
			var did := int(e["mon"].get("drop_item_id", 0))
			if did > 0:
				GameRegistry.add_item(did, 1)
		GameRegistry.change_currency(tot_gold)
		GameRegistry.give_party_exp(tot_exp)
		_battle_state["log"] = "Victory! +%d EXP, +%d %s!" % [tot_exp, tot_gold, GameRegistry.get_term("currency", "Change")]
		AudioDirector.play_sfx(66, 10)
		_render_battle()
		return

	var atk_e: Dictionary = alive[randi() % alive.size()]
	if not GameRegistry.party.is_empty():
		var pt := GameRegistry.party[randi() % GameRegistry.party.size()]
		var mdmg := maxi(1, int(float(atk_e["mon"].get("atk", 5)) * 0.6 - float(GameRegistry.get_hero_def(pt)) * 0.3 + randf() * 5.0))
		if bool(_battle_state.get("guarding", false)):
			mdmg = maxi(1, mdmg / 2)
		pt["hp"] = maxi(1, int(pt.get("hp", 1)) - mdmg)
		_battle_state["log"] = String(_battle_state["log"]) + "\n%s strikes %s for %d!" % [
			String(atk_e["mon"].get("name", "")), String(pt.get("name", "")), mdmg
		]
	_render_battle()


func _load_tex(res_path: String) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path]
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded is Texture2D:
			tex = loaded
	elif FileAccess.file_exists(res_path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(res_path))
		if img != null:
			tex = ImageTexture.create_from_image(img)
	_tex_cache[res_path] = tex
	return tex
