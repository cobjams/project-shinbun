extends RefCounted
## Shared save-slot metadata, screenshot thumbnail, and UI card helpers for TitleSaveMenu.

const SAVE_SLOT_COUNT: int = 3
const BASE_VIEWPORT_SIZE := Vector2(312.0, 204.0)
const THUMB_SIZE := Vector2i(104, 68)
const THUMB_DISPLAY_SIZE := Vector2(58.0, 38.0)

const GOLD_COLOR := Color(0.97, 0.82, 0.28, 1.0)
const TEXT_IDLE_COLOR := Color(0.92, 0.94, 0.98, 1.0)
const TEXT_MUTED_COLOR := Color(0.62, 0.66, 0.74, 1.0)


static func get_thumbnail_path(slot: int) -> String:
	return GameRegistry.get_save_thumbnail_path(slot)


static func get_slot_summary(slot: int) -> Dictionary:
	return GameRegistry.get_slot_summary(slot)


static func has_any_save() -> bool:
	return GameRegistry.has_any_save(SAVE_SLOT_COUNT)


static func find_slot_by_occupied(want_occupied: bool, fallback: int) -> int:
	for idx in range(SAVE_SLOT_COUNT):
		if GameRegistry.has_save_game(idx) == want_occupied:
			return idx
	return fallback


static func find_most_recent_slot(fallback: int = 0) -> int:
	return GameRegistry.find_most_recent_slot(fallback, SAVE_SLOT_COUNT)


static func resize_thumb(img: Image) -> Image:
	return GameRegistry.resize_save_thumbnail(img)


static func save_thumbnail_image(slot: int, img: Image) -> bool:
	return GameRegistry.save_slot_thumbnail(slot, img)


static func load_thumbnail_texture(slot: int) -> Texture2D:
	return GameRegistry.load_slot_thumbnail(slot)


static func clear_save_slot(slot: int) -> void:
	GameRegistry.delete_save_slot(slot)


static func init_ctrl(ctrl: Control, node_name: String, parent: Node, full_rect: bool) -> Control:
	ctrl.name = node_name
	ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if full_rect:
		ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(ctrl)
	return ctrl


static func make_lbl(
	node_name: String, txt: String, pos_y: float, h: float, parent: Node
) -> Label:
	var lbl := init_ctrl(Label.new(), node_name, parent, false) as Label
	lbl.text = txt
	lbl.position = Vector2(0.0, pos_y)
	lbl.size = Vector2(BASE_VIEWPORT_SIZE.x, h)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return lbl


static func make_slot_style(selected: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2 if selected else 0)
	style.set_content_margin_all(4.0)
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	return style


static func make_debug_badge_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.32, 0.12, 0.04, 0.90)
	style.border_color = Color(1.0, 0.62, 0.20, 0.95)
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	style.content_margin_left = 4.0
	style.content_margin_right = 4.0
	style.content_margin_top = 0.0
	style.content_margin_bottom = 0.0
	return style


static func build_slot_cards(parent: Control, prefix: String) -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	for i in range(SAVE_SLOT_COUNT):
		var panel := init_ctrl(PanelContainer.new(), "%s_%d" % [prefix, i], parent, false)
		panel.position = Vector2(14.0, float(i * 50))
		panel.size = Vector2(284.0, 46.0)
		var hbox := init_ctrl(HBoxContainer.new(), "HBox", panel, false) as HBoxContainer
		hbox.add_theme_constant_override("separation", 6)
		var frame := init_ctrl(ColorRect.new(), "Frame", hbox, false) as ColorRect
		frame.custom_minimum_size = Vector2(60.0, 38.0)
		frame.color = Color(0.0, 0.0, 0.0, 0.25)
		var thumb_tex := init_ctrl(TextureRect.new(), "Tex", frame, false) as TextureRect
		thumb_tex.position = Vector2(1.0, 0.0)
		thumb_tex.size = THUMB_DISPLAY_SIZE
		thumb_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var thumb_fb := init_ctrl(Label.new(), "Fallback", frame, true) as Label
		thumb_fb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		thumb_fb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var vbox := init_ctrl(VBoxContainer.new(), "VBox", hbox, false) as VBoxContainer
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 1)
		var row1 := init_ctrl(HBoxContainer.new(), "Row1", vbox, false) as HBoxContainer
		row1.add_theme_constant_override("separation", 4)
		var line1 := init_ctrl(Label.new(), "L1", row1, false) as Label
		line1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line1.clip_text = true
		var dbg_badge := init_ctrl(PanelContainer.new(), "DebugBadge", row1, false) as PanelContainer
		dbg_badge.add_theme_stylebox_override("panel", make_debug_badge_style())
		dbg_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dbg_badge.visible = false
		var dbg_lbl := init_ctrl(Label.new(), "DebugLabel", dbg_badge, false) as Label
		dbg_lbl.text = "DEBUG"
		dbg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dbg_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.28, 1.0))
		cards.append({
			"panel": panel, "thumb_tex": thumb_tex, "thumb_fallback": thumb_fb,
			"line1": line1,
			"line2": init_ctrl(Label.new(), "L2", vbox, false),
			"line3": init_ctrl(Label.new(), "L3", vbox, false),
			"debug_badge": dbg_badge,
			"debug_label": dbg_lbl,
		})
	return cards


static func build_confirm_panel(parent: Node) -> Dictionary:
	var panel := init_ctrl(PanelContainer.new(), "ConfirmPanel", parent, false) as PanelContainer
	panel.position = Vector2((BASE_VIEWPORT_SIZE.x - 188.0) * 0.5, 74.0)
	panel.size = Vector2(188.0, 56.0)
	panel.visible = false
	var box := init_ctrl(VBoxContainer.new(), "VBox", panel, false) as VBoxContainer
	box.add_theme_constant_override("separation", 8)
	var prompt := init_ctrl(Label.new(), "Prompt", box, false) as Label
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hbox := init_ctrl(HBoxContainer.new(), "Row", box, false) as HBoxContainer
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 28)
	var yes_lbl := init_ctrl(Label.new(), "Yes", hbox, false) as Label
	yes_lbl.text = "Yes"
	var no_lbl := init_ctrl(Label.new(), "No", hbox, false) as Label
	no_lbl.text = "No"
	return {"panel": panel, "prompt": prompt, "yes": yes_lbl, "no": no_lbl}


static func refresh_slot_cards(cards: Array[Dictionary], cursor: int, mode: String) -> void:
	for i in range(mini(SAVE_SLOT_COUNT, cards.size())):
		var card := cards[i]
		var selected := (i == cursor)
		var summary := get_slot_summary(i)
		var exists := bool(summary["exists"])
		(card["panel"] as PanelContainer).add_theme_stylebox_override("panel", make_slot_style(selected))
		var thumb_tex := card["thumb_tex"] as TextureRect
		var thumb_fb := card["thumb_fallback"] as Label
		var loaded_tex := load_thumbnail_texture(i) if exists else null
		thumb_tex.texture = loaded_tex
		thumb_tex.visible = loaded_tex != null
		thumb_fb.visible = loaded_tex == null
		if loaded_tex == null:
			thumb_fb.text = "SAVE" if exists else "EMPTY"
			thumb_fb.add_theme_color_override("font_color", GOLD_COLOR if selected else TEXT_MUTED_COLOR)
		var l1 := card["line1"] as Label
		var l2 := card["line2"] as Label
		var l3 := card["line3"] as Label
		var is_dbg := exists and bool(summary.get("debug_tainted", false))
		if card.has("debug_badge"):
			(card["debug_badge"] as Control).visible = is_dbg
		var title_col := GOLD_COLOR if selected else (TEXT_IDLE_COLOR if exists else TEXT_MUTED_COLOR)
		var body_col := TEXT_IDLE_COLOR if exists else TEXT_MUTED_COLOR
		if exists:
			l1.text = "SLOT %d   %s" % [i + 1, String(summary["map_name"])]
			l2.text = "%s  Lv.%d   Party: %d" % [
				String(summary["leader_name"]), int(summary["leader_level"]), int(summary["party_size"])
			]
			l3.text = "%s: %d   Steps: %d" % [
				GameRegistry.get_term("currency", "Gold"), int(summary["gold"]), int(summary["step_count"])
			]
		else:
			l1.text = "SLOT %d   Empty" % [i + 1]
			l2.text = "-- Empty Slot --"
			if mode in ["new", "select_file"]:
				l3.text = "Start New Game in Slot %d" % [i + 1]
			else:
				l3.text = ("Save Progress to Slot %d" % [i + 1]) if mode == "save" else "No Save Data"
		l1.add_theme_color_override("font_color", title_col)
		l2.add_theme_color_override("font_color", body_col)
		l3.add_theme_color_override("font_color", body_col)


static func refresh_confirm_labels(cdict: Dictionary, cursor: int) -> void:
	var panel := cdict["panel"] as PanelContainer
	panel.add_theme_stylebox_override("panel", MenuStack.get_window_style(true))
	var filt := (
		CanvasItem.TEXTURE_FILTER_NEAREST if MenuStack.use_psx_window_skin
		else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	)
	panel.texture_filter = filt
	var yes_col := GOLD_COLOR if cursor == 0 else TEXT_IDLE_COLOR
	var no_col := GOLD_COLOR if cursor == 1 else TEXT_IDLE_COLOR
	(cdict["yes"] as Label).add_theme_color_override("font_color", yes_col)
	(cdict["no"] as Label).add_theme_color_override("font_color", no_col)


static func is_nav_event(event: InputEvent) -> bool:
	return (
		event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")
		or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")
	)


static func is_any_button_press(event: InputEvent) -> bool:
	if event is InputEventKey:
		return (event as InputEventKey).pressed and not (event as InputEventKey).echo
	if event is InputEventJoypadButton or event is InputEventAction or event is InputEventScreenTouch:
		return event.is_pressed()
	return is_left_click(event)


static func is_left_click(event: InputEvent) -> bool:
	var mb := event as InputEventMouseButton
	return mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT


static func process_slot_list_input(
	event: InputEvent, cards: Array[Dictionary], cursor: int
) -> Dictionary:
	var res := {"cursor": cursor, "action": "", "handled": true}
	if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		var dy := 1 if event.is_action_pressed("ui_down") else -1
		res["cursor"] = (cursor + dy + SAVE_SLOT_COUNT) % SAVE_SLOT_COUNT
		res["action"] = "move"
		AudioDirector.play_sfx(2, 10)
	elif event.is_action_pressed("ui_cancel"):
		res["action"] = "cancel"
	elif event.is_action_pressed("ui_accept"):
		res["action"] = "confirm"
	elif is_left_click(event):
		var pos := (event as InputEventMouseButton).position
		for i in range(cards.size()):
			if (cards[i]["panel"] as PanelContainer).get_global_rect().has_point(pos):
				res["cursor"] = i
				res["action"] = "confirm"
				break
	else:
		res["handled"] = false
	return res


static func process_confirm_input(event: InputEvent, cdict: Dictionary, cursor: int) -> Dictionary:
	var res := {"cursor": cursor, "choice": -1, "handled": true}
	if is_nav_event(event):
		res["cursor"] = 1 - cursor
		AudioDirector.play_sfx(2, 10)
		refresh_confirm_labels(cdict, int(res["cursor"]))
	elif event.is_action_pressed("ui_cancel"):
		res["choice"] = 1
	elif event.is_action_pressed("ui_accept"):
		res["choice"] = cursor
	elif is_left_click(event):
		var pos := (event as InputEventMouseButton).position
		if (cdict["yes"] as Label).get_global_rect().has_point(pos):
			res["cursor"] = 0
			res["choice"] = 0
		elif (cdict["no"] as Label).get_global_rect().has_point(pos):
			res["cursor"] = 1
			res["choice"] = 1
	else:
		res["handled"] = false
	return res
