extends CanvasLayer
## Built-in looping Title Screen, Option B Start Menu (Continue / Select File / Options
## / Debug, or New Game / Options / Debug), and 3-slot Save/Load UI with blurred title & thumbnails.

signal ingame_picker_finished()

enum TitleState { INACTIVE, ATTRACT, MENU, SLOTS, OPTIONS, CONFIRM_ERASE }
enum LoopPhase { BLACK, FADE_IN, TITLE_ANIM, HOLD, FADE_OUT }
enum IngameMode { NONE, SAVE_POINT, PAUSE_SAVE, PAUSE_LOAD, INGAME_CONFIRM_OVERWRITE }

const SlotHelper := preload("res://addons/shinbun_runtime/ui/SaveSlotHelper.gd")

const TITLE_LAYER: int = 31
const INGAME_SLOT_LAYER: int = 45
const SAVE_SLOT_COUNT: int = SlotHelper.SAVE_SLOT_COUNT
const BASE_VIEWPORT_SIZE := SlotHelper.BASE_VIEWPORT_SIZE
const OPTIONS_COUNT: int = 7
const OPTIONS_TARGET_Y: float = 30.0
const OPTIONS_OFF_Y: float = 48.0

const BLACK_HOLD_SEC: float = 0.45
const TITLE_HOLD_SEC: float = 10.0
const TITLE_FADE_MULT: float = 2.0
const MENU_SLIDE_SEC: float = 0.25
const BLUR_TWEEN_SEC: float = 0.22
const BLUR_TARGET_AMOUNT: float = 2.6
const BLUR_TARGET_DIM: float = 0.18

const GOLD_COLOR := SlotHelper.GOLD_COLOR
const TEXT_IDLE_COLOR := SlotHelper.TEXT_IDLE_COLOR
const HEADER_TOP_Y: float = 6.0
const OPTION_STEP_Y: float = 22.0
const SKIN_NAMES: Array[String] = [
	"PS1 Translucent", "Dark Mosaic", "Blue Riveted", "Silver Granite"
]

const BLUR_SHADER_CODE := """shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float blur_amount : hint_range(0.0, 6.0) = 0.0;
uniform float dim_amount : hint_range(0.0, 0.8) = 0.0;
void fragment() {
	vec2 s = vec2(1.0 / 312.0, 1.0 / 204.0) * blur_amount;
	vec4 a = texture(screen_texture, SCREEN_UV) * 0.20;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(s.x, 0.0), 0.0, 1.0)) * 0.10;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(-s.x, 0.0), 0.0, 1.0)) * 0.10;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(0.0, s.y), 0.0, 1.0)) * 0.10;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(0.0, -s.y), 0.0, 1.0)) * 0.10;
	vec2 d1 = s * 0.85;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(d1.x, d1.y), 0.0, 1.0)) * 0.06;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(-d1.x, d1.y), 0.0, 1.0)) * 0.06;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(d1.x, -d1.y), 0.0, 1.0)) * 0.06;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(-d1.x, -d1.y), 0.0, 1.0)) * 0.06;
	vec2 d2 = s * 1.9;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(d2.x, 0.0), 0.0, 1.0)) * 0.04;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(-d2.x, 0.0), 0.0, 1.0)) * 0.04;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(0.0, d2.y), 0.0, 1.0)) * 0.04;
	a += texture(screen_texture, clamp(SCREEN_UV + vec2(0.0, -d2.y), 0.0, 1.0)) * 0.04;
	COLOR = vec4(a.rgb * (1.0 - dim_amount), 1.0);
}
"""

var _enabled: bool = true

@export_group("Title & Save Menu")
@export var enabled: bool = true:
	get:
		return _enabled
	set(val):
		set_enabled(val)
@export var disable_pause_on_cancel: bool = true:
	set(val):
		disable_pause_on_cancel = val
		if _enabled and is_inside_tree():
			MapDirector.open_pause_on_cancel = not disable_pause_on_cancel
@export var black_hold_sec: float = BLACK_HOLD_SEC
@export var title_hold_sec: float = TITLE_HOLD_SEC
@export var blur_enabled: bool = true
@export var blur_target_amount: float = BLUR_TARGET_AMOUNT
@export var blur_target_dim: float = BLUR_TARGET_DIM

var active_save_slot: int:
	get:
		return GameRegistry.active_save_slot
	set(val):
		GameRegistry.active_save_slot = clampi(val, 0, SAVE_SLOT_COUNT - 1)

var _on_title_active: bool = false
var _transitioning_from_title: bool = false
var _title_state: int = TitleState.INACTIVE
var _loop_phase: int = LoopPhase.BLACK
var _loop_timer: float = 0.0

var _title_text_enabled: bool = true
var _title_text: String = ""
var _title_color_idx: int = 0
var _title_place_idx: int = 0
var _title_effect_idx: int = 0
var _title_target_y: float = 78.0

var _menu_options: Array[Dictionary] = []
var _menu_cursor: int = 0
var _slot_cursor: int = 0
var _options_cursor: int = 0
var _confirm_cursor: int = 1
var _blur_amount: float = 0.0
var _dim_amount: float = 0.0

var _ingame_mode: int = IngameMode.NONE
var _ingame_slot_cursor: int = 0
var _ingame_confirm_cursor: int = 1
var _ingame_prev_mode: int = IngameMode.NONE
var _pending_pause_load_slot: int = -1
var _cached_world_screenshot: Image = null

var _bg_tex: TextureRect = null
var _loop_title_lbl: Label = null
var _blur_overlay: ColorRect = null
var _blur_mat: ShaderMaterial = null
var _menu_root: Control = null
var _menu_labels: Array[Label] = []
var _title_slot_ui: Dictionary = {}
var _options_box: Control = null
var _options_rows: Array[Label] = []
var _options_hint_lbl: Label = null
var _ingame_layer: CanvasLayer = null
var _ingame_header_lbl: Label = null
var _ingame_slot_ui: Dictionary = {}

var _title_anim_tween: Tween = null
var _ui_tween: Tween = null
var _blur_tween: Tween = null


func _ready() -> void:
	layer = TITLE_LAYER
	visible = false
	_build_ui()
	MapDirector.title_entered.connect(_enter_title_screen)
	MapDirector.title_exited.connect(_exit_title_screen)
	GameRegistry.game_saved.connect(_on_game_saved)
	AudioDirector.volume_settings_changed.connect(_on_volume_settings_changed)
	TouchControls.display_mode_changed.connect(_on_touch_display_mode_changed)
	MenuStack.ui_theme_changed.connect(_apply_ui_theme)
	EventDirector.event_started.connect(_on_event_started)
	_apply_ui_theme()
	if _enabled:
		_activate_runtime_hooks()
		if MapDirector.is_on_title():
			_enter_title_screen()


func _activate_runtime_hooks() -> void:
	MapDirector.use_custom_title_screen = true
	MapDirector.open_pause_on_cancel = not disable_pause_on_cancel
	TouchControls.register_framed_overlay("TitleSaveMenu")
	MenuStack.set_custom_save_load_handler(self)


func set_enabled(value: bool) -> void:
	if _enabled == value and is_inside_tree():
		return
	_enabled = value
	if not is_inside_tree():
		return
	if _enabled:
		_activate_runtime_hooks()
		if MapDirector.is_on_title():
			_enter_title_screen()
	else:
		if _ingame_mode != IngameMode.NONE:
			_close_ingame_slot_picker()
		if _on_title_active:
			_exit_title_screen()
		visible = false
		MenuStack.clear_custom_save_load_handler()
		TouchControls.unregister_framed_overlay("TitleSaveMenu")
		MapDirector.use_custom_title_screen = false
		MapDirector.open_pause_on_cancel = true


func _process(delta: float) -> void:
	if not _enabled:
		return
	if _on_title_active:
		advance_attract_loop(delta)


func _input(event: InputEvent) -> void:
	if not _enabled:
		return
	if _ingame_mode != IngameMode.NONE:
		_handle_ingame_slot_input(event)
	elif _on_title_active:
		_handle_title_input(event)


func get_title_state() -> int:
	return _title_state


func get_loop_phase() -> int:
	return _loop_phase


func get_menu_cursor() -> int:
	return _menu_cursor


func get_menu_option_ids() -> Array[String]:
	var ids: Array[String] = []
	for opt in _menu_options:
		ids.append(String(opt["id"]))
	return ids


func is_blur_active() -> bool:
	return _blur_amount > 0.01 and _blur_overlay != null and _blur_overlay.visible


func get_thumbnail_path(slot: int) -> String:
	return SlotHelper.get_thumbnail_path(slot)


func get_slot_summary(slot: int) -> Dictionary:
	return SlotHelper.get_slot_summary(slot)


func find_most_recent_slot(fallback: int = 0) -> int:
	return SlotHelper.find_most_recent_slot(fallback)


func save_thumbnail_image(slot: int, img: Image) -> bool:
	return SlotHelper.save_thumbnail_image(slot, img)


func load_thumbnail_texture(slot: int) -> Texture2D:
	return SlotHelper.load_thumbnail_texture(slot)


func clear_save_slot(slot: int) -> void:
	SlotHelper.clear_save_slot(slot)


func capture_world_screenshot() -> Image:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return null
	if _on_title_active or MapDirector.get_current_map_node() == null:
		return null
	return GameRegistry.capture_viewport_thumbnail(get_viewport())


func _build_ui() -> void:
	var attract := SlotHelper.init_ctrl(Control.new(), "AttractContainer", self, true) as Control
	var bg_black := (
		SlotHelper.init_ctrl(ColorRect.new(), "BackgroundBlack", attract, true) as ColorRect
	)
	bg_black.color = Color.BLACK

	_bg_tex = SlotHelper.init_ctrl(TextureRect.new(), "BgTexture", attract, true) as TextureRect
	_bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bg_tex.modulate = Color(1.0, 1.0, 1.0, 0.0)

	_loop_title_lbl = SlotHelper.make_lbl("LoopTitleLabel", "", 0.0, 28.0, attract)
	_loop_title_lbl.visible = false

	var blur_copy := BackBufferCopy.new()
	blur_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(blur_copy)

	_blur_overlay = SlotHelper.init_ctrl(ColorRect.new(), "BlurOverlay", self, true) as ColorRect
	_blur_overlay.visible = false
	var sh := Shader.new()
	sh.code = BLUR_SHADER_CODE
	_blur_mat = ShaderMaterial.new()
	_blur_mat.shader = sh
	_blur_overlay.material = _blur_mat

	_menu_root = SlotHelper.init_ctrl(Control.new(), "MenuRoot", self, true) as Control
	_menu_root.visible = false
	_menu_labels.clear()
	for i in range(4):
		_menu_labels.append(SlotHelper.make_lbl("MenuOption_%d" % i, "", 82.0, 20.0, _menu_root))

	_title_slot_ui = _build_slot_picker_group(_menu_root, "Title")
	_build_options_ui()

	_ingame_layer = CanvasLayer.new()
	_ingame_layer.name = "IngameSlotLayer"
	_ingame_layer.layer = INGAME_SLOT_LAYER
	_ingame_layer.visible = false
	add_child(_ingame_layer)

	var dim := (
		SlotHelper.init_ctrl(ColorRect.new(), "IngameBackdrop", _ingame_layer, true) as ColorRect
	)
	dim.color = Color(0.0, 0.0, 0.0, 0.62)
	_ingame_header_lbl = SlotHelper.make_lbl(
		"IngameHeader", "SAVE GAME", HEADER_TOP_Y, 20.0, _ingame_layer
	)
	_ingame_slot_ui = _build_slot_picker_group(_ingame_layer, "Ingame")


func _build_slot_picker_group(parent: Node, prefix: String) -> Dictionary:
	var box := SlotHelper.init_ctrl(Control.new(), "%sSlotsContainer" % prefix, parent, false)
	box.position = Vector2(0.0, 26.0)
	box.size = Vector2(BASE_VIEWPORT_SIZE.x, 178.0)
	var cards := SlotHelper.build_slot_cards(box, "%sSlot" % prefix)
	var hint := SlotHelper.make_lbl("%sHintLabel" % prefix, "", 158.0, 16.0, box)
	return {
		"box": box, "cards": cards, "hint": hint, "confirm": SlotHelper.build_confirm_panel(parent)
	}


func _build_options_ui() -> void:
	_options_box = SlotHelper.init_ctrl(Control.new(), "OptionsContainer", _menu_root, false)
	_options_box.position = Vector2(0.0, OPTIONS_TARGET_Y)
	_options_box.size = Vector2(BASE_VIEWPORT_SIZE.x, 174.0)
	_options_box.visible = false
	_options_rows.clear()
	for i in range(OPTIONS_COUNT):
		_options_rows.append(
			SlotHelper.make_lbl("OptionRow_%d" % i, "", float(i * 18), 16.0, _options_box)
		)
	_options_hint_lbl = SlotHelper.make_lbl("OptionsHintLabel", "", 144.0, 16.0, _options_box)


func _apply_ui_theme() -> void:
	for lbl in _menu_labels + [_ingame_header_lbl]:
		MenuStack.apply_ui_font_to_label(lbl, 12, false, true)
	for lbl in _options_rows:
		MenuStack.apply_ui_font_to_label(lbl, 10, false, true)
	MenuStack.apply_ui_font_to_label(_options_hint_lbl, 9, true, true)
	for ui_group in [_title_slot_ui, _ingame_slot_ui]:
		if ui_group.is_empty():
			continue
		MenuStack.apply_ui_font_to_label(ui_group["hint"] as Label, 9, true, true)
		var cdict := ui_group["confirm"] as Dictionary
		for key in ["prompt", "yes", "no"]:
			MenuStack.apply_ui_font_to_label(cdict[key] as Label, 10, false, true)
		for card in ui_group["cards"]:
			MenuStack.apply_ui_font_to_label(card["thumb_fallback"] as Label, 8, true, true)
			MenuStack.apply_ui_font_to_label(card["line1"] as Label, 10, false, true)
			MenuStack.apply_ui_font_to_label(card["line2"] as Label, 9, true, true)
			MenuStack.apply_ui_font_to_label(card["line3"] as Label, 9, true, true)
			if card.has("debug_label"):
				MenuStack.apply_ui_font_to_label(card["debug_label"] as Label, 8, true, true)
				(card["debug_label"] as Label).add_theme_color_override("font_color", Color(1.0, 0.78, 0.28, 1.0))
	_refresh_menu_option_colors()
	_refresh_options_ui()
	if not _title_slot_ui.is_empty():
		SlotHelper.refresh_slot_cards(
			_title_slot_ui["cards"] as Array[Dictionary], _slot_cursor, "select_file"
		)
	_refresh_ingame_slot_ui()


func _enter_title_screen() -> void:
	if not _enabled:
		return
	_on_title_active = true
	_transitioning_from_title = false
	_cached_world_screenshot = null
	_pending_pause_load_slot = -1
	_ingame_mode = IngameMode.NONE
	_ingame_layer.visible = false
	_reset_title_tweens()
	_configure_title_visuals()
	_title_state = TitleState.ATTRACT
	_loop_phase = LoopPhase.BLACK
	_loop_timer = 0.0
	_menu_cursor = 0
	_slot_cursor = SlotHelper.find_most_recent_slot(active_save_slot)
	_options_cursor = 0
	_confirm_cursor = 1
	_hide_title_overlays()
	visible = true


func _exit_title_screen() -> void:
	_on_title_active = false
	_transitioning_from_title = false
	_title_state = TitleState.INACTIVE
	_reset_title_tweens()
	_hide_title_overlays()
	_loop_title_lbl.visible = false
	visible = false


func _hide_title_overlays() -> void:
	_set_blur_params(0.0, 0.0)
	_menu_root.visible = false
	_options_box.visible = false
	(_title_slot_ui["box"] as Control).visible = false
	(_title_slot_ui["confirm"]["panel"] as PanelContainer).visible = false


func _reset_title_tweens() -> void:
	for tw in [_ui_tween, _blur_tween, _title_anim_tween]:
		if tw != null and tw.is_valid():
			tw.kill()
	ScreenFX.cleanup_title_animation(_loop_title_lbl)


func _configure_title_visuals() -> void:
	var te := GameRegistry.title_edit
	var tex := ScreenFX.load_psx_title_bg(int(te.get("bg_id", 1)))
	_bg_tex.texture = tex if tex != null else ScreenFX.load_psx_title_bg(1)
	_bg_tex.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_title_text_enabled = bool(te.get("text_enabled", true))
	var raw_title := String(te.get("title_text", "")).strip_edges()
	_title_text = raw_title if not raw_title.is_empty() else String(GameRegistry.game_title)
	_title_color_idx = int(te.get("color", 0))
	_title_place_idx = int(te.get("place", 0))
	_title_effect_idx = int(te.get("effect", 0))

	var vp := _get_logical_vp_size()
	_title_target_y = ScreenFX.get_psx_title_y(_title_place_idx, vp.y) - 12.0
	if _title_text_enabled and not _title_text.is_empty():
		var display_title := String(te.get("title_text", _title_text))
		ScreenFX.apply_psx_title_label_style(_loop_title_lbl, display_title, _title_color_idx)
		_loop_title_lbl.size = Vector2(vp.x, 28.0)
		_loop_title_lbl.position = Vector2(0.0, _title_target_y)
		_loop_title_lbl.modulate = Color.WHITE
	_loop_title_lbl.visible = false


func advance_attract_loop(delta: float) -> void:
	var base_fade := maxf(0.1, ScreenFX.default_fade_sec)
	var fade_dur := base_fade * TITLE_FADE_MULT
	_loop_timer += maxf(0.0, delta)
	match _loop_phase:
		LoopPhase.BLACK:
			_bg_tex.modulate = Color(1.0, 1.0, 1.0, 0.0)
			_loop_title_lbl.visible = false
			if _loop_timer >= black_hold_sec:
				_loop_phase = LoopPhase.FADE_IN
				_loop_timer = 0.0
		LoopPhase.FADE_IN:
			var alpha_in := clampf(_loop_timer / fade_dur, 0.0, 1.0)
			_bg_tex.modulate = Color(1.0, 1.0, 1.0, alpha_in)
			if alpha_in >= 1.0:
				_start_title_label_animation()
		LoopPhase.TITLE_ANIM:
			var done := _title_anim_tween == null or not _title_anim_tween.is_running()
			if done or _loop_timer >= base_fade + 0.2:
				_title_anim_tween = null
				ScreenFX.cleanup_title_animation(_loop_title_lbl)
				_loop_title_lbl.modulate = Color.WHITE
				_loop_title_lbl.visible = _title_text_enabled and not _title_text.is_empty()
				_loop_phase = LoopPhase.HOLD
				_loop_timer = 0.0
		LoopPhase.HOLD:
			if _loop_timer >= title_hold_sec:
				_loop_phase = LoopPhase.FADE_OUT
				_loop_timer = 0.0
		LoopPhase.FADE_OUT:
			var alpha_out := 1.0 - clampf(_loop_timer / fade_dur, 0.0, 1.0)
			_bg_tex.modulate = Color(1.0, 1.0, 1.0, alpha_out)
			if _loop_title_lbl.visible:
				_loop_title_lbl.modulate = Color(1.0, 1.0, 1.0, alpha_out)
			if alpha_out <= 0.0:
				ScreenFX.cleanup_title_animation(_loop_title_lbl)
				_loop_title_lbl.visible = false
				_bg_tex.modulate = Color(1.0, 1.0, 1.0, 0.0)
				_loop_phase = LoopPhase.BLACK
				_loop_timer = 0.0


func _start_title_label_animation() -> void:
	_loop_timer = 0.0
	if not _title_text_enabled or _title_text.is_empty():
		_loop_title_lbl.visible = false
		_loop_phase = LoopPhase.HOLD
		return
	var vp := _get_logical_vp_size()
	var display_title := String(GameRegistry.title_edit.get("title_text", _title_text))
	ScreenFX.apply_psx_title_label_style(_loop_title_lbl, display_title, _title_color_idx)
	_loop_title_lbl.size = Vector2(vp.x, 28.0)
	_title_anim_tween = ScreenFX.animate_psx_title_label(
		_loop_title_lbl, _title_effect_idx, _title_target_y, vp
	)
	if _title_anim_tween != null and _title_anim_tween.is_valid():
		_loop_phase = LoopPhase.TITLE_ANIM
	else:
		_loop_title_lbl.modulate = Color.WHITE
		_loop_title_lbl.visible = true
		_loop_phase = LoopPhase.HOLD


func _new_ui_tween(ease_mode: Tween.EaseType) -> Tween:
	if _ui_tween != null and _ui_tween.is_valid():
		_ui_tween.kill()
	_ui_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(ease_mode)
	return _ui_tween


func _rebuild_title_menu_options(preferred_id: String = "") -> void:
	if SlotHelper.has_any_save():
		_menu_options = [
			{"id": "continue", "label": "Continue"},
			{"id": "select_file", "label": "Select File"},
			{"id": "options", "label": "Options"},
		]
	else:
		_menu_options = [
			{"id": "new_game", "label": "New Game"},
			{"id": "options", "label": "Options"},
		]
	if GameRegistry.is_playtest_debug_available():
		_menu_options.append({"id": "debug", "label": "Debug"})
	var base_y := 56.0 if _menu_options.size() >= 4 else (70.0 if _menu_options.size() == 3 else 82.0)
	_menu_cursor = 0
	for i in range(_menu_labels.size()):
		var lbl := _menu_labels[i]
		if i < _menu_options.size():
			_menu_options[i]["y"] = base_y + float(i) * OPTION_STEP_Y
			lbl.text = String(_menu_options[i]["label"])
			lbl.visible = true
			lbl.modulate = Color.WHITE
			if String(_menu_options[i]["id"]) == preferred_id:
				_menu_cursor = i
		else:
			lbl.visible = false
	_refresh_menu_option_colors()


func _open_start_menu() -> void:
	_title_state = TitleState.MENU
	(_title_slot_ui["box"] as Control).visible = false
	(_title_slot_ui["confirm"]["panel"] as PanelContainer).visible = false
	_options_box.visible = false
	_rebuild_title_menu_options()
	_menu_root.visible = true
	if blur_enabled:
		_tween_blur(blur_target_amount, blur_target_dim)
	else:
		_tween_blur(0.0, 0.0)

	var vp := _get_logical_vp_size()
	for i in range(_menu_options.size()):
		_menu_labels[i].position = Vector2(0.0, vp.y + 12.0 + float(i) * OPTION_STEP_Y)
	if _can_animate():
		var tw := _new_ui_tween(Tween.EASE_OUT)
		for i in range(_menu_options.size()):
			tw.tween_property(_menu_labels[i], "position:y", float(_menu_options[i]["y"]), MENU_SLIDE_SEC)
	else:
		for i in range(_menu_options.size()):
			_menu_labels[i].position.y = float(_menu_options[i]["y"])


func _close_start_menu() -> void:
	_title_state = TitleState.ATTRACT
	_tween_blur(0.0, 0.0)
	var vp := _get_logical_vp_size()
	if _can_animate():
		var tw := _new_ui_tween(Tween.EASE_IN)
		for i in range(_menu_options.size()):
			tw.tween_property(
				_menu_labels[i], "position:y", vp.y + 12.0 + float(i) * OPTION_STEP_Y, MENU_SLIDE_SEC * 0.8
			)
		tw.finished.connect(func() -> void: _menu_root.visible = _title_state != TitleState.ATTRACT)
	else:
		_menu_root.visible = false


func _open_title_slots() -> void:
	_title_state = TitleState.SLOTS
	_slot_cursor = SlotHelper.find_most_recent_slot(active_save_slot)
	(_title_slot_ui["confirm"]["panel"] as PanelContainer).visible = false
	SlotHelper.refresh_slot_cards(
		_title_slot_ui["cards"] as Array[Dictionary], _slot_cursor, "select_file"
	)
	_set_hint(_title_slot_ui, "[OK: Play/Load  X: Erase  Back: Return]", false)
	_animate_submenu_transition(_title_slot_ui["box"] as Control, 26.0, 44.0, true, TitleState.SLOTS)


func _open_title_options() -> void:
	_title_state = TitleState.OPTIONS
	_options_cursor = 0
	_refresh_options_ui()
	_animate_submenu_transition(
		_options_box, OPTIONS_TARGET_Y, OPTIONS_OFF_Y, true, TitleState.OPTIONS
	)


func _back_to_title_menu(from_box: Control, exit_y: float, keep_id: String) -> void:
	_title_state = TitleState.MENU
	(_title_slot_ui["confirm"]["panel"] as PanelContainer).visible = false
	_rebuild_title_menu_options(keep_id)
	var back_y := 26.0 if from_box != _options_box else OPTIONS_TARGET_Y
	_animate_submenu_transition(from_box, back_y, exit_y, false, TitleState.MENU)


func _animate_submenu_transition(
	box: Control, target_y: float, off_y: float, entering: bool, active_state: int
) -> void:
	for i in range(_menu_options.size()):
		_menu_labels[i].visible = true
	box.visible = true
	if not _can_animate():
		for i in range(_menu_options.size()):
			var is_sel := (i == _menu_cursor)
			var target_pos_y := HEADER_TOP_Y if (entering and is_sel) else float(_menu_options[i]["y"])
			_menu_labels[i].position.y = target_pos_y
			_menu_labels[i].modulate.a = 0.0 if (entering and not is_sel) else 1.0
			_menu_labels[i].visible = (not entering) or is_sel
		box.position.y = target_y
		box.modulate.a = 1.0
		box.visible = entering
		return
	var tw := _new_ui_tween(Tween.EASE_OUT)
	if entering:
		box.modulate.a = 0.0
		box.position.y = off_y
		for i in range(_menu_options.size()):
			if i == _menu_cursor:
				tw.tween_property(_menu_labels[i], "position:y", HEADER_TOP_Y, MENU_SLIDE_SEC)
			else:
				tw.tween_property(_menu_labels[i], "modulate:a", 0.0, MENU_SLIDE_SEC * 0.65)
		tw.tween_property(box, "position:y", target_y, MENU_SLIDE_SEC)
		tw.tween_property(box, "modulate:a", 1.0, MENU_SLIDE_SEC)
		tw.finished.connect(func() -> void:
			if _title_state in [active_state, TitleState.CONFIRM_ERASE]:
				for i in range(_menu_options.size()):
					_menu_labels[i].visible = (i == _menu_cursor)
		)
	else:
		for i in range(_menu_options.size()):
			_menu_labels[i].position.y = HEADER_TOP_Y if i == _menu_cursor else float(_menu_options[i]["y"])
			tw.tween_property(_menu_labels[i], "position:y", float(_menu_options[i]["y"]), MENU_SLIDE_SEC)
			tw.tween_property(_menu_labels[i], "modulate:a", 1.0, MENU_SLIDE_SEC)
		tw.tween_property(box, "position:y", off_y, MENU_SLIDE_SEC * 0.8)
		tw.tween_property(box, "modulate:a", 0.0, MENU_SLIDE_SEC * 0.8)
		tw.finished.connect(func() -> void: box.visible = _title_state != TitleState.MENU)


func _refresh_menu_option_colors() -> void:
	for i in range(_menu_options.size()):
		if i < _menu_labels.size():
			_menu_labels[i].add_theme_color_override(
				"font_color", GOLD_COLOR if i == _menu_cursor else TEXT_IDLE_COLOR
			)


func _on_volume_settings_changed(_music_vol: float, _sfx_vol: float) -> void:
	_refresh_options_ui()


func _on_touch_display_mode_changed(_mode: int) -> void:
	_refresh_options_ui()


func _refresh_options_ui() -> void:
	if _options_rows.size() < OPTIONS_COUNT:
		return
	var skin_idx := clampi(MenuStack.psx_window_skin_style, 0, SKIN_NAMES.size() - 1)
	var spd_labels := BattleSystem.BATTLE_MSG_SPEED_LABELS
	var spd_idx := clampi(BattleSystem.battle_message_speed, 0, spd_labels.size() - 1)
	var rows := [
		"Music Vol: %d%%" % int(round(AudioDirector.music_volume * 100.0)),
		"SFX Vol: %d%%" % int(round(AudioDirector.sfx_volume * 100.0)),
		"Audio: %s" % ("ON" if AudioDirector.audio_enabled else "OFF"),
		"Battle Msg: %s" % String(spd_labels[spd_idx]),
		"Window Skin: %s" % SKIN_NAMES[skin_idx],
		"Touch Controls: %s" % TouchControls.get_display_mode_label(),
		"Back",
	]
	for i in range(OPTIONS_COUNT):
		_options_rows[i].text = rows[i]
		_options_rows[i].add_theme_color_override(
			"font_color", GOLD_COLOR if i == _options_cursor else TEXT_IDLE_COLOR
		)
	if _options_hint_lbl != null:
		_options_hint_lbl.text = "[Up/Down: Select  L/R/OK: Change  Back: Return]"
		_options_hint_lbl.add_theme_color_override("font_color", TEXT_IDLE_COLOR)


func _set_hint(ui_group: Dictionary, msg: String, highlight: bool) -> void:
	var hint := ui_group.get("hint") as Label
	if hint != null:
		hint.text = msg
		hint.add_theme_color_override("font_color", GOLD_COLOR if highlight else TEXT_IDLE_COLOR)


func _is_playtest_debug_hotkey(event: InputEvent) -> bool:
	if not GameRegistry.is_playtest_debug_available():
		return false
	if event.is_action_pressed(GameRegistry.ACTION_DEBUG_MENU) or event.is_action_pressed(GameRegistry.ACTION_DEBUG_HUD):
		return true
	if event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode in [KEY_F9, KEY_F10]:
			return true
	return false


func _handle_title_input(event: InputEvent) -> void:
	if _transitioning_from_title:
		get_viewport().set_input_as_handled()
		return
	if MenuStack.has_active_menu() or BattleSystem.is_active():
		return
	if _is_playtest_debug_hotkey(event):
		return
	match _title_state:
		TitleState.ATTRACT:
			if SlotHelper.is_any_button_press(event):
				AudioDirector.play_sfx(1, 10)
				_open_start_menu()
				get_viewport().set_input_as_handled()
		TitleState.MENU:
			_handle_title_menu_input(event)
		TitleState.SLOTS:
			_handle_title_slots_step(event)
		TitleState.OPTIONS:
			_handle_title_options_input(event)
		TitleState.CONFIRM_ERASE:
			if _handle_confirm_step(event, true):
				get_viewport().set_input_as_handled()


func _handle_title_menu_input(event: InputEvent) -> void:
	if _menu_options.is_empty():
		return
	if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_left"):
		_menu_cursor = (_menu_cursor - 1 + _menu_options.size()) % _menu_options.size()
		AudioDirector.play_sfx(2, 10)
		_refresh_menu_option_colors()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("ui_right"):
		_menu_cursor = (_menu_cursor + 1) % _menu_options.size()
		AudioDirector.play_sfx(2, 10)
		_refresh_menu_option_colors()
	elif event.is_action_pressed("ui_cancel"):
		AudioDirector.play_sfx(2, 10)
		_close_start_menu()
	elif event.is_action_pressed("ui_accept"):
		_activate_title_menu_option(_menu_cursor)
	elif SlotHelper.is_left_click(event):
		var pos := (event as InputEventMouseButton).position
		for i in range(_menu_options.size()):
			if _menu_labels[i].get_global_rect().has_point(pos):
				_menu_cursor = i
				_refresh_menu_option_colors()
				_activate_title_menu_option(i)
				break
	else:
		return
	get_viewport().set_input_as_handled()


func _activate_title_menu_option(idx: int) -> void:
	var opt_id := String(_menu_options[clampi(idx, 0, _menu_options.size() - 1)]["id"])
	AudioDirector.play_sfx(1, 10)
	match opt_id:
		"continue":
			_launch_title_game(true, SlotHelper.find_most_recent_slot(active_save_slot))
		"new_game":
			_launch_title_game(false, 0)
		"select_file":
			_open_title_slots()
		"options":
			_open_title_options()
		"debug":
			_open_title_debug()


func _open_title_debug() -> void:
	if not GameRegistry.is_playtest_debug_available():
		return
	_menu_root.visible = false
	await MenuStack.open_debug_menu("title")
	if _on_title_active:
		_menu_root.visible = true
		_rebuild_title_menu_options("debug")
		for i in range(_menu_options.size()):
			_menu_labels[i].position.y = float(_menu_options[i]["y"])
			_menu_labels[i].modulate.a = 1.0


func _handle_title_slots_step(event: InputEvent) -> void:
	var cards := _title_slot_ui["cards"] as Array[Dictionary]
	if GameRegistry.is_drop_action_pressed(event):
		if GameRegistry.has_save_game(_slot_cursor):
			AudioDirector.play_sfx(1, 10)
			_title_state = TitleState.CONFIRM_ERASE
			_confirm_cursor = 1
			_show_confirm(_title_slot_ui["confirm"], "Erase Slot %d?" % [_slot_cursor + 1], 1)
		else:
			AudioDirector.play_sfx(3, 10)
			_set_hint(_title_slot_ui, "Slot %d is already empty." % [_slot_cursor + 1], true)
		get_viewport().set_input_as_handled()
		return
	var act := SlotHelper.process_slot_list_input(event, cards, _slot_cursor)
	_slot_cursor = int(act["cursor"])
	match String(act["action"]):
		"move":
			SlotHelper.refresh_slot_cards(cards, _slot_cursor, "select_file")
			_set_hint(_title_slot_ui, "[OK: Play/Load  X: Erase  Back: Return]", false)
		"cancel":
			AudioDirector.play_sfx(2, 10)
			_back_to_title_menu(_title_slot_ui["box"] as Control, 44.0, "select_file")
		"confirm":
			SlotHelper.refresh_slot_cards(cards, _slot_cursor, "select_file")
			AudioDirector.play_sfx(1, 10)
			_launch_title_game(GameRegistry.has_save_game(_slot_cursor), _slot_cursor)
	if bool(act["handled"]):
		get_viewport().set_input_as_handled()


func _handle_title_options_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		var dy := 1 if event.is_action_pressed("ui_down") else -1
		_options_cursor = (_options_cursor + dy + OPTIONS_COUNT) % OPTIONS_COUNT
		AudioDirector.play_sfx(2, 10)
		_refresh_options_ui()
	elif event.is_action_pressed("ui_cancel"):
		AudioDirector.play_sfx(2, 10)
		_back_to_title_menu(_options_box, OPTIONS_OFF_Y, "options")
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		_apply_option_change(1 if event.is_action_pressed("ui_right") else -1, false)
	elif event.is_action_pressed("ui_accept"):
		_apply_option_change(1, true)
	elif SlotHelper.is_left_click(event):
		var pos := (event as InputEventMouseButton).position
		for i in range(_options_rows.size()):
			if _options_rows[i].get_global_rect().has_point(pos):
				_options_cursor = i
				_apply_option_change(1, true)
				break
	else:
		return
	get_viewport().set_input_as_handled()


func _apply_option_change(step_dir: int, wrap_volume: bool = false) -> void:
	match _options_cursor:
		0:
			if wrap_volume:
				var next_m := 0.0 if AudioDirector.music_volume >= 0.99 else AudioDirector.music_volume + 0.1
				AudioDirector.set_music_volume(next_m)
			else:
				AudioDirector.adjust_music_volume(float(step_dir) * 0.1)
			AudioDirector.play_sfx(2, 10)
			_refresh_options_ui()
		1:
			if wrap_volume:
				var next_s := 0.0 if AudioDirector.sfx_volume >= 0.99 else AudioDirector.sfx_volume + 0.1
				AudioDirector.set_sfx_volume(next_s)
			else:
				AudioDirector.adjust_sfx_volume(float(step_dir) * 0.1)
			AudioDirector.play_sfx(1, 10)
			_refresh_options_ui()
		2:
			AudioDirector.set_audio_enabled(not AudioDirector.audio_enabled)
			AudioDirector.play_sfx(1, 10)
			_refresh_options_ui()
		3:
			var spd_cnt := BattleSystem.BATTLE_MSG_SPEED_LABELS.size()
			BattleSystem.battle_message_speed = posmod(
				BattleSystem.battle_message_speed + step_dir, spd_cnt
			)
			AudioDirector.play_sfx(2, 10)
			_refresh_options_ui()
		4:
			MenuStack.psx_window_skin_style = posmod(
				MenuStack.psx_window_skin_style + step_dir, SKIN_NAMES.size()
			)
			AudioDirector.play_sfx(2, 10)
			_refresh_options_ui()
		5:
			TouchControls.cycle_display_mode(step_dir)
			AudioDirector.play_sfx(2, 10)
			_refresh_options_ui()
		6:
			AudioDirector.play_sfx(2, 10)
			_back_to_title_menu(_options_box, OPTIONS_OFF_Y, "options")


func _launch_title_game(is_load: bool, slot: int) -> void:
	active_save_slot = clampi(slot, 0, SAVE_SLOT_COUNT - 1)
	_transitioning_from_title = true
	if is_load:
		await MapDirector.load_saved_game(active_save_slot)
	else:
		await MapDirector.start_new_game()


func _on_event_started(_event_id: int, _page_index: int) -> void:
	if not _on_title_active and not MenuStack.has_active_menu():
		var shot := capture_world_screenshot()
		if shot != null:
			_cached_world_screenshot = shot


func handle_save_load_menu(action: String, source: String) -> bool:
	if not _enabled or _on_title_active:
		return false
	if action == "save":
		if _cached_world_screenshot == null:
			_cached_world_screenshot = MenuStack.get_cached_save_thumbnail()
		if _cached_world_screenshot == null:
			_cached_world_screenshot = capture_world_screenshot()
		_open_ingame_slot_picker(
			IngameMode.SAVE_POINT if source == "save_point" else IngameMode.PAUSE_SAVE
		)
		await ingame_picker_finished
		return true
	if action == "load":
		_pending_pause_load_slot = -1
		_open_ingame_slot_picker(IngameMode.PAUSE_LOAD)
		await ingame_picker_finished
		if _pending_pause_load_slot >= 0:
			var load_slot := _pending_pause_load_slot
			_pending_pause_load_slot = -1
			if source == "pause":
				MenuStack.close_pause_menu(true)
			MenuStack.load_save_requested.emit(load_slot)
			MapDirector.load_saved_game.call_deferred(load_slot)
		return true
	return false


func _on_game_saved(slot: int) -> void:
	if not _enabled:
		return
	active_save_slot = clampi(slot, 0, SAVE_SLOT_COUNT - 1)
	var shot := _cached_world_screenshot
	if shot == null:
		shot = MenuStack.get_cached_save_thumbnail()
	if shot == null:
		shot = capture_world_screenshot()
	if shot != null:
		save_thumbnail_image(slot, shot)


func _open_ingame_slot_picker(mode: int) -> void:
	_ingame_mode = mode
	_ingame_slot_cursor = clampi(active_save_slot, 0, SAVE_SLOT_COUNT - 1)
	if mode == IngameMode.PAUSE_LOAD and not GameRegistry.has_save_game(_ingame_slot_cursor):
		_ingame_slot_cursor = SlotHelper.find_slot_by_occupied(true, _ingame_slot_cursor)
	(_ingame_slot_ui["confirm"]["panel"] as PanelContainer).visible = false
	_refresh_ingame_slot_ui()
	_ingame_layer.visible = true


func _close_ingame_slot_picker() -> void:
	_ingame_mode = IngameMode.NONE
	(_ingame_slot_ui["confirm"]["panel"] as PanelContainer).visible = false
	_ingame_layer.visible = false
	ingame_picker_finished.emit()


func _refresh_ingame_slot_ui() -> void:
	if _ingame_header_lbl == null or _ingame_slot_ui.is_empty():
		return
	var is_load := (_ingame_mode == IngameMode.PAUSE_LOAD)
	_ingame_header_lbl.text = "LOAD GAME" if is_load else "SAVE GAME"
	_ingame_header_lbl.add_theme_color_override("font_color", GOLD_COLOR)
	SlotHelper.refresh_slot_cards(
		_ingame_slot_ui["cards"] as Array[Dictionary],
		_ingame_slot_cursor,
		"load" if is_load else "save",
	)
	var act := "Load" if is_load else "Save"
	_set_hint(_ingame_slot_ui, "[Up/Down: Slot  OK: %s  Back: Cancel]" % act, false)


func _handle_ingame_slot_input(event: InputEvent) -> void:
	if _ingame_mode == IngameMode.INGAME_CONFIRM_OVERWRITE:
		_handle_confirm_step(event, false)
		get_viewport().set_input_as_handled()
		return
	var act := SlotHelper.process_slot_list_input(
		event, _ingame_slot_ui["cards"] as Array[Dictionary], _ingame_slot_cursor
	)
	_ingame_slot_cursor = int(act["cursor"])
	match String(act["action"]):
		"move":
			_refresh_ingame_slot_ui()
		"cancel":
			AudioDirector.play_sfx(MenuStack.cursor_move_sfx)
			_close_ingame_slot_picker()
		"confirm":
			_refresh_ingame_slot_ui()
			_confirm_ingame_slot(_ingame_slot_cursor)
	get_viewport().set_input_as_handled()


func _confirm_ingame_slot(slot: int) -> void:
	var has_save := GameRegistry.has_save_game(slot)
	if _ingame_mode == IngameMode.PAUSE_LOAD:
		if not has_save:
			AudioDirector.play_sfx(3, 10)
			_set_hint(_ingame_slot_ui, "No save data in Slot %d." % [slot + 1], true)
			return
		AudioDirector.play_sfx(1, 10)
		active_save_slot = slot
		_pending_pause_load_slot = slot
		_close_ingame_slot_picker()
		return
	if has_save:
		AudioDirector.play_sfx(1, 10)
		_ingame_prev_mode = _ingame_mode
		_ingame_mode = IngameMode.INGAME_CONFIRM_OVERWRITE
		_ingame_confirm_cursor = 1
		_show_confirm(_ingame_slot_ui["confirm"], "Overwrite Slot %d?" % [slot + 1], 1)
	else:
		_commit_ingame_save(slot)


func _commit_ingame_save(slot: int) -> void:
	var was_save_point := (_ingame_mode == IngameMode.SAVE_POINT)
	var ok := GameRegistry.save_game(
		slot, PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing, PartyCaterpillar.hero_visible
	)
	if ok:
		active_save_slot = slot
		AudioDirector.play_sfx(MenuStack.choice_confirm_sfx, 12)
	else:
		AudioDirector.play_sfx(3, 10)
	_close_ingame_slot_picker()
	if not was_save_point and MenuStack.get_active_mode() == "pause":
		MenuStack.set_pause_status_message("Saved to Slot %d!" % [slot + 1] if ok else "Save failed.")


func _show_confirm(cdict: Dictionary, prompt_text: String, cursor: int) -> void:
	(cdict["prompt"] as Label).text = prompt_text
	SlotHelper.refresh_confirm_labels(cdict, cursor)
	(cdict["panel"] as PanelContainer).visible = true


func _handle_confirm_step(event: InputEvent, is_title: bool) -> bool:
	var cdict := (_title_slot_ui if is_title else _ingame_slot_ui)["confirm"] as Dictionary
	var cur := _confirm_cursor if is_title else _ingame_confirm_cursor
	var res := SlotHelper.process_confirm_input(event, cdict, cur)
	if is_title:
		_confirm_cursor = int(res["cursor"])
	else:
		_ingame_confirm_cursor = int(res["cursor"])
	var choice := int(res["choice"])
	if choice >= 0:
		(cdict["panel"] as PanelContainer).visible = false
		if is_title:
			_title_state = TitleState.SLOTS
			if choice == 0:
				AudioDirector.play_sfx(1, 10)
				clear_save_slot(_slot_cursor)
				SlotHelper.refresh_slot_cards(
					_title_slot_ui["cards"] as Array[Dictionary], _slot_cursor, "select_file"
				)
				_set_hint(_title_slot_ui, "Erased Slot %d." % [_slot_cursor + 1], true)
			else:
				AudioDirector.play_sfx(2, 10)
		else:
			_ingame_mode = _ingame_prev_mode
			if choice == 0:
				_commit_ingame_save(_ingame_slot_cursor)
			else:
				AudioDirector.play_sfx(2, 10)
	return bool(res["handled"])


func _tween_blur(target_blur: float, target_dim: float) -> void:
	if _blur_tween != null and _blur_tween.is_valid():
		_blur_tween.kill()
	if not _can_animate():
		_set_blur_params(target_blur, target_dim)
		return
	if target_blur > 0.001:
		_blur_overlay.visible = true
	var b0 := _blur_amount
	var d0 := _dim_amount
	_blur_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_blur_tween.tween_method(
		func(t: float) -> void: _set_blur_params(lerpf(b0, target_blur, t), lerpf(d0, target_dim, t)),
		0.0, 1.0, BLUR_TWEEN_SEC,
	)


func _set_blur_params(blur_val: float, dim_val: float) -> void:
	_blur_amount = blur_val
	_dim_amount = dim_val
	if _blur_mat != null:
		_blur_mat.set_shader_parameter("blur_amount", blur_val)
		_blur_mat.set_shader_parameter("dim_amount", dim_val)
	if _blur_overlay != null:
		_blur_overlay.visible = blur_val > 0.001 or dim_val > 0.001


func _get_logical_vp_size() -> Vector2:
	var sz := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2.ZERO
	return sz if (sz.x > 0.0 and sz.y > 0.0) else BASE_VIEWPORT_SIZE


func _can_animate() -> bool:
	return DisplayServer.get_name() != "headless" and is_inside_tree()
