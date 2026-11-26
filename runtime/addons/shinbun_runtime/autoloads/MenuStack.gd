extends CanvasLayer
## PS1 RPG Maker MenuStack autoload.
## Stack-based native Godot 4 Control UI for typewriter dialogue boxes,
## choice prompts, Pause Menu (Item/Magic/S ATK/Equip/Status/System),
## Inn, Item/Skill/Trade Shops, Save, Title Card, and Credits + Snapshots.

signal message_dismissed()
signal choice_selected(index: int)
signal menu_pushed(menu_name: String)
signal menu_popped(menu_name: String)
signal modal_closed()
signal load_save_requested(slot: int)
signal ui_theme_changed()

@export_group("PSX Window Styling")
@export var use_psx_window_skin: bool = true:
	set(val):
		use_psx_window_skin = val
		_refresh_ui_theme()
@export_enum("Dark Mosaic (PS1 In-Game)", "Blue Riveted", "Silver Granite", "Classic Bevel (OVL[15])") var psx_window_skin_style: int = 0:
	set(val):
		psx_window_skin_style = val
		_refresh_ui_theme()
@export var use_psx_bitmap_font: bool = true:
	set(val):
		use_psx_bitmap_font = val
		_refresh_ui_theme()
@export var psx_bitmap_font_shadow: bool = true:
	set(val):
		psx_bitmap_font_shadow = val
		_refresh_ui_theme()
@export var window_bg_color: Color = Color(0.06, 0.11, 0.28, 0.94):
	set(val):
		window_bg_color = val
		_refresh_ui_theme()
@export var window_border_color: Color = Color(0.88, 0.90, 0.96, 1.0):
	set(val):
		window_border_color = val
		_refresh_ui_theme()
@export var highlight_color: Color = Color(0.97, 0.82, 0.28, 1.0)
@export var typewriter_cps: float = 55.0
@export var message1_scroll_px_per_sec: float = 22.0
@export var scrolling_width_ratio: float = 0.67
@export var scrolling_text_align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
@export var balloon_expand_sec: float = 0.07
@export var choice_confirm_sfx: int = 1
@export var cursor_move_sfx: int = 2

var _stack: Array[String] = []
var _mode: String = ""

var _dialogue_open: bool = false
var _typewriter_tween: Tween = null
var _scroll_tween: Tween = null
var _balloon_expand_tween: Tween = null
var _waiting_choice: bool = false
var _choice_index: int = 0
var _choice_options: Array[String] = []

var _window_frame_tex_cache: Dictionary = {}
var _psx_font_standard: FontFile = null
var _psx_font_compact: FontFile = null
var _psx_font_standard_checked: bool = false
var _psx_font_compact_checked: bool = false

var _dialogue_box: PanelContainer
var _dialogue_label: Label
var _dialogue_hint: Label
var _balloon_root: Control
var _balloon_bg: NinePatchRect
var _balloon_fallback: PanelContainer
var _balloon_tail: TextureRect
var _balloon_label: Label
var _balloon_body_tex: Texture2D = null
var _balloon_tail_tex: Texture2D = null
var _balloon_tex_checked: bool = false
var _scroll_clip: Control
var _scroll_label: Label
var _choice_box: PanelContainer
var _choice_label: Label

var _overlay_root: Control

# Pause / Inn / Shop state
var _pause_tab: String = "main"
var _pause_main_cur: int = 0
var _pause_sub_cur: int = 0
var _pause_hero_idx: int = 0
var _pause_msg: String = ""

var _inn_cost: int = 0
var _inn_cursor: int = 0

var _shop_items: Array[int] = []
var _shop_mode: String = "item" # "item" | "skill" | "trade"
var _shop_sell_tab: bool = false
var _shop_hero_idx: int = 0
var _shop_trade_offer_idx: int = 0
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
	_refresh_ui_theme()


func _make_window_style(gold_border: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = window_bg_color
	style.border_color = highlight_color if gold_border else window_border_color
	style.set_border_width_all(2)
	style.set_content_margin_all(6)
	return style


func get_default_text_color() -> Color:
	if use_psx_window_skin and psx_window_skin_style == 2:
		return Color(0.08, 0.10, 0.14, 1.0)
	return Color(1.0, 1.0, 1.0, 1.0)


func get_window_style(gold_border: bool = false) -> StyleBox:
	if use_psx_window_skin:
		if psx_window_skin_style == 3:
			var bevel := StyleBoxFlat.new()
			bevel.bg_color = Color(0.18, 0.18, 0.22, 0.86)
			bevel.border_color = highlight_color if gold_border else Color(0.75, 0.75, 0.75, 1.0)
			bevel.set_border_width_all(2)
			bevel.set_content_margin_all(5)
			return bevel
		var frame_path := "res://assets/ui/ui_window_frame_dark.png"
		if psx_window_skin_style == 1:
			frame_path = "res://assets/ui/ui_window_frame_blue.png"
		elif psx_window_skin_style == 2:
			frame_path = "res://assets/ui/ui_window_frame_silver.png"
		if not _window_frame_tex_cache.has(frame_path):
			_window_frame_tex_cache[frame_path] = GameRegistry.load_texture(frame_path)
		var tex: Texture2D = _window_frame_tex_cache.get(frame_path) as Texture2D
		if tex != null:
			var sbox := StyleBoxTexture.new()
			sbox.texture = tex
			sbox.texture_margin_left = 4.0
			sbox.texture_margin_top = 4.0
			sbox.texture_margin_right = 4.0
			sbox.texture_margin_bottom = 4.0
			sbox.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
			sbox.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
			sbox.content_margin_left = 7.0
			sbox.content_margin_top = 6.0
			sbox.content_margin_right = 7.0
			sbox.content_margin_bottom = 6.0
			sbox.modulate_color = Color(1.06, 1.04, 0.96, 1.0) if gold_border else Color.WHITE
			return sbox
	return _make_window_style(gold_border)


func get_ui_bitmap_font(compact: bool = false) -> Font:
	if compact:
		if _psx_font_compact_checked:
			return _psx_font_compact
		_psx_font_compact_checked = true
		var ctex := GameRegistry.load_texture("res://assets/ui/font_psx_ui_compact.png")
		if ctex != null:
			_psx_font_compact = _build_com681_bitmap_font(ctex)
		return _psx_font_compact
	if _psx_font_standard_checked:
		return _psx_font_standard
	_psx_font_standard_checked = true
	var stex := GameRegistry.load_texture("res://assets/ui/font_psx_ui.png")
	if stex != null:
		_psx_font_standard = _build_com681_bitmap_font(stex)
	return _psx_font_standard


func _build_com681_bitmap_font(tex: Texture2D) -> FontFile:
	var src := tex.get_image()
	if src == null:
		return null
	if src.get_format() != Image.FORMAT_RGBA8:
		src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var h := src.get_height()
	if w < 256 or h < 240:
		return null
	var raw := src.get_data()
	var pixel_count := w * h
	if raw.size() < pixel_count * 4:
		return null
	var mask_bytes := PackedByteArray()
	mask_bytes.resize(pixel_count * 2)
	for i in range(pixel_count):
		var p := i * 4
		var lit := raw[p + 3] > 128 and (raw[p] > 178 or raw[p + 1] > 178 or raw[p + 2] > 178)
		var o := i * 2
		mask_bytes[o] = 255
		mask_bytes[o + 1] = 255 if lit else 0
	var mask := Image.create_from_data(w, h, false, Image.FORMAT_LA8, mask_bytes)

	var font := FontFile.new()
	font.fixed_size = 12
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.generate_mipmaps = false
	var fsz := Vector2i(12, 0)
	font.set_cache_ascent(0, 12, 10.0)
	font.set_cache_descent(0, 12, 2.0)
	font.set_texture_image(0, fsz, 0, mask)
	for ch in range(0x20, 0x7F):
		if ch == 0x20:
			font.set_glyph_advance(0, 12, ch, Vector2(4.0, 0.0))
			continue
		var u := (ch & 0xF) * 16
		var v := (ch >> 4) * 16
		var max_x := -1
		for gy in range(12):
			var row_off := (v + gy) * w + u
			for gx in range(12):
				if mask_bytes[(row_off + gx) * 2 + 1] > 128:
					if gx > max_x:
						max_x = gx
		var gw := clampi(max_x + 1, 2, 12) if max_x >= 0 else 5
		font.set_glyph_texture_idx(0, fsz, ch, 0)
		font.set_glyph_uv_rect(0, fsz, ch, Rect2(float(u), float(v), float(gw), 12.0))
		font.set_glyph_size(0, fsz, ch, Vector2(float(gw), 12.0))
		font.set_glyph_offset(0, fsz, ch, Vector2(0.0, -10.0))
		font.set_glyph_advance(0, 12, ch, Vector2(float(gw + 1), 0.0))
	if ThemeDB.fallback_font != null:
		font.fallbacks = [ThemeDB.fallback_font]
	return font


func apply_ui_font_to_label(lbl: Label, font_size: int, compact: bool = false, with_shadow: bool = true) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_size_override("font_size", font_size)
	if use_psx_bitmap_font:
		var bf := get_ui_bitmap_font(compact)
		if bf != null:
			lbl.add_theme_font_override("font", bf)
			lbl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			if with_shadow and psx_bitmap_font_shadow:
				lbl.add_theme_color_override("font_shadow_color", Color(0.12, 0.12, 0.14, 0.92))
				lbl.add_theme_constant_override("shadow_offset_x", 1)
				lbl.add_theme_constant_override("shadow_offset_y", 1)
			else:
				lbl.remove_theme_color_override("font_shadow_color")
				lbl.remove_theme_constant_override("shadow_offset_x")
				lbl.remove_theme_constant_override("shadow_offset_y")
			return
	lbl.remove_theme_font_override("font")
	lbl.remove_theme_color_override("font_shadow_color")
	lbl.remove_theme_constant_override("shadow_offset_x")
	lbl.remove_theme_constant_override("shadow_offset_y")
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_PARENT_NODE


func _apply_panel_style(panel: PanelContainer, gold_border: bool = false) -> void:
	if panel == null:
		return
	panel.add_theme_stylebox_override("panel", get_window_style(gold_border))
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if use_psx_window_skin else CanvasItem.TEXTURE_FILTER_PARENT_NODE


func _refresh_ui_theme() -> void:
	if not is_node_ready() or _dialogue_box == null:
		return
	var text_col := get_default_text_color()
	_apply_panel_style(_dialogue_box, false)
	_apply_panel_style(_choice_box, true)
	_apply_panel_style(_panel_box, true)

	apply_ui_font_to_label(_dialogue_label, 9, false, true)
	_dialogue_label.add_theme_color_override("font_color", text_col)
	apply_ui_font_to_label(_dialogue_hint, 8, false, true)
	apply_ui_font_to_label(_choice_label, 9, false, true)
	_choice_label.add_theme_color_override("font_color", text_col)
	apply_ui_font_to_label(_balloon_label, 9, false, false)
	apply_ui_font_to_label(_scroll_label, 10, false, false)
	apply_ui_font_to_label(_modal_label, 10, false, true)
	ui_theme_changed.emit()


func _build_dialogue_and_choice_ui() -> void:
	_dialogue_box = PanelContainer.new()
	_dialogue_box.name = "PSXDialogueWindow"
	_dialogue_box.visible = false
	_dialogue_box.add_theme_stylebox_override("panel", _make_window_style())
	add_child(_dialogue_box)

	var dvbox := VBoxContainer.new()
	dvbox.add_theme_constant_override("separation", 1)
	_dialogue_box.add_child(dvbox)

	_dialogue_label = Label.new()
	_dialogue_label.name = "DialogueText"
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dialogue_label.add_theme_font_size_override("font_size", 9)
	dvbox.add_child(_dialogue_label)

	_dialogue_hint = Label.new()
	_dialogue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dialogue_hint.text = "▼"
	_dialogue_hint.add_theme_font_size_override("font_size", 8)
	_dialogue_hint.add_theme_color_override("font_color", highlight_color)
	dvbox.add_child(_dialogue_hint)

	_choice_box = PanelContainer.new()
	_choice_box.name = "PSXChoiceWindow"
	_choice_box.visible = false
	_choice_box.add_theme_stylebox_override("panel", _make_window_style(true))
	add_child(_choice_box)

	_choice_label = Label.new()
	_choice_label.name = "ChoiceText"
	_choice_label.add_theme_font_size_override("font_size", 9)
	_choice_box.add_child(_choice_label)

	_balloon_root = Control.new()
	_balloon_root.name = "PSXSpeechBalloon"
	_balloon_root.visible = false
	_balloon_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_balloon_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_balloon_root)

	_balloon_bg = NinePatchRect.new()
	_balloon_bg.name = "BalloonBody"
	_balloon_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_balloon_bg.patch_margin_left = 8
	_balloon_bg.patch_margin_right = 8
	_balloon_bg.patch_margin_top = 6
	_balloon_bg.patch_margin_bottom = 6
	_balloon_bg.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	_balloon_bg.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE
	_balloon_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_balloon_root.add_child(_balloon_bg)

	var balloon_style := StyleBoxFlat.new()
	balloon_style.bg_color = Color(0.80, 0.80, 0.84, 1.0)
	balloon_style.border_color = Color(0.58, 0.58, 0.71, 1.0)
	balloon_style.set_border_width_all(2)
	balloon_style.set_corner_radius_all(4)
	_balloon_fallback = PanelContainer.new()
	_balloon_fallback.name = "BalloonFallback"
	_balloon_fallback.visible = false
	_balloon_fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_balloon_fallback.add_theme_stylebox_override("panel", balloon_style)
	_balloon_root.add_child(_balloon_fallback)

	_balloon_label = Label.new()
	_balloon_label.name = "BalloonText"
	_balloon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_balloon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_balloon_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_balloon_label.add_theme_font_size_override("font_size", 9)
	_balloon_label.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 1.0))
	_balloon_root.add_child(_balloon_label)

	_balloon_tail = TextureRect.new()
	_balloon_tail.name = "BalloonTail"
	_balloon_tail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_balloon_tail.size = Vector2(8.0, 8.0)
	_balloon_tail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_balloon_tail.stretch_mode = TextureRect.STRETCH_KEEP
	_balloon_tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_balloon_root.add_child(_balloon_tail)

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
	_scroll_label.add_theme_font_size_override("font_size", 10)
	_scroll_label.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0, 1.0))
	_scroll_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_scroll_label.add_theme_constant_override("outline_size", 2)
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
	_modal_label.add_theme_font_size_override("font_size", 10)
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


func _ensure_balloon_textures() -> bool:
	if not _balloon_tex_checked:
		_balloon_tex_checked = true
		_balloon_body_tex = GameRegistry.load_texture("res://assets/ui/ui_speech_balloon_body.png")
		_balloon_tail_tex = GameRegistry.load_texture("res://assets/ui/ui_speech_balloon_tail.png")
		if _balloon_body_tex != null:
			_balloon_bg.texture = _balloon_body_tex
		if _balloon_tail_tex != null:
			_balloon_tail.texture = _balloon_tail_tex
	return _balloon_body_tex != null


func _measure_text_size(lbl: Label, text: String, align: HorizontalAlignment, max_width: float, font_size: int) -> Vector2:
	var font := lbl.get_theme_font("font") if lbl != null else null
	if font != null:
		return font.get_multiline_string_size(text, align, max_width, font_size)
	var raw_lines := text.split("\n")
	var max_len := 1
	for ln in raw_lines:
		max_len = maxi(max_len, ln.length())
	var char_w := float(font_size) * 0.62
	return Vector2(minf(max_width, float(max_len) * char_w), float(maxi(1, raw_lines.size())) * (float(font_size) + 3.0))


func _paginate_dialogue_text(text: String, max_width: float, font_size: int = 9, max_lines: int = 4) -> Array[String]:
	var font := _dialogue_label.get_theme_font("font") if _dialogue_label != null else null
	var visual_lines: Array[String] = []
	var paragraphs := text.split("\n")
	for para in paragraphs:
		if para.strip_edges().is_empty():
			visual_lines.append("")
			continue
		var lead := ""
		var idx := 0
		while idx < para.length() and para[idx] == " ":
			lead += " "
			idx += 1
		var rest := para.substr(idx).strip_edges(false, true)
		var words := rest.split(" ", false)
		if words.is_empty():
			visual_lines.append("")
			continue
		var cur := lead + words[0]
		for wi in range(1, words.size()):
			var cand := cur + " " + words[wi]
			var w_px := font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x if font != null else float(cand.length()) * (float(font_size) * 0.62)
			if w_px <= max_width:
				cur = cand
			else:
				visual_lines.append(cur)
				cur = words[wi]
		visual_lines.append(cur)

	if visual_lines.is_empty():
		return [""]
	var pages: Array[String] = []
	var page_buf: PackedStringArray = PackedStringArray()
	for vline in visual_lines:
		if page_buf.is_empty() and vline == "":
			continue
		page_buf.append(vline)
		if page_buf.size() >= max_lines:
			while not page_buf.is_empty() and page_buf[page_buf.size() - 1] == "":
				page_buf.remove_at(page_buf.size() - 1)
			if not page_buf.is_empty():
				pages.append("\n".join(page_buf))
			page_buf.clear()
	while not page_buf.is_empty() and page_buf[page_buf.size() - 1] == "":
		page_buf.remove_at(page_buf.size() - 1)
	if not page_buf.is_empty():
		pages.append("\n".join(page_buf))
	return pages if not pages.is_empty() else [""]


func _layout_speech_balloon(chunk: String, anchor: Vector2, sprite_h: float, vp: Vector2) -> void:
	var has_tex := _ensure_balloon_textures()
	_balloon_bg.visible = has_tex
	_balloon_fallback.visible = not has_tex
	_balloon_tail.visible = has_tex and _balloon_tail_tex != null

	var max_inner_w := maxf(64.0, vp.x - 32.0)
	var text_sz := _measure_text_size(_balloon_label, chunk, HORIZONTAL_ALIGNMENT_CENTER, max_inner_w, 9)
	var inner_w := maxf(8.0, ceilf(text_sz.x) + 4.0)
	inner_w = ceilf(inner_w * 0.5) * 2.0
	var bw := clampf(inner_w + 16.0, 24.0, maxf(24.0, vp.x - 16.0))
	var bh := maxf(21.0, ceilf(text_sz.y) + 8.0)

	var above := true
	var by := roundf(anchor.y - (bh + 3.0))
	if by < 6.0:
		above = false
		by = clampf(roundf(anchor.y + sprite_h + 3.0), 6.0, maxf(6.0, vp.y - bh - 6.0))
	var bx := clampf(roundf(anchor.x - bw * 0.5), 8.0, maxf(8.0, vp.x - bw - 8.0))

	var tail_x := clampf(roundf(anchor.x - 4.0), bx + 8.0, maxf(bx + 8.0, bx + bw - 16.0))
	var tail_y := (by + bh - 5.0) if above else (by - 3.0)
	_balloon_tail.flip_v = not above
	_balloon_tail.position = Vector2(tail_x, tail_y)
	_balloon_tail.size = Vector2(8.0, 8.0)

	var target_node: Control = _balloon_bg if has_tex else _balloon_fallback
	_balloon_label.position = Vector2(bx + 8.0, by + 3.0)
	_balloon_label.size = Vector2(maxf(8.0, bw - 16.0), maxf(12.0, bh - 6.0))

	if _balloon_expand_tween != null and _balloon_expand_tween.is_valid():
		_balloon_expand_tween.kill()
	if DisplayServer.get_name() != "headless" and is_inside_tree() and balloon_expand_sec > 0.0:
		var start_w := minf(bw, 24.0)
		var start_x := clampf(roundf(tail_x + 4.0 - start_w * 0.5), bx, bx + bw - start_w)
		target_node.position = Vector2(start_x, by)
		target_node.size = Vector2(start_w, bh)
		_balloon_expand_tween = create_tween().set_parallel(true)
		_balloon_expand_tween.tween_property(target_node, "position:x", bx, balloon_expand_sec)
		_balloon_expand_tween.tween_property(target_node, "size:x", bw, balloon_expand_sec)
	else:
		target_node.position = Vector2(bx, by)
		target_node.size = Vector2(bw, bh)


func _fit_dialogue_box_for_chunk(chunk: String, vp: Vector2) -> void:
	var bottom_margin := 8.0
	var top_margin := 8.0
	var box_w := maxf(120.0, vp.x - 16.0)
	var inner_w := maxf(80.0, box_w - 16.0)
	_dialogue_box.size = Vector2(box_w, 66.0)
	_dialogue_label.custom_minimum_size = Vector2(inner_w, 0.0)
	_dialogue_label.size = Vector2(inner_w, 40.0)
	_dialogue_label.text = chunk
	var text_sz := _measure_text_size(_dialogue_label, chunk, HORIZONTAL_ALIGNMENT_LEFT, inner_w, 9)
	var hint_h := maxf(10.0, _dialogue_hint.get_combined_minimum_size().y)
	var panel_min_h := _dialogue_box.get_combined_minimum_size().y
	var min_h := 66.0
	var max_h := maxf(min_h, vp.y - top_margin - bottom_margin)
	var desired_h := maxf(maxf(min_h, panel_min_h), ceilf(text_sz.y) + ceilf(hint_h) + 18.0)
	var box_h := clampf(desired_h, min_h, max_h)
	_dialogue_box.size = Vector2(box_w, box_h)
	_dialogue_box.position = Vector2(8.0, maxf(top_margin, vp.y - bottom_margin - box_h))


func show_message(text: String, style: int = 0) -> void:
	if ScreenFX.is_pre_fade_intro():
		await ScreenFX.finish_pre_fade_intro()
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
		var scroll_w := clampf(roundf(vp.x * scrolling_width_ratio), 120.0, maxf(120.0, vp.x - 16.0))
		var scroll_x := roundf((vp.x - scroll_w) * 0.5)
		_scroll_label.horizontal_alignment = scrolling_text_align
		_scroll_label.text = text
		_scroll_label.size = Vector2(scroll_w, 0.0)
		var measured := _measure_text_size(_scroll_label, text, scrolling_text_align, scroll_w, 10)
		var est_lines := maxi(1, int(ceilf(measured.y / 12.0)))
		var label_h := maxf(measured.y + float(est_lines) * 2.0 + 16.0, _scroll_label.get_combined_minimum_size().y)
		_scroll_label.size = Vector2(scroll_w, label_h)
		_scroll_label.position = Vector2(scroll_x, vp.y + 8.0)
		_scroll_clip.visible = true
		_dialogue_open = true
		_mode = "message1"
		if _scroll_tween != null and _scroll_tween.is_valid():
			_scroll_tween.kill()
		if DisplayServer.get_name() != "headless" and is_inside_tree():
			var target_y := -label_h - 10.0
			var travel := (vp.y + 8.0) - target_y
			var dur := maxf(2.0, travel / maxf(10.0, message1_scroll_px_per_sec))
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
	var sprite_h := 32.0
	if style == 1:
		anchor = PartyCaterpillar.get_leader_screen_pos()
	elif style == 2:
		anchor = EventDirector.get_active_event_screen_pos()
		sprite_h = EventDirector.get_active_event_sprite_height()

	var use_balloon := (style == 1 or style == 2) and anchor.x >= 0.0 and anchor.y >= 0.0
	var chunks: Array[String] = []
	if use_balloon:
		var lines := text.split("\n")
		for i in range(0, maxi(1, lines.size()), 3):
			chunks.append("\n".join(lines.slice(i, mini(lines.size(), i + 3))))
	else:
		var paginate_w := maxf(100.0, vp.x - 36.0)
		chunks = _paginate_dialogue_text(text, paginate_w, 9, 4)
		_fit_dialogue_box_for_chunk(chunks[0], vp)
		_dialogue_box.visible = true

	var target_lbl := _balloon_label if use_balloon else _dialogue_label
	_dialogue_open = true
	_mode = "dialogue"

	for chunk in chunks:
		if use_balloon:
			_layout_speech_balloon(chunk, anchor, sprite_h, vp)
			_balloon_root.visible = true
		else:
			_fit_dialogue_box_for_chunk(chunk, vp)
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
	if _balloon_expand_tween != null and _balloon_expand_tween.is_valid():
		_balloon_expand_tween.kill()
	_dialogue_box.visible = false
	_balloon_root.visible = false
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
	var box_w := maxf(120.0, vp.x - 16.0)
	var inner_w := maxf(80.0, box_w - 16.0)
	_choice_box.size = Vector2(box_w, 44.0)
	_choice_label.custom_minimum_size = Vector2(inner_w, 0.0)
	_choice_label.size = Vector2(inner_w, 32.0)
	var c_sz := _measure_text_size(_choice_label, _choice_label.text, HORIZONTAL_ALIGNMENT_LEFT, inner_w, 9)
	var c_h := clampf(maxf(_choice_box.get_combined_minimum_size().y, ceilf(c_sz.y) + 16.0), 44.0, maxf(44.0, vp.y - 16.0))
	_choice_box.size = Vector2(box_w, c_h)
	_choice_box.position = Vector2(8.0, maxf(8.0, vp.y - 8.0 - c_h))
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


func _get_pause_tabs() -> Array:
	var tabs := [["item", GameRegistry.get_term("item", "Item")]]
	if GameRegistry.is_game_system_enabled(0):
		tabs.append(["magic", GameRegistry.get_term("magic", "Magic")])
	if GameRegistry.is_game_system_enabled(10):
		tabs.append(["satk", GameRegistry.get_term("s_atk", "S ATK")])
	tabs.append(["equip", GameRegistry.get_term("equip", "Equip")])
	tabs.append(["status", "Status"])
	tabs.append(["system", "System"])
	return tabs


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


func _windowed_slice_bounds(total: int, cursor: int, max_rows: int) -> Vector2i:
	if total <= max_rows:
		return Vector2i(0, total)
	var start := clampi(cursor - (max_rows / 2), 0, total - max_rows)
	return Vector2i(start, start + max_rows)


func _render_pause_menu() -> void:
	var vp := get_viewport().get_visible_rect().size
	_panel_box.position = Vector2(8.0, 8.0)
	_panel_box.size = Vector2(vp.x - 16.0, vp.y - 16.0)
	_panel_box.visible = true
	for ch in _panel_vbox.get_children():
		ch.queue_free()

	var hdr := Label.new()
	var gold_part := "%s: %d | " % [GameRegistry.get_term("currency", "Gold"), GameRegistry.currency] if GameRegistry.is_game_system_enabled(9) else ""
	hdr.text = "MENU | %sMap #%02d (Esc/M)" % [gold_part, GameRegistry.current_map_id]
	hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_ui_font_to_label(hdr, 9, false, true)
	hdr.add_theme_color_override("font_color", highlight_color)
	_panel_vbox.add_child(hdr)

	var tabs := _get_pause_tabs()
	var tab_line := PackedStringArray()
	for i in range(tabs.size()):
		var active: bool = (_pause_tab == String(tabs[i][0])) or (_pause_tab == "main" and _pause_main_cur == i)
		tab_line.append(("[%s]" if active else " %s ") % String(tabs[i][1]))
	var t_lbl := Label.new()
	t_lbl.text = " ".join(tab_line)
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_ui_font_to_label(t_lbl, 8, false, true)
	t_lbl.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0))
	_panel_vbox.add_child(t_lbl)

	var body := Label.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_ui_font_to_label(body, 8, false, true)
	body.add_theme_color_override("font_color", get_default_text_color())
	body.text = _build_pause_body_text()
	_panel_vbox.add_child(body)

	var msg_lbl := Label.new()
	msg_lbl.text = _pause_msg
	apply_ui_font_to_label(msg_lbl, 8, false, true)
	msg_lbl.add_theme_color_override("font_color", highlight_color)
	_panel_vbox.add_child(msg_lbl)


func _status_badges(flags: int) -> String:
	var b := PackedStringArray()
	if (flags & 0x01) != 0: b.append("PSN")
	if (flags & 0x02) != 0: b.append("PAR")
	if (flags & 0x04) != 0: b.append("PET")
	return "[%s]" % "/".join(b) if not b.is_empty() else ""


func _build_pause_body_text() -> String:
	var lines := PackedStringArray()
	var hp_term := GameRegistry.get_term("hp", "HP")
	var mp_term := GameRegistry.get_term("mp", "MP")
	var lv_term := GameRegistry.get_term("level", "Lv")

	if _pause_tab == "main":
		lines.append("Party (%d members):" % GameRegistry.party.size())
		for p in GameRegistry.party:
			var badge := _status_badges(int(p.get("status_flags", 0)))
			lines.append("  %s (%s)  %s.%d   %s %d/%d   %s %d/%d   %s" % [
				String(p.get("name", "")), String(p.get("class_name", "")),
				lv_term, int(p.get("level", 1)),
				hp_term, int(p.get("hp", 0)), int(p.get("maxHp", 0)),
				mp_term, int(p.get("mp", 0)), int(p.get("maxMp", 0)),
				badge,
			])
	elif _pause_tab == "item":
		lines.append("[Enter=Use, X=Drop, S=Sort]")
		var ids := GameRegistry.get_positive_inventory_ids()
		if ids.is_empty():
			lines.append("(Inventory is empty)")
		else:
			var win := _windowed_slice_bounds(ids.size(), _pause_sub_cur, 8)
			for i in range(win.x, win.y):
				var iid := ids[i]
				var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
				var pre := "▶ " if i == _pause_sub_cur else "  "
				var flag_note := "" if bool(it.get("can_drop", true)) else " [Key]"
				lines.append("%s%s x%d%s" % [pre, String(it.get("name", "Item#%d" % iid)), GameRegistry.get_item_count(iid), flag_note])
	elif _pause_tab in ["magic", "satk"]:
		var hero: Dictionary = _selected_pause_hero()
		var satk_only := (_pause_tab == "satk")
		lines.append("< %s >" % String(hero.get("name", "Hero")))
		var mgs := _get_pause_spell_ids(hero, satk_only)
		if mgs.is_empty():
			lines.append("(None learned)")
		else:
			var win := _windowed_slice_bounds(mgs.size(), _pause_sub_cur, 8)
			for i in range(win.x, win.y):
				var mid := mgs[i]
				var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
				var pre := "▶ " if i == _pause_sub_cur else "  "
				var cost_lbl := hp_term if bool(mg.get("is_special_attack", false)) else mp_term
				lines.append("%s%s (%s %d)" % [pre, String(mg.get("name", "Magic#%d" % mid)), cost_lbl, int(mg.get("mp_cost", 0))])
	elif _pause_tab == "equip":
		var hero: Dictionary = _selected_pause_hero()
		lines.append("< %s >" % String(hero.get("name", "Hero")))
		var eq: Dictionary = hero.get("equip", {})
		var slot_flags := [["head", 2], ["body", 3], ["rhand", 4], ["lhand", 5], ["acc1", 6], ["acc2", 7]]
		var slot_parts := PackedStringArray()
		for sp in slot_flags:
			var sk := String(sp[0])
			var enabled := GameRegistry.is_game_system_enabled(int(sp[1]))
			var eiid := int(eq.get(sk, 0))
			var ename := "Off" if not enabled else (String(GameRegistry.items_by_id.get(eiid, {}).get("name", "-")) if eiid > 0 else "-")
			slot_parts.append("%s:%s" % [sk.to_upper(), ename])
		for pair_i in range(0, slot_parts.size(), 2):
			if pair_i + 1 < slot_parts.size():
				lines.append(" %s | %s" % [slot_parts[pair_i], slot_parts[pair_i + 1]])
			else:
				lines.append(" %s" % slot_parts[pair_i])
		lines.append("Gear (Enter=Equip):")
		var gears := _get_equippable_inventory_ids()
		if gears.is_empty():
			lines.append(" (None)")
		else:
			var win := _windowed_slice_bounds(gears.size(), _pause_sub_cur, 5)
			for i in range(win.x, win.y):
				var giid := gears[i]
				var git: Dictionary = GameRegistry.items_by_id.get(giid, {})
				var pre := "▶ " if i == _pause_sub_cur else "  "
				lines.append("%s%s (Pwr %d)" % [pre, String(git.get("name", "Gear#%d" % giid)), int(git.get("power", 0))])
	elif _pause_tab == "status":
		var hero: Dictionary = _selected_pause_hero()
		var cstats := GameRegistry.get_hero_combat_stats(hero)
		var cid := int(hero.get("class_id", 1))
		var sk_lv := int(hero.get("skill_levels", {}).get(str(cid), 1))
		var lv := int(hero.get("level", 1))
		var next_exp := maxi(0, GameRegistry.get_exp_for_level(lv + 1) - int(hero.get("exp", 0))) if lv < 99 else 0
		lines.append("< %s >  (%s Lv.%d | %s.%d)  %s" % [
			String(hero.get("name", "")), String(hero.get("class_name", "")), sk_lv,
			lv_term, lv, _status_badges(int(hero.get("status_flags", 0))),
		])
		lines.append("  %s: %d/%d   %s: %d/%d" % [
			hp_term, int(hero.get("hp", 0)), int(hero.get("maxHp", 0)),
			mp_term, int(hero.get("mp", 0)), int(hero.get("maxMp", 0)),
		])
		lines.append("  %s(R/L): %d/%d   %s: %d   %s: %d   %s: %d   %s: %d" % [
			GameRegistry.get_term("str", "STR"), int(cstats["atk_r"]), int(cstats["atk_l"]),
			GameRegistry.get_term("def", "DEF"), int(cstats["guard"]),
			GameRegistry.get_term("agi", "AGI"), int(cstats["agi"]),
			GameRegistry.get_term("luck", "Luck"), int(cstats["luck"]),
			GameRegistry.get_term("m_def", "M DEF"), int(cstats["mdef"]),
		])
		lines.append("  %s: %d   Next Lv: %d" % [GameRegistry.get_term("exp", "EXP"), int(hero.get("exp", 0)), next_exp])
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


func _get_pause_spell_ids(hero: Dictionary, satk_only: bool) -> Array[int]:
	var res: Array[int] = []
	for raw_id in hero.get("magics", []):
		var mid := int(raw_id)
		var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
		if mg.is_empty():
			continue
		var is_sa := bool(mg.get("is_special_attack", false)) or bool(mg.get("is_satk", false))
		if is_sa == satk_only:
			res.append(mid)
	return res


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


func open_inn(cost: int) -> void:
	push_menu("inn")
	_mode = "inn"
	_inn_cost = 0 if not GameRegistry.is_game_system_enabled(9) else maxi(0, cost)
	_inn_cursor = 0
	_render_inn()
	await modal_closed
	pop_menu()
	_mode = ""


func _render_inn() -> void:
	var vp := get_viewport().get_visible_rect().size
	_panel_box.position = Vector2(24.0, 56.0)
	_panel_box.size = Vector2(vp.x - 48.0, 124.0)
	_panel_box.visible = true
	for ch in _panel_vbox.get_children():
		ch.queue_free()

	var lbl := Label.new()
	lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_ui_font_to_label(lbl, 9, false, true)
	lbl.add_theme_color_override("font_color", get_default_text_color())
	var cost_txt := "Free Rest" if _inn_cost <= 0 else ("%d %s" % [_inn_cost, GameRegistry.get_term("currency", "Gold")])
	var y_pre := "▶ Yes" if _inn_cursor == 0 else "  Yes"
	var n_pre := "▶ No" if _inn_cursor == 1 else "  No"
	lbl.text = "Welcome to the Inn!\nStay for %s?\n\n%s   |   %s" % [cost_txt, y_pre, n_pre]
	_panel_vbox.add_child(lbl)


func open_shop(entries: Array, shop_mode_or_flag: Variant = "item", legacy_sell: bool = false) -> void:
	push_menu("shop")
	_mode = "shop"
	_shop_items.clear()
	for raw_id in entries:
		_shop_items.append(int(raw_id))
	if typeof(shop_mode_or_flag) == TYPE_STRING:
		_shop_mode = String(shop_mode_or_flag)
	else:
		_shop_mode = "trade" if legacy_sell else "item"
	_shop_sell_tab = false
	_shop_hero_idx = 0
	_shop_trade_offer_idx = 0
	_shop_cursor = 0
	_shop_msg = ""
	_render_shop()
	await modal_closed
	pop_menu()
	_mode = ""


func _get_sellable_inventory_ids() -> Array[int]:
	var res: Array[int] = []
	for iid in GameRegistry.get_positive_inventory_ids():
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		if not it.is_empty() and bool(it.get("can_sell", true)):
			res.append(iid)
	return res


func _render_shop() -> void:
	var vp := get_viewport().get_visible_rect().size
	_panel_box.position = Vector2(8.0, 8.0)
	_panel_box.size = Vector2(vp.x - 16.0, vp.y - 16.0)
	_panel_box.visible = true
	for ch in _panel_vbox.get_children():
		ch.queue_free()

	var hdr := Label.new()
	hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var gname := GameRegistry.get_term("currency", "Gold")
	if _shop_mode == "skill":
		var hero := GameRegistry.party[clampi(_shop_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1))] if not GameRegistry.party.is_empty() else {}
		hdr.text = "GUILD | <%s> (L/R Hero, Enter, Esc)" % String(hero.get("name", ""))
	elif _shop_mode == "trade":
		hdr.text = "TRADE | %s: %d (L/R Offer, Enter, Esc)" % [gname, GameRegistry.currency]
	else:
		var mode_lbl := "[BUY] Sell" if not _shop_sell_tab else "Buy [SELL]"
		hdr.text = "SHOP | %s | %s: %d" % [mode_lbl, gname, GameRegistry.currency]
	apply_ui_font_to_label(hdr, 9, false, true)
	hdr.add_theme_color_override("font_color", highlight_color)
	_panel_vbox.add_child(hdr)

	var body := Label.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_ui_font_to_label(body, 8, false, true)
	body.add_theme_color_override("font_color", get_default_text_color())
	var lines := PackedStringArray()

	if _shop_mode == "skill":
		var hero := GameRegistry.party[clampi(_shop_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1))] if not GameRegistry.party.is_empty() else {}
		var win := _windowed_slice_bounds(_shop_items.size(), _shop_cursor, 8)
		for i in range(win.x, win.y):
			var sid := _shop_items[i]
			var sk: Dictionary = GameRegistry.classes_by_id.get(sid, {})
			var ok := GameRegistry.can_hero_change_skill(hero, sid)
			var pre := "▶ " if i == _shop_cursor else "  "
			lines.append("%s%s [%s]" % [pre, String(sk.get("name", "Skill#%d" % sid)), "OK" if ok else "Req"])
	elif _shop_mode == "item" and _shop_sell_tab:
		var sids := _get_sellable_inventory_ids()
		if sids.is_empty():
			lines.append("(No sellable items)")
		else:
			var win := _windowed_slice_bounds(sids.size(), _shop_cursor, 8)
			for i in range(win.x, win.y):
				var iid := sids[i]
				var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
				var pre := "▶ " if i == _shop_cursor else "  "
				lines.append("%s%s (x%d) +%d" % [pre, String(it.get("name", "")), GameRegistry.get_item_count(iid), int(it.get("price", 0)) / 2])
	else:
		if _shop_mode == "trade":
			var offers := _get_sellable_inventory_ids()
			if offers.is_empty():
				lines.append("Offer: <None>")
			else:
				var oid := offers[clampi(_shop_trade_offer_idx, 0, offers.size() - 1)]
				var oit: Dictionary = GameRegistry.items_by_id.get(oid, {})
				lines.append("Offer: <%s (+%d)>" % [String(oit.get("name", "")), int(oit.get("price", 0)) / 2])
		var win := _windowed_slice_bounds(_shop_items.size(), _shop_cursor, 7)
		for i in range(win.x, win.y):
			var iid := _shop_items[i]
			var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
			var pre := "▶ " if i == _shop_cursor else "  "
			lines.append("%s%s - %d" % [pre, String(it.get("name", "Item#%d" % iid)), int(it.get("price", 0))])

	body.text = "\n".join(lines)
	_panel_vbox.add_child(body)

	var m := Label.new()
	m.text = _shop_msg
	apply_ui_font_to_label(m, 8, false, true)
	m.add_theme_color_override("font_color", highlight_color)
	_panel_vbox.add_child(m)


func open_save_menu() -> void:
	push_menu("save")
	_mode = "save"
	AudioDirector.save_bgm()
	var vp := get_viewport().get_visible_rect().size
	_panel_box.position = Vector2(24.0, 56.0)
	_panel_box.size = Vector2(vp.x - 48.0, 124.0)
	_panel_box.visible = true
	for ch in _panel_vbox.get_children():
		ch.queue_free()

	var lbl := Label.new()
	lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_ui_font_to_label(lbl, 9, false, true)
	lbl.add_theme_color_override("font_color", get_default_text_color())
	lbl.text = "SAVE PROGRESS?\n\nMap #%02d (%d, %d) | %s: %d\n\n[Enter = Save, Esc = Cancel]" % [
		GameRegistry.current_map_id, PartyCaterpillar.leader_tile.x, PartyCaterpillar.leader_tile.y,
		GameRegistry.get_term("currency", "Gold"), GameRegistry.currency
	]
	_panel_vbox.add_child(lbl)
	await modal_closed
	pop_menu()
	_mode = ""


func run_battle(monster_ids: Array, bg_id: int = 1, no_flee: bool = false) -> bool:
	return await BattleSystem.run_battle(monster_ids, bg_id, no_flee, 0)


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


func show_credits(bgm_id: int = 255) -> void:
	push_menu("credits")
	_mode = "modal"
	if bgm_id > 0 and bgm_id != 255:
		AudioDirector.play_bgm(bgm_id)
	var cr := GameRegistry.credits
	var lines := PackedStringArray([GameRegistry.game_title, ""])
	var entries: Array = cr.get("entries", [])
	if not entries.is_empty():
		for raw_e in entries:
			var e: Dictionary = raw_e
			var r := String(e.get("role", "")).strip_edges()
			var a := String(e.get("author", "")).strip_edges()
			if not r.is_empty() or not a.is_empty():
				lines.append("%s: %s" % [r, a] if not r.is_empty() else a)
	else:
		lines.append(String(cr.get("game_design", "")))
		lines.append(String(cr.get("game_concept", "")))
		lines.append(String(cr.get("programmer", "")))
		lines.append(String(cr.get("thanks", "")))
	if not GameRegistry.snapshots.is_empty():
		lines.append("")
		lines.append("Adventure Snapshots (%d):" % GameRegistry.snapshots.size())
		for sn in GameRegistry.snapshots:
			lines.append("  • %s (%d, %d)" % [String(sn.get("map_name", "")), int(sn.get("tile_x", 0)), int(sn.get("tile_y", 0))])
	lines.append("")
	lines.append("[Press Enter / Space]")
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

	if _mode == "inn":
		_handle_inn_input(event)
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


func _handle_inn_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		_inn_cursor = 1 - _inn_cursor
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_inn()
	elif event.is_action_pressed("ui_cancel"):
		AudioDirector.play_sfx(cursor_move_sfx)
		_panel_box.visible = false
		modal_closed.emit()
	elif event.is_action_pressed("ui_accept"):
		if _inn_cursor == 0 and GameRegistry.currency >= _inn_cost:
			if _inn_cost > 0:
				GameRegistry.change_currency(-_inn_cost)
			GameRegistry.revive_and_restore_party()
			AudioDirector.play_sfx(10, 10)
			_panel_box.visible = false
			modal_closed.emit()
		elif _inn_cursor == 1:
			AudioDirector.play_sfx(cursor_move_sfx)
			_panel_box.visible = false
			modal_closed.emit()
		else:
			AudioDirector.play_sfx(3, 8)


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

	if _pause_tab == "item" and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_X or event.keycode == KEY_DELETE:
			var ids := GameRegistry.get_positive_inventory_ids()
			if not ids.is_empty():
				var iid := ids[clampi(_pause_sub_cur, 0, ids.size() - 1)]
				var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
				if bool(it.get("can_drop", true)):
					GameRegistry.add_item(iid, -1)
					_pause_msg = "Dropped %s." % String(it.get("name", ""))
				else:
					_pause_msg = "Cannot drop this item!"
				_render_pause_menu()
			return
		elif event.keycode == KEY_S or event.keycode == KEY_TAB:
			_pause_sub_cur = 0
			_pause_msg = "Inventory sorted."
			_render_pause_menu()
			return

	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		var dx := 1 if event.is_action_pressed("ui_right") else -1
		if _pause_tab in ["magic", "satk", "equip", "status"] and not GameRegistry.party.is_empty():
			_pause_hero_idx = (_pause_hero_idx + dx + GameRegistry.party.size()) % GameRegistry.party.size()
			_pause_sub_cur = 0
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_pause_menu()
		elif _pause_tab == "main":
			var tlen := _get_pause_tabs().size()
			_pause_main_cur = (_pause_main_cur + dx + tlen) % tlen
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
			return _get_pause_tabs().size()
		"item":
			return maxi(1, GameRegistry.get_positive_inventory_ids().size())
		"magic":
			return maxi(1, _get_pause_spell_ids(_selected_pause_hero(), false).size())
		"satk":
			return maxi(1, _get_pause_spell_ids(_selected_pause_hero(), true).size())
		"equip":
			return maxi(1, _get_equippable_inventory_ids().size())
		"system":
			return 4
	return 1


func _confirm_pause_action() -> void:
	if _pause_tab == "main":
		var tabs := _get_pause_tabs()
		_pause_tab = String(tabs[_pause_main_cur % tabs.size()][0])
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
		var itype := int(it.get("item_type", 0))
		var h := _selected_pause_hero()
		if itype == 10:
			var s_idx := int(it.get("sub_type", 0))
			var skeys: Array[String] = ["str", "def", "maxHp", "maxMp", "agi", "luck", "mdef"]
			var sname: String = skeys[clampi(s_idx, 0, skeys.size() - 1)]
			var boost := maxi(1, int(it.get("power", 1)))
			GameRegistry.change_hero_stat(int(h.get("id", 1)), sname, boost)
			GameRegistry.add_item(iid, -1)
			_pause_msg = "Used %s: %s +%d!" % [String(it.get("name", "")), sname.to_upper(), boost]
			AudioDirector.play_sfx(10, 10)
		elif itype == 7:
			var brk := int(it.get("break_rate_pct", 100))
			if brk >= 100 or (brk > 0 and (randi() % 100) < brk):
				GameRegistry.add_item(iid, -1)
			var pwr := absi(int(it.get("power", 25)))
			var sub := int(it.get("sub_type", 0))
			if sub == 1:
				GameRegistry.change_party_mp(pwr)
				_pause_msg = "Used %s: +%d MP!" % [String(it.get("name", "")), pwr]
			elif sub in [2, 3, 4, 5, 6, 7, 9]:
				GameRegistry.cure_party_status()
				_pause_msg = "Used %s: Status cured!" % String(it.get("name", ""))
			elif sub == 8:
				GameRegistry.revive_and_restore_party()
				_pause_msg = "Used %s: Revived!" % String(it.get("name", ""))
			else:
				GameRegistry.change_party_hp(pwr)
				_pause_msg = "Used %s: +%d HP!" % [String(it.get("name", "")), pwr]
			AudioDirector.play_sfx(10, 10)
		else:
			_pause_msg = "Used %s, nothing happened." % String(it.get("name", ""))
	elif _pause_tab in ["magic", "satk"]:
		var h := _selected_pause_hero()
		var mgs := _get_pause_spell_ids(h, _pause_tab == "satk")
		if mgs.is_empty():
			return
		var mid := mgs[clampi(_pause_sub_cur, 0, mgs.size() - 1)]
		var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
		var eff := int(mg.get("effect_id", 0))
		var cost := int(mg.get("mp_cost", 0))
		if not bool(mg.get("is_special_attack", false)) and GameRegistry.hero_has_ability(h, 1):
			cost = maxi(1, cost / 2) if cost > 0 else 0
		if eff == 31 and not GameRegistry.prohibit_escape:
			var minfo := GameRegistry.get_map_info(GameRegistry.current_map_id)
			var ex := int(minfo.get("escape_x", -1))
			var ey := int(minfo.get("escape_y", -1))
			if ex >= 0 and ey >= 0:
				_panel_box.visible = false
				modal_closed.emit()
				await MapDirector.change_map(GameRegistry.current_map_id, Vector2i(ex, ey), 0)
				return
		if eff in [2, 3, 4, 5, 6, 7, 8, 10, 11, 36] and int(h.get("mp", 0)) >= cost:
			h["mp"] = int(h["mp"]) - cost
			if eff in [3, 4, 5, 6, 7, 8, 11]:
				GameRegistry.cure_party_status()
			if eff in [10, 11]:
				GameRegistry.revive_and_restore_party()
			elif eff == 36:
				GameRegistry.change_party_mp(maxi(1, int(mg.get("power", 10))))
			elif eff == 2:
				GameRegistry.change_party_hp(maxi(10, int(mg.get("power", 25))))
			_pause_msg = "Cast %s!" % String(mg.get("name", ""))
			AudioDirector.play_sfx(10, 10)
		else:
			_pause_msg = "Cannot use right now."
			AudioDirector.play_sfx(3, 10)
	elif _pause_tab == "equip":
		var gears := _get_equippable_inventory_ids()
		if gears.is_empty():
			return
		var giid := gears[clampi(_pause_sub_cur, 0, gears.size() - 1)]
		var git: Dictionary = GameRegistry.items_by_id.get(giid, {})
		var sk := GameRegistry.get_item_slot_kind(git)
		var gsf_map := {"head": 2, "body": 3, "rhand": 4, "lhand": 5, "acc": 6}
		if not GameRegistry.is_game_system_enabled(int(gsf_map.get(sk, 4))):
			_pause_msg = "Equipment slot disabled!"
			AudioDirector.play_sfx(3, 10)
			return
		if GameRegistry.equip_item_on_hero(_pause_hero_idx, giid):
			_pause_msg = "Equipped %s!" % String(git.get("name", ""))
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
		return

	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		var dx := 1 if event.is_action_pressed("ui_right") else -1
		if _shop_mode == "item":
			_shop_sell_tab = not _shop_sell_tab
			_shop_cursor = 0
		elif _shop_mode == "skill" and not GameRegistry.party.is_empty():
			_shop_hero_idx = (_shop_hero_idx + dx + GameRegistry.party.size()) % GameRegistry.party.size()
		elif _shop_mode == "trade":
			var offers := _get_sellable_inventory_ids()
			if not offers.is_empty():
				_shop_trade_offer_idx = (_shop_trade_offer_idx + dx + offers.size()) % offers.size()
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_shop()
		return

	var list_len := _get_sellable_inventory_ids().size() if (_shop_mode == "item" and _shop_sell_tab) else _shop_items.size()
	if list_len <= 0:
		return

	if event.is_action_pressed("ui_up"):
		_shop_cursor = (_shop_cursor - 1 + list_len) % list_len
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_shop()
	elif event.is_action_pressed("ui_down"):
		_shop_cursor = (_shop_cursor + 1) % list_len
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_shop()
	elif event.is_action_pressed("ui_accept"):
		_confirm_shop_action()
		_render_shop()


func _confirm_shop_action() -> void:
	if _shop_mode == "skill":
		var sid := _shop_items[clampi(_shop_cursor, 0, _shop_items.size() - 1)]
		var hero := GameRegistry.party[clampi(_shop_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1))] if not GameRegistry.party.is_empty() else {}
		if GameRegistry.can_hero_change_skill(hero, sid):
			var sk: Dictionary = GameRegistry.classes_by_id.get(sid, {})
			var req_item := int(sk.get("req_item_id", 0))
			if req_item > 0:
				GameRegistry.add_item(req_item, -1)
			GameRegistry.change_hero_skill(int(hero.get("id", 1)), sid)
			_shop_msg = "%s learned %s!" % [String(hero.get("name", "")), String(sk.get("name", ""))]
			AudioDirector.play_sfx(11, 10)
		else:
			_shop_msg = "Requirements not met."
			AudioDirector.play_sfx(3, 8)
		return

	if _shop_mode == "item" and _shop_sell_tab:
		var sids := _get_sellable_inventory_ids()
		if sids.is_empty():
			return
		var iid := sids[clampi(_shop_cursor, 0, sids.size() - 1)]
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		GameRegistry.add_item(iid, -1)
		GameRegistry.change_currency(int(it.get("price", 0)) / 2)
		_shop_msg = "Sold %s!" % String(it.get("name", ""))
		AudioDirector.play_sfx(11, 10)
		return

	var buy_iid := _shop_items[clampi(_shop_cursor, 0, _shop_items.size() - 1)]
	var bit: Dictionary = GameRegistry.items_by_id.get(buy_iid, {})
	var bprice := int(bit.get("price", 0))

	if _shop_mode == "trade":
		var offers := _get_sellable_inventory_ids()
		if offers.is_empty():
			_shop_msg = "No item to trade."
			AudioDirector.play_sfx(3, 8)
			return
		var oid := offers[clampi(_shop_trade_offer_idx, 0, offers.size() - 1)]
		var oit: Dictionary = GameRegistry.items_by_id.get(oid, {})
		var trade_val := int(oit.get("price", 0)) / 2
		var diff := maxi(0, bprice - trade_val)
		if GameRegistry.currency >= diff:
			GameRegistry.add_item(oid, -1)
			if diff > 0:
				GameRegistry.change_currency(-diff)
			GameRegistry.add_item(buy_iid, 1)
			_shop_msg = "Traded for %s!" % String(bit.get("name", ""))
			AudioDirector.play_sfx(11, 10)
		else:
			_shop_msg = "Not enough %s!" % GameRegistry.get_term("currency", "Gold")
			AudioDirector.play_sfx(3, 8)
		return

	if GameRegistry.currency >= bprice:
		GameRegistry.change_currency(-bprice)
		GameRegistry.add_item(buy_iid, 1)
		_shop_msg = "Bought %s!" % String(bit.get("name", ""))
		AudioDirector.play_sfx(11, 10)
	else:
		_shop_msg = "Not enough %s!" % GameRegistry.get_term("currency", "Gold")
		AudioDirector.play_sfx(3, 8)
