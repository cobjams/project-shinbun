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
signal save_menu_requested(source: String)
signal load_menu_requested(source: String)
signal _custom_save_load_finished()
signal _credits_interrupt()
signal ui_theme_changed()

@export_group("PSX Window Styling")
@export var use_psx_window_skin: bool = true:
	set(val):
		use_psx_window_skin = val
		_refresh_ui_theme()
@export_enum("Tinted Translucent (PS1 Authentic)", "Dark Mosaic", "Blue Riveted", "Silver Granite") var psx_window_skin_style: int = 0:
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
@export var dialogue_font_size: int = 11:
	set(val):
		dialogue_font_size = clampi(val, 8, 16)
		_refresh_ui_theme()
@export var menu_font_size: int = 10:
	set(val):
		menu_font_size = clampi(val, 8, 16)
		_refresh_ui_theme()
@export var dialogue_bg_color: Color = Color(0.05, 0.05, 0.07, 0.72):
	set(val):
		dialogue_bg_color = val
		_refresh_ui_theme()
@export var menu_window_bg_color: Color = Color(0.03, 0.06, 0.04, 0.62):
	set(val):
		menu_window_bg_color = val
		_refresh_ui_theme()
@export var menu_backdrop_color: Color = Color(0.08, 0.56, 0.08, 1.0):
	set(val):
		menu_backdrop_color = val
		_refresh_ui_theme()
@export var selection_highlight_color: Color = Color(0.76, 0.84, 0.88, 0.42):
	set(val):
		selection_highlight_color = val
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
@export var dialogue_box_height_px: float = 66.0
@export var show_dialogue_continue_arrow: bool = true:
	set(val):
		show_dialogue_continue_arrow = val
		_refresh_ui_theme()
@export var dialogue_hint_color: Color = Color(1.0, 1.0, 1.0, 0.45):
	set(val):
		dialogue_hint_color = val
		_refresh_ui_theme()
@export var typewriter_cps: float = 55.0
@export var message1_scroll_px_per_sec: float = 22.0
@export var scrolling_width_ratio: float = 0.67
@export var scrolling_text_align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
@export var scrolling_center_headings: bool = true
@export var scrolling_line_spacing_px: int = 5
@export var allow_dpad_quick_scroll: bool = true
@export var quick_scroll_speed_multiplier: float = 4.0
@export var balloon_expand_sec: float = 0.07
@export var choice_confirm_sfx: int = 4
@export var cursor_move_sfx: int = 2
@export var cancel_sfx: int = 1
@export var error_sfx: int = 3
@export var shop_transaction_sfx: int = 4
@export var item_break_sfx: int = 30
@export var show_field_item_break_message: bool = true
@export var field_item_event_delay_sec: float = 0.4
@export var status_toast_duration_sec: float = 1.6
@export var status_toast_fade_sec: float = 0.25

@export_group("Game Over")
@export var game_over_enter_sec: float = 1.2
@export var game_over_exit_sec: float = 0.85
@export var game_over_color_idx: int = 3
@export var game_over_auto_load_save: bool = false

@export_group("End Credits")
@export var credits_fade_sec: float = 1.0
@export var credits_hold_sec: float = 4.0
@export var credits_snapshot_fade_sec: float = 0.5
@export var credits_snapshot_hold_sec: float = 1.0
@export var credits_snapshot_dim_brightness: float = 0.5
@export var include_ps1_engine_staff_credits: bool = true
@export var credits_skip_empty_user_slots: bool = false
@export var credits_return_to_title: bool = true
@export var credits_hold_fast_forward_multiplier: float = 4.0
@export var credits_allow_cancel_skip: bool = true
@export var custom_credit_pages: Array[Dictionary] = []

@export_group("Menu Scrolling")
@export var menu_continuous_scroll: bool = true
@export var menu_scroll_initial_delay_sec: float = 0.26
@export var menu_scroll_repeat_sec: float = 0.08

@export_group("Debug / Test Play Options")
@export var show_debug_settings: bool = false

const PlaytestDebugUIScript := preload("res://addons/shinbun_runtime/debug/PlaytestDebugUI.gd")
const ITEM_MENU_VISIBLE_ROWS := 7
const ITEM_MENU_PAGE_SIZE := 14
const EQUIP_ITEM_VISIBLE_ROWS := 8

const SKILL_ABILITY_NAMES: Array[String] = [
	"",
	"First Attack",
	"Treasure Find UP",
	"1/2 MP Cost",
	"2 x Magic Damage",
	"Critical Hit UP",
	"Battle Heal",
	"Counter Attack",
	"Attack +1",
	"Reflect Attack",
	"HP Drain",
	"EXP UP",
	"No Class",
	"Random Ability",
	"AI",
	"Resist Magic",
]

var _stack: Array[String] = []
var _mode: String = ""

var _dialogue_open: bool = false
var _dialogue_close_gen: int = 0
var _balloon_close_gen: int = 0
var _balloon_open_style: int = -1
var _balloon_open_anchor: Vector2 = Vector2(-1.0, -1.0)
var _banner_close_gen: int = 0
var _message2_waiting_input: bool = false
var _typewriter_tween: Tween = null
var _scroll_tween: Tween = null
var _balloon_expand_tween: Tween = null
var _balloon_final_rect: Rect2 = Rect2()
var _waiting_choice: bool = false
var _choice_index: int = 0
var _choice_options: Array[String] = []

var _window_frame_tex_cache: Dictionary = {}
var _psx_font_standard: FontFile = null
var _psx_font_compact: FontFile = null
var _psx_font_compact_nofb: FontFile = null
var _psx_font_balloon: FontFile = null
var _psx_font_standard_checked: bool = false
var _psx_font_compact_checked: bool = false
var _psx_font_compact_nofb_checked: bool = false
var _psx_font_balloon_checked: bool = false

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
var _scroll_vbox: VBoxContainer
var _scroll_label: Label
var _choice_box: PanelContainer
var _choice_label: Label

var _overlay_root: Control
var _menu_bg_rect: ColorRect
var _menu_bg_shader: Shader = null
var _menu_windows_root: Control

# Pause / Inn / Shop state
var _pause_tab: String = "main"
var _pause_main_cur: int = 0
var _pause_sub_cur: int = 0
var _pause_hero_idx: int = 0
var _pause_msg: String = ""
var _equip_stage: String = "hero" # "hero" | "slot" | "item"
var _equip_slot_cur: int = 0
var _pause_target_picking: bool = false
var _pause_target_cur: int = 0
var _pause_target_kind: String = "" # "item" | "magic" | "satk"
var _pause_target_id: int = 0
var _pause_target_eq_hero_idx: int = -1
var _pause_confirm_kind: String = "" # "" | "return_title" | "drop_item"
var _pause_confirm_cur: int = 1
var _pause_confirm_item_id: int = 0

var _inn_cost: int = 0
var _inn_cursor: int = 0
var _inn_rested: bool = false

var _shop_items: Array[int] = []
var _shop_mode: String = "item" # "item" | "skill" | "trade"
var _shop_stage: String = "root" # "root" | "buy" | "buy_confirm" | "sell" | "sell_confirm"
var _shop_root_cur: int = 0
var _shop_sell_tab: bool = false
var _shop_hero_idx: int = 0
var _shop_trade_offer_idx: int = 0
var _shop_cursor: int = 0
var _shop_msg: String = ""
var _shop_confirm_item_id: int = 0
var _shop_confirm_qty: int = 1
var _shop_confirm_max_qty: int = 1
var _debug_ui: Node = null
var _debug_from_pause: bool = false
var _deferred_debug_action: Dictionary = {}
var _deferred_field_item_use: Dictionary = {}
var _allow_headless_field_item_delay: bool = false

var _panel_box: PanelContainer
var _panel_vbox: VBoxContainer
var _modal_rect: ColorRect
var _modal_label: Label
var _status_toast_panel: PanelContainer = null
var _status_toast_label: Label = null
var _status_toast_timer: float = 0.0
var _status_toast_is_error: bool = false

var custom_save_load_handler: Variant = null
var _custom_save_load_active: bool = false
var _save_load_request_claimed: bool = false
var _cached_save_thumb: Image = null
var _capturing_save_thumb: bool = false
var _slot_picker_active: bool = false
var _slot_picker_source: String = ""
var _slot_picker_is_load: bool = false
var _slot_picker_cursor: int = 0
var _slot_picker_confirm: String = ""
var _slot_picker_confirm_cur: int = 1
var _slot_picker_msg: String = ""
var _slot_picker_card_nodes: Array[Dictionary] = []
var _slot_picker_yes_lbl: Label = null
var _slot_picker_no_lbl: Label = null
var _title_settings_cur: int = 0
var _scroll_hold_action: String = ""
var _scroll_hold_timer: float = 0.0
var _snapshot_hidden_prev_visible: bool = true
var _snapshot_hidden_active: bool = false
var _credits_layer: CanvasLayer = null
var _credits_backdrop: ColorRect = null
var _credits_snap_rect: TextureRect = null
var _credits_text_root: Control = null
var _credits_active: bool = false
var _credits_cancel_requested: bool = false
var _credits_active_slots: Array[Dictionary] = []
var _credits_active_tweens: Array[Tween] = []
var credits_last_pages_shown: int = 0
var credits_last_snapshots_shown: Array[int] = []
var credits_last_rendered_lines: Array[String] = []

const PS1_DEFAULT_ENDING_SCRIPT: Array = [
	{"snap": false, "kh": false, "fo": false, "g": [
		{"a": [1, 25, 1, 50], "i": [[108, 3, "ORIGINAL GAME STAFF"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "@credit_role", 0]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "@credit_author", 0]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "@credit_role", 1]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "@credit_author", 1]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "@credit_role", 2]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "@credit_author", 2]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "@credit_role", 3]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "@credit_author", 3]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "MAIN DIRECTOR"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "Daizaburo Takami"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "DIRECTOR"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Kentaro Takemoto"], [138, 2, "Nobusuke Nosaka"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[63, 1, "PLANNER"]]},
		{"a": [6, 25, 1, 50], "i": [[93, 2, "Toshiharu Kawashima"], [123, 2, "Masato Horiai"], [153, 2, "Kunito Ikeda"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[63, 1, "GRAPHIC DESIGN"]]},
		{"a": [6, 25, 1, 25], "i": [[108, 2, "Hironobu Terakado"], [153, 2, "Masaru Endo"]]},
	]},
	{"snap": true, "kh": true, "fo": false, "g": [
		{"a": [6, 25, 1, 25], "i": [[93, 2, "Koji Katuno"], [123, 2, "Horomiti Sakuma"], [153, 2, "Hidehiko Tukamoto"]]},
	]},
	{"snap": true, "kh": true, "fo": false, "g": [
		{"a": [6, 25, 1, 25], "i": [[93, 2, "Tomoyuki Fumotogawa"], [123, 2, "Takeshi Takahashi"], [153, 2, "Ken Shimizu"]]},
	]},
	{"snap": true, "kh": true, "fo": false, "g": [
		{"a": [6, 25, 1, 50], "i": [[93, 2, "Shinich Matuoka"], [123, 2, "Syungo Yamasaki"], [153, 2, "Hajime Okano"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "PROGRAM MANAGER"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "Takashi Mori"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "PROGRAMMER"]]},
		{"a": [6, 25, 1, 25], "i": [[108, 2, "Yuzaburo Tsuruoka"], [138, 2, "Takamichi Nitta"]]},
	]},
	{"snap": true, "kh": true, "fo": false, "g": [
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Tetsukuni Moriguchi"], [138, 2, "Akihito Tsubokawa"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "SOUND"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "Kenichi Hirata"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "PACKAGE DESIGN"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Hajime Senboku"], [138, 2, "Tsuyoshi Kusano"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "SALES"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Hidetake Komiya"], [138, 2, "Mitsuhiro Yuuki"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "PUBLICITY"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Akiyoshi Yamazaki"], [138, 2, "Shinichi Mayuzumi"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[63, 1, "SOFTWARE MANUAL"]]},
		{"a": [6, 25, 1, 50], "i": [[93, 2, "Keisuke Kawashima"], [123, 2, "Asuka Hinoki"], [153, 2, "Hiroko Kaji"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "PACKAGE ILLUSTRATION"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "Shin Yamanouchi"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "SUPERVISOR"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Kazuo Fuchigami"], [138, 2, "Takato Yoshinari"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[63, 1, "SPECIAL THANKS"]]},
		{"a": [6, 25, 1, 25], "i": [[93, 2, "Yasuomi Nakanishi"], [123, 2, "Eiji Yamada"], [153, 2, "Akira kato"]]},
	]},
	{"snap": true, "kh": true, "fo": false, "g": [
		{"a": [6, 25, 1, 25], "i": [[93, 2, "Takanori Nagamine"], [123, 2, "Seigirou Ai"], [153, 2, "Hijiri Soumatou"]]},
	]},
	{"snap": true, "kh": true, "fo": false, "g": [
		{"a": [6, 25, 1, 25], "i": [[93, 2, "Hiroyuki Izumi"], [123, 2, "Ryuichi Nakamura"], [153, 2, "Shinichiro Sasayama"]]},
	]},
	{"snap": true, "kh": true, "fo": false, "g": [
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Junichi Ikehata"], [153, 2, "Takashi Saruyama"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "EXECUTIVE PRODUCER"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "Hirokazu Hamamura"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "PRODUCER"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Kenji Sugiuchi"], [138, 2, "Toru Yoshida"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [1, 25, 1, 50], "i": [[108, 3, "RPG MAKER STAFF"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "DIRECTOR"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "Tadahiro Sato"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "PROGRAMMER"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "Yuzaburo Tsuruoka"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "GRAPHIC DESIGN"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Yuzuru Suzuki"], [138, 2, "Michihiko Kosugi"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "DEBUG TEAM"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "POLE TO WIN, Inc."]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "SPECIAL THANKS"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Akira Maeda"], [138, 2, "Nobuhiro Onuki"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "PRODUCT COORDINATOR"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "Satoshi Shimojima"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "ASSISTANT PRODUCER"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "Franz Stoppenbach"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "PRODUCER"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Kenji Sugiuchi"], [138, 2, "Mark Johnson"]]},
	]},
	{"snap": true, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[78, 1, "EXECUTIVE PRODUCER"]]},
		{"a": [6, 25, 1, 50], "i": [[108, 2, "Hirokazu Hamamura"], [138, 2, "Hideaki Irie"]]},
	]},
	{"snap": false, "kh": false, "fo": false, "g": [
		{"a": [4, 25, 1, 50], "i": [[93, 1, "LOCALIZATION TEAM"]]},
		{"a": [6, 25, 1, 50], "i": [[123, 2, "AGETEC, Inc."]]},
	]},
	{"snap": false, "kh": false, "fo": true, "g": []},
	{"snap": false, "kh": false, "fo": false, "g": [
		{"a": [1, 120, 1, 60], "i": [[108, 3, "End"]]},
	]},
]


func _ready() -> void:
	layer = 40
	_build_dialogue_and_choice_ui()
	_build_overlay_panels()
	_build_credits_overlay()
	_debug_ui = PlaytestDebugUIScript.new()
	_debug_ui.name = "PlaytestDebugUI"
	add_child(_debug_ui)
	_debug_ui.call("attach", self)
	if MapDirector != null:
		if not MapDirector.map_changed.is_connected(_on_map_changed_clear_thumb):
			MapDirector.map_changed.connect(_on_map_changed_clear_thumb)
		if not MapDirector.title_entered.is_connected(clear_cached_save_thumbnail):
			MapDirector.title_entered.connect(clear_cached_save_thumbnail)
		if not MapDirector.title_entered.is_connected(hide_status_toast):
			MapDirector.title_entered.connect(hide_status_toast)
		if not MapDirector.title_entered.is_connected(_close_pending_dialogue_containers):
			MapDirector.title_entered.connect(_close_pending_dialogue_containers)
	_refresh_ui_theme()


func _process(delta: float) -> void:
	if _debug_ui != null:
		_debug_ui.call("tick", delta)
	if _status_toast_timer > 0.0:
		_status_toast_timer -= delta
		if _status_toast_timer <= 0.0:
			hide_status_toast()
		elif _status_toast_panel != null:
			var fade_sec := maxf(0.05, status_toast_fade_sec)
			_status_toast_panel.modulate.a = clampf(_status_toast_timer / fade_sec, 0.0, 1.0) if _status_toast_timer < fade_sec else 1.0
	if _mode == "message1" and _dialogue_open and _scroll_tween != null and _scroll_tween.is_valid() and _scroll_tween.is_running():
		var mult := maxf(1.0, quick_scroll_speed_multiplier) if (allow_dpad_quick_scroll and _is_any_dpad_pressed()) else 1.0
		_scroll_tween.set_speed_scale(mult)
	if menu_continuous_scroll and not _capturing_save_thumb and _mode in ["pause", "shop", "save", "slot_picker", "title_settings", "debug"] and _pause_confirm_kind.is_empty():
		var held := _get_active_scroll_hold_action()
		if held.is_empty():
			_scroll_hold_action = ""
			_scroll_hold_timer = menu_scroll_initial_delay_sec
		elif held != _scroll_hold_action:
			_scroll_hold_action = held
			_scroll_hold_timer = menu_scroll_initial_delay_sec
		else:
			_scroll_hold_timer -= delta
			while _scroll_hold_timer <= 0.0:
				_scroll_hold_timer += maxf(0.03, menu_scroll_repeat_sec)
				if not _step_menu_scroll_action(_scroll_hold_action, true):
					break


func _make_window_style(gold_border: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = window_bg_color
	style.border_color = highlight_color if gold_border else window_border_color
	style.set_border_width_all(2)
	style.set_content_margin_all(6)
	return style


func get_default_text_color() -> Color:
	if use_psx_window_skin and psx_window_skin_style == 3:
		return Color(0.08, 0.10, 0.14, 1.0)
	return Color(1.0, 1.0, 1.0, 1.0)


func make_tinted_window_style(bg_color: Color, gold_border: bool = false, pad_x: float = 6.0, pad_y: float = 4.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = highlight_color if gold_border else Color(0.62, 0.62, 0.66, 1.0)
	style.set_border_width_all(2)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.90)
	style.shadow_size = 1
	style.shadow_offset = Vector2(1.0, 1.0)
	style.content_margin_left = pad_x
	style.content_margin_top = pad_y
	style.content_margin_right = pad_x
	style.content_margin_bottom = pad_y
	return style


func make_selection_row_style(selected: bool) -> StyleBox:
	if selected:
		var style := StyleBoxFlat.new()
		style.bg_color = selection_highlight_color
		style.content_margin_left = 3.0
		style.content_margin_top = 1.0
		style.content_margin_right = 3.0
		style.content_margin_bottom = 1.0
		return style
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 3.0
	empty.content_margin_top = 1.0
	empty.content_margin_right = 3.0
	empty.content_margin_bottom = 1.0
	return empty


func get_window_style(gold_border: bool = false) -> StyleBox:
	if use_psx_window_skin:
		if psx_window_skin_style == 0:
			return make_tinted_window_style(dialogue_bg_color, gold_border, 6.0, 5.0)
		var frame_path := "res://assets/ui/ui_window_frame_dark.png"
		if psx_window_skin_style == 2:
			frame_path = "res://assets/ui/ui_window_frame_blue.png"
		elif psx_window_skin_style == 3:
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
			sbox.content_margin_top = 5.0
			sbox.content_margin_right = 7.0
			sbox.content_margin_bottom = 5.0
			sbox.modulate_color = Color(1.06, 1.04, 0.96, 1.0) if gold_border else Color.WHITE
			return sbox
	return _make_window_style(gold_border)


func text_needs_bitmap_fallback(txt: String) -> bool:
	for ci in range(txt.length()):
		var cp := txt.unicode_at(ci)
		if cp >= 0x7F and cp != 0x201C and cp != 0x201D and cp != 0x2019:
			return true
	return false


func get_ui_bitmap_font(compact: bool = false, with_fallback: bool = true) -> Font:
	if compact:
		if not with_fallback:
			if _psx_font_compact_nofb_checked:
				return _psx_font_compact_nofb
			_psx_font_compact_nofb_checked = true
			var ctex_nf := GameRegistry.load_texture("res://assets/ui/font_psx_ui_compact.png")
			if ctex_nf != null:
				_psx_font_compact_nofb = _build_com681_bitmap_font(ctex_nf, false)
			return _psx_font_compact_nofb
		if _psx_font_compact_checked:
			return _psx_font_compact
		_psx_font_compact_checked = true
		var ctex := GameRegistry.load_texture("res://assets/ui/font_psx_ui_compact.png")
		if ctex != null:
			_psx_font_compact = _build_com681_bitmap_font(ctex, true)
		return _psx_font_compact
	if not with_fallback:
		if _psx_font_balloon_checked:
			return _psx_font_balloon
		_psx_font_balloon_checked = true
		var btex := GameRegistry.load_texture("res://assets/ui/font_psx_ui.png")
		if btex != null:
			_psx_font_balloon = _build_com681_bitmap_font(btex, false)
		return _psx_font_balloon
	if _psx_font_standard_checked:
		return _psx_font_standard
	_psx_font_standard_checked = true
	var stex := GameRegistry.load_texture("res://assets/ui/font_psx_ui.png")
	if stex != null:
		_psx_font_standard = _build_com681_bitmap_font(stex, true)
	return _psx_font_standard


func _build_com681_bitmap_font(tex: Texture2D, with_fallback: bool = true) -> FontFile:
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
		_register_com681_glyph(font, fsz, mask_bytes, w, h, ch, ch)
	# COMDATA[681] stores opening double quote at 0xA6 and closing double quote at 0x22.
	_register_com681_glyph(font, fsz, mask_bytes, w, h, 0x201C, 0xA6)
	_register_com681_glyph(font, fsz, mask_bytes, w, h, 0x201D, 0x22)
	_register_com681_glyph(font, fsz, mask_bytes, w, h, 0x2019, 0x27)
	if with_fallback and ThemeDB.fallback_font != null:
		font.fallbacks = [ThemeDB.fallback_font]
	return font


func _register_com681_glyph(
	font: FontFile,
	fsz: Vector2i,
	mask_bytes: PackedByteArray,
	tex_w: int,
	tex_h: int,
	codepoint: int,
	cell_idx: int,
) -> void:
	if cell_idx == 0x20:
		font.set_glyph_advance(0, 12, codepoint, Vector2(4.0, 0.0))
		return
	var u := (cell_idx & 0xF) * 16
	var v := (cell_idx >> 4) * 16
	if u + 12 > tex_w or v + 12 > tex_h:
		return
	var max_x := -1
	for gy in range(12):
		var row_off := (v + gy) * tex_w + u
		for gx in range(12):
			if mask_bytes[(row_off + gx) * 2 + 1] > 128:
				if gx > max_x:
					max_x = gx
	var gw := clampi(max_x + 1, 2, 12) if max_x >= 0 else 5
	font.set_glyph_texture_idx(0, fsz, codepoint, 0)
	font.set_glyph_uv_rect(0, fsz, codepoint, Rect2(float(u), float(v), float(gw), 12.0))
	font.set_glyph_size(0, fsz, codepoint, Vector2(float(gw), 12.0))
	font.set_glyph_offset(0, fsz, codepoint, Vector2(0.0, -10.0))
	font.set_glyph_advance(0, 12, codepoint, Vector2(float(gw + 1), 0.0))


func apply_ui_font_to_label(lbl: Label, font_size: int, compact: bool = false, with_shadow: bool = true, with_fallback: bool = true) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_size_override("font_size", font_size)
	if use_psx_bitmap_font:
		var bf := get_ui_bitmap_font(compact, with_fallback)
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
	if _menu_bg_rect != null and _menu_bg_rect.material is ShaderMaterial:
		(_menu_bg_rect.material as ShaderMaterial).set_shader_parameter("base_color", menu_backdrop_color)

	apply_ui_font_to_label(_dialogue_label, dialogue_font_size, false, true)
	_dialogue_label.add_theme_color_override("font_color", text_col)
	_dialogue_label.add_theme_constant_override("line_spacing", 2)
	apply_ui_font_to_label(_dialogue_hint, 8, false, false)
	_dialogue_hint.add_theme_color_override("font_color", dialogue_hint_color)
	_dialogue_hint.visible = show_dialogue_continue_arrow and _dialogue_box.visible
	apply_ui_font_to_label(_choice_label, dialogue_font_size, false, true)
	_choice_label.add_theme_color_override("font_color", text_col)
	apply_ui_font_to_label(_balloon_label, 9, false, false, false)
	apply_ui_font_to_label(_scroll_label, 10, false, false)
	apply_ui_font_to_label(_modal_label, 10, false, true)
	_apply_status_toast_theme()
	if _debug_ui != null:
		_debug_ui.call("apply_theme")
	ui_theme_changed.emit()


func _apply_status_toast_theme() -> void:
	if _status_toast_panel == null or _status_toast_label == null:
		return
	if use_psx_window_skin and psx_window_skin_style == 0:
		_status_toast_panel.add_theme_stylebox_override("panel", make_tinted_window_style(menu_window_bg_color, true, 10.0, 3.0))
		_status_toast_panel.texture_filter = CanvasItem.TEXTURE_FILTER_PARENT_NODE
	else:
		_apply_panel_style(_status_toast_panel, true)
	apply_ui_font_to_label(_status_toast_label, 9, false, true)
	_status_toast_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.45, 0.45, 1.0) if _status_toast_is_error else highlight_color,
	)


func show_status_toast(text: String, duration_sec: float = -1.0, is_error: bool = false) -> void:
	if _status_toast_panel == null or _status_toast_label == null:
		return
	_status_toast_is_error = is_error
	_status_toast_label.text = text
	_apply_status_toast_theme()
	_status_toast_panel.custom_minimum_size = Vector2(96.0, 18.0)
	_status_toast_panel.reset_size()
	var sz := _status_toast_panel.get_combined_minimum_size()
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(312.0, 204.0)
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(312.0, 204.0)
	_status_toast_panel.position = Vector2(roundf((vp.x - sz.x) * 0.5), 8.0)
	_status_toast_panel.size = sz
	_status_toast_panel.modulate.a = 1.0
	_status_toast_panel.visible = true
	_status_toast_timer = maxf(0.25, duration_sec if duration_sec > 0.0 else status_toast_duration_sec)


func hide_status_toast() -> void:
	_status_toast_timer = 0.0
	if _status_toast_panel != null:
		_status_toast_panel.visible = false
		_status_toast_panel.modulate.a = 1.0


func is_status_toast_visible() -> bool:
	return _status_toast_panel != null and _status_toast_panel.visible and _status_toast_timer > 0.0


func _build_dialogue_and_choice_ui() -> void:
	_dialogue_box = PanelContainer.new()
	_dialogue_box.name = "PSXDialogueWindow"
	_dialogue_box.visible = false
	_dialogue_box.clip_contents = true
	_dialogue_box.add_theme_stylebox_override("panel", _make_window_style())
	add_child(_dialogue_box)

	var dcontent := Control.new()
	dcontent.name = "DialogueContent"
	dcontent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dcontent.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dcontent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_box.add_child(dcontent)

	_dialogue_label = Label.new()
	_dialogue_label.name = "DialogueText"
	_dialogue_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_dialogue_label.clip_text = true
	_dialogue_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_label.add_theme_font_size_override("font_size", 9)
	_dialogue_label.add_theme_constant_override("line_spacing", 2)
	dcontent.add_child(_dialogue_label)

	_dialogue_hint = Label.new()
	_dialogue_hint.name = "DialogueContinueHint"
	_dialogue_hint.anchor_left = 1.0
	_dialogue_hint.anchor_right = 1.0
	_dialogue_hint.anchor_top = 1.0
	_dialogue_hint.anchor_bottom = 1.0
	_dialogue_hint.offset_left = -10.0
	_dialogue_hint.offset_right = 0.0
	_dialogue_hint.offset_top = -10.0
	_dialogue_hint.offset_bottom = 2.0
	_dialogue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dialogue_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_dialogue_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_hint.text = "▼"
	_dialogue_hint.add_theme_font_size_override("font_size", 8)
	_dialogue_hint.add_theme_color_override("font_color", dialogue_hint_color)
	dcontent.add_child(_dialogue_hint)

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
	_balloon_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_balloon_label.clip_text = false
	_balloon_label.custom_minimum_size = Vector2.ZERO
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

	_scroll_vbox = VBoxContainer.new()
	_scroll_vbox.name = "Message1ScrollBox"
	_scroll_vbox.add_theme_constant_override("separation", 0)
	_scroll_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_clip.add_child(_scroll_vbox)

	_scroll_label = Label.new()
	_scroll_label.name = "Message1ScrollText"
	_scroll_label.visible = false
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

	_menu_bg_rect = ColorRect.new()
	_menu_bg_rect.name = "MenuBackdrop"
	_menu_bg_rect.visible = false
	_menu_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_bg_shader = Shader.new()
	_menu_bg_shader.code = """shader_type canvas_item;
uniform vec4 base_color : source_color = vec4(0.08, 0.56, 0.08, 1.0);
void fragment() {
	vec2 center = vec2(0.36, 0.16);
	float d = distance(UV * vec2(1.25, 1.0), center * vec2(1.25, 1.0));
	float spot = clamp(1.0 - d * 1.15, 0.0, 1.0);
	float vig_x = smoothstep(0.0, 0.055, UV.x) * smoothstep(1.0, 0.945, UV.x);
	float vig_y = smoothstep(0.0, 0.055, UV.y) * smoothstep(1.0, 0.945, UV.y);
	float vig = mix(0.22, 1.0, vig_x * vig_y);
	vec3 col = base_color.rgb * (0.28 + 0.95 * pow(spot, 1.35)) * vig;
	COLOR = vec4(col, base_color.a);
}
"""
	var bg_mat := ShaderMaterial.new()
	bg_mat.shader = _menu_bg_shader
	bg_mat.set_shader_parameter("base_color", menu_backdrop_color)
	_menu_bg_rect.material = bg_mat
	_overlay_root.add_child(_menu_bg_rect)

	_menu_windows_root = Control.new()
	_menu_windows_root.name = "MenuWindowsRoot"
	_menu_windows_root.visible = false
	_menu_windows_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu_windows_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_root.add_child(_menu_windows_root)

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

	_status_toast_panel = PanelContainer.new()
	_status_toast_panel.name = "SaveStatusToast"
	_status_toast_panel.visible = false
	_status_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_root.add_child(_status_toast_panel)

	_status_toast_label = Label.new()
	_status_toast_label.name = "SaveStatusToastLabel"
	_status_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_toast_panel.add_child(_status_toast_label)


func _build_credits_overlay() -> void:
	_credits_layer = CanvasLayer.new()
	_credits_layer.name = "CreditsLayer"
	_credits_layer.layer = 60
	_credits_layer.visible = false
	add_child(_credits_layer)

	_credits_backdrop = ColorRect.new()
	_credits_backdrop.name = "CreditsBackdrop"
	_credits_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_credits_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_credits_layer.add_child(_credits_backdrop)

	_credits_snap_rect = TextureRect.new()
	_credits_snap_rect.name = "CreditsSnapshot"
	_credits_snap_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits_snap_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_credits_snap_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_credits_snap_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_credits_snap_rect.modulate = Color(0.0, 0.0, 0.0, 1.0)
	_credits_snap_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_credits_layer.add_child(_credits_snap_rect)

	_credits_text_root = Control.new()
	_credits_text_root.name = "CreditsTextRoot"
	_credits_text_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits_text_root.clip_contents = true
	_credits_text_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_credits_layer.add_child(_credits_text_root)


func set_snapshot_capture_hidden(hidden: bool) -> void:
	if hidden:
		if not _snapshot_hidden_active:
			_snapshot_hidden_prev_visible = visible
			_snapshot_hidden_active = true
		visible = false
	else:
		if _snapshot_hidden_active:
			visible = _snapshot_hidden_prev_visible
			_snapshot_hidden_active = false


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
	return not _stack.is_empty() or _dialogue_open or _waiting_choice or _mode != "" or _capturing_save_thumb or BattleSystem.is_in_battle()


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


func _layout_speech_balloon(chunk: String, anchor: Vector2, sprite_h: float, vp: Vector2, animate_open: bool = true) -> void:
	var has_tex := _ensure_balloon_textures()
	_balloon_bg.visible = has_tex
	_balloon_fallback.visible = not has_tex
	_balloon_tail.visible = has_tex and _balloon_tail_tex != null

	var needs_unicode_fallback := false
	for ci in range(chunk.length()):
		if chunk.unicode_at(ci) >= 127:
			needs_unicode_fallback = true
			break
	apply_ui_font_to_label(_balloon_label, 9, false, false, needs_unicode_fallback)

	var max_inner_w := maxf(64.0, vp.x - 32.0)
	var bfont := _balloon_label.get_theme_font("font") if _balloon_label != null else null
	var raw_lines := chunk.split("\n")
	var longest_unwrapped := 0.0
	for ln in raw_lines:
		var lw := bfont.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9).x if bfont != null else float(ln.length()) * 5.6
		longest_unwrapped = maxf(longest_unwrapped, lw)

	var text_sz := Vector2.ZERO
	var inner_w := 10.0
	if longest_unwrapped <= max_inner_w:
		_balloon_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		text_sz = _measure_text_size(_balloon_label, chunk, HORIZONTAL_ALIGNMENT_CENTER, -1.0, 9)
		inner_w = maxf(10.0, ceilf(maxf(longest_unwrapped, text_sz.x)) + 2.0)
	else:
		_balloon_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_sz = _measure_text_size(_balloon_label, chunk, HORIZONTAL_ALIGNMENT_CENTER, max_inner_w, 9)
		inner_w = clampf(ceilf(text_sz.x) + 6.0, 10.0, max_inner_w)

	var pad_x := 6.0
	var pad_y := 5.0
	inner_w = ceilf(inner_w * 0.5) * 2.0
	var bw := clampf(inner_w + pad_x * 2.0, 24.0, maxf(24.0, vp.x - 16.0))
	var inner_h := maxf(11.0, ceilf(text_sz.y))
	var bh := maxf(21.0, inner_h + pad_y * 2.0)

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
	_balloon_final_rect = Rect2(bx, by, bw, bh)
	# Assign text and clear custom_minimum_size BEFORE sizing so Godot never
	# keeps a stale minimum height from a taller previous balloon chunk.
	_balloon_label.custom_minimum_size = Vector2.ZERO
	_balloon_label.text = chunk
	_balloon_label.visible_characters = -1
	_balloon_label.size = Vector2.ZERO
	_balloon_label.position = Vector2(bx + pad_x, by + pad_y)
	_balloon_label.size = Vector2(maxf(10.0, bw - pad_x * 2.0), maxf(11.0, bh - pad_y * 2.0))

	if _balloon_expand_tween != null and _balloon_expand_tween.is_valid():
		_balloon_expand_tween.kill()
	if animate_open and DisplayServer.get_name() != "headless" and is_inside_tree() and balloon_expand_sec > 0.0:
		var start_w := minf(bw, 24.0)
		var start_x := clampf(roundf(tail_x + 4.0 - start_w * 0.5), bx, bx + bw - start_w)
		target_node.position = Vector2(start_x, by)
		target_node.size = Vector2(start_w, bh)
		_balloon_label.modulate.a = 0.0
		_balloon_expand_tween = create_tween().set_parallel(true)
		_balloon_expand_tween.tween_property(target_node, "position:x", bx, balloon_expand_sec)
		_balloon_expand_tween.tween_property(target_node, "size:x", bw, balloon_expand_sec)
		_balloon_expand_tween.tween_property(_balloon_label, "modulate:a", 1.0, balloon_expand_sec)
	else:
		target_node.position = Vector2(bx, by)
		target_node.size = Vector2(bw, bh)
		_balloon_label.modulate.a = 1.0


func _get_dialogue_box_margins() -> Dictionary:
	var sb: StyleBox = null
	if _dialogue_box != null:
		sb = _dialogue_box.get_theme_stylebox("panel")
	if sb == null:
		sb = get_window_style(false)
	return {
		"left": sb.get_margin(SIDE_LEFT),
		"right": sb.get_margin(SIDE_RIGHT),
		"top": sb.get_margin(SIDE_TOP),
		"bottom": sb.get_margin(SIDE_BOTTOM),
	}


func _fit_dialogue_box_for_chunk(chunk: String, vp: Vector2) -> void:
	var bottom_margin := 6.0
	var top_margin := 6.0
	var box_w := maxf(140.0, vp.x - 24.0)
	var margins := _get_dialogue_box_margins()
	var inner_w := maxf(80.0, box_w - float(margins["left"]) - float(margins["right"]))
	var vert_m := float(margins["top"]) + float(margins["bottom"])
	var line_sp := _dialogue_label.get_theme_constant("line_spacing") if _dialogue_label != null else 2
	var font := _dialogue_label.get_theme_font("font") if _dialogue_label != null else null
	var line_h := ceilf(font.get_height(dialogue_font_size)) if font != null else float(dialogue_font_size + 4)
	var raw_lines := maxi(1, chunk.split("\n").size())
	var measured := _measure_text_size(_dialogue_label, chunk, HORIZONTAL_ALIGNMENT_LEFT, inner_w, dialogue_font_size)
	var est_lines := maxi(raw_lines, int(ceil(measured.y / maxf(1.0, line_h))))
	var needed_inner_h := maxf(measured.y, float(est_lines) * line_h) + float(maxi(0, est_lines - 1)) * float(line_sp) + 2.0
	var box_h := clampf(maxf(dialogue_box_height_px, ceilf(needed_inner_h + vert_m)), 46.0, maxf(46.0, vp.y - top_margin - bottom_margin))
	var box_y := clampf(vp.y - bottom_margin - box_h, top_margin, maxf(top_margin, vp.y - bottom_margin - box_h))
	var target_size := Vector2(box_w, box_h)
	var target_pos := Vector2(roundf((vp.x - box_w) * 0.5), box_y)
	if not _dialogue_box.custom_minimum_size.is_equal_approx(target_size):
		_dialogue_box.custom_minimum_size = target_size
	if not _dialogue_box.size.is_equal_approx(target_size):
		_dialogue_box.size = target_size
	if not _dialogue_box.position.is_equal_approx(target_pos):
		_dialogue_box.position = target_pos


func _play_message_sfx() -> void:
	var msg_sfx := int(GameRegistry.config.get("message_sfx", 0))
	if msg_sfx > 0:
		AudioDirector.play_sfx(msg_sfx, 10)


func _is_date_prefix(s: String) -> bool:
	var slash := s.find("/")
	if slash <= 0 or slash > 4:
		return false
	for i in range(slash):
		var c := s.unicode_at(i)
		if c < 48 or c > 57:
			return false
	if slash + 1 >= s.length():
		return false
	var next_c := s.unicode_at(slash + 1)
	return (next_c >= 48 and next_c <= 57) or next_c == 63 # '0'-'9' or '?'


func is_scrolling_heading_line(raw_line: String, idx: int, lines: PackedStringArray) -> bool:
	var s := raw_line.strip_edges()
	if s.is_empty() or raw_line.begins_with("  "):
		return false
	var letter_count := 0
	var digit_count := 0
	for i in range(s.length()):
		var c := s.unicode_at(i)
		if (c >= 65 and c <= 90) or (c >= 97 and c <= 122):
			letter_count += 1
		elif c >= 48 and c <= 57:
			digit_count += 1
	if letter_count == 0 and digit_count == 0:
		return true
	if _is_date_prefix(s):
		return false
	if s.length() <= 36 and letter_count >= 2:
		var first_ch := s.substr(0, 1)
		if first_ch in ["-", "=", "*", "~"] and s.ends_with(first_ch):
			return true
		if s == s.to_upper() and not s.ends_with(",") and not s.ends_with(";") and not s.ends_with("..."):
			return true
	var prev_blank := (idx <= 0) or lines[idx - 1].strip_edges().is_empty()
	var next_blank := (idx >= lines.size() - 1) or lines[idx + 1].strip_edges().is_empty()
	if prev_blank and next_blank and s.length() <= 44 and letter_count >= 2:
		if not s.begins_with("'") and not s.begins_with("\"") and not s.begins_with("\u201c") and not s.begins_with("- ") and not (s.ends_with(".") and not s.ends_with("...")) and not s.ends_with(" -"):
			return true
	return false


func format_psx_quotes(text: String) -> String:
	if text.find("\"") < 0:
		return text
	var n := text.length()
	var out := ""
	for i in range(n):
		var c := text.substr(i, 1)
		if c == "\"":
			var prev_c := text.substr(i - 1, 1) if i > 0 else ""
			var next_c := text.substr(i + 1, 1) if i + 1 < n else ""
			var is_open_ctx := (i == 0) or (prev_c in [" ", "\t", "\n", "\r", "(", "[", "{", "-", "\u2014"])
			var has_inner_char := (i + 1 < n) and not (next_c in [" ", "\t", "\n", "\r", "\"", ")", "]", "}", ".", ",", "!", "?", ":", ";"])
			if is_open_ctx and has_inner_char:
				out += "\u201c"
				continue
		out += c
	return out


func _close_dialogue_box_immediately() -> void:
	_dialogue_close_gen += 1
	if _dialogue_box != null:
		_dialogue_box.visible = false
	if _dialogue_hint != null:
		_dialogue_hint.visible = false


func _schedule_dialogue_box_close() -> void:
	_dialogue_close_gen += 1
	call_deferred("_flush_pending_dialogue_close", _dialogue_close_gen)


func _flush_pending_dialogue_close(gen: int) -> void:
	if gen != _dialogue_close_gen or _dialogue_open:
		return
	if _dialogue_box != null:
		_dialogue_box.visible = false
	if _dialogue_hint != null:
		_dialogue_hint.visible = false


func _close_balloon_immediately() -> void:
	_balloon_close_gen += 1
	if _balloon_root != null:
		_balloon_root.visible = false
	_balloon_open_style = -1
	_balloon_open_anchor = Vector2(-1.0, -1.0)


func _schedule_balloon_close() -> void:
	_balloon_close_gen += 1
	call_deferred("_flush_pending_balloon_close", _balloon_close_gen)


func _flush_pending_balloon_close(gen: int) -> void:
	if gen != _balloon_close_gen or _dialogue_open:
		return
	if _balloon_root != null:
		_balloon_root.visible = false
	_balloon_open_style = -1
	_balloon_open_anchor = Vector2(-1.0, -1.0)


func _close_banner_immediately() -> void:
	_banner_close_gen += 1
	ScreenFX.hide_message_banner_immediate()


func _schedule_banner_close() -> void:
	_banner_close_gen += 1
	call_deferred("_flush_pending_banner_close", _banner_close_gen)


func _flush_pending_banner_close(gen: int) -> void:
	if gen != _banner_close_gen or _dialogue_open:
		return
	await ScreenFX.hide_message_banner()


func _close_pending_dialogue_containers() -> void:
	_close_dialogue_box_immediately()
	_close_balloon_immediately()
	_close_banner_immediately()


func show_message(text: String, style: int = 0) -> void:
	await GameRegistry.wait_pending_snapshot_capture()
	text = format_psx_quotes(text)
	if ScreenFX.is_pre_fade_intro():
		await ScreenFX.finish_pre_fade_intro()

	if style == 4:
		_banner_close_gen += 1
		_close_dialogue_box_immediately()
		_close_balloon_immediately()
		var banner_already_open := ScreenFX.is_message_banner_open()
		var banner_pages := ScreenFX.paginate_message_banner(text)
		_dialogue_open = true
		_mode = "message2"
		_message2_waiting_input = false
		for page_idx in range(banner_pages.size()):
			var has_more := page_idx < banner_pages.size() - 1
			if page_idx == 0:
				if banner_already_open:
					ScreenFX.transition_message_banner(banner_pages[0], has_more, banner_pages, 0)
				else:
					ScreenFX.show_message_banner(banner_pages[0], has_more, banner_pages, 0)
			else:
				await ScreenFX.fade_out_message_banner_text()
				ScreenFX.set_message_banner_page(banner_pages[page_idx], has_more, page_idx)
			_message2_waiting_input = true
			await message_dismissed
			_message2_waiting_input = false
		await ScreenFX.fade_out_message_banner_text()
		_dialogue_open = false
		_mode = ""
		_schedule_banner_close()
		return

	var vp := get_viewport().get_visible_rect().size
	if style == 3:
		_close_pending_dialogue_containers()
		var scroll_w := clampf(roundf(vp.x * scrolling_width_ratio), 120.0, maxf(120.0, vp.x - 16.0))
		var scroll_x := roundf((vp.x - scroll_w) * 0.5)
		var spacing_px := maxi(0, scrolling_line_spacing_px)
		_scroll_vbox.add_theme_constant_override("separation", spacing_px)
		for ch in _scroll_vbox.get_children():
			_scroll_vbox.remove_child(ch)
			ch.queue_free()
		var raw_lines := text.split("\n")
		var total_h := 0.0
		for i in range(raw_lines.size()):
			var raw_line := String(raw_lines[i])
			if raw_line.strip_edges().is_empty():
				var spacer := Control.new()
				spacer.custom_minimum_size = Vector2(scroll_w, 14.0)
				spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_scroll_vbox.add_child(spacer)
				total_h += 14.0 + float(spacing_px)
				continue
			var align := HORIZONTAL_ALIGNMENT_CENTER if (scrolling_center_headings and is_scrolling_heading_line(raw_line, i, raw_lines)) else scrolling_text_align
			var lbl := Label.new()
			lbl.horizontal_alignment = align
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lbl.custom_minimum_size = Vector2(scroll_w, 0.0)
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			apply_ui_font_to_label(lbl, 10, false, false)
			lbl.add_theme_constant_override("line_spacing", spacing_px)
			lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0, 1.0))
			lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
			lbl.add_theme_constant_override("outline_size", 2)
			lbl.text = raw_line.strip_edges() if align == HORIZONTAL_ALIGNMENT_CENTER else raw_line
			var measured := _measure_text_size(lbl, lbl.text, align, scroll_w, 10)
			var est_lines := maxi(1, int(ceil(measured.y / 12.0)))
			var line_h := maxf(13.0, ceilf(measured.y) + float(est_lines - 1) * float(spacing_px) + 2.0)
			lbl.custom_minimum_size = Vector2(scroll_w, line_h)
			_scroll_vbox.add_child(lbl)
			total_h += line_h + float(spacing_px)
		var box_h := maxf(24.0, total_h + 16.0)
		_scroll_vbox.size = Vector2(scroll_w, box_h)
		_scroll_vbox.position = Vector2(scroll_x, vp.y + 8.0)
		_scroll_clip.visible = true
		_dialogue_open = true
		_mode = "message1"
		if _scroll_tween != null and _scroll_tween.is_valid():
			_scroll_tween.kill()
		if DisplayServer.get_name() != "headless" and is_inside_tree():
			var target_y := -box_h - 8.0
			var travel := (vp.y + 8.0) - target_y
			var dur := maxf(2.0, travel / maxf(10.0, message1_scroll_px_per_sec))
			_scroll_tween = create_tween()
			_scroll_tween.tween_property(_scroll_vbox, "position:y", target_y, dur)
			_scroll_tween.set_speed_scale(maxf(1.0, quick_scroll_speed_multiplier) if (allow_dpad_quick_scroll and _is_any_dpad_pressed()) else 1.0)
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
	var balloon_already_open := false
	if use_balloon:
		_balloon_close_gen += 1
		_close_dialogue_box_immediately()
		_close_banner_immediately()
		balloon_already_open = _balloon_root.visible and _balloon_open_style == style and _balloon_open_anchor.distance_to(anchor) <= 2.0
		_balloon_open_style = style
		_balloon_open_anchor = anchor
		var lines := text.split("\n")
		for i in range(0, maxi(1, lines.size()), 3):
			chunks.append("\n".join(lines.slice(i, mini(lines.size(), i + 3))))
	else:
		_dialogue_close_gen += 1
		_close_balloon_immediately()
		_close_banner_immediately()
		var dlg_box_w := maxf(140.0, vp.x - 24.0)
		var dlg_margins := _get_dialogue_box_margins()
		var paginate_w := maxf(100.0, dlg_box_w - float(dlg_margins["left"]) - float(dlg_margins["right"]) - 4.0)
		var max_dlg_lines := 3 if dialogue_font_size >= 10 else 4
		chunks = _paginate_dialogue_text(text, paginate_w, dialogue_font_size, max_dlg_lines)

	var target_lbl := _balloon_label if use_balloon else _dialogue_label
	_dialogue_open = true
	_mode = "dialogue"

	for chunk_idx in range(chunks.size()):
		var chunk := chunks[chunk_idx]
		if _typewriter_tween != null and _typewriter_tween.is_valid():
			_typewriter_tween.kill()
		if use_balloon:
			var animate_open := (chunk_idx == 0) and not balloon_already_open
			_layout_speech_balloon(chunk, anchor, sprite_h, vp, animate_open)
			if not _balloon_root.visible:
				_balloon_root.visible = true
			if _dialogue_hint != null:
				_dialogue_hint.visible = false
		else:
			_fit_dialogue_box_for_chunk(chunk, vp)
			if not _dialogue_box.visible:
				_dialogue_box.visible = true
			target_lbl.text = chunk
			target_lbl.visible_characters = 0
			var total_chars := chunk.length()
			if total_chars > 0 and is_inside_tree() and DisplayServer.get_name() != "headless" and not (allow_dpad_quick_scroll and _is_any_dpad_pressed()):
				if _dialogue_hint != null:
					_dialogue_hint.visible = false
				var dur := clampf(float(total_chars) / maxf(10.0, typewriter_cps), 0.08, 2.2)
				_typewriter_tween = create_tween()
				_typewriter_tween.tween_property(target_lbl, "visible_characters", total_chars, dur)
				_typewriter_tween.finished.connect(func() -> void:
					if _dialogue_hint != null:
						_dialogue_hint.visible = show_dialogue_continue_arrow, CONNECT_ONE_SHOT)
			else:
				target_lbl.visible_characters = -1
				if _dialogue_hint != null:
					_dialogue_hint.visible = show_dialogue_continue_arrow
		await message_dismissed

	if _typewriter_tween != null and _typewriter_tween.is_valid():
		_typewriter_tween.kill()
	if _balloon_expand_tween != null and _balloon_expand_tween.is_valid():
		_balloon_expand_tween.kill()
	_dialogue_open = false
	_mode = ""
	if use_balloon:
		_schedule_balloon_close()
	else:
		_schedule_dialogue_box_close()


func _on_scroll_finished() -> void:
	if _mode == "message1":
		message_dismissed.emit()


func show_choices(options: Array) -> int:
	await GameRegistry.wait_pending_snapshot_capture()
	if options.is_empty():
		return 0
	_close_pending_dialogue_containers()
	_choice_options.clear()
	for opt in options:
		_choice_options.append(format_psx_quotes(String(opt)))
	_choice_index = 0
	_waiting_choice = true
	_mode = "choice"
	_refresh_choice_label()
	var vp := get_viewport().get_visible_rect().size
	var box_w := maxf(140.0, vp.x - 24.0)
	var inner_w := maxf(80.0, box_w - 16.0)
	_choice_box.size = Vector2(box_w, 42.0)
	_choice_label.custom_minimum_size = Vector2(inner_w, 0.0)
	_choice_label.size = Vector2(inner_w, 30.0)
	var c_sz := _measure_text_size(_choice_label, _choice_label.text, HORIZONTAL_ALIGNMENT_LEFT, inner_w, dialogue_font_size)
	var c_h := clampf(maxf(_choice_box.get_combined_minimum_size().y, ceilf(c_sz.y) + 14.0), 42.0, maxf(42.0, vp.y - 12.0))
	_choice_box.size = Vector2(box_w, c_h)
	_choice_box.position = Vector2(roundf((vp.x - box_w) * 0.5), maxf(6.0, vp.y - 6.0 - c_h))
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


func _clear_menu_windows() -> void:
	if _menu_windows_root == null:
		return
	for ch in _menu_windows_root.get_children():
		_menu_windows_root.remove_child(ch)
		ch.queue_free()


func _hide_menu_overlay() -> void:
	if _panel_box != null:
		_panel_box.visible = false
	if _menu_bg_rect != null:
		_menu_bg_rect.visible = false
	if _menu_windows_root != null:
		_menu_windows_root.visible = false
	_clear_menu_windows()


func _create_menu_window(pos: Vector2, sz: Vector2, gold_border: bool = false, pad_x: float = 5.0, pad_y: float = 3.0) -> PanelContainer:
	var win := PanelContainer.new()
	win.position = pos
	win.size = sz
	win.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if use_psx_window_skin and psx_window_skin_style == 0:
		win.add_theme_stylebox_override("panel", make_tinted_window_style(menu_window_bg_color, gold_border, pad_x, pad_y))
		win.texture_filter = CanvasItem.TEXTURE_FILTER_PARENT_NODE
	else:
		_apply_panel_style(win, gold_border)
	_menu_windows_root.add_child(win)
	return win


func _create_selectable_row(selected: bool, min_h: float = 13.0) -> PanelContainer:
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(0.0, min_h)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_stylebox_override("panel", make_selection_row_style(selected))
	return row


func _make_menu_label(
	text: String,
	fsize: int = -1,
	color: Color = Color(-1.0, -1.0, -1.0, -1.0),
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sz := fsize if fsize > 0 else menu_font_size
	apply_ui_font_to_label(lbl, sz, false, true)
	var col := color if color.a >= 0.0 else get_default_text_color()
	lbl.add_theme_color_override("font_color", col)
	return lbl


func _add_scrollbar_to_hbox(hbox: HBoxContainer, total: int, visible_rows: int, scroll_start: int) -> void:
	if total <= visible_rows or visible_rows <= 0:
		return
	var track := ColorRect.new()
	track.custom_minimum_size = Vector2(5.0, 0.0)
	track.size_flags_vertical = Control.SIZE_EXPAND_FILL
	track.color = Color(0.68, 0.70, 0.72, 0.90)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(track)

	var frac_h := clampf(float(visible_rows) / float(total), 0.12, 1.0)
	var max_start := maxi(1, total - visible_rows)
	var frac_y := clampf(float(scroll_start) / float(max_start), 0.0, 1.0) * (1.0 - frac_h)
	var thumb := ColorRect.new()
	thumb.color = Color(0.24, 0.26, 0.30, 1.0)
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	thumb.anchor_left = 0.0
	thumb.anchor_right = 1.0
	thumb.anchor_top = frac_y
	thumb.anchor_bottom = clampf(frac_y + frac_h, frac_y + 0.08, 1.0)
	track.add_child(thumb)


func _create_currency_window(pos: Vector2, sz: Vector2) -> void:
	var cur_win := _create_menu_window(pos, sz, false, 6.0, 2.0)
	var hb := HBoxContainer.new()
	cur_win.add_child(hb)
	var gname_lbl := _make_menu_label(GameRegistry.get_term("currency", "Gold"), menu_font_size)
	gname_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(gname_lbl)
	var gval_lbl := _make_menu_label(str(GameRegistry.currency), menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT)
	hb.add_child(gval_lbl)


func _format_signed_delta(val: int) -> String:
	return "+%d" % val if val >= 0 else "%d" % val


func _format_item_effect(it: Dictionary, compact: bool = false) -> String:
	if it.is_empty():
		return ""
	var itype := int(it.get("item_type", 0))
	var pwr := int(it.get("power", 0))
	var sub := int(it.get("sub_type", 0))
	var hp_term := GameRegistry.get_term("hp", "HP")
	var mp_term := GameRegistry.get_term("mp", "MP")
	var str_term := GameRegistry.get_term("str", "STR")
	var def_term := GameRegistry.get_term("def", "DEF")
	var sta_term := GameRegistry.get_term("sta", "STA")
	var int_term := GameRegistry.get_term("int", "INT")
	var agi_term := GameRegistry.get_term("agi", "AGI")
	var luck_term := GameRegistry.get_term("luck", "Luck")
	var mdef_term := GameRegistry.get_term("m_def", "M DEF")
	var exp_term := GameRegistry.get_term("exp", "EXP")
	var pwr_s := _format_signed_delta(pwr)
	match itype:
		1:
			var atk_term := GameRegistry.get_term("attack", "Attack")
			var hits := int(it.get("attack_hits", 1))
			var hits_lbl := "Double" if hits >= 2 else "Single"
			var rng_idx := int(it.get("attack_range", 0))
			var rng_lbl := "All" if rng_idx == 2 else ("Group" if rng_idx == 1 else "Single")
			if compact:
				return "%s:%s %s/%s" % [atk_term, pwr_s, "2x" if hits >= 2 else "1x", rng_lbl]
			return "Weapon: %s:%s %s Atk:%s" % [atk_term, pwr_s, hits_lbl, rng_lbl]
		2, 3, 4:
			return "%s: %s" % [def_term, pwr_s]
		5:
			match sub:
				1: return "%s: %s" % [str_term, pwr_s]
				2: return "%s: %s" % [def_term, pwr_s]
				3: return "%s: %s" % [agi_term, pwr_s]
				4: return "%s: %s" % [luck_term, pwr_s]
				5: return "%s: %s" % [mdef_term, pwr_s]
				6, 7, 8, 9: return "Resist: %s%%" % pwr_s
				_: return "Accessory"
		6:
			var mid := int(it.get("attached_magic_id", 0))
			if mid > 0:
				var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
				if not mg.is_empty():
					return "%s: %s" % [GameRegistry.get_term("magic", "Magic"), String(mg.get("name", ""))]
			return "Magic Item"
		7:
			if sub == 1:
				return "%s: %s" % [mp_term, pwr_s]
			if sub in [2, 3, 4, 5, 6, 7, 8, 9]:
				return GameRegistry.get_medicine_status_label(sub)
			return "%s: %s" % [hp_term, pwr_s]
		10:
			var skeys := [str_term, def_term, sta_term, int_term, agi_term, luck_term, mdef_term, exp_term]
			var sname := String(skeys[clampi(sub, 0, skeys.size() - 1)])
			return "%s: %s" % [sname, pwr_s]
	return "Key Item" if not bool(it.get("can_drop", true)) else ""


func _format_magic_effect(mg: Dictionary) -> String:
	if mg.is_empty():
		return ""
	var eff := int(mg.get("effect_id", 0))
	var pwr := int(mg.get("power", 0))
	var rng := int(mg.get("range", 0))
	var scope := "All" if rng >= 1 else "Single"
	var hp_term := GameRegistry.get_term("hp", "HP")
	var mp_term := GameRegistry.get_term("mp", "MP")
	var str_term := GameRegistry.get_term("str", "STR")
	var def_term := GameRegistry.get_term("def", "DEF")
	var agi_term := GameRegistry.get_term("agi", "AGI")
	var mag_term := GameRegistry.get_term("magic", "Magic")
	var satk_term := GameRegistry.get_term("s_atk", "S ATK")
	match eff:
		1: return "Power: %d (%s)" % [pwr, scope]
		2: return "%s +%d (%s)" % [hp_term, pwr, scope]
		3, 4, 5, 6, 7, 8: return "%s (%s)" % [GameRegistry.get_magic_status_label(eff), scope]
		9: return "Cure Curse (%s)" % scope
		10: return "Revive (%s)" % scope
		11: return "Full Restore (%s)" % scope
		12: return "%s -%d (%s)" % [str_term, pwr, scope]
		13: return "%s -%d (%s)" % [def_term, pwr, scope]
		14: return "%s -%d (%s)" % [agi_term, pwr, scope]
		15, 16, 17, 18, 19, 20: return "%s (%s)" % [GameRegistry.get_magic_status_label(eff), scope]
		21: return "Instant KO (%s)" % scope
		22: return "%s +%d (%s)" % [str_term, pwr, scope]
		23: return "%s +%d (%s)" % [def_term, pwr, scope]
		24: return "%s +%d (%s)" % [agi_term, pwr, scope]
		25: return "Drain %d (%s)" % [pwr, scope]
		26: return "Reflect %s (%s)" % [mag_term, scope]
		27: return "Resist %s 100%% (%s)" % [mag_term, scope]
		28: return "Resist %s 50%% (%s)" % [mag_term, scope]
		29: return "Resist %s 50%% (%s)" % [satk_term, scope]
		30: return "Scan Enemy"
		31: return "Escape"
		32: return "Teleport"
		33: return "Escape Dungeon"
		34: return "Encounter Down"
		35: return "Check Item"
		36: return "%s +%d (%s)" % [mp_term, pwr, scope]
	return "Power: %d" % pwr


func _get_pause_tabs() -> Array:
	var tabs := [["item", GameRegistry.get_term("item", "Item")]]
	if GameRegistry.is_game_system_enabled(0):
		tabs.append(["magic", GameRegistry.get_term("magic", "Magic")])
	tabs.append(["status", "Status"])
	tabs.append(["equip", GameRegistry.get_term("equip", "Equip")])
	if GameRegistry.is_game_system_enabled(GameRegistry.SYS_FLAG_SKILL):
		tabs.append(["satk", GameRegistry.get_term("s_atk", "S ATK")])
	tabs.append(["system", "Settings"])
	return tabs


func set_custom_save_load_handler(handler: Variant) -> void:
	custom_save_load_handler = handler


func clear_custom_save_load_handler() -> void:
	custom_save_load_handler = null


func claim_save_load_request() -> void:
	_save_load_request_claimed = true


func complete_save_load_request() -> void:
	_custom_save_load_active = false
	_save_load_request_claimed = false
	if _mode == "pause":
		_custom_save_load_finished.emit()
	else:
		modal_closed.emit()


func close_pause_menu(clear_bgm_pause: bool = false) -> void:
	if clear_bgm_pause:
		AudioDirector.clear_menu_bgm_pause()
	_slot_picker_active = false
	_slot_picker_confirm = ""
	_slot_picker_msg = ""
	_pause_confirm_kind = ""
	_pause_confirm_cur = 1
	_pause_confirm_item_id = 0
	_hide_menu_overlay()
	if _mode == "pause" or "pause_menu" in _stack:
		modal_closed.emit()


func set_pause_status_message(msg: String) -> void:
	_pause_msg = msg
	if _mode == "pause" and not _slot_picker_active:
		_render_pause_menu()


func get_active_mode() -> String:
	return _mode


func get_cached_save_thumbnail() -> Image:
	return _cached_save_thumb


func clear_cached_save_thumbnail() -> void:
	_cached_save_thumb = null


func _on_map_changed_clear_thumb(_map_id: int, _map_node: Node2D) -> void:
	clear_cached_save_thumbnail()
	_close_pending_dialogue_containers()


func _capture_clean_save_thumbnail() -> Image:
	_cached_save_thumb = null
	hide_status_toast()
	if _dialogue_box != null:
		_dialogue_box.visible = false
	if _choice_box != null:
		_choice_box.visible = false
	if _balloon_root != null:
		_balloon_root.visible = false
	if _panel_box != null:
		_panel_box.visible = false
	if _menu_bg_rect != null:
		_menu_bg_rect.visible = false
	if _menu_windows_root != null:
		_menu_windows_root.visible = false
	var target_vp := get_viewport()
	if TouchControls != null and TouchControls.is_game_frame_active():
		var gvp := TouchControls.get_game_viewport()
		if gvp != null:
			target_vp = gvp
	var prev_capturing := _capturing_save_thumb
	if DisplayServer.get_name() != "headless" and is_inside_tree():
		_capturing_save_thumb = true
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_cached_save_thumb = GameRegistry.capture_viewport_thumbnail(target_vp)
		_capturing_save_thumb = prev_capturing
	else:
		_cached_save_thumb = GameRegistry.capture_viewport_thumbnail(target_vp)
	return _cached_save_thumb


func commit_save_and_close(slot: int, close_pause: bool = false) -> bool:
	_capturing_save_thumb = true
	hide_status_toast()
	_hide_menu_overlay()
	if _dialogue_box != null:
		_dialogue_box.visible = false
	if _choice_box != null:
		_choice_box.visible = false
	if _balloon_root != null:
		_balloon_root.visible = false
	var thumb := await _capture_clean_save_thumbnail()
	var ok := GameRegistry.save_game(
		slot, PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing, PartyCaterpillar.hero_visible, thumb
	)
	if ok:
		AudioDirector.play_sfx(choice_confirm_sfx, 12)
	else:
		AudioDirector.play_sfx(error_sfx, 10)
	clear_cached_save_thumbnail()
	_capturing_save_thumb = false
	if close_pause and (_mode == "pause" or "pause_menu" in _stack):
		close_pause_menu(false)
	var msg := ("Saved to Slot %d!" % [slot + 1]) if ok else "Save failed."
	show_status_toast(msg, -1.0, not ok)
	return ok


func _try_delegate_save_load(action: String, source: String) -> Dictionary:
	_save_load_request_claimed = false
	if custom_save_load_handler is Callable:
		var cb := custom_save_load_handler as Callable
		if cb.is_valid():
			_custom_save_load_active = true
			var res: Variant = await cb.call(action, source)
			_custom_save_load_active = false
			if res == null or bool(res):
				return {"handled": true, "claimed": false}
	elif custom_save_load_handler is Object:
		var obj := custom_save_load_handler as Object
		if is_instance_valid(obj) and obj.has_method("handle_save_load_menu"):
			_custom_save_load_active = true
			var res: Variant = await obj.call("handle_save_load_menu", action, source)
			_custom_save_load_active = false
			if res == null or bool(res):
				return {"handled": true, "claimed": false}
	if action == "save":
		save_menu_requested.emit(source)
	else:
		load_menu_requested.emit(source)
	if _save_load_request_claimed:
		_custom_save_load_active = true
		return {"handled": false, "claimed": true}
	return {"handled": false, "claimed": false}


func open_pause_menu() -> void:
	if has_active_menu():
		return
	_close_pending_dialogue_containers()
	push_menu("pause_menu")
	_mode = "pause"
	AudioDirector.pause_bgm_for_menu()
	_pause_tab = "main"
	_pause_main_cur = 0
	_pause_sub_cur = 0
	_pause_hero_idx = 0
	_pause_msg = ""
	_equip_stage = "hero" if GameRegistry.party.size() > 1 else "slot"
	_equip_slot_cur = 0
	_pause_target_picking = false
	_pause_target_cur = 0
	_pause_target_kind = ""
	_pause_target_id = 0
	_pause_target_eq_hero_idx = -1
	_pause_confirm_kind = ""
	_pause_confirm_cur = 1
	_pause_confirm_item_id = 0
	_deferred_field_item_use.clear()
	AudioDirector.play_sfx(choice_confirm_sfx, 10)
	_render_pause_menu()
	await modal_closed
	_hide_menu_overlay()
	_mode = ""
	clear_cached_save_thumbnail()
	AudioDirector.resume_bgm_from_menu()
	var f_act: Dictionary = {}
	if not _deferred_field_item_use.is_empty():
		f_act = _deferred_field_item_use.duplicate(true)
		_deferred_field_item_use.clear()
	var f_kind := String(f_act.get("kind", ""))
	if f_kind == "event" and field_item_event_delay_sec > 0.0 and is_inside_tree() and (DisplayServer.get_name() != "headless" or _allow_headless_field_item_delay):
		await get_tree().create_timer(field_item_event_delay_sec).timeout
	pop_menu()
	if not f_act.is_empty():
		var broken_name := String(f_act.get("broken_item_name", ""))
		if f_kind == "event":
			EventDirector.trigger_use_item_event_index(int(f_act.get("ev_idx", -1)), int(f_act.get("player_facing", PartyCaterpillar.leader_facing)), broken_name)
		elif f_kind == "escape":
			await MapDirector.change_map(int(f_act.get("map_id", GameRegistry.current_map_id)), f_act.get("tile", Vector2i.ZERO), 0)
			if not broken_name.is_empty() and show_field_item_break_message and is_inside_tree() and not MapDirector.is_on_title():
				AudioDirector.play_sfx(item_break_sfx, 10)
				await show_message("%s Was Broken!" % broken_name)
	if not _deferred_debug_action.is_empty():
		var act := _deferred_debug_action.duplicate(true)
		_deferred_debug_action.clear()
		await _execute_debug_action(act)


func show_debug_toast(text: String, duration_sec: float = 2.4) -> void:
	if _debug_ui != null:
		_debug_ui.call("show_toast", text, duration_sec)


func get_debug_ui() -> Node:
	return _debug_ui


func open_debug_menu(source: String = "map") -> void:
	if not GameRegistry.is_playtest_debug_available() or has_active_menu() or _debug_ui == null:
		return
	if source == "title" and GameRegistry.party.is_empty() and not GameRegistry.heroes_by_id.is_empty():
		GameRegistry.reset_for_new_game()
	_debug_from_pause = false
	_deferred_debug_action.clear()
	push_menu("debug")
	_mode = "debug"
	_debug_ui.call("prepare_open", source)
	AudioDirector.play_sfx(choice_confirm_sfx, 10)
	_debug_ui.call("render")
	await modal_closed
	_hide_menu_overlay()
	pop_menu()
	_mode = ""
	if not _deferred_debug_action.is_empty():
		var act := _deferred_debug_action.duplicate(true)
		_deferred_debug_action.clear()
		await _execute_debug_action(act)


func _execute_debug_action(act: Dictionary) -> void:
	var atype := String(act.get("type", ""))
	if atype == "warp_map":
		if MapDirector.is_on_title() and GameRegistry.party.is_empty():
			GameRegistry.reset_for_new_game()
			GameRegistry.mark_debug_tainted("warp_map")
		PartyCaterpillar.set_hero_visible(true)
		ScreenFX.reset_screen_colors_immediate()
		await MapDirector.change_map(
			int(act.get("map_id", 1)),
			act.get("tile", Vector2i(1, 1)) as Vector2i,
			0,
			int(act.get("facing", 2))
		)
	elif atype == "warp_field":
		if MapDirector.is_on_title() and GameRegistry.party.is_empty():
			GameRegistry.reset_for_new_game()
			GameRegistry.mark_debug_tainted("warp_field")
		await MapDirector.enter_field_map(int(act.get("field_id", 1)), 0, 0)
	elif atype == "battle_test":
		if MapDirector.is_on_title() and GameRegistry.party.is_empty():
			GameRegistry.reset_for_new_game()
		var mids: Array = act.get("monster_ids", [])
		var bgm_id := int(act.get("bgm_id", 0))
		if not mids.is_empty():
			await BattleSystem.run_battle_test(mids, bgm_id)


func _windowed_slice_bounds(total: int, cursor: int, max_rows: int) -> Vector2i:
	if total <= max_rows:
		return Vector2i(0, total)
	var start := clampi(cursor - (max_rows / 2), 0, total - max_rows)
	return Vector2i(start, start + max_rows)


func _status_badges(flags: int) -> String:
	var b := PackedStringArray()
	if (flags & GameRegistry.STATUS_POISON) != 0: b.append("PSN")
	if (flags & GameRegistry.STATUS_PARALYZE) != 0: b.append("PAR")
	if (flags & GameRegistry.STATUS_PETRIFY) != 0: b.append("PET")
	if (flags & GameRegistry.STATUS_SILENCE) != 0: b.append("SIL")
	if (flags & GameRegistry.STATUS_SLEEP) != 0: b.append("SLP")
	if (flags & GameRegistry.STATUS_CONFUSE) != 0: b.append("CON")
	return "[%s]" % "/".join(b) if not b.is_empty() else ""


func _render_pause_menu() -> void:
	var vp := get_viewport().get_visible_rect().size
	_panel_box.visible = false
	if _menu_bg_rect != null:
		_menu_bg_rect.visible = true
	if _menu_windows_root != null:
		_menu_windows_root.visible = true
	_clear_menu_windows()

	var tabs := _get_pause_tabs()
	var hp_term := GameRegistry.get_term("hp", "HP")
	var mp_term := GameRegistry.get_term("mp", "MP")
	var lv_term := GameRegistry.get_term("level", "Lv")

	if _pause_tab == "main":
		var cmd_h := float(tabs.size()) * 15.0 + 10.0
		var cmd_win := _create_menu_window(Vector2(24.0, 26.0), Vector2(88.0, cmd_h), false, 4.0, 4.0)
		var cmd_vb := VBoxContainer.new()
		cmd_vb.add_theme_constant_override("separation", 1)
		cmd_win.add_child(cmd_vb)
		for i in range(tabs.size()):
			var row := _create_selectable_row(i == _pause_main_cur, 14.0)
			row.add_child(_make_menu_label(String(tabs[i][1]), menu_font_size))
			cmd_vb.add_child(row)

		if GameRegistry.is_game_system_enabled(9):
			_create_currency_window(Vector2(vp.x - 118.0, 12.0), Vector2(104.0, 22.0))

		var party_win := _create_menu_window(Vector2(122.0, 40.0), Vector2(vp.x - 136.0, vp.y - 54.0), false, 6.0, 5.0)
		var pvb := VBoxContainer.new()
		pvb.add_theme_constant_override("separation", 4)
		party_win.add_child(pvb)
		for p in GameRegistry.party:
			var card := VBoxContainer.new()
			card.add_theme_constant_override("separation", 1)
			pvb.add_child(card)
			var top_hb := HBoxContainer.new()
			card.add_child(top_hb)
			var nm := _make_menu_label(String(p.get("name", "")), menu_font_size, highlight_color)
			nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			top_hb.add_child(nm)
			var badge := _status_badges(int(p.get("status_flags", 0)))
			var cls_txt := "%s %s.%d%s" % [String(p.get("class_name", "")), lv_term, int(p.get("level", 1)), (" " + badge) if not badge.is_empty() else ""]
			top_hb.add_child(_make_menu_label(cls_txt, 8, Color(0.82, 0.90, 0.96, 1.0), HORIZONTAL_ALIGNMENT_RIGHT))
			var stat_hb := HBoxContainer.new()
			card.add_child(stat_hb)
			var hp_lbl := _make_menu_label("%s %d/%d" % [hp_term, int(p.get("hp", 0)), int(p.get("maxHp", 0))], 8)
			hp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			stat_hb.add_child(hp_lbl)
			stat_hb.add_child(_make_menu_label("%s %d/%d" % [mp_term, int(p.get("mp", 0)), int(p.get("maxMp", 0))], 8, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT))
		return

	if _pause_tab == "equip":
		_render_pause_equip_menu(vp)
		return

	var tab_title := "Menu"
	for t in tabs:
		if String(t[0]) == _pause_tab:
			tab_title = String(t[1])
			break
	var title_win := _create_menu_window(Vector2(14.0, 10.0), Vector2(82.0, 22.0), false, 6.0, 2.0)
	title_win.add_child(_make_menu_label(tab_title, menu_font_size, highlight_color))

	if _pause_tab == "item":
		if GameRegistry.is_game_system_enabled(9):
			_create_currency_window(Vector2(vp.x - 118.0, 10.0), Vector2(104.0, 22.0))
	elif _pause_tab in ["magic", "satk", "status"]:
		var hero := _selected_pause_hero()
		var hero_win := _create_menu_window(Vector2(vp.x - 154.0, 10.0), Vector2(140.0, 22.0), false, 6.0, 2.0)
		var htxt := ("< %s >" if GameRegistry.party.size() > 1 else "%s") % String(hero.get("name", "Hero"))
		hero_win.add_child(_make_menu_label(htxt, menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_CENTER))

	var body_win := _create_menu_window(Vector2(14.0, 36.0), Vector2(vp.x - 28.0, vp.y - 68.0), false, 6.0, 4.0)
	var footer_text := _pause_msg

	if _pause_tab == "item":
		var ids := GameRegistry.get_inventory_and_equipped_ids()
		var hb := HBoxContainer.new()
		hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hb.add_theme_constant_override("separation", 4)
		body_win.add_child(hb)
		var grid := GridContainer.new()
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 1)
		hb.add_child(grid)
		if ids.is_empty():
			grid.add_child(_make_menu_label("(Inventory is empty)", menu_font_size))
			if footer_text.is_empty():
				footer_text = "[Esc: Back]"
		else:
			_pause_sub_cur = clampi(_pause_sub_cur, 0, ids.size() - 1)
			var total_rows := (ids.size() + 1) / 2
			var row_cur := _pause_sub_cur / 2
			var rwin := _windowed_slice_bounds(total_rows, row_cur, 7)
			for i in range(rwin.x * 2, mini(ids.size(), rwin.y * 2)):
				var iid := ids[i]
				var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
				var row := _create_selectable_row(i == _pause_sub_cur, 15.0)
				var rhb := HBoxContainer.new()
				row.add_child(rhb)
				var nm_lbl := _make_menu_label(String(it.get("name", "Item#%d" % iid)), menu_font_size)
				nm_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				nm_lbl.clip_text = true
				rhb.add_child(nm_lbl)
				var inv_cnt := GameRegistry.get_item_count(iid)
				var eq_cnt := GameRegistry.get_equipped_count(iid)
				var suffix := "[E]" if (inv_cnt <= 0 and eq_cnt > 0) else (("%d E" % inv_cnt) if (inv_cnt > 0 and eq_cnt > 0) else str(inv_cnt))
				var scol := highlight_color if (inv_cnt <= 0 and eq_cnt > 0) else Color(-1.0, -1.0, -1.0, -1.0)
				rhb.add_child(_make_menu_label(suffix, menu_font_size, scol, HORIZONTAL_ALIGNMENT_RIGHT))
				grid.add_child(row)
			_add_scrollbar_to_hbox(hb, total_rows, 7, rwin.x)
			if footer_text.is_empty():
				var sel_it: Dictionary = GameRegistry.items_by_id.get(ids[_pause_sub_cur], {})
				var eff := _format_item_effect(sel_it)
				if int(sel_it.get("item_type", 0)) == 1:
					footer_text = eff
				else:
					footer_text = "%s   [Enter:Use  X:Drop  S:Sort]" % eff if not eff.is_empty() else "[Enter:Use  X:Drop  S:Sort]"
	elif _pause_tab in ["magic", "satk"]:
		var hero: Dictionary = _selected_pause_hero()
		var satk_only := (_pause_tab == "satk")
		var mgs := _get_pause_spell_ids(hero, satk_only)
		var hb := HBoxContainer.new()
		hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hb.add_theme_constant_override("separation", 4)
		body_win.add_child(hb)
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 1)
		hb.add_child(vb)
		if mgs.is_empty():
			vb.add_child(_make_menu_label("(None learned)", menu_font_size))
		else:
			_pause_sub_cur = clampi(_pause_sub_cur, 0, mgs.size() - 1)
			var win := _windowed_slice_bounds(mgs.size(), _pause_sub_cur, 7)
			for i in range(win.x, win.y):
				var mid := mgs[i]
				var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
				var cost_lbl := hp_term if bool(mg.get("is_special_attack", false)) else mp_term
				var row := _create_selectable_row(i == _pause_sub_cur, 15.0)
				var rhb := HBoxContainer.new()
				row.add_child(rhb)
				var nm := _make_menu_label(String(mg.get("name", "Magic#%d" % mid)), menu_font_size)
				nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				rhb.add_child(nm)
				rhb.add_child(_make_menu_label("%s %d" % [cost_lbl, int(mg.get("mp_cost", 0))], menu_font_size, highlight_color, HORIZONTAL_ALIGNMENT_RIGHT))
				vb.add_child(row)
			_add_scrollbar_to_hbox(hb, mgs.size(), 7, win.x)
			if footer_text.is_empty():
				var sel_mg: Dictionary = GameRegistry.magics_by_id.get(mgs[_pause_sub_cur], {})
				footer_text = _format_magic_effect(sel_mg)
	elif _pause_tab == "status":
		var hero: Dictionary = _selected_pause_hero()
		var cstats := GameRegistry.get_hero_combat_stats(hero)
		var cid := int(hero.get("class_id", 1))
		var sk_lv := int(hero.get("skill_levels", {}).get(str(cid), 1))
		var lv := int(hero.get("level", 1))
		var next_exp := maxi(0, GameRegistry.get_exp_for_level(lv + 1) - int(hero.get("exp", 0))) if lv < 99 else 0
		var main_hb := HBoxContainer.new()
		main_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		main_hb.add_theme_constant_override("separation", 8)
		body_win.add_child(main_hb)
		var sfile := String(hero.get("sprite_file", ""))
		var stex := GameRegistry.load_texture("res://assets/sprites/" + sfile) if not sfile.is_empty() else null
		if stex != null:
			var spr_rect := TextureRect.new()
			spr_rect.custom_minimum_size = Vector2(30.0, 40.0)
			spr_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			spr_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var at := AtlasTexture.new()
			at.atlas = stex
			at.region = Rect2(24.0, 0.0, 24.0, 32.0)
			spr_rect.texture = at
			main_hb.add_child(spr_rect)
		var svb := VBoxContainer.new()
		svb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		svb.add_theme_constant_override("separation", 3)
		main_hb.add_child(svb)
		var badge := _status_badges(int(hero.get("status_flags", 0)))
		svb.add_child(_make_menu_label("%s   %s Lv.%d   %s.%d %s" % [
			String(hero.get("name", "")), String(hero.get("class_name", "")), sk_lv, lv_term, lv, badge
		], menu_font_size, highlight_color))
		var sgrid := GridContainer.new()
		sgrid.columns = 2
		sgrid.add_theme_constant_override("h_separation", 10)
		sgrid.add_theme_constant_override("v_separation", 2)
		svb.add_child(sgrid)
		var stat_entries := [
			"%s: %d/%d" % [hp_term, int(hero.get("hp", 0)), int(hero.get("maxHp", 0))],
			"%s: %d/%d" % [mp_term, int(hero.get("mp", 0)), int(hero.get("maxMp", 0))],
			"%s(R/L): %d/%d" % [GameRegistry.get_term("str", "STR"), int(cstats["atk_r"]), int(cstats["atk_l"])],
			"%s: %d" % [GameRegistry.get_term("def", "DEF"), int(cstats["guard"])],
			"%s: %d" % [GameRegistry.get_term("agi", "AGI"), int(cstats["agi"])],
			"%s: %d" % [GameRegistry.get_term("luck", "Luck"), int(cstats["luck"])],
			"%s: %d" % [GameRegistry.get_term("m_def", "M DEF"), int(cstats["mdef"])],
			"%s: %d" % [GameRegistry.get_term("exp", "EXP"), int(hero.get("exp", 0))],
			"Next Lv: %d" % next_exp,
		]
		for se in stat_entries:
			var sl := _make_menu_label(se, 9)
			sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sgrid.add_child(sl)
		if footer_text.is_empty():
			footer_text = "[L/R: Switch Hero   Esc: Back]"
	elif _pause_tab == "system":
		var opts := _get_system_menu_options()
		var hb := HBoxContainer.new()
		hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hb.add_theme_constant_override("separation", 4)
		body_win.add_child(hb)
		var svb := VBoxContainer.new()
		svb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		svb.add_theme_constant_override("separation", 1)
		hb.add_child(svb)
		_pause_sub_cur = clampi(_pause_sub_cur, 0, maxi(0, opts.size() - 1))
		var swin := _windowed_slice_bounds(opts.size(), _pause_sub_cur, 7)
		for i in range(swin.x, swin.y):
			var row := _create_selectable_row(i == _pause_sub_cur, 14.0)
			row.add_child(_make_menu_label(String(opts[i]["label"]), menu_font_size))
			svb.add_child(row)
		_add_scrollbar_to_hbox(hb, opts.size(), 7, swin.x)
		if footer_text.is_empty():
			footer_text = "[L/R: Adjust  Enter: Select  Esc: Back]"

	if _pause_target_picking:
		footer_text = "[U/D: Target   Enter: Confirm   Esc: Cancel]"
	elif not _pause_confirm_kind.is_empty():
		footer_text = "[L/R: Select   Enter: Confirm   Esc: Cancel]"
	var footer_win := _create_menu_window(Vector2(14.0, vp.y - 28.0), Vector2(vp.x - 28.0, 20.0), false, 6.0, 2.0)
	var fcol := get_default_text_color() if (_pause_target_picking or not _pause_confirm_kind.is_empty() or _pause_msg.is_empty()) else highlight_color
	var footer_fsize := 8 if footer_text.length() > 32 else 9
	var footer_lbl := _make_menu_label(footer_text, footer_fsize, fcol)
	footer_lbl.clip_text = true
	footer_win.add_child(footer_lbl)

	if not _pause_confirm_kind.is_empty():
		var confirm_title := "Confirm?"
		var confirm_sub := ""
		if _pause_confirm_kind == "return_title":
			confirm_title = "Return to Main Menu?"
			confirm_sub = "Unsaved progress will be lost."
		elif _pause_confirm_kind == "drop_item":
			var cit: Dictionary = GameRegistry.items_by_id.get(_pause_confirm_item_id, {})
			confirm_title = "Drop %s?" % String(cit.get("name", "Item"))
		var cpop_w := clampf(vp.x - 48.0, 200.0, 248.0)
		var cpop_h := 64.0 if not confirm_sub.is_empty() else 50.0
		var cpop_win := _create_menu_window(Vector2(roundf((vp.x - cpop_w) * 0.5), roundf((vp.y - cpop_h) * 0.5) - 6.0), Vector2(cpop_w, cpop_h), true, 8.0, 6.0)
		var cvb := VBoxContainer.new()
		cvb.add_theme_constant_override("separation", 4)
		cpop_win.add_child(cvb)
		cvb.add_child(_make_menu_label(confirm_title, menu_font_size, highlight_color, HORIZONTAL_ALIGNMENT_CENTER))
		if not confirm_sub.is_empty():
			cvb.add_child(_make_menu_label(confirm_sub, 8, get_default_text_color(), HORIZONTAL_ALIGNMENT_CENTER))
		var chb := HBoxContainer.new()
		chb.alignment = BoxContainer.ALIGNMENT_CENTER
		chb.add_theme_constant_override("separation", 18)
		cvb.add_child(chb)
		var yes_row := _create_selectable_row(_pause_confirm_cur == 0, 14.0)
		yes_row.custom_minimum_size = Vector2(54.0, 14.0)
		yes_row.add_child(_make_menu_label("Yes", menu_font_size, highlight_color if _pause_confirm_cur == 0 else get_default_text_color(), HORIZONTAL_ALIGNMENT_CENTER))
		chb.add_child(yes_row)
		var no_row := _create_selectable_row(_pause_confirm_cur == 1, 14.0)
		no_row.custom_minimum_size = Vector2(54.0, 14.0)
		no_row.add_child(_make_menu_label("No", menu_font_size, highlight_color if _pause_confirm_cur == 1 else get_default_text_color(), HORIZONTAL_ALIGNMENT_CENTER))
		chb.add_child(no_row)

	if _pause_target_picking and not GameRegistry.party.is_empty():
		_pause_target_cur = clampi(_pause_target_cur, 0, GameRegistry.party.size() - 1)
		var tgt_title := ""
		var food_sub := -1
		if _pause_target_kind == "item":
			var tgt_it: Dictionary = GameRegistry.items_by_id.get(_pause_target_id, {})
			tgt_title = "Use %s on:" % String(tgt_it.get("name", "Item"))
			if int(tgt_it.get("item_type", 0)) == 10:
				food_sub = int(tgt_it.get("sub_type", 0))
		else:
			var tgt_mg: Dictionary = GameRegistry.magics_by_id.get(_pause_target_id, {})
			tgt_title = "Cast %s on:" % String(tgt_mg.get("name", "Magic"))
		var shown_party := mini(GameRegistry.party.size(), 5)
		var pwin_t := _windowed_slice_bounds(GameRegistry.party.size(), _pause_target_cur, shown_party)
		var pop_w := clampf(vp.x - 16.0, 236.0, 296.0)
		var pop_h := 28.0 + float(pwin_t.y - pwin_t.x) * 18.0
		var pop_win := _create_menu_window(Vector2(roundf((vp.x - pop_w) * 0.5), roundf((vp.y - pop_h) * 0.5) - 6.0), Vector2(pop_w, pop_h), true, 6.0, 4.0)
		var pvb := VBoxContainer.new()
		pvb.add_theme_constant_override("separation", 3)
		pop_win.add_child(pvb)
		pvb.add_child(_make_menu_label(tgt_title, 9, highlight_color))
		var skeys_f := ["str", "def", "maxHp", "maxMp", "agi", "luck", "mdef", "exp"]
		var flabels_f := [
			GameRegistry.get_term("str", "STR"), GameRegistry.get_term("def", "DEF"),
			GameRegistry.get_term("sta", "STA"), GameRegistry.get_term("int", "INT"),
			GameRegistry.get_term("agi", "AGI"), GameRegistry.get_term("luck", "Luck"),
			GameRegistry.get_term("m_def", "M DEF"), GameRegistry.get_term("exp", "EXP"),
		]
		for hi in range(pwin_t.x, pwin_t.y):
			var member: Dictionary = GameRegistry.party[hi]
			var crow := _create_selectable_row(hi == _pause_target_cur, 15.0)
			var chb := HBoxContainer.new()
			chb.add_theme_constant_override("separation", 8)
			crow.add_child(chb)
			var nm_l := _make_menu_label(String(member.get("name", "Hero")), 9)
			nm_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			nm_l.clip_text = true
			chb.add_child(nm_l)
			var stat_col := Color(0.85, 0.92, 0.98, 1.0)
			if food_sub >= 0:
				var fidx := clampi(food_sub, 0, skeys_f.size() - 1)
				var fstat_lbl := _make_menu_label("%s %d" % [String(flabels_f[fidx]), int(member.get(skeys_f[fidx], 0))], 8, stat_col, HORIZONTAL_ALIGNMENT_RIGHT)
				fstat_lbl.custom_minimum_size = Vector2(54.0, 0.0)
				chb.add_child(fstat_lbl)
				var fhp_lbl := _make_menu_label("%s %d/%d" % [hp_term, int(member.get("hp", 0)), int(member.get("maxHp", 0))], 8, stat_col, HORIZONTAL_ALIGNMENT_RIGHT)
				fhp_lbl.custom_minimum_size = Vector2(72.0, 0.0)
				chb.add_child(fhp_lbl)
			else:
				var st_f := int(member.get("status_flags", 0))
				var st_lbl := "DTH" if int(member.get("hp", 0)) <= 0 else GameRegistry.format_status_flags(st_f)
				var thp_lbl := _make_menu_label("%s %d/%d" % [hp_term, int(member.get("hp", 0)), int(member.get("maxHp", 0))], 8, stat_col, HORIZONTAL_ALIGNMENT_RIGHT)
				thp_lbl.custom_minimum_size = Vector2(68.0, 0.0)
				chb.add_child(thp_lbl)
				var tmp_lbl := _make_menu_label("%s %d/%d" % [mp_term, int(member.get("mp", 0)), int(member.get("maxMp", 0))], 8, stat_col, HORIZONTAL_ALIGNMENT_RIGHT)
				tmp_lbl.custom_minimum_size = Vector2(60.0, 0.0)
				chb.add_child(tmp_lbl)
				var tst_lbl := _make_menu_label(st_lbl, 8, highlight_color if not st_lbl.is_empty() else stat_col, HORIZONTAL_ALIGNMENT_RIGHT)
				tst_lbl.custom_minimum_size = Vector2(26.0, 0.0)
				chb.add_child(tst_lbl)
			pvb.add_child(crow)


func _get_system_menu_options() -> Array[Dictionary]:
	var spd_lbl := BattleSystem.BATTLE_MSG_SPEED_LABELS[clampi(BattleSystem.battle_message_speed, 0, BattleSystem.BATTLE_MSG_SPEED_LABELS.size() - 1)]
	var opts: Array[Dictionary] = [
		{"id": "save", "label": "Save Game"},
		{"id": "load", "label": "Load Game"},
		{"id": "battle_msg_speed", "label": "Battle Msg: %s" % spd_lbl},
		{"id": "music_volume", "label": "Music Vol: %d%%" % int(round(AudioDirector.music_volume * 100.0))},
		{"id": "sfx_volume", "label": "SFX Vol: %d%%" % int(round(AudioDirector.sfx_volume * 100.0))},
		{"id": "audio", "label": "Audio: %s" % ("ON" if AudioDirector.audio_enabled else "OFF")},
		{"id": "touch_controls", "label": "Touch Pad: %s" % TouchControls.get_display_mode_label()},
	]
	if GameRegistry.is_playtest_debug_available():
		opts.append({"id": "playtest_debug", "label": "Playtest Debug..."})
	opts.append({"id": "title", "label": "Return to Title"})
	return opts


func _get_title_settings_options() -> Array[Dictionary]:
	var spd_lbl := BattleSystem.BATTLE_MSG_SPEED_LABELS[clampi(BattleSystem.battle_message_speed, 0, BattleSystem.BATTLE_MSG_SPEED_LABELS.size() - 1)]
	return [
		{"id": "music_volume", "label": "Music Vol: %d%%" % int(round(AudioDirector.music_volume * 100.0))},
		{"id": "sfx_volume", "label": "SFX Vol: %d%%" % int(round(AudioDirector.sfx_volume * 100.0))},
		{"id": "audio", "label": "Audio: %s" % ("ON" if AudioDirector.audio_enabled else "OFF")},
		{"id": "battle_msg_speed", "label": "Battle Msg: %s" % spd_lbl},
		{"id": "touch_controls", "label": "Touch Pad: %s" % TouchControls.get_display_mode_label()},
		{"id": "back", "label": "Back"},
	]


func open_title_settings_menu() -> void:
	if has_active_menu():
		return
	push_menu("title_settings")
	_mode = "title_settings"
	_title_settings_cur = 0
	AudioDirector.play_sfx(choice_confirm_sfx, 10)
	_render_title_settings()
	await modal_closed
	_hide_menu_overlay()
	pop_menu()
	_mode = ""


func _render_title_settings() -> void:
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(312.0, 204.0)
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(312.0, 204.0)
	_panel_box.visible = false
	if _menu_bg_rect != null:
		_menu_bg_rect.visible = true
	if _menu_windows_root != null:
		_menu_windows_root.visible = true
	_clear_menu_windows()

	var title_win := _create_menu_window(Vector2(14.0, 10.0), Vector2(96.0, 22.0), false, 6.0, 2.0)
	title_win.add_child(_make_menu_label("Settings", menu_font_size, highlight_color))

	var opts := _get_title_settings_options()
	_title_settings_cur = clampi(_title_settings_cur, 0, maxi(0, opts.size() - 1))
	var body_win := _create_menu_window(Vector2(14.0, 36.0), Vector2(vp.x - 28.0, vp.y - 68.0), false, 6.0, 4.0)
	var svb := VBoxContainer.new()
	svb.add_theme_constant_override("separation", 2)
	body_win.add_child(svb)
	for i in range(opts.size()):
		var row := _create_selectable_row(i == _title_settings_cur, 16.0)
		row.add_child(_make_menu_label(String(opts[i]["label"]), menu_font_size))
		svb.add_child(row)

	var footer_win := _create_menu_window(Vector2(14.0, vp.y - 28.0), Vector2(vp.x - 28.0, 20.0), false, 6.0, 2.0)
	footer_win.add_child(_make_menu_label("[U/D: Select  L/R: Adjust  Esc: Back]", 9, get_default_text_color()))


func _find_equipped_hero_idx_for_item(item_id: int) -> int:
	if item_id <= 0:
		return -1
	var preferred := clampi(_pause_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1))
	var order: Array[int] = []
	if not GameRegistry.party.is_empty():
		order.append(preferred)
	for hi in range(GameRegistry.party.size()):
		if hi != preferred:
			order.append(hi)
	for hi in order:
		var eq_var: Variant = GameRegistry.party[hi].get("equip", {})
		if typeof(eq_var) == TYPE_DICTIONARY:
			for slot in GameRegistry.EQUIP_SLOT_NAMES:
				if int((eq_var as Dictionary).get(slot, 0)) == item_id:
					return hi
	return -1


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


func _format_equip_slot_label(slot: String) -> String:
	match slot:
		"head": return "Head"
		"body": return "Body"
		"rhand": return "R Hand"
		"lhand": return "L Hand"
		"acc1": return "Access1"
		"acc2": return "Access2"
	return slot.to_upper()


func _get_enabled_equip_slots() -> Array[String]:
	var slots: Array[String] = []
	for sk in GameRegistry.EQUIP_SLOT_NAMES:
		var flag_idx := int(GameRegistry.EQUIP_SLOT_SYS_FLAGS.get(sk, 4))
		if GameRegistry.is_game_system_enabled(flag_idx):
			slots.append(sk)
	return slots


func _get_selected_equip_slot() -> String:
	var slots := _get_enabled_equip_slots()
	if slots.is_empty():
		return ""
	return slots[clampi(_equip_slot_cur, 0, slots.size() - 1)]


func _get_equip_entries_for_slot(hero: Dictionary, slot: String) -> Array[Dictionary]:
	if slot.is_empty():
		return []
	var can_eq_bag: Array[Dictionary] = []
	var cant_eq_bag: Array[Dictionary] = []
	var eq_only: Array[Dictionary] = []
	for giid in _get_equippable_inventory_ids():
		var git: Dictionary = GameRegistry.items_by_id.get(giid, {})
		if git.is_empty():
			continue
		if not (slot in GameRegistry.get_valid_equip_slots(git)):
			continue
		var entry := {
			"kind": "item",
			"item_id": giid,
			"item_type": int(git.get("item_type", 0)),
		}
		var avail := GameRegistry.get_item_count(giid)
		if avail > 0:
			if GameRegistry.can_hero_equip(hero, git):
				can_eq_bag.append(entry)
			else:
				cant_eq_bag.append(entry)
		elif GameRegistry.get_equipped_count(giid) > 0:
			eq_only.append(entry)
	var sort_fn := func(a: Dictionary, b: Dictionary) -> bool:
		var ta := int(a["item_type"])
		var tb := int(b["item_type"])
		if ta != tb:
			return ta < tb
		return int(a["item_id"]) < int(b["item_id"])
	can_eq_bag.sort_custom(sort_fn)
	cant_eq_bag.sort_custom(sort_fn)
	eq_only.sort_custom(sort_fn)
	var entries: Array[Dictionary] = []
	for e in can_eq_bag:
		entries.append(e)
	for e in cant_eq_bag:
		entries.append(e)
	for e in eq_only:
		entries.append(e)
	return entries


func _render_equip_stats_window(
	pos: Vector2,
	sz: Vector2,
	hero: Dictionary,
	preview_stats: Dictionary,
	show_preview: bool
) -> void:
	var cur_stats := GameRegistry.get_hero_combat_stats(hero)
	var cur_res: Array = cur_stats.get("magic_resist", [0, 0, 0, 0])
	var prev_res: Array = preview_stats.get("magic_resist", cur_res) if show_preview else cur_res
	var atk_term := GameRegistry.get_term("attack", "Attack")
	var stat_rows := [
		{"header": false, "label": atk_term + "R", "cur": int(cur_stats.get("atk_r", 0)), "new": int(preview_stats.get("atk_r", 0))},
		{"header": false, "label": atk_term + "L", "cur": int(cur_stats.get("atk_l", 0)), "new": int(preview_stats.get("atk_l", 0))},
		{"header": false, "label": GameRegistry.get_term("guard", "Guard"), "cur": int(cur_stats.get("guard", 0)), "new": int(preview_stats.get("guard", 0))},
		{"header": false, "label": GameRegistry.get_term("agi", "AGI"), "cur": int(cur_stats.get("agi", 0)), "new": int(preview_stats.get("agi", 0))},
		{"header": false, "label": GameRegistry.get_term("luck", "Luck"), "cur": int(cur_stats.get("luck", 0)), "new": int(preview_stats.get("luck", 0))},
		{"header": false, "label": GameRegistry.get_term("m_def", "M DEF"), "cur": int(cur_stats.get("mdef", 0)), "new": int(preview_stats.get("mdef", 0))},
		{"header": true, "label": "%s GRD" % GameRegistry.get_term("magic", "Magic")},
		{"header": false, "label": GameRegistry.get_term("elem_1", "MagicA"), "cur": int(cur_res[0]) if cur_res.size() > 0 else 0, "new": int(prev_res[0]) if prev_res.size() > 0 else 0},
		{"header": false, "label": GameRegistry.get_term("elem_2", "MagicB"), "cur": int(cur_res[1]) if cur_res.size() > 1 else 0, "new": int(prev_res[1]) if prev_res.size() > 1 else 0},
		{"header": false, "label": GameRegistry.get_term("elem_3", "MagicC"), "cur": int(cur_res[2]) if cur_res.size() > 2 else 0, "new": int(prev_res[2]) if prev_res.size() > 2 else 0},
		{"header": false, "label": GameRegistry.get_term("none", "None"), "cur": int(cur_res[3]) if cur_res.size() > 3 else 0, "new": int(prev_res[3]) if prev_res.size() > 3 else 0},
	]
	var stat_win := _create_menu_window(pos, sz, false, 4.0, 2.0)
	var svb := VBoxContainer.new()
	svb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	svb.add_theme_constant_override("separation", 0)
	stat_win.add_child(svb)
	var gain_col := Color(0.42, 0.96, 0.52, 1.0)
	var loss_col := Color(1.0, 0.42, 0.42, 1.0)
	var eq_col := Color(0.65, 0.68, 0.72, 0.85)
	for sr in stat_rows:
		if bool(sr["header"]):
			var hdr := _make_menu_label(String(sr["label"]), 8, Color(0.82, 0.90, 0.96, 1.0))
			hdr.custom_minimum_size = Vector2(0.0, 10.0)
			hdr.clip_text = true
			svb.add_child(hdr)
			continue
		var rhb := HBoxContainer.new()
		rhb.custom_minimum_size = Vector2(0.0, 10.0)
		rhb.add_theme_constant_override("separation", 2)
		svb.add_child(rhb)
		var lbl := _make_menu_label(String(sr["label"]), 8)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.clip_text = true
		rhb.add_child(lbl)
		var cur_val := int(sr["cur"])
		if show_preview:
			var new_val := int(sr["new"])
			var delta := new_val - cur_val
			var delta_txt := ("+%d" % delta) if delta > 0 else (str(delta) if delta < 0 else "=")
			var delta_col := gain_col if delta > 0 else (loss_col if delta < 0 else eq_col)
			var val_col := gain_col if delta > 0 else (loss_col if delta < 0 else get_default_text_color())
			var dlbl := _make_menu_label(delta_txt, 8, delta_col, HORIZONTAL_ALIGNMENT_RIGHT)
			dlbl.custom_minimum_size = Vector2(26.0, 0.0)
			rhb.add_child(dlbl)
			var vlbl := _make_menu_label(str(new_val), 8, val_col, HORIZONTAL_ALIGNMENT_RIGHT)
			vlbl.custom_minimum_size = Vector2(22.0, 0.0)
			rhb.add_child(vlbl)
		else:
			var vlbl := _make_menu_label(str(cur_val), 8, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT)
			vlbl.custom_minimum_size = Vector2(26.0, 0.0)
			rhb.add_child(vlbl)


func _render_pause_equip_menu(vp: Vector2) -> void:
	var mx := 8.0
	var my := 6.0
	var gap := 4.0
	var left_w := clampf(roundf(vp.x * 0.40), 116.0, 134.0)
	var right_x := mx + left_w + gap
	var right_w := vp.x - right_x - mx
	var footer_h := 20.0
	var footer_y := vp.y - my - footer_h

	if not GameRegistry.party.is_empty():
		_pause_hero_idx = clampi(_pause_hero_idx, 0, GameRegistry.party.size() - 1)
	if GameRegistry.party.size() <= 1 and _equip_stage == "hero":
		_equip_stage = "slot"

	var hero: Dictionary = _selected_pause_hero()
	var eq: Dictionary = hero.get("equip", {})
	var slots := _get_enabled_equip_slots()
	if not slots.is_empty():
		_equip_slot_cur = clampi(_equip_slot_cur, 0, slots.size() - 1)
	else:
		_equip_slot_cur = 0

	var stat_y := my
	var stat_h := 0.0
	if _equip_stage == "hero":
		var vis_h := clampi(GameRegistry.party.size(), 1, 3)
		var hero_h := float(vis_h) * 13.0 + 9.0
		var hero_win := _create_menu_window(Vector2(mx, my), Vector2(left_w, hero_h), false, 4.0, 3.0)
		var hhb := HBoxContainer.new()
		hhb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hhb.add_theme_constant_override("separation", 2)
		hero_win.add_child(hhb)
		var hvb := VBoxContainer.new()
		hvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hvb.add_theme_constant_override("separation", 1)
		hhb.add_child(hvb)
		var hwin := _windowed_slice_bounds(GameRegistry.party.size(), _pause_hero_idx, vis_h)
		for hi in range(hwin.x, hwin.y):
			var m: Dictionary = GameRegistry.party[hi]
			var row := _create_selectable_row(hi == _pause_hero_idx, 12.0)
			var hlbl := _make_menu_label(String(m.get("name", "Hero")), 9)
			hlbl.clip_text = true
			row.add_child(hlbl)
			hvb.add_child(row)
		_add_scrollbar_to_hbox(hhb, GameRegistry.party.size(), vis_h, hwin.x)
		stat_y = my + hero_h + gap
		stat_h = (vp.y - my) - stat_y
	else:
		var hero_win := _create_menu_window(Vector2(mx, my), Vector2(left_w, 20.0), false, 6.0, 2.0)
		var hlbl := _make_menu_label(String(hero.get("name", "Hero")), 9)
		hlbl.clip_text = true
		hero_win.add_child(hlbl)
		stat_y = my + 20.0 + gap
		stat_h = footer_y - gap - stat_y

	var show_preview := false
	var preview_stats: Dictionary = {}
	var footer_text := _pause_msg

	if _equip_stage == "hero" or _equip_stage == "slot":
		_render_equip_stats_window(Vector2(mx, stat_y), Vector2(left_w, stat_h), hero, preview_stats, false)
		var slot_h := clampf(float(maxi(1, slots.size())) * 16.0 + 10.0, 42.0, 114.0)
		var slot_win := _create_menu_window(Vector2(right_x, my), Vector2(right_w, slot_h), false, 5.0, 4.0)
		var svb := VBoxContainer.new()
		svb.add_theme_constant_override("separation", 1)
		slot_win.add_child(svb)
		if slots.is_empty():
			svb.add_child(_make_menu_label("(All slots disabled)", 9))
		else:
			for si in range(slots.size()):
				var sk := slots[si]
				var eiid := int(eq.get(sk, 0))
				var ename := String(GameRegistry.items_by_id.get(eiid, {}).get("name", "")) if eiid > 0 else ""
				var row := _create_selectable_row(_equip_stage == "slot" and si == _equip_slot_cur, 15.0)
				var rhb := HBoxContainer.new()
				rhb.add_theme_constant_override("separation", 4)
				row.add_child(rhb)
				var slbl := _make_menu_label(_format_equip_slot_label(sk), 9, Color(0.80, 0.90, 0.96, 1.0))
				slbl.custom_minimum_size = Vector2(46.0, 0.0)
				rhb.add_child(slbl)
				var vlbl := _make_menu_label(ename, 9)
				vlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				vlbl.clip_text = true
				rhb.add_child(vlbl)
				svb.add_child(row)
		if _equip_stage == "slot":
			if footer_text.is_empty() and not slots.is_empty():
				var sel_slot := slots[_equip_slot_cur]
				var cur_eq_id := int(eq.get(sel_slot, 0))
				if cur_eq_id > 0:
					footer_text = _format_item_effect(GameRegistry.items_by_id.get(cur_eq_id, {}))
			if footer_text.is_empty():
				footer_text = "[Enter:Equip  X:Unequip  Esc:Back]"
			var footer_win := _create_menu_window(Vector2(mx, footer_y), Vector2(vp.x - mx * 2.0, footer_h), false, 6.0, 2.0)
			var fcol := get_default_text_color() if _pause_msg.is_empty() else highlight_color
			var flbl := _make_menu_label(footer_text, 8 if footer_text.length() > 32 else 9, fcol)
			flbl.clip_text = true
			footer_win.add_child(flbl)
		return

	# _equip_stage == "item"
	var sel_slot := _get_selected_equip_slot()
	var cur_eq_id := int(eq.get(sel_slot, 0)) if not sel_slot.is_empty() else 0
	var cur_eq_name := String(GameRegistry.items_by_id.get(cur_eq_id, {}).get("name", "")) if cur_eq_id > 0 else ""
	var slot_cursed := (not sel_slot.is_empty()) and GameRegistry.is_slot_cursed(hero, sel_slot)
	var entries := _get_equip_entries_for_slot(hero, sel_slot)
	if not entries.is_empty():
		_pause_sub_cur = clampi(_pause_sub_cur, 0, entries.size() - 1)
		var sel_entry: Dictionary = entries[_pause_sub_cur]
		if not slot_cursed:
			var sel_iid := int(sel_entry["item_id"])
			var sel_it: Dictionary = GameRegistry.items_by_id.get(sel_iid, {})
			if GameRegistry.can_hero_equip(hero, sel_it) and GameRegistry.get_item_count(sel_iid) > 0:
				show_preview = true
				preview_stats = GameRegistry.preview_hero_equip_stats(hero, sel_slot, sel_iid)
	else:
		_pause_sub_cur = 0

	_render_equip_stats_window(Vector2(mx, stat_y), Vector2(left_w, stat_h), hero, preview_stats, show_preview)

	var hdr_win := _create_menu_window(Vector2(right_x, my), Vector2(right_w, 20.0), false, 6.0, 2.0)
	var shb := HBoxContainer.new()
	shb.add_theme_constant_override("separation", 4)
	hdr_win.add_child(shb)
	var sh_slot := _make_menu_label(_format_equip_slot_label(sel_slot), 9, highlight_color)
	sh_slot.custom_minimum_size = Vector2(46.0, 0.0)
	shb.add_child(sh_slot)
	var sh_val := _make_menu_label(
		cur_eq_name if cur_eq_id > 0 else "(Empty)",
		9,
		get_default_text_color() if cur_eq_id > 0 else Color(0.68, 0.74, 0.80, 0.90)
	)
	sh_val.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sh_val.clip_text = true
	shb.add_child(sh_val)

	var list_y := my + 20.0 + gap
	var list_h := footer_y - gap - list_y
	var item_win := _create_menu_window(Vector2(right_x, list_y), Vector2(right_w, list_h), false, 5.0, 4.0)
	var ihb := HBoxContainer.new()
	ihb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ihb.add_theme_constant_override("separation", 3)
	item_win.add_child(ihb)
	var ivb := VBoxContainer.new()
	ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ivb.add_theme_constant_override("separation", 1)
	ihb.add_child(ivb)

	if entries.is_empty():
		ivb.add_child(_make_menu_label("(No matching gear)", 9))
		if footer_text.is_empty():
			footer_text = "[Esc: Back]"
	else:
		var ewin := _windowed_slice_bounds(entries.size(), _pause_sub_cur, EQUIP_ITEM_VISIBLE_ROWS)
		for i in range(ewin.x, ewin.y):
			var entry: Dictionary = entries[i]
			var row := _create_selectable_row(i == _pause_sub_cur, 15.0)
			var rhb := HBoxContainer.new()
			rhb.add_theme_constant_override("separation", 4)
			row.add_child(rhb)
			var giid := int(entry["item_id"])
			var git: Dictionary = GameRegistry.items_by_id.get(giid, {})
			var avail := GameRegistry.get_item_count(giid)
			var can_eq := GameRegistry.can_hero_equip(hero, git) and avail > 0
			var tcol := get_default_text_color() if can_eq else Color(0.55, 0.56, 0.60, 0.85)
			var nm := _make_menu_label(String(git.get("name", "Gear#%d" % giid)), 9, tcol)
			nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			nm.clip_text = true
			rhb.add_child(nm)
			var cnt_txt := str(avail) if avail > 0 else "[E]"
			rhb.add_child(_make_menu_label(cnt_txt, 9, tcol, HORIZONTAL_ALIGNMENT_RIGHT))
			ivb.add_child(row)
		_add_scrollbar_to_hbox(ihb, entries.size(), EQUIP_ITEM_VISIBLE_ROWS, ewin.x)

		if footer_text.is_empty():
			var sel_entry: Dictionary = entries[_pause_sub_cur]
			var sel_giid := int(sel_entry["item_id"])
			var sel_git: Dictionary = GameRegistry.items_by_id.get(sel_giid, {})
			var eff := _format_item_effect(sel_git)
			var sel_avail := GameRegistry.get_item_count(sel_giid)
			if sel_avail <= 0:
				footer_text = ("Equipped - " + eff) if not eff.is_empty() else "Equipped (No spare copy)"
			elif not GameRegistry.can_hero_equip(hero, sel_git):
				footer_text = ("Cannot equip - " + eff) if not eff.is_empty() else "Cannot equip that item!"
			else:
				footer_text = eff if not eff.is_empty() else "[Enter:Equip  X:Unequip  Esc:Back]"

	var footer_win := _create_menu_window(Vector2(mx, footer_y), Vector2(vp.x - mx * 2.0, footer_h), false, 6.0, 2.0)
	var fcol := get_default_text_color() if _pause_msg.is_empty() else highlight_color
	var flbl := _make_menu_label(footer_text, 8 if footer_text.length() > 32 else 9, fcol)
	flbl.clip_text = true
	footer_win.add_child(flbl)


func _get_equippable_inventory_ids() -> Array[int]:
	var seen: Dictionary = {}
	for iid in GameRegistry.get_positive_inventory_ids():
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		if GameRegistry.is_equippable_slot(GameRegistry.get_item_slot_kind(it)):
			seen[iid] = true
	for iid in GameRegistry.get_equipped_item_ids():
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		if GameRegistry.is_equippable_slot(GameRegistry.get_item_slot_kind(it)):
			seen[iid] = true
	var res: Array[int] = []
	for k in seen.keys():
		res.append(int(k))
	res.sort()
	return res


func open_inn(cost: int) -> bool:
	_close_pending_dialogue_containers()
	push_menu("inn")
	_mode = "inn"
	AudioDirector.pause_bgm_for_menu()
	_inn_cost = 0 if not GameRegistry.is_game_system_enabled(9) else maxi(0, cost)
	_inn_cursor = 0
	_inn_rested = false
	_render_inn()
	await modal_closed
	pop_menu()
	_mode = ""
	AudioDirector.resume_bgm_from_menu()
	return _inn_rested


func _render_inn() -> void:
	var vp := get_viewport().get_visible_rect().size
	_panel_box.position = Vector2(24.0, 44.0)
	_panel_box.size = Vector2(vp.x - 48.0, 116.0)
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
	_close_pending_dialogue_containers()
	if typeof(shop_mode_or_flag) == TYPE_STRING:
		_shop_mode = String(shop_mode_or_flag)
	else:
		_shop_mode = "trade" if legacy_sell else "item"
	# RPG3.EXE 0x8003E480 (Skill Shop checks Flag #8) and 0x8003C288 (Item Shop checks Flag #9).
	if _shop_mode == "skill" and not GameRegistry.is_game_system_enabled(GameRegistry.SYS_FLAG_SKILL):
		return
	if _shop_mode == "item" and not GameRegistry.is_game_system_enabled(GameRegistry.SYS_FLAG_GOLD):
		return
	push_menu("shop")
	_mode = "shop"
	AudioDirector.pause_bgm_for_menu()
	_shop_items.clear()
	for raw_id in entries:
		_shop_items.append(int(raw_id))
	_shop_stage = "root" if _shop_mode == "item" else "buy"
	_shop_root_cur = 0
	_shop_sell_tab = false
	_shop_hero_idx = 0
	_shop_trade_offer_idx = 0
	_shop_cursor = 0
	_shop_msg = ""
	_shop_confirm_item_id = 0
	_shop_confirm_qty = 1
	_shop_confirm_max_qty = 1
	_render_shop()
	await modal_closed
	_hide_menu_overlay()
	pop_menu()
	_mode = ""
	AudioDirector.resume_bgm_from_menu()


func _get_sellable_inventory_ids() -> Array[int]:
	var res: Array[int] = []
	for iid in GameRegistry.get_positive_inventory_ids():
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		if not it.is_empty() and bool(it.get("can_sell", true)):
			res.append(iid)
	return res


func _render_shop() -> void:
	var vp := get_viewport().get_visible_rect().size
	_panel_box.visible = false
	if _menu_bg_rect != null:
		_menu_bg_rect.visible = true
	if _menu_windows_root != null:
		_menu_windows_root.visible = true
	_clear_menu_windows()

	var cur_x := vp.x - 122.0
	var cur_w := 104.0

	if _shop_mode == "item":
		if _shop_stage == "root":
			var root_win := _create_menu_window(Vector2(18.0, 14.0), Vector2(80.0, 22.0), false, 4.0, 2.0)
			var rhb := HBoxContainer.new()
			rhb.add_theme_constant_override("separation", 4)
			root_win.add_child(rhb)
			var buy_cell := _create_selectable_row(_shop_root_cur == 0, 14.0)
			buy_cell.add_child(_make_menu_label("Buy", menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_CENTER))
			rhb.add_child(buy_cell)
			var sell_cell := _create_selectable_row(_shop_root_cur == 1, 14.0)
			sell_cell.add_child(_make_menu_label("Sell", menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_CENTER))
			rhb.add_child(sell_cell)
			_create_currency_window(Vector2(cur_x, 14.0), Vector2(cur_w, 22.0))
			if not _shop_msg.is_empty():
				var msg_win := _create_menu_window(Vector2(14.0, vp.y - 28.0), Vector2(vp.x - 28.0, 20.0), false, 6.0, 2.0)
				msg_win.add_child(_make_menu_label(_shop_msg, 9, highlight_color))
			return

		if _shop_stage == "buy":
			var badge_win := _create_menu_window(Vector2(18.0, 14.0), Vector2(40.0, 22.0), false, 6.0, 2.0)
			badge_win.add_child(_make_menu_label("Buy", menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_CENTER))
			_create_currency_window(Vector2(cur_x, 14.0), Vector2(cur_w, 22.0))

			var tbl_w := minf(234.0, vp.x - 32.0)
			var tbl_x := roundf((vp.x - tbl_w) * 0.5)
			var tbl_win := _create_menu_window(Vector2(tbl_x, 40.0), Vector2(tbl_w, vp.y - 72.0), false, 6.0, 4.0)
			var thb := HBoxContainer.new()
			thb.size_flags_vertical = Control.SIZE_EXPAND_FILL
			thb.add_theme_constant_override("separation", 4)
			tbl_win.add_child(thb)
			var tvb := VBoxContainer.new()
			tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tvb.add_theme_constant_override("separation", 1)
			thb.add_child(tvb)

			var hdr_row := HBoxContainer.new()
			hdr_row.add_theme_constant_override("separation", 4)
			tvb.add_child(hdr_row)
			var h_name := _make_menu_label("Name", menu_font_size)
			h_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hdr_row.add_child(h_name)
			var h_price := _make_menu_label("Price", menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT)
			h_price.custom_minimum_size = Vector2(44.0, 0.0)
			hdr_row.add_child(h_price)
			var h_owned := _make_menu_label("Owned", menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT)
			h_owned.custom_minimum_size = Vector2(36.0, 0.0)
			hdr_row.add_child(h_owned)

			var footer_txt := _shop_msg
			if _shop_items.is_empty():
				tvb.add_child(_make_menu_label("(Nothing for sale)", menu_font_size))
			else:
				_shop_cursor = clampi(_shop_cursor, 0, _shop_items.size() - 1)
				var win := _windowed_slice_bounds(_shop_items.size(), _shop_cursor, 7)
				for i in range(win.x, win.y):
					var iid := _shop_items[i]
					var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
					var price := int(it.get("price", 0))
					var owned := GameRegistry.get_item_count(iid) + GameRegistry.get_equipped_count(iid)
					var afford := GameRegistry.currency >= price
					var tcol := get_default_text_color() if afford else Color(0.55, 0.56, 0.60, 0.85)
					var row := _create_selectable_row(i == _shop_cursor, 14.0)
					var rhb := HBoxContainer.new()
					rhb.add_theme_constant_override("separation", 4)
					row.add_child(rhb)
					var c_name := _make_menu_label(String(it.get("name", "Item#%d" % iid)), menu_font_size, tcol)
					c_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					c_name.clip_text = true
					rhb.add_child(c_name)
					var c_price := _make_menu_label(str(price), menu_font_size, tcol, HORIZONTAL_ALIGNMENT_RIGHT)
					c_price.custom_minimum_size = Vector2(44.0, 0.0)
					rhb.add_child(c_price)
					var c_owned := _make_menu_label(str(owned), menu_font_size, tcol, HORIZONTAL_ALIGNMENT_RIGHT)
					c_owned.custom_minimum_size = Vector2(36.0, 0.0)
					rhb.add_child(c_owned)
					tvb.add_child(row)
				_add_scrollbar_to_hbox(thb, _shop_items.size(), 7, win.x)
				if footer_txt.is_empty():
					var sel_it: Dictionary = GameRegistry.items_by_id.get(_shop_items[_shop_cursor], {})
					footer_txt = _format_item_effect(sel_it)

			var desc_win := _create_menu_window(Vector2(14.0, vp.y - 28.0), Vector2(vp.x - 28.0, 20.0), false, 6.0, 2.0)
			var fcol := highlight_color if not _shop_msg.is_empty() else get_default_text_color()
			var desc_lbl := _make_menu_label(footer_txt, 8 if footer_txt.length() > 32 else menu_font_size, fcol)
			desc_lbl.clip_text = true
			desc_win.add_child(desc_lbl)
			return

		if _shop_stage == "buy_confirm" or _shop_stage == "sell_confirm":
			var is_buy := (_shop_stage == "buy_confirm")
			var it: Dictionary = GameRegistry.items_by_id.get(_shop_confirm_item_id, {})
			var unit_price := int(it.get("price", 0)) if is_buy else (int(it.get("price", 0)) / 2)
			var qty := clampi(_shop_confirm_qty, 1, maxi(1, _shop_confirm_max_qty))
			var total_cost := unit_price * qty
			var after_balance := (GameRegistry.currency - total_cost) if is_buy else (GameRegistry.currency + total_cost)
			var owned := (GameRegistry.get_item_count(_shop_confirm_item_id) + GameRegistry.get_equipped_count(_shop_confirm_item_id)) if is_buy else GameRegistry.get_item_count(_shop_confirm_item_id)

			var cbadge_win := _create_menu_window(Vector2(16.0, 14.0), Vector2(40.0, 22.0), false, 6.0, 2.0)
			cbadge_win.add_child(_make_menu_label("Buy" if is_buy else "Sell", menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_CENTER))

			var item_win := _create_menu_window(Vector2(60.0, 14.0), Vector2(maxf(90.0, vp.x - 186.0), 22.0), false, 6.0, 2.0)
			var ihb := HBoxContainer.new()
			ihb.add_theme_constant_override("separation", 4)
			item_win.add_child(ihb)
			var iname := _make_menu_label(String(it.get("name", "Item#%d" % _shop_confirm_item_id)), menu_font_size)
			iname.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			iname.clip_text = true
			ihb.add_child(iname)
			ihb.add_child(_make_menu_label(str(owned), menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT))

			_create_currency_window(Vector2(cur_x, 14.0), Vector2(cur_w, 22.0))

			var cdesc_win := _create_menu_window(Vector2(16.0, 40.0), Vector2(vp.x - 32.0, 20.0), false, 6.0, 2.0)
			var eff_txt := _format_item_effect(it)
			if eff_txt.is_empty():
				eff_txt = String(it.get("name", ""))
			var cdesc_lbl := _make_menu_label(eff_txt, 8 if eff_txt.length() > 32 else menu_font_size)
			cdesc_lbl.clip_text = true
			cdesc_win.add_child(cdesc_lbl)

			var conf_w := minf(206.0, vp.x - 36.0)
			var conf_x := roundf((vp.x - conf_w) * 0.5)
			var conf_win := _create_menu_window(Vector2(conf_x, 74.0), Vector2(conf_w, 74.0), false, 6.0, 4.0)
			var cvb := VBoxContainer.new()
			cvb.add_theme_constant_override("separation", 2)
			conf_win.add_child(cvb)
			var cur_term := GameRegistry.get_term("currency", "Gold")
			var conf_rows := [
				["Price", str(unit_price)],
				["Quantity", str(qty)],
				["Total", str(total_cost)],
				["Balance of %s" % cur_term, str(after_balance)],
			]
			for ri in range(conf_rows.size()):
				var crow := _create_selectable_row(ri == 1, 14.0)
				var chb := HBoxContainer.new()
				crow.add_child(chb)
				var klbl := _make_menu_label(String(conf_rows[ri][0]), menu_font_size, highlight_color if ri == 1 else Color(-1.0, -1.0, -1.0, -1.0))
				klbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				chb.add_child(klbl)
				chb.add_child(_make_menu_label(String(conf_rows[ri][1]), menu_font_size, highlight_color if ri == 1 else Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT))
				cvb.add_child(crow)

			var hint_win := _create_menu_window(Vector2(14.0, vp.y - 28.0), Vector2(vp.x - 28.0, 20.0), false, 6.0, 2.0)
			hint_win.add_child(_make_menu_label("[U/D: Qty  L/R: +/-10  Enter: %s  Esc: Back]" % ("Buy" if is_buy else "Sell"), 9, get_default_text_color()))
			return

		# _shop_stage == "sell"
		var sbadge_win := _create_menu_window(Vector2(18.0, 14.0), Vector2(40.0, 22.0), false, 6.0, 2.0)
		sbadge_win.add_child(_make_menu_label("Sell", menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_CENTER))
		_create_currency_window(Vector2(cur_x, 14.0), Vector2(cur_w, 22.0))

		var sell_win := _create_menu_window(Vector2(18.0, 40.0), Vector2(vp.x - 36.0, vp.y - 72.0), false, 6.0, 4.0)
		var shb := HBoxContainer.new()
		shb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		shb.add_theme_constant_override("separation", 4)
		sell_win.add_child(shb)
		var sgrid := GridContainer.new()
		sgrid.columns = 2
		sgrid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sgrid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sgrid.add_theme_constant_override("h_separation", 8)
		sgrid.add_theme_constant_override("v_separation", 1)
		shb.add_child(sgrid)

		var sids := _get_sellable_inventory_ids()
		var s_footer := _shop_msg
		if sids.is_empty():
			sgrid.add_child(_make_menu_label("(No sellable items)", menu_font_size))
			if s_footer.is_empty():
				s_footer = "[Esc: Back]"
		else:
			_shop_cursor = clampi(_shop_cursor, 0, sids.size() - 1)
			var total_rows := (sids.size() + 1) / 2
			var row_cur := _shop_cursor / 2
			var rwin := _windowed_slice_bounds(total_rows, row_cur, 7)
			for i in range(rwin.x * 2, mini(sids.size(), rwin.y * 2)):
				var iid := sids[i]
				var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
				var row := _create_selectable_row(i == _shop_cursor, 15.0)
				var rhb := HBoxContainer.new()
				row.add_child(rhb)
				var nm_lbl := _make_menu_label(String(it.get("name", "")), menu_font_size)
				nm_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				nm_lbl.clip_text = true
				rhb.add_child(nm_lbl)
				rhb.add_child(_make_menu_label(str(GameRegistry.get_item_count(iid)), menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT))
				sgrid.add_child(row)
			_add_scrollbar_to_hbox(shb, total_rows, 7, rwin.x)
			if s_footer.is_empty():
				var sit: Dictionary = GameRegistry.items_by_id.get(sids[_shop_cursor], {})
				var eff := _format_item_effect(sit)
				var sell_val := int(sit.get("price", 0)) / 2
				s_footer = "%s   Sell: %d" % [eff, sell_val] if not eff.is_empty() else ("Sell: %d" % sell_val)

		var sdesc_win := _create_menu_window(Vector2(14.0, vp.y - 28.0), Vector2(vp.x - 28.0, 20.0), false, 6.0, 2.0)
		var sfcol := highlight_color if not _shop_msg.is_empty() else get_default_text_color()
		var sdesc_lbl := _make_menu_label(s_footer, 8 if s_footer.length() > 32 else menu_font_size, sfcol)
		sdesc_lbl.clip_text = true
		sdesc_win.add_child(sdesc_lbl)
		return

	# _shop_mode == "skill" | "trade"
	var mode_title := "Guild" if _shop_mode == "skill" else "Trade"
	var m_win := _create_menu_window(Vector2(18.0, 14.0), Vector2(68.0, 22.0), false, 6.0, 2.0)
	m_win.add_child(_make_menu_label(mode_title, menu_font_size, highlight_color))
	if _shop_mode == "skill":
		var hero := GameRegistry.party[clampi(_shop_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1))] if not GameRegistry.party.is_empty() else {}
		var h_win := _create_menu_window(Vector2(vp.x - 154.0, 14.0), Vector2(136.0, 22.0), false, 6.0, 2.0)
		h_win.add_child(_make_menu_label("< %s >" % String(hero.get("name", "")), menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_CENTER))
	else:
		_create_currency_window(Vector2(cur_x, 14.0), Vector2(cur_w, 22.0))

	var body_win := _create_menu_window(Vector2(18.0, 40.0), Vector2(vp.x - 36.0, vp.y - 72.0), false, 6.0, 4.0)
	var bhb := HBoxContainer.new()
	bhb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bhb.add_theme_constant_override("separation", 4)
	body_win.add_child(bhb)
	var bvb := VBoxContainer.new()
	bvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bvb.add_theme_constant_override("separation", 1)
	bhb.add_child(bvb)

	var m_footer := _shop_msg
	if _shop_mode == "trade":
		var offers := _get_sellable_inventory_ids()
		var offer_txt := "Offer: <None>"
		if not offers.is_empty():
			var oid := offers[clampi(_shop_trade_offer_idx, 0, offers.size() - 1)]
			var oit: Dictionary = GameRegistry.items_by_id.get(oid, {})
			offer_txt = "Offer (L/R): <%s (+%d)>" % [String(oit.get("name", "")), int(oit.get("price", 0)) / 2]
		bvb.add_child(_make_menu_label(offer_txt, 9, highlight_color))

	if _shop_items.is_empty():
		bvb.add_child(_make_menu_label("(Empty)", menu_font_size))
	else:
		_shop_cursor = clampi(_shop_cursor, 0, _shop_items.size() - 1)
		var max_r := 6 if _shop_mode == "trade" else 7
		var win := _windowed_slice_bounds(_shop_items.size(), _shop_cursor, max_r)
		var hero := GameRegistry.party[clampi(_shop_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1))] if not GameRegistry.party.is_empty() else {}
		for i in range(win.x, win.y):
			var row := _create_selectable_row(i == _shop_cursor, 14.0)
			var rhb := HBoxContainer.new()
			row.add_child(rhb)
			if _shop_mode == "skill":
				var sid := _shop_items[i]
				var sk: Dictionary = GameRegistry.classes_by_id.get(sid, {})
				var ok := GameRegistry.can_hero_change_skill(hero, sid)
				var nm := _make_menu_label(String(sk.get("name", "Skill#%d" % sid)), menu_font_size)
				nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				rhb.add_child(nm)
				rhb.add_child(_make_menu_label("OK" if ok else "Req", menu_font_size, Color(0.55, 0.95, 0.6) if ok else Color(0.75, 0.55, 0.55), HORIZONTAL_ALIGNMENT_RIGHT))
			else:
				var iid := _shop_items[i]
				var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
				var nm := _make_menu_label(String(it.get("name", "Item#%d" % iid)), menu_font_size)
				nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				rhb.add_child(nm)
				rhb.add_child(_make_menu_label(str(int(it.get("price", 0))), menu_font_size, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT))
			bvb.add_child(row)
		_add_scrollbar_to_hbox(bhb, _shop_items.size(), max_r, win.x)
		if m_footer.is_empty() and _shop_mode == "trade":
			var sel_it: Dictionary = GameRegistry.items_by_id.get(_shop_items[_shop_cursor], {})
			m_footer = _format_item_effect(sel_it)
		elif m_footer.is_empty() and _shop_mode == "skill":
			var sel_sk: Dictionary = GameRegistry.classes_by_id.get(_shop_items[_shop_cursor], {})
			m_footer = _format_skill_description(sel_sk)
		elif m_footer.is_empty():
			m_footer = "[L/R: Hero   Enter: Learn   Esc: Exit]"

	var mdesc := _create_menu_window(Vector2(14.0, vp.y - 28.0), Vector2(vp.x - 28.0, 20.0), false, 6.0, 2.0)
	var mdesc_fsize := 8 if ((_shop_mode == "skill" and _shop_msg.is_empty()) or m_footer.length() > 32) else 9
	var mdesc_lbl := _make_menu_label(m_footer, mdesc_fsize, highlight_color if not _shop_msg.is_empty() else get_default_text_color())
	mdesc_lbl.clip_text = true
	mdesc.add_child(mdesc_lbl)


func format_skill_ability_name(ability_id: int) -> String:
	if ability_id <= 0 or ability_id >= SKILL_ABILITY_NAMES.size():
		return ""
	match ability_id:
		GameRegistry.ABILITY_HALF_MP_COST:
			return "1/2 %s Cost" % GameRegistry.get_term("mp", "MP")
		GameRegistry.ABILITY_DOUBLE_MAGIC_DAMAGE:
			return "2 x %s Damage" % GameRegistry.get_term("magic", "Magic")
		GameRegistry.ABILITY_EXP_UP:
			return "%s UP" % GameRegistry.get_term("exp", "EXP")
	return SKILL_ABILITY_NAMES[ability_id]


func _format_skill_description(sk: Dictionary) -> String:
	if sk.is_empty():
		return ""
	var parts: PackedStringArray = PackedStringArray()
	var ab_id := int(sk.get("ability_id", 0))
	var ab_name := format_skill_ability_name(ab_id)
	if not ab_name.is_empty():
		parts.append(ab_name)
	var smods: Array = sk.get("stat_mods", [])
	var stat_labels := [
		GameRegistry.get_term("str", "STR"),
		GameRegistry.get_term("def", "DEF"),
		GameRegistry.get_term("sta", "STA"),
		GameRegistry.get_term("int", "INT"),
		GameRegistry.get_term("agi", "AGI"),
		GameRegistry.get_term("luck", "Luck"),
		GameRegistry.get_term("m_def", "M DEF"),
	]
	var mod_parts := PackedStringArray()
	for si in range(mini(smods.size(), stat_labels.size())):
		var sv := int(smods[si])
		if sv != 0:
			mod_parts.append("%s%s" % [String(stat_labels[si]), _format_signed_delta(sv)])
	if not mod_parts.is_empty():
		parts.append(" ".join(mod_parts))
	var satks: Array = sk.get("s_atk_learns", [])
	if not satks.is_empty():
		var first_sid := int(satks[0])
		var first_sm: Dictionary = GameRegistry.magics_by_id.get(first_sid, {})
		var first_name := String(first_sm.get("name", "S ATK#%d" % first_sid))
		if satks.size() > 1:
			parts.append("%s: %s (+%d)" % [GameRegistry.get_term("s_atk", "S ATK"), first_name, satks.size() - 1])
		else:
			parts.append("%s: %s" % [GameRegistry.get_term("s_atk", "S ATK"), first_name])
	var req_item := int(sk.get("req_item_id", 0))
	if req_item > 0:
		var rit: Dictionary = GameRegistry.items_by_id.get(req_item, {})
		if not rit.is_empty():
			parts.append("Req: %s" % String(rit.get("name", "Item#%d" % req_item)))
	var req_lv := int(sk.get("req_level", 255))
	if req_lv != 255 and GameRegistry.is_game_system_enabled(1):
		parts.append("Lv.%d+" % req_lv)
	var req_prev := int(sk.get("req_prev_skill_id", 0))
	if req_prev > 0:
		var psk: Dictionary = GameRegistry.classes_by_id.get(req_prev, {})
		if not psk.is_empty():
			parts.append("From: %s" % String(psk.get("name", "")))
	return " | ".join(parts) if not parts.is_empty() else "No special ability"


func open_save_menu() -> void:
	await GameRegistry.wait_pending_snapshot_capture()
	_close_pending_dialogue_containers()
	push_menu("save")
	_mode = "save"
	AudioDirector.pause_bgm_for_menu()
	AudioDirector.save_bgm()
	var dlg := await _try_delegate_save_load("save", "save_point")
	if bool(dlg["handled"]):
		_custom_save_load_active = false
		_slot_picker_active = false
		_hide_menu_overlay()
		pop_menu()
		_mode = ""
		clear_cached_save_thumbnail()
		AudioDirector.resume_bgm_from_menu()
		return
	if bool(dlg["claimed"]):
		await modal_closed
		_custom_save_load_active = false
		_slot_picker_active = false
		_hide_menu_overlay()
		pop_menu()
		_mode = ""
		clear_cached_save_thumbnail()
		AudioDirector.resume_bgm_from_menu()
		return
	_open_slot_picker("save_point")
	await modal_closed
	_slot_picker_active = false
	_hide_menu_overlay()
	pop_menu()
	_mode = ""
	clear_cached_save_thumbnail()
	AudioDirector.resume_bgm_from_menu()


func open_load_menu(source: String = "title") -> void:
	if has_active_menu():
		return
	_close_pending_dialogue_containers()
	push_menu("load")
	_mode = "slot_picker"
	var dlg := await _try_delegate_save_load("load", source)
	if bool(dlg["handled"]):
		_custom_save_load_active = false
		_slot_picker_active = false
		_hide_menu_overlay()
		pop_menu()
		_mode = ""
		return
	if bool(dlg["claimed"]):
		await modal_closed
		_custom_save_load_active = false
		_slot_picker_active = false
		_hide_menu_overlay()
		pop_menu()
		_mode = ""
		return
	_open_slot_picker("title_load")
	await modal_closed
	_slot_picker_active = false
	_hide_menu_overlay()
	pop_menu()
	_mode = ""


func _open_slot_picker(source: String) -> void:
	var slot_count := GameRegistry.get_save_slot_count()
	_slot_picker_active = true
	_slot_picker_source = source
	_slot_picker_is_load = source in ["pause_load", "title_load"]
	_slot_picker_confirm = ""
	_slot_picker_confirm_cur = 1
	_slot_picker_msg = ""
	if _slot_picker_is_load:
		if GameRegistry.has_any_save(slot_count):
			var preferred := clampi(GameRegistry.active_save_slot, 0, slot_count - 1)
			_slot_picker_cursor = preferred if GameRegistry.has_save_game(preferred) else GameRegistry.find_most_recent_slot(preferred, slot_count)
		else:
			_slot_picker_cursor = 0
	else:
		_slot_picker_cursor = clampi(GameRegistry.active_save_slot, 0, slot_count - 1)
	_render_slot_picker()


func _close_slot_picker(completed_action: bool) -> void:
	var was_pause := _slot_picker_source in ["pause_save", "pause_load"]
	var is_load := _slot_picker_is_load
	_slot_picker_active = false
	_slot_picker_confirm = ""
	_slot_picker_msg = ""
	_slot_picker_card_nodes.clear()
	_slot_picker_yes_lbl = null
	_slot_picker_no_lbl = null
	if was_pause:
		if is_load and completed_action:
			close_pause_menu(true)
		else:
			_render_pause_menu()
	else:
		_hide_menu_overlay()
		modal_closed.emit()


func _render_slot_picker() -> void:
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(312.0, 204.0)
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(312.0, 204.0)
	_panel_box.visible = false
	if _menu_bg_rect != null:
		_menu_bg_rect.visible = true
	if _menu_windows_root != null:
		_menu_windows_root.visible = true
	_clear_menu_windows()
	_slot_picker_card_nodes.clear()
	_slot_picker_yes_lbl = null
	_slot_picker_no_lbl = null

	var slot_count := GameRegistry.get_save_slot_count()
	_slot_picker_cursor = clampi(_slot_picker_cursor, 0, slot_count - 1)
	var header_win := _create_menu_window(Vector2(14.0, 6.0), Vector2(vp.x - 28.0, 20.0), false, 6.0, 2.0)
	var header_txt := "LOAD GAME" if _slot_picker_is_load else "SAVE GAME"
	header_win.add_child(_make_menu_label(header_txt, menu_font_size, highlight_color, HORIZONTAL_ALIGNMENT_CENTER))

	var bounds := _windowed_slice_bounds(slot_count, _slot_picker_cursor, 3)
	var card_idx := 0
	for slot in range(bounds.x, bounds.y):
		var selected := (slot == _slot_picker_cursor)
		var summary := GameRegistry.get_slot_summary(slot)
		var exists := bool(summary.get("exists", false))
		var card_y := 29.0 + float(card_idx) * 48.0
		var card_win := _create_menu_window(Vector2(14.0, card_y), Vector2(vp.x - 28.0, 45.0), selected, 6.0, 4.0)
		_slot_picker_card_nodes.append({"slot": slot, "win": card_win})

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_win.add_child(hb)

		var thumb_frame := ColorRect.new()
		thumb_frame.custom_minimum_size = Vector2(54.0, 35.0)
		thumb_frame.color = Color(0.0, 0.0, 0.0, 0.28)
		thumb_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(thumb_frame)

		var loaded_tex := GameRegistry.load_slot_thumbnail(slot) if exists else null
		if loaded_tex != null:
			var tex_rect := TextureRect.new()
			tex_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
			tex_rect.texture = loaded_tex
			tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			thumb_frame.add_child(tex_rect)
		else:
			var fb_col := highlight_color if selected else Color(0.62, 0.66, 0.74, 1.0)
			var fb_lbl := _make_menu_label("SAVE" if exists else "EMPTY", 8, fb_col, HORIZONTAL_ALIGNMENT_CENTER)
			fb_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
			thumb_frame.add_child(fb_lbl)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 1)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(vb)

		var default_col := get_default_text_color()
		var muted_col := Color(0.62, 0.66, 0.74, 1.0)
		var title_col := highlight_color if selected else (default_col if exists else muted_col)
		var body_col := default_col if exists else muted_col
		if exists:
			var is_dbg_save := bool(summary.get("debug_tainted", false))
			var row1 := HBoxContainer.new()
			row1.add_theme_constant_override("separation", 4)
			row1.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vb.add_child(row1)
			var slot_lbl := _make_menu_label("SLOT %d   %s" % [slot + 1, String(summary.get("map_name", ""))], 9, title_col)
			slot_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slot_lbl.clip_text = true
			row1.add_child(slot_lbl)
			if is_dbg_save:
				var dbg_badge := PanelContainer.new()
				dbg_badge.name = "DebugBadge"
				dbg_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
				dbg_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				var dbg_style := StyleBoxFlat.new()
				dbg_style.bg_color = Color(0.32, 0.12, 0.04, 0.90)
				dbg_style.border_color = Color(1.0, 0.62, 0.20, 0.95)
				dbg_style.set_border_width_all(1)
				dbg_style.set_corner_radius_all(2)
				dbg_style.content_margin_left = 4.0
				dbg_style.content_margin_right = 4.0
				dbg_style.content_margin_top = 0.0
				dbg_style.content_margin_bottom = 0.0
				dbg_badge.add_theme_stylebox_override("panel", dbg_style)
				var dbg_lbl := _make_menu_label("DEBUG", 8, Color(1.0, 0.78, 0.28, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
				dbg_badge.add_child(dbg_lbl)
				row1.add_child(dbg_badge)
			vb.add_child(_make_menu_label("%s  Lv.%d   Party: %d" % [
				String(summary.get("leader_name", "Hero")), int(summary.get("leader_level", 1)), int(summary.get("party_size", 0))
			], 8, body_col))
			vb.add_child(_make_menu_label("%s: %d   Steps: %d" % [
				GameRegistry.get_term("currency", "Gold"), int(summary.get("gold", 0)), int(summary.get("step_count", 0))
			], 8, body_col))
		else:
			vb.add_child(_make_menu_label("SLOT %d   Empty" % [slot + 1], 9, title_col))
			vb.add_child(_make_menu_label("-- Empty Slot --", 8, body_col))
			vb.add_child(_make_menu_label("No Save Data" if _slot_picker_is_load else ("Save Progress to Slot %d" % [slot + 1]), 8, body_col))
		card_idx += 1

	var footer_win := _create_menu_window(Vector2(14.0, vp.y - 26.0), Vector2(vp.x - 28.0, 20.0), false, 6.0, 2.0)
	var default_hint := "[U/D: Slot  OK: Load  X: Erase  Back: Cancel]" if _slot_picker_is_load else "[U/D: Slot  OK: Save  X: Erase  Back: Cancel]"
	var footer_txt := _slot_picker_msg if not _slot_picker_msg.is_empty() else default_hint
	var footer_col := highlight_color if not _slot_picker_msg.is_empty() else get_default_text_color()
	footer_win.add_child(_make_menu_label(footer_txt, 8, footer_col, HORIZONTAL_ALIGNMENT_CENTER))

	if not _slot_picker_confirm.is_empty():
		var cwin := _create_menu_window(Vector2(roundf((vp.x - 188.0) * 0.5), 74.0), Vector2(188.0, 56.0), true, 8.0, 6.0)
		var cvb := VBoxContainer.new()
		cvb.add_theme_constant_override("separation", 8)
		cvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cwin.add_child(cvb)
		var prompt_txt := ("Erase Slot %d?" if _slot_picker_confirm == "erase" else "Overwrite Slot %d?") % [_slot_picker_cursor + 1]
		cvb.add_child(_make_menu_label(prompt_txt, 10, get_default_text_color(), HORIZONTAL_ALIGNMENT_CENTER))
		var chb := HBoxContainer.new()
		chb.alignment = BoxContainer.ALIGNMENT_CENTER
		chb.add_theme_constant_override("separation", 28)
		chb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cvb.add_child(chb)
		_slot_picker_yes_lbl = _make_menu_label("Yes", 10, highlight_color if _slot_picker_confirm_cur == 0 else get_default_text_color())
		_slot_picker_no_lbl = _make_menu_label("No", 10, highlight_color if _slot_picker_confirm_cur == 1 else get_default_text_color())
		chb.add_child(_slot_picker_yes_lbl)
		chb.add_child(_slot_picker_no_lbl)


func _handle_slot_picker_input(event: InputEvent) -> void:
	if not _slot_picker_confirm.is_empty():
		if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
			_slot_picker_confirm_cur = 1 - _slot_picker_confirm_cur
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_slot_picker()
		elif event.is_action_pressed("ui_cancel"):
			AudioDirector.play_sfx(cancel_sfx, 10)
			_slot_picker_confirm = ""
			_render_slot_picker()
		elif event.is_action_pressed("ui_accept"):
			await _resolve_slot_picker_confirm(_slot_picker_confirm_cur == 0)
		elif _is_left_click(event):
			var pos := (event as InputEventMouseButton).position
			if _slot_picker_yes_lbl != null and _slot_picker_yes_lbl.get_global_rect().has_point(pos):
				_slot_picker_confirm_cur = 0
				await _resolve_slot_picker_confirm(true)
			elif _slot_picker_no_lbl != null and _slot_picker_no_lbl.get_global_rect().has_point(pos):
				_slot_picker_confirm_cur = 1
				await _resolve_slot_picker_confirm(false)
		return

	if GameRegistry.is_drop_action_pressed(event):
		if GameRegistry.has_save_game(_slot_picker_cursor):
			AudioDirector.play_sfx(choice_confirm_sfx, 10)
			_slot_picker_confirm = "erase"
			_slot_picker_confirm_cur = 1
			_slot_picker_msg = ""
		else:
			AudioDirector.play_sfx(error_sfx, 10)
			_slot_picker_msg = "Slot %d is already empty." % [_slot_picker_cursor + 1]
		_render_slot_picker()
		return

	var slot_count := GameRegistry.get_save_slot_count()
	if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		var act := "ui_down" if event.is_action_pressed("ui_down") else "ui_up"
		_reset_scroll_hold(act)
		_step_menu_scroll_action(act, false)
	elif event.is_action_pressed("ui_cancel") or GameRegistry.is_menu_action_pressed(event):
		AudioDirector.play_sfx(cancel_sfx, 10)
		_close_slot_picker(false)
	elif event.is_action_pressed("ui_accept"):
		await _activate_slot_picker_selection()
	elif _is_left_click(event):
		var pos := (event as InputEventMouseButton).position
		for card in _slot_picker_card_nodes:
			var cwin := card.get("win") as Control
			if cwin != null and cwin.get_global_rect().has_point(pos):
				_slot_picker_cursor = int(card["slot"])
				_render_slot_picker()
				await _activate_slot_picker_selection()
				break


func _resolve_slot_picker_confirm(confirmed: bool) -> void:
	var kind := _slot_picker_confirm
	_slot_picker_confirm = ""
	if not confirmed:
		AudioDirector.play_sfx(cancel_sfx, 10)
		_render_slot_picker()
		return
	if kind == "erase":
		if GameRegistry.delete_save_slot(_slot_picker_cursor):
			AudioDirector.play_sfx(choice_confirm_sfx, 10)
			_slot_picker_msg = "Erased Slot %d." % [_slot_picker_cursor + 1]
		else:
			AudioDirector.play_sfx(error_sfx, 10)
			_slot_picker_msg = "Erase failed."
		_render_slot_picker()
	elif kind == "overwrite":
		await _commit_slot_save(_slot_picker_cursor)


func _activate_slot_picker_selection() -> void:
	var slot := _slot_picker_cursor
	var has_save := GameRegistry.has_save_game(slot)
	if _slot_picker_is_load:
		if not has_save:
			AudioDirector.play_sfx(error_sfx, 10)
			_slot_picker_msg = "No save data in Slot %d." % [slot + 1]
			_render_slot_picker()
			return
		await _commit_slot_load(slot)
		return
	if has_save:
		AudioDirector.play_sfx(choice_confirm_sfx, 10)
		_slot_picker_confirm = "overwrite"
		_slot_picker_confirm_cur = 1
		_slot_picker_msg = ""
		_render_slot_picker()
	else:
		await _commit_slot_save(slot)


func _commit_slot_save(slot: int) -> void:
	var was_pause := (_slot_picker_source == "pause_save")
	_slot_picker_active = false
	_slot_picker_confirm = ""
	_slot_picker_msg = ""
	_slot_picker_card_nodes.clear()
	_slot_picker_yes_lbl = null
	_slot_picker_no_lbl = null
	await commit_save_and_close(slot, was_pause)
	if not was_pause:
		_hide_menu_overlay()
		modal_closed.emit()


func _commit_slot_load(slot: int) -> void:
	AudioDirector.play_sfx(choice_confirm_sfx, 10)
	_close_slot_picker(true)
	load_save_requested.emit(slot)
	await MapDirector.load_saved_game(slot)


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


func compute_credits_snapshot_index(slide_idx: int, snap_count: int, total_snap_slots: int = 37) -> int:
	if snap_count <= 0 or slide_idx <= 0 or total_snap_slots <= 0:
		return 0
	return mini(snap_count, int((slide_idx * snap_count + total_snap_slots - 1) / total_snap_slots))


func _resolve_credit_slot_text(slot_kind: String, slot_index: int) -> String:
	var cr := GameRegistry.credits
	if slot_kind == "game_title":
		return GameRegistry.game_title
	var entries: Array = cr.get("entries", [])
	if slot_index >= 0 and slot_index < entries.size() and typeof(entries[slot_index]) == TYPE_DICTIONARY:
		var e: Dictionary = entries[slot_index]
		if slot_kind == "credit_role":
			return String(e.get("role", "")).strip_edges()
		if slot_kind == "credit_author":
			return String(e.get("author", "")).strip_edges()
	var fallback_keys: Array[String] = ["game_design", "game_concept", "programmer", "thanks"]
	if slot_kind == "credit_author" and slot_index >= 0 and slot_index < fallback_keys.size():
		return String(cr.get(fallback_keys[slot_index], "")).strip_edges()
	return ""


func _expand_default_ending_script() -> Array[Dictionary]:
	var ops: Array[Dictionary] = []
	var cur_anim: Array = []
	for page_idx in range(PS1_DEFAULT_ENDING_SCRIPT.size()):
		var pg: Dictionary = PS1_DEFAULT_ENDING_SCRIPT[page_idx]
		if page_idx > 0:
			if bool(pg.get("kh", false)):
				ops.append({"op": "clear_sub"})
			elif not bool(pg.get("fo", false)):
				ops.append({"op": "clear_all"})
		if bool(pg.get("snap", false)):
			ops.append({"op": "next_snapshot"})
		if bool(pg.get("fo", false)):
			ops.append({"op": "clear_all"})
			ops.append({"op": "fade_out_snapshot"})
		var groups: Array = pg.get("g", [])
		for gi in range(groups.size()):
			var grp: Dictionary = groups[gi]
			var a: Array = grp.get("a", [1, 25, 1, 50])
			if a != cur_anim:
				ops.append({
					"op": "set_anim",
					"in_fx": int(a[0]),
					"in_frames": int(a[1]),
					"out_fx": int(a[2]),
					"out_frames": int(a[3]),
				})
				cur_anim = a.duplicate()
			var items: Array = grp.get("i", [])
			for raw_it in items:
				var it: Array = raw_it
				var y_val := int(it[0])
				var c_val := int(it[1])
				var label_or_kind := String(it[2])
				if label_or_kind == "@credit_role" or label_or_kind == "@credit_author":
					ops.append({
						"op": "text",
						"y": y_val,
						"color": c_val,
						"slot_kind": label_or_kind.substr(1),
						"slot_index": int(it[3]),
					})
				else:
					ops.append({
						"op": "text",
						"y": y_val,
						"color": c_val,
						"text": label_or_kind,
					})
			if gi < groups.size() - 1:
				ops.append({"op": "wait_enter"})
		ops.append({"op": "wait_hold", "frames": 240})
	ops.append({"op": "end"})
	return ops


func _convert_custom_credit_pages(pages: Array[Dictionary]) -> Array[Dictionary]:
	var ops: Array[Dictionary] = []
	for page_idx in range(pages.size()):
		var pg: Dictionary = pages[page_idx]
		if pg.has("op"):
			ops.append(pg.duplicate(true))
			continue
		if page_idx > 0:
			ops.append({"op": "clear_sub" if bool(pg.get("keep_header", false)) else "clear_all"})
		if bool(pg.get("snapshot", false)):
			ops.append({"op": "next_snapshot"})
		if bool(pg.get("fade_out_snapshot", false)):
			ops.append({"op": "fade_out_snapshot"})
		var hold_frames := int(round(float(pg.get("hold_sec", credits_hold_sec)) * 60.0))
		var in_fx := int(pg.get("in_fx", 4))
		var in_frames := int(pg.get("in_frames", 25))
		var out_frames := int(pg.get("out_frames", 50))
		if pg.has("lines"):
			var raw_lines: Array = pg.get("lines", [])
			ops.append({"op": "set_anim", "in_fx": int(pg.get("in_fx", 1)), "in_frames": in_frames, "out_fx": 1, "out_frames": out_frames})
			for li in range(raw_lines.size()):
				var entry: Variant = raw_lines[li]
				var count := raw_lines.size()
				var auto_y := 108 + int(round((float(li) - float(count - 1) * 0.5) * 30.0))
				if typeof(entry) == TYPE_DICTIONARY:
					var ed := entry as Dictionary
					ops.append({"op": "text", "y": int(ed.get("y", auto_y)), "color": int(ed.get("color", 2)), "text": String(ed.get("text", ""))})
				else:
					ops.append({"op": "text", "y": auto_y, "color": int(pg.get("color", 3 if count == 1 else 2)), "text": String(entry)})
		else:
			var has_role := pg.has("role") and not String(pg.get("role", "")).is_empty()
			var authors: Array = pg.get("authors", [])
			if pg.has("author") and authors.is_empty():
				authors = [String(pg.get("author", ""))]
			var total := (1 if has_role else 0) + authors.size()
			var base_y := 108 - int(round(float(maxi(0, total - 1)) * 15.0))
			if has_role:
				ops.append({"op": "set_anim", "in_fx": in_fx, "in_frames": in_frames, "out_fx": 1, "out_frames": out_frames})
				ops.append({"op": "text", "y": base_y, "color": int(pg.get("role_color", 1)), "text": String(pg.get("role", ""))})
				if not authors.is_empty():
					ops.append({"op": "wait_enter"})
				base_y += 30
			if not authors.is_empty():
				ops.append({"op": "set_anim", "in_fx": 6, "in_frames": in_frames, "out_fx": 1, "out_frames": out_frames})
				for ai in range(authors.size()):
					ops.append({"op": "text", "y": base_y + ai * 30, "color": int(pg.get("author_color", 2)), "text": String(authors[ai])})
		ops.append({"op": "wait_hold", "frames": maxi(1, hold_frames)})
	ops.append({"op": "end"})
	return ops


func _filter_ending_script(raw_ops: Array[Dictionary]) -> Array[Dictionary]:
	var ops := raw_ops
	if not include_ps1_engine_staff_credits:
		var last_user_slot_end := -1
		for i in range(ops.size()):
			var o: Dictionary = ops[i]
			if String(o.get("op", "")) == "text" and o.has("slot_kind"):
				for j in range(i + 1, ops.size()):
					if String(ops[j].get("op", "")) == "wait_hold":
						last_user_slot_end = j
						break
		var tail_start := -1
		for i in range(ops.size() - 1, -1, -1):
			if String(ops[i].get("op", "")) == "fade_out_snapshot":
				tail_start = i
				break
		if last_user_slot_end >= 0 and tail_start > last_user_slot_end:
			var trimmed: Array[Dictionary] = []
			for i in range(last_user_slot_end + 1):
				trimmed.append(ops[i])
			trimmed.append({"op": "clear_all"})
			for i in range(tail_start, ops.size()):
				trimmed.append(ops[i])
			ops = trimmed
	if credits_skip_empty_user_slots:
		var filtered: Array[Dictionary] = []
		var i := 0
		while i < ops.size():
			var o: Dictionary = ops[i]
			if String(o.get("op", "")) == "text" and String(o.get("slot_kind", "")) in ["credit_role", "credit_author"]:
				# Check if this entire user slot block (up to wait_hold) is empty.
				var block_start := filtered.size()
				while block_start > 0 and String(filtered[block_start - 1].get("op", "")) in ["set_anim", "next_snapshot", "clear_all", "clear_sub"]:
					block_start -= 1
				var block_end := i
				var any_non_empty := false
				while block_end < ops.size():
					var bo: Dictionary = ops[block_end]
					var bop := String(bo.get("op", ""))
					if bop == "text" and bo.has("slot_kind"):
						if not _resolve_credit_slot_text(String(bo.get("slot_kind", "")), int(bo.get("slot_index", 0))).is_empty():
							any_non_empty = true
					if bop == "wait_hold":
						break
					block_end += 1
				if not any_non_empty:
					filtered.resize(block_start)
					i = block_end + 1
					continue
			filtered.append(o)
			i += 1
		ops = filtered
	return ops


func build_credits_script() -> Array[Dictionary]:
	if not custom_credit_pages.is_empty():
		return _convert_custom_credit_pages(custom_credit_pages)
	var raw_script: Variant = GameRegistry.credits.get("ending_script", [])
	var ops: Array[Dictionary] = []
	if typeof(raw_script) == TYPE_ARRAY and not (raw_script as Array).is_empty():
		for item in (raw_script as Array):
			if typeof(item) == TYPE_DICTIONARY:
				ops.append((item as Dictionary).duplicate(true))
	else:
		ops = _expand_default_ending_script()
	return _filter_ending_script(ops)


func _credits_is_fast_forward() -> bool:
	return credits_hold_fast_forward_multiplier > 1.0 and (
		Input.is_action_pressed("ui_accept") or Input.is_action_pressed("ui_down")
	)


func _credits_clear_all_nodes() -> void:
	for tw in _credits_active_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_credits_active_tweens.clear()
	_credits_active_slots.clear()
	if _credits_text_root != null:
		for ch in _credits_text_root.get_children():
			_credits_text_root.remove_child(ch)
			ch.queue_free()


func _credits_wait(duration_sec: float) -> void:
	if duration_sec <= 0.0 or _credits_cancel_requested:
		return
	var elapsed := 0.0
	while elapsed < duration_sec and not _credits_cancel_requested:
		await get_tree().process_frame
		if _credits_cancel_requested:
			break
		var mult := credits_hold_fast_forward_multiplier if _credits_is_fast_forward() else 1.0
		elapsed += get_process_delta_time() * mult


func _credits_await_tweens(tweens: Array[Tween]) -> void:
	while not _credits_cancel_requested:
		var any_running := false
		var mult := credits_hold_fast_forward_multiplier if _credits_is_fast_forward() else 1.0
		for tw in tweens:
			if tw != null and tw.is_valid() and tw.is_running():
				tw.set_speed_scale(mult)
				any_running = true
		if not any_running:
			break
		await get_tree().process_frame
	for tw in tweens:
		if tw != null and tw.is_valid():
			if _credits_cancel_requested:
				tw.kill()
			_credits_active_tweens.erase(tw)


func _credits_fade_snap_to(target_brightness: float, dur_sec: float) -> void:
	if _credits_snap_rect == null or _credits_cancel_requested:
		return
	var target_col := Color(target_brightness, target_brightness, target_brightness, 1.0)
	if dur_sec <= 0.0:
		_credits_snap_rect.modulate = target_col
		return
	var tw := create_tween()
	tw.tween_property(_credits_snap_rect, "modulate", target_col, dur_sec)
	_credits_active_tweens.append(tw)
	var tw_list: Array[Tween] = [tw]
	await _credits_await_tweens(tw_list)


func show_credits(bgm_id: int = 255) -> void:
	await GameRegistry.wait_pending_snapshot_capture()
	_close_pending_dialogue_containers()
	_hide_menu_overlay()
	push_menu("credits")
	_mode = "credits"
	_credits_active = true
	_credits_cancel_requested = false
	credits_last_pages_shown = 0
	credits_last_snapshots_shown.clear()
	credits_last_rendered_lines.clear()

	var script := build_credits_script()
	var total_snap_slots := 0
	for op_rec in script:
		if String(op_rec.get("op", "")) == "next_snapshot":
			total_snap_slots += 1
	var snap_count := GameRegistry.snapshots.size()
	var cur_snap := 0
	var slide_idx := 0
	var cur_in_fx := 1
	var cur_in_frames := 25
	var cur_out_frames := 50

	if bgm_id != 255:
		AudioDirector.play_bgm(0)

	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		if bgm_id > 0 and bgm_id != 255:
			AudioDirector.play_bgm(bgm_id, false, -1.0, true)
		for op_rec in script:
			var kind := String(op_rec.get("op", ""))
			if kind == "text":
				var txt := String(op_rec.get("text", ""))
				if op_rec.has("slot_kind"):
					txt = _resolve_credit_slot_text(String(op_rec.get("slot_kind", "")), int(op_rec.get("slot_index", 0)))
				if not txt.is_empty():
					credits_last_rendered_lines.append(txt)
			elif kind == "wait_hold":
				credits_last_pages_shown += 1
			elif kind == "next_snapshot":
				slide_idx += 1
				var new_snap := compute_credits_snapshot_index(slide_idx, snap_count, total_snap_slots)
				if new_snap != cur_snap:
					cur_snap = new_snap
					if cur_snap > 0:
						credits_last_snapshots_shown.append(cur_snap)
			elif kind == "fade_out_snapshot":
				cur_snap = 0
			elif kind == "end":
				break
		_credits_active = false
		pop_menu()
		_mode = ""
		if credits_return_to_title:
			MapDirector.return_to_title()
		return

	await ScreenFX.fade_to_black(credits_fade_sec)
	_credits_clear_all_nodes()
	_credits_snap_rect.texture = null
	_credits_snap_rect.modulate = Color(0.0, 0.0, 0.0, 1.0)
	_credits_layer.visible = true
	ScreenFX.set_blackout_immediate(false)

	if bgm_id > 0 and bgm_id != 255:
		AudioDirector.play_bgm(bgm_id, false, -1.0, true)

	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(312.0, 204.0)
	var pending_enter_tweens: Array[Tween] = []
	var hold_scale := credits_hold_sec / 4.0 if credits_hold_sec > 0.0 else 0.0

	for op_rec in script:
		if _credits_cancel_requested:
			break
		var kind := String(op_rec.get("op", ""))
		match kind:
			"set_anim":
				cur_in_fx = int(op_rec.get("in_fx", 1))
				cur_in_frames = maxi(1, int(op_rec.get("in_frames", 25)))
				cur_out_frames = maxi(1, int(op_rec.get("out_frames", 50)))
			"text":
				var txt := String(op_rec.get("text", ""))
				if op_rec.has("slot_kind"):
					txt = _resolve_credit_slot_text(String(op_rec.get("slot_kind", "")), int(op_rec.get("slot_index", 0)))
				if txt.is_empty():
					continue
				credits_last_rendered_lines.append(txt)
				var ps1_y := int(op_rec.get("y", 108))
				var color_idx := int(op_rec.get("color", 2))
				var lbl := Label.new()
				lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ScreenFX.apply_psx_title_label_style(lbl, txt, color_idx)
				var sx := ScreenFX.fit_psx_title_label_horizontal(lbl, vp.x, 12.0)
				var target_x := roundf((vp.x - lbl.size.x) * 0.5)
				var target_y := roundf(vp.y * 0.5 - 12.0 + float(ps1_y - 108))
				lbl.position = Vector2(target_x, target_y)
				lbl.scale = Vector2(sx, 1.0)
				lbl.modulate = Color(1.0, 1.0, 1.0, 1.0)
				_credits_text_root.add_child(lbl)
				var dur := float(cur_in_frames) / 60.0
				var tw: Tween = null
				match cur_in_fx:
					1:
						lbl.modulate.a = 0.0
						tw = create_tween()
						tw.tween_property(lbl, "modulate:a", 1.0, dur)
					4:
						lbl.position.x = target_x + vp.x
						tw = create_tween()
						tw.tween_property(lbl, "position:x", target_x, dur)
					6:
						lbl.scale = Vector2(0.05 * sx, 0.05)
						lbl.modulate.a = 0.0
						tw = create_tween().set_parallel(true)
						tw.tween_property(lbl, "scale", Vector2(sx, 1.0), dur)
						tw.tween_property(lbl, "modulate:a", 1.0, dur)
					_:
						pass
				if tw != null:
					_credits_active_tweens.append(tw)
					pending_enter_tweens.append(tw)
				_credits_active_slots.append({"label": lbl, "out_frames": cur_out_frames})
			"wait_enter":
				if not pending_enter_tweens.is_empty():
					var enter_batch := pending_enter_tweens.duplicate()
					pending_enter_tweens.clear()
					await _credits_await_tweens(enter_batch)
			"wait_hold":
				if not pending_enter_tweens.is_empty():
					var enter_batch := pending_enter_tweens.duplicate()
					pending_enter_tweens.clear()
					await _credits_await_tweens(enter_batch)
				credits_last_pages_shown += 1
				var hold_dur := (float(op_rec.get("frames", 240)) / 60.0) * hold_scale
				await _credits_wait(hold_dur)
			"clear_all", "clear_sub":
				var start_idx := 1 if kind == "clear_sub" else 0
				if _credits_active_slots.size() > start_idx:
					var fade_tweens: Array[Tween] = []
					var to_free: Array[Label] = []
					for si in range(start_idx, _credits_active_slots.size()):
						var slot_info: Dictionary = _credits_active_slots[si]
						var slbl := slot_info.get("label") as Label
						if slbl != null and is_instance_valid(slbl):
							var out_sec := maxf(0.05, float(slot_info.get("out_frames", 50)) / 60.0)
							var ftw := create_tween()
							ftw.tween_property(slbl, "modulate:a", 0.0, out_sec)
							_credits_active_tweens.append(ftw)
							fade_tweens.append(ftw)
							to_free.append(slbl)
					_credits_active_slots.resize(start_idx)
					await _credits_await_tweens(fade_tweens)
					for flbl in to_free:
						if flbl != null and is_instance_valid(flbl):
							flbl.queue_free()
			"next_snapshot":
				slide_idx += 1
				var new_snap := compute_credits_snapshot_index(slide_idx, snap_count, total_snap_slots)
				if new_snap != cur_snap:
					if cur_snap != 0:
						await _credits_fade_snap_to(0.0, credits_snapshot_fade_sec)
					cur_snap = new_snap
					if cur_snap > 0:
						var stex := GameRegistry.get_snapshot_texture(cur_snap - 1)
						_credits_snap_rect.texture = stex
						_credits_snap_rect.modulate = Color(0.0, 0.0, 0.0, 1.0)
						credits_last_snapshots_shown.append(cur_snap)
						if stex != null:
							await _credits_fade_snap_to(1.0, credits_snapshot_fade_sec)
							await _credits_wait(credits_snapshot_hold_sec)
							await _credits_fade_snap_to(clampf(credits_snapshot_dim_brightness, 0.0, 1.0), credits_snapshot_fade_sec)
					else:
						_credits_snap_rect.texture = null
			"fade_out_snapshot":
				if cur_snap != 0 or _credits_snap_rect.texture != null:
					await _credits_fade_snap_to(0.0, credits_snapshot_fade_sec)
					_credits_snap_rect.texture = null
					cur_snap = 0
			"end":
				if not _credits_active_slots.is_empty():
					var end_tweens: Array[Tween] = []
					for slot_info in _credits_active_slots:
						var slbl := slot_info.get("label") as Label
						if slbl != null and is_instance_valid(slbl):
							var out_sec := maxf(0.05, float(slot_info.get("out_frames", 60)) / 60.0)
							var ftw := create_tween()
							ftw.tween_property(slbl, "modulate:a", 0.0, out_sec)
							_credits_active_tweens.append(ftw)
							end_tweens.append(ftw)
					await _credits_await_tweens(end_tweens)
				break

	_credits_clear_all_nodes()
	_credits_snap_rect.texture = null
	_credits_snap_rect.modulate = Color(0.0, 0.0, 0.0, 1.0)
	_credits_active = false
	_credits_cancel_requested = false
	pop_menu()
	_mode = ""
	if credits_return_to_title:
		_credits_layer.visible = false
		MapDirector.return_to_title()
	else:
		ScreenFX.set_blackout_immediate(true)
		_credits_layer.visible = false
		await ScreenFX.fade_from_black(credits_fade_sec)


func show_game_over() -> void:
	_close_pending_dialogue_containers()
	push_menu("gameover")
	_mode = ""
	_dialogue_box.visible = false
	_balloon_root.visible = false
	_choice_box.visible = false
	_hide_menu_overlay()
	EventDirector.reset_runtime_state()
	AudioDirector.play_bgm(0)
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(312.0, 204.0)
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(312.0, 204.0)
	_modal_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	_modal_rect.visible = true
	ScreenFX.set_blackout_immediate(false)

	_modal_label.anchor_left = 0.0
	_modal_label.anchor_top = 0.0
	_modal_label.anchor_right = 0.0
	_modal_label.anchor_bottom = 0.0
	var target_y := roundf(vp.y * 0.5 - 14.0)
	_modal_label.size = Vector2(vp.x, 28.0)
	_modal_label.position = Vector2(0.0, target_y)
	ScreenFX.apply_psx_title_label_style(_modal_label, "Game Over", game_over_color_idx)

	if DisplayServer.get_name() != "headless" and is_inside_tree():
		var tw := ScreenFX.animate_psx_title_label(_modal_label, 7, target_y, vp, game_over_enter_sec)
		if tw != null and tw.is_valid():
			await tw.finished
		_mode = "modal"
		await modal_closed
		_mode = ""
		await ScreenFX.animate_psx_title_label_exit_split(_modal_label, vp, game_over_exit_sec)
		await get_tree().create_timer(0.25).timeout

	ScreenFX.cleanup_title_animation(_modal_label)
	_modal_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_label.scale = Vector2.ONE
	_modal_label.modulate = Color.WHITE
	_modal_label.visible = true
	apply_ui_font_to_label(_modal_label, 10, false, true)
	_modal_label.add_theme_color_override("font_color", get_default_text_color())
	_modal_rect.visible = false
	pop_menu()
	_mode = ""
	if game_over_auto_load_save and GameRegistry.has_any_save():
		var reload_slot := GameRegistry.active_save_slot
		if not GameRegistry.has_save_game(reload_slot):
			reload_slot = GameRegistry.find_most_recent_slot(reload_slot)
		await MapDirector.load_saved_game(reload_slot)
	else:
		MapDirector.return_to_title()


func _unhandled_input(event: InputEvent) -> void:
	if _capturing_save_thumb:
		get_viewport().set_input_as_handled()
		return
	if _mode == "" or _custom_save_load_active:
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
			_play_message_sfx()
			choice_selected.emit(_choice_index)
			get_viewport().set_input_as_handled()
		return

	if _mode == "message1" and _dialogue_open:
		if allow_dpad_quick_scroll and _is_dpad_event_pressed(event):
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or _is_left_click(event):
			if _scroll_tween != null and _scroll_tween.is_valid():
				_scroll_tween.kill()
			_play_message_sfx()
			message_dismissed.emit()
			get_viewport().set_input_as_handled()
		return

	if _mode == "dialogue" and _dialogue_open:
		if allow_dpad_quick_scroll and _is_dpad_event_pressed(event):
			_finish_dialogue_typewriter()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_accept") or _is_left_click(event):
			if not _finish_dialogue_typewriter():
				_play_message_sfx()
				message_dismissed.emit()
			get_viewport().set_input_as_handled()
		return

	if _mode == "message2" and _dialogue_open:
		if allow_dpad_quick_scroll and _is_dpad_event_pressed(event):
			if _message2_waiting_input:
				ScreenFX.finish_banner_fade_in()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_accept") or _is_left_click(event):
			if _message2_waiting_input and not ScreenFX.finish_banner_fade_in():
				_play_message_sfx()
				_message2_waiting_input = false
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

	if _mode == "save" or _mode == "slot_picker":
		get_viewport().set_input_as_handled()
		if _slot_picker_active:
			await _handle_slot_picker_input(event)
		return

	if _mode == "title_settings":
		_handle_title_settings_input(event)
		get_viewport().set_input_as_handled()
		return

	if _mode == "debug":
		if _debug_ui != null:
			var should_close := bool(_debug_ui.call("handle_input", event))
			if should_close:
				var act: Dictionary = _debug_ui.call("consume_pending_action")
				if _debug_from_pause:
					_debug_from_pause = false
					if act.is_empty():
						_mode = "pause"
						_render_pause_menu()
					else:
						_deferred_debug_action = act
						close_pause_menu(String(act.get("type", "")) in ["warp_map", "warp_field"])
				else:
					_deferred_debug_action = act
					modal_closed.emit()
		get_viewport().set_input_as_handled()
		return

	if _mode == "credits":
		if credits_allow_cancel_skip and event.is_action_pressed("ui_cancel"):
			_credits_cancel_requested = true
			_credits_interrupt.emit()
		get_viewport().set_input_as_handled()
		return

	if _mode == "modal":
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or _is_left_click(event):
			modal_closed.emit()
			get_viewport().set_input_as_handled()


func _is_left_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT


func _is_any_dpad_pressed() -> bool:
	return Input.is_action_pressed("ui_up") or Input.is_action_pressed("ui_down") or Input.is_action_pressed("ui_left") or Input.is_action_pressed("ui_right")


func _is_dpad_event_pressed(event: InputEvent) -> bool:
	return event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")


func _finish_dialogue_typewriter() -> bool:
	var finished_any := false
	if _typewriter_tween != null and _typewriter_tween.is_valid() and _typewriter_tween.is_running():
		_typewriter_tween.kill()
		_dialogue_label.visible_characters = -1
		if _dialogue_hint != null and _dialogue_box.visible:
			_dialogue_hint.visible = show_dialogue_continue_arrow
		finished_any = true
	if _balloon_expand_tween != null and _balloon_expand_tween.is_valid() and _balloon_expand_tween.is_running():
		_balloon_expand_tween.kill()
		if _balloon_final_rect.size.x > 0.0:
			var target_node: Control = _balloon_bg if _balloon_bg.visible else _balloon_fallback
			target_node.position = _balloon_final_rect.position
			target_node.size = _balloon_final_rect.size
		if _balloon_label != null:
			_balloon_label.visible_characters = -1
			_balloon_label.modulate.a = 1.0
		finished_any = true
	return finished_any


func _handle_inn_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		_inn_cursor = 1 - _inn_cursor
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_inn()
	elif event.is_action_pressed("ui_cancel"):
		AudioDirector.play_sfx(cancel_sfx, 10)
		_panel_box.visible = false
		modal_closed.emit()
	elif event.is_action_pressed("ui_accept"):
		if _inn_cursor == 0 and GameRegistry.currency >= _inn_cost:
			if _inn_cost > 0:
				GameRegistry.change_currency(-_inn_cost)
			GameRegistry.revive_and_restore_party()
			_inn_rested = true
			if not AudioDirector.play_jingle(5, 0, -1.0, true):
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
			_panel_box.visible = false
			modal_closed.emit()
		elif _inn_cursor == 1:
			AudioDirector.play_sfx(cancel_sfx, 10)
			_panel_box.visible = false
			modal_closed.emit()
		else:
			AudioDirector.play_sfx(error_sfx, 10)


func _reset_scroll_hold(action: String) -> void:
	_scroll_hold_action = action
	_scroll_hold_timer = menu_scroll_initial_delay_sec


func _get_active_scroll_hold_action() -> String:
	if _custom_save_load_active:
		return ""
	if _slot_picker_active and not _slot_picker_confirm.is_empty():
		return ""
	for act in ["ui_down", "ui_up", "ui_right", "ui_left"]:
		if Input.is_action_pressed(act):
			return act
	return ""


func _step_index(cur: int, delta: int, total: int, is_repeat: bool) -> int:
	if total <= 0:
		return 0
	if is_repeat:
		return clampi(cur + delta, 0, total - 1)
	return (cur + delta + total) % total


func _adjust_pause_system_option(opt_id: String, dx: int, is_repeat: bool) -> bool:
	if opt_id == "music_volume":
		var prev := AudioDirector.music_volume
		AudioDirector.adjust_music_volume(float(dx) * 0.1)
		if is_equal_approx(prev, AudioDirector.music_volume):
			return false
		AudioDirector.play_sfx(cursor_move_sfx)
		return true
	if opt_id == "sfx_volume":
		var prev := AudioDirector.sfx_volume
		AudioDirector.adjust_sfx_volume(float(dx) * 0.1)
		if is_equal_approx(prev, AudioDirector.sfx_volume):
			return false
		AudioDirector.play_sfx(choice_confirm_sfx, 10)
		return true
	if is_repeat:
		return false
	if opt_id == "battle_msg_speed":
		var cnt := BattleSystem.BATTLE_MSG_SPEED_LABELS.size()
		BattleSystem.battle_message_speed = (BattleSystem.battle_message_speed + dx + cnt) % cnt
		AudioDirector.play_sfx(choice_confirm_sfx, 10)
		return true
	if opt_id == "audio":
		AudioDirector.set_audio_enabled(not AudioDirector.audio_enabled)
		AudioDirector.play_sfx(choice_confirm_sfx, 10)
		return true
	if opt_id == "touch_controls":
		TouchControls.cycle_display_mode(dx)
		AudioDirector.play_sfx(choice_confirm_sfx, 10)
		return true
	return false


func _step_two_col_page_or_col(cur: int, dx: int, list_len: int, page_size: int, force_page: bool) -> int:
	if list_len <= 1:
		return 0
	if force_page:
		return clampi(cur + dx * page_size, 0, list_len - 1)
	if dx < 0:
		if (cur % 2) == 1:
			return cur - 1
		return maxi(0, cur - page_size)
	if dx > 0:
		if (cur % 2) == 0:
			return cur + 1 if (cur + 1) < list_len else cur
		return mini(list_len - 1, cur + page_size)
	return cur


func _step_menu_scroll_action(action: String, is_repeat: bool) -> bool:
	var dy := 1 if action == "ui_down" else (-1 if action == "ui_up" else 0)
	var dx := 1 if action == "ui_right" else (-1 if action == "ui_left" else 0)
	if dx == 0 and dy == 0:
		return false

	if _mode in ["save", "slot_picker"] or (_mode == "pause" and _slot_picker_active):
		if not _slot_picker_active or not _slot_picker_confirm.is_empty() or dy == 0:
			return false
		var slot_count := GameRegistry.get_save_slot_count()
		var next_slot := _step_index(_slot_picker_cursor, dy, slot_count, is_repeat)
		if is_repeat and next_slot == _slot_picker_cursor:
			return false
		_slot_picker_cursor = next_slot
		_slot_picker_msg = ""
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_slot_picker()
		return true

	if _mode == "debug":
		if _debug_ui != null:
			return bool(_debug_ui.call("step_scroll", action, is_repeat))
		return false

	if _mode == "title_settings":
		var opts := _get_title_settings_options()
		if dy != 0:
			var next_cur := _step_index(_title_settings_cur, dy, opts.size(), is_repeat)
			if is_repeat and next_cur == _title_settings_cur:
				return false
			_title_settings_cur = next_cur
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_title_settings()
			return true
		var opt_id := String(opts[clampi(_title_settings_cur, 0, opts.size() - 1)]["id"])
		if _adjust_pause_system_option(opt_id, dx, is_repeat):
			_render_title_settings()
			return true
		return false

	if _mode == "pause":
		if _pause_target_picking:
			var step_t := dy if dy != 0 else dx
			var pn := maxi(1, GameRegistry.party.size())
			var next_t := _step_index(_pause_target_cur, step_t, pn, is_repeat)
			if is_repeat and next_t == _pause_target_cur:
				return false
			_pause_target_cur = next_t
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_pause_menu()
			return true
		if _pause_tab == "equip":
			if _equip_stage == "hero":
				if dx != 0:
					return false
				var pn := GameRegistry.party.size()
				if pn <= 1:
					return false
				var next_h := _step_index(_pause_hero_idx, dy, pn, is_repeat)
				if is_repeat and next_h == _pause_hero_idx:
					return false
				_pause_hero_idx = next_h
				_pause_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_pause_menu()
				return true
			if _equip_stage == "slot":
				if dx != 0:
					return false
				var slots := _get_enabled_equip_slots()
				if slots.is_empty():
					return false
				var next_sl := _step_index(_equip_slot_cur, dy, slots.size(), is_repeat)
				if is_repeat and next_sl == _equip_slot_cur:
					return false
				_equip_slot_cur = next_sl
				_pause_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_pause_menu()
				return true
			# _equip_stage == "item"
			var entries := _get_equip_entries_for_slot(_selected_pause_hero(), _get_selected_equip_slot())
			if entries.is_empty():
				return false
			var next_ei := _pause_sub_cur
			if dx != 0:
				next_ei = clampi(_pause_sub_cur + dx * EQUIP_ITEM_VISIBLE_ROWS, 0, entries.size() - 1)
				if next_ei == _pause_sub_cur:
					return false
			else:
				next_ei = _step_index(_pause_sub_cur, dy, entries.size(), is_repeat)
				if is_repeat and next_ei == _pause_sub_cur:
					return false
			_pause_sub_cur = next_ei
			_pause_msg = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_pause_menu()
			return true
		if dx != 0:
			if _pause_tab in ["magic", "satk", "status"] and not GameRegistry.party.is_empty():
				if is_repeat:
					return false
				_pause_hero_idx = (_pause_hero_idx + dx + GameRegistry.party.size()) % GameRegistry.party.size()
				_pause_sub_cur = 0
				_pause_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_pause_menu()
				return true
			if _pause_tab == "item":
				var ilen := _pause_list_len()
				var next_i := _step_two_col_page_or_col(_pause_sub_cur, dx, ilen, ITEM_MENU_PAGE_SIZE, false)
				if next_i == _pause_sub_cur:
					return false
				_pause_sub_cur = next_i
				_pause_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_pause_menu()
				return true
			if _pause_tab == "system":
				var sopts := _get_system_menu_options()
				var s_id := String(sopts[clampi(_pause_sub_cur, 0, sopts.size() - 1)]["id"])
				if _adjust_pause_system_option(s_id, dx, is_repeat):
					_render_pause_menu()
					return true
				return false
			if _pause_tab == "main":
				if is_repeat:
					return false
				var tlen := _get_pause_tabs().size()
				_pause_main_cur = (_pause_main_cur + dx + tlen) % tlen
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_pause_menu()
				return true
			return false
		var max_len := _pause_list_len()
		if _pause_tab == "main":
			var next_m := _step_index(_pause_main_cur, dy, max_len, is_repeat)
			if is_repeat and next_m == _pause_main_cur:
				return false
			_pause_main_cur = next_m
		elif _pause_tab == "item":
			var step := 2 if max_len > 2 else 1
			var cand := _pause_sub_cur + dy * step
			if is_repeat:
				if cand < 0 or cand >= max_len:
					return false
			else:
				if cand >= max_len:
					cand = _pause_sub_cur % 2
					if cand >= max_len:
						cand = 0
				elif cand < 0:
					var col := _pause_sub_cur % 2
					var last_row := (max_len - 1) / 2
					cand = last_row * 2 + col
					if cand >= max_len:
						cand = max_len - 1
			_pause_sub_cur = cand
			_pause_msg = ""
		else:
			var next_s := _step_index(_pause_sub_cur, dy, max_len, is_repeat)
			if is_repeat and next_s == _pause_sub_cur:
				return false
			_pause_sub_cur = next_s
			_pause_msg = ""
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_pause_menu()
		return true

	if _mode == "shop":
		if _shop_mode == "item" and _shop_stage in ["buy_confirm", "sell_confirm"]:
			var prev_q := _shop_confirm_qty
			if dy != 0:
				var q_delta := -dy
				if is_repeat:
					_shop_confirm_qty = clampi(_shop_confirm_qty + q_delta, 1, _shop_confirm_max_qty)
				elif _shop_confirm_qty + q_delta > _shop_confirm_max_qty:
					_shop_confirm_qty = 1
				elif _shop_confirm_qty + q_delta < 1:
					_shop_confirm_qty = _shop_confirm_max_qty
				else:
					_shop_confirm_qty += q_delta
			elif dx != 0:
				var q_step := 10 if _shop_confirm_max_qty > 10 else 1
				_shop_confirm_qty = clampi(_shop_confirm_qty + dx * q_step, 1, _shop_confirm_max_qty)
			if is_repeat and _shop_confirm_qty == prev_q:
				return false
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_shop()
			return true
		if _shop_mode == "item" and _shop_stage == "root":
			if dx != 0 and not is_repeat:
				_shop_root_cur = 1 - _shop_root_cur
				_shop_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_shop()
				return true
			return false
		if dx != 0:
			if _shop_mode == "item" and _shop_stage == "sell":
				var sids := _get_sellable_inventory_ids()
				if sids.is_empty():
					return false
				var next_sc := _step_two_col_page_or_col(_shop_cursor, dx, sids.size(), ITEM_MENU_PAGE_SIZE, false)
				if next_sc == _shop_cursor:
					return false
				_shop_cursor = next_sc
				_shop_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_shop()
				return true
			if _shop_mode == "item" and _shop_stage == "buy":
				if _shop_items.is_empty():
					return false
				var next_bc := clampi(_shop_cursor + dx * ITEM_MENU_VISIBLE_ROWS, 0, _shop_items.size() - 1)
				if next_bc == _shop_cursor:
					return false
				_shop_cursor = next_bc
				_shop_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_shop()
				return true
			if is_repeat:
				return false
			if _shop_mode == "skill" and not GameRegistry.party.is_empty():
				_shop_hero_idx = (_shop_hero_idx + dx + GameRegistry.party.size()) % GameRegistry.party.size()
				_shop_msg = ""
			elif _shop_mode == "trade":
				var offers := _get_sellable_inventory_ids()
				if not offers.is_empty():
					_shop_trade_offer_idx = (_shop_trade_offer_idx + dx + offers.size()) % offers.size()
					_shop_msg = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_shop()
			return true
		var is_sell_view := (_shop_mode == "item" and _shop_stage == "sell")
		var list_len := _get_sellable_inventory_ids().size() if is_sell_view else _shop_items.size()
		if list_len <= 0:
			return false
		if is_sell_view and list_len > 2:
			var cand := _shop_cursor + dy * 2
			if is_repeat:
				if cand < 0 or cand >= list_len:
					return false
			else:
				if cand >= list_len:
					cand = _shop_cursor % 2
					if cand >= list_len:
						cand = 0
				elif cand < 0:
					var col := _shop_cursor % 2
					var last_row := (list_len - 1) / 2
					cand = last_row * 2 + col
					if cand >= list_len:
						cand = list_len - 1
			_shop_cursor = cand
		else:
			var next_c := _step_index(_shop_cursor, dy, list_len, is_repeat)
			if is_repeat and next_c == _shop_cursor:
				return false
			_shop_cursor = next_c
		_shop_msg = ""
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_shop()
		return true

	return false


func _handle_title_settings_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or GameRegistry.is_menu_action_pressed(event):
		AudioDirector.play_sfx(cancel_sfx, 10)
		_hide_menu_overlay()
		modal_closed.emit()
		return
	for act in ["ui_up", "ui_down", "ui_left", "ui_right"]:
		if event.is_action_pressed(act):
			_reset_scroll_hold(act)
			_step_menu_scroll_action(act, false)
			return
	if event.is_action_pressed("ui_accept"):
		var opts := _get_title_settings_options()
		var opt_id := String(opts[clampi(_title_settings_cur, 0, opts.size() - 1)]["id"])
		match opt_id:
			"music_volume":
				var next_m := 0.0 if AudioDirector.music_volume >= 0.99 else AudioDirector.music_volume + 0.1
				AudioDirector.set_music_volume(next_m)
				AudioDirector.play_sfx(cursor_move_sfx)
			"sfx_volume":
				var next_s := 0.0 if AudioDirector.sfx_volume >= 0.99 else AudioDirector.sfx_volume + 0.1
				AudioDirector.set_sfx_volume(next_s)
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
			"audio":
				AudioDirector.set_audio_enabled(not AudioDirector.audio_enabled)
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
			"battle_msg_speed":
				var cnt := BattleSystem.BATTLE_MSG_SPEED_LABELS.size()
				BattleSystem.battle_message_speed = (BattleSystem.battle_message_speed + 1) % cnt
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
			"touch_controls":
				TouchControls.cycle_display_mode(1)
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
			"back":
				AudioDirector.play_sfx(cancel_sfx, 10)
				_hide_menu_overlay()
				modal_closed.emit()
				return
		_render_title_settings()


func _handle_pause_input(event: InputEvent) -> void:
	if _slot_picker_active:
		await _handle_slot_picker_input(event)
		return

	if not _pause_confirm_kind.is_empty():
		if event.is_action_pressed("ui_cancel") or GameRegistry.is_menu_action_pressed(event):
			_resolve_pause_confirm(false)
		elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
			_pause_confirm_cur = 0
			AudioDirector.play_sfx(cursor_move_sfx, 10)
			_render_pause_menu()
		elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
			_pause_confirm_cur = 1
			AudioDirector.play_sfx(cursor_move_sfx, 10)
			_render_pause_menu()
		elif event.is_action_pressed("ui_accept"):
			_resolve_pause_confirm(_pause_confirm_cur == 0)
		return

	if _pause_target_picking:
		if event.is_action_pressed("ui_cancel") or GameRegistry.is_menu_action_pressed(event):
			_pause_target_picking = false
			_pause_msg = ""
			AudioDirector.play_sfx(cancel_sfx, 10)
			_render_pause_menu()
		elif event.is_action_pressed("ui_up") or event.is_action_pressed("ui_left"):
			var act := "ui_up" if event.is_action_pressed("ui_up") else "ui_left"
			_reset_scroll_hold(act)
			_step_menu_scroll_action(act, false)
		elif event.is_action_pressed("ui_down") or event.is_action_pressed("ui_right"):
			var act := "ui_down" if event.is_action_pressed("ui_down") else "ui_right"
			_reset_scroll_hold(act)
			_step_menu_scroll_action(act, false)
		elif event.is_action_pressed("ui_accept"):
			_confirm_pause_target_choice()
			_render_pause_menu()
		return

	if event.is_action_pressed("ui_cancel") or GameRegistry.is_menu_action_pressed(event):
		if _pause_tab == "equip":
			if _equip_stage == "item":
				_equip_stage = "slot"
				_pause_msg = ""
			elif _equip_stage == "slot" and GameRegistry.party.size() > 1:
				_equip_stage = "hero"
				_pause_msg = ""
			else:
				_pause_tab = "main"
				_pause_msg = ""
			AudioDirector.play_sfx(cancel_sfx, 10)
			_render_pause_menu()
		elif _pause_tab != "main":
			_pause_tab = "main"
			_pause_msg = ""
			_pause_target_picking = false
			AudioDirector.play_sfx(cancel_sfx, 10)
			_render_pause_menu()
		else:
			AudioDirector.play_sfx(cancel_sfx, 10)
			_hide_menu_overlay()
			modal_closed.emit()
		return

	if _pause_tab == "equip":
		if GameRegistry.is_drop_action_pressed(event):
			if _equip_stage in ["slot", "item"]:
				var sel_slot := _get_selected_equip_slot()
				var hero := _selected_pause_hero()
				var eq: Dictionary = hero.get("equip", {})
				var old_id := int(eq.get(sel_slot, 0)) if not sel_slot.is_empty() else 0
				if sel_slot.is_empty() or old_id <= 0:
					_pause_msg = "Slot is already empty."
					AudioDirector.play_sfx(error_sfx, 10)
				elif GameRegistry.is_slot_cursed(hero, sel_slot):
					_pause_msg = "Item is cursed!"
					AudioDirector.play_sfx(error_sfx, 10)
				elif GameRegistry.unequip_slot_on_hero(_pause_hero_idx, sel_slot):
					var old_name := String(GameRegistry.items_by_id.get(old_id, {}).get("name", ""))
					_pause_msg = "Unequipped %s." % old_name
					if _equip_stage == "item":
						_equip_stage = "slot"
					AudioDirector.play_sfx(choice_confirm_sfx, 10)
				else:
					_pause_msg = "Cannot unequip!"
					AudioDirector.play_sfx(error_sfx, 10)
				_render_pause_menu()
			return
		if _equip_stage == "slot" and GameRegistry.party.size() > 1:
			if GameRegistry.is_l1_action_pressed(event):
				_pause_hero_idx = (_pause_hero_idx - 1 + GameRegistry.party.size()) % GameRegistry.party.size()
				_pause_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_pause_menu()
				return
			elif GameRegistry.is_r1_action_pressed(event):
				_pause_hero_idx = (_pause_hero_idx + 1) % GameRegistry.party.size()
				_pause_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_pause_menu()
				return
		elif _equip_stage == "item":
			var elen := _get_equip_entries_for_slot(_selected_pause_hero(), _get_selected_equip_slot()).size()
			if GameRegistry.is_l1_action_pressed(event):
				var next_el := clampi(_pause_sub_cur - EQUIP_ITEM_VISIBLE_ROWS, 0, maxi(0, elen - 1))
				if next_el != _pause_sub_cur:
					_pause_sub_cur = next_el
					_pause_msg = ""
					AudioDirector.play_sfx(cursor_move_sfx)
					_render_pause_menu()
				return
			elif GameRegistry.is_r1_action_pressed(event):
				var next_er := clampi(_pause_sub_cur + EQUIP_ITEM_VISIBLE_ROWS, 0, maxi(0, elen - 1))
				if next_er != _pause_sub_cur:
					_pause_sub_cur = next_er
					_pause_msg = ""
					AudioDirector.play_sfx(cursor_move_sfx)
					_render_pause_menu()
				return

	if _pause_tab == "item":
		if GameRegistry.is_drop_action_pressed(event):
			var ids := GameRegistry.get_inventory_and_equipped_ids()
			if not ids.is_empty():
				var iid := ids[clampi(_pause_sub_cur, 0, ids.size() - 1)]
				var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
				if GameRegistry.get_item_count(iid) <= 0:
					_pause_msg = "Unequip before dropping!"
					AudioDirector.play_sfx(error_sfx, 10)
				elif bool(it.get("can_drop", true)):
					_pause_confirm_kind = "drop_item"
					_pause_confirm_item_id = iid
					_pause_confirm_cur = 1
					_pause_msg = ""
					AudioDirector.play_sfx(choice_confirm_sfx, 10)
				else:
					_pause_msg = "Cannot drop this item!"
					AudioDirector.play_sfx(error_sfx, 10)
				_render_pause_menu()
			return
		elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_S or event.keycode == KEY_TAB):
			_pause_sub_cur = 0
			_pause_msg = "Inventory sorted."
			_render_pause_menu()
			return
		elif GameRegistry.is_l1_action_pressed(event):
			var ilen_l := _pause_list_len()
			var next_l := _step_two_col_page_or_col(_pause_sub_cur, -1, ilen_l, ITEM_MENU_PAGE_SIZE, true)
			if next_l != _pause_sub_cur:
				_pause_sub_cur = next_l
				_pause_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_pause_menu()
			return
		elif GameRegistry.is_r1_action_pressed(event):
			var ilen_r := _pause_list_len()
			var next_r := _step_two_col_page_or_col(_pause_sub_cur, 1, ilen_r, ITEM_MENU_PAGE_SIZE, true)
			if next_r != _pause_sub_cur:
				_pause_sub_cur = next_r
				_pause_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_pause_menu()
			return

	if _pause_tab in ["magic", "satk", "status"] and GameRegistry.party.size() > 1:
		if GameRegistry.is_l1_action_pressed(event):
			_step_menu_scroll_action("ui_left", false)
			return
		elif GameRegistry.is_r1_action_pressed(event):
			_step_menu_scroll_action("ui_right", false)
			return

	for act in ["ui_left", "ui_right", "ui_up", "ui_down"]:
		if event.is_action_pressed(act):
			_reset_scroll_hold(act)
			_step_menu_scroll_action(act, false)
			return

	if event.is_action_pressed("ui_accept"):
		await _confirm_pause_action()
		if _mode == "pause" and not _slot_picker_active:
			_render_pause_menu()


func _pause_list_len() -> int:
	match _pause_tab:
		"main":
			return _get_pause_tabs().size()
		"item":
			return maxi(1, GameRegistry.get_inventory_and_equipped_ids().size())
		"magic":
			return maxi(1, _get_pause_spell_ids(_selected_pause_hero(), false).size())
		"satk":
			return maxi(1, _get_pause_spell_ids(_selected_pause_hero(), true).size())
		"equip":
			if _equip_stage == "hero":
				return maxi(1, GameRegistry.party.size())
			if _equip_stage == "slot":
				return maxi(1, _get_enabled_equip_slots().size())
			return maxi(1, _get_equip_entries_for_slot(_selected_pause_hero(), _get_selected_equip_slot()).size())
		"system":
			return maxi(1, _get_system_menu_options().size())
	return 1


func _did_item_break(brk_res: Dictionary) -> bool:
	return bool(brk_res.get("broke", false)) or (bool(brk_res.get("removed_from_equip", false)) and bool(brk_res.get("consumed", false)))


func _confirm_pause_action() -> void:
	if _pause_tab == "main":
		var tabs := _get_pause_tabs()
		_pause_tab = String(tabs[_pause_main_cur % tabs.size()][0])
		_pause_sub_cur = 0
		_pause_msg = ""
		if _pause_tab == "equip":
			_equip_stage = "hero" if GameRegistry.party.size() > 1 else "slot"
			_equip_slot_cur = 0
			_pause_hero_idx = clampi(_pause_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1))
		AudioDirector.play_sfx(choice_confirm_sfx)
		return
	if _pause_tab == "item":
		var ids := GameRegistry.get_inventory_and_equipped_ids()
		if ids.is_empty():
			return
		var iid := ids[clampi(_pause_sub_cur, 0, ids.size() - 1)]
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		var eq_hero_idx := _find_equipped_hero_idx_for_item(iid) if GameRegistry.get_item_count(iid) <= 0 else -1
		var ev_idx := EventDirector.find_use_item_event_index(PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing, iid)
		if ev_idx >= 0:
			AudioDirector.play_sfx(choice_confirm_sfx, 10)
			var brk_res := GameRegistry.roll_item_break(iid, eq_hero_idx)
			var did_break := _did_item_break(brk_res)
			_deferred_field_item_use = {
				"kind": "event",
				"ev_idx": ev_idx,
				"player_facing": PartyCaterpillar.leader_facing,
				"broken_item_name": String(it.get("name", "Item")) if did_break else "",
			}
			_hide_menu_overlay()
			modal_closed.emit()
			return
		var itype := int(it.get("item_type", 0))
		if itype == 10 or itype == 7:
			if GameRegistry.party.size() > 1:
				_pause_target_picking = true
				_pause_target_cur = clampi(_pause_hero_idx, 0, GameRegistry.party.size() - 1)
				_pause_target_kind = "item"
				_pause_target_id = iid
				_pause_target_eq_hero_idx = eq_hero_idx
				_pause_msg = ""
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
				return
			_apply_pause_item_on_hero(iid, 0, eq_hero_idx)
		elif int(it.get("attached_magic_id", 0)) > 0:
			var mag_id := int(it.get("attached_magic_id", 0))
			var mg: Dictionary = GameRegistry.magics_by_id.get(mag_id, {})
			var eff := int(mg.get("effect_id", 0))
			var rng := int(mg.get("range", 0))
			if eff == 31 and not GameRegistry.prohibit_escape:
				var minfo := GameRegistry.get_map_info(GameRegistry.current_map_id)
				var ex := int(minfo.get("escape_x", -1))
				var ey := int(minfo.get("escape_y", -1))
				if ex >= 0 and ey >= 0:
					var brk_res := GameRegistry.roll_item_break(iid, eq_hero_idx)
					var did_break := _did_item_break(brk_res)
					_deferred_field_item_use = {
						"kind": "escape",
						"map_id": GameRegistry.current_map_id,
						"tile": Vector2i(ex, ey),
						"broken_item_name": String(it.get("name", "Item")) if did_break else "",
					}
					_hide_menu_overlay()
					modal_closed.emit()
					return
			if eff in [2, 3, 4, 5, 6, 7, 8, 10, 11, 36]:
				if rng == 0 and GameRegistry.party.size() > 1:
					_pause_target_picking = true
					_pause_target_cur = clampi(_pause_hero_idx, 0, GameRegistry.party.size() - 1)
					_pause_target_kind = "item"
					_pause_target_id = iid
					_pause_target_eq_hero_idx = eq_hero_idx
					_pause_msg = ""
					AudioDirector.play_sfx(choice_confirm_sfx, 10)
					return
				_apply_pause_item_on_hero(iid, clampi(_pause_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1)), eq_hero_idx)
			else:
				_pause_msg = "Use %s in battle." % String(it.get("name", ""))
				AudioDirector.play_sfx(error_sfx, 10)
		else:
			_pause_msg = "Used %s, nothing happened." % String(it.get("name", ""))
		var next_ids := GameRegistry.get_inventory_and_equipped_ids()
		_pause_sub_cur = clampi(_pause_sub_cur, 0, maxi(0, next_ids.size() - 1))
	elif _pause_tab in ["magic", "satk"]:
		var h := _selected_pause_hero()
		var mgs := _get_pause_spell_ids(h, _pause_tab == "satk")
		if mgs.is_empty():
			return
		var mid := mgs[clampi(_pause_sub_cur, 0, mgs.size() - 1)]
		var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
		var eff := int(mg.get("effect_id", 0))
		var rng := int(mg.get("range", 0))
		var cost := int(mg.get("mp_cost", 0))
		if not bool(mg.get("is_special_attack", false)) and GameRegistry.hero_has_ability(h, GameRegistry.ABILITY_HALF_MP_COST):
			cost = maxi(1, cost / 2) if cost > 0 else 0
		if eff == 31 and not GameRegistry.prohibit_escape:
			var minfo := GameRegistry.get_map_info(GameRegistry.current_map_id)
			var ex := int(minfo.get("escape_x", -1))
			var ey := int(minfo.get("escape_y", -1))
			if ex >= 0 and ey >= 0:
				_hide_menu_overlay()
				modal_closed.emit()
				await MapDirector.change_map(GameRegistry.current_map_id, Vector2i(ex, ey), 0)
				return
		if eff in [2, 3, 4, 5, 6, 7, 8, 10, 11, 36] and int(h.get("mp", 0)) >= cost:
			if rng == 0 and GameRegistry.party.size() > 1:
				_pause_target_picking = true
				_pause_target_cur = clampi(_pause_hero_idx, 0, GameRegistry.party.size() - 1)
				_pause_target_kind = _pause_tab
				_pause_target_id = mid
				_pause_target_eq_hero_idx = -1
				_pause_msg = ""
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
				return
			_apply_pause_magic_on_hero(mid, clampi(_pause_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1)))
		else:
			_pause_msg = "Cannot use right now."
			AudioDirector.play_sfx(error_sfx, 10)
	elif _pause_tab == "equip":
		if _equip_stage == "hero":
			_equip_stage = "slot"
			_equip_slot_cur = 0
			_pause_msg = ""
			AudioDirector.play_sfx(choice_confirm_sfx, 10)
			return
		if _equip_stage == "slot":
			if _get_enabled_equip_slots().is_empty():
				_pause_msg = "Equipment slots disabled!"
				AudioDirector.play_sfx(error_sfx, 10)
				return
			_equip_stage = "item"
			_pause_sub_cur = 0
			_pause_msg = ""
			AudioDirector.play_sfx(choice_confirm_sfx, 10)
			return
		var hero := _selected_pause_hero()
		var sel_slot := _get_selected_equip_slot()
		var entries := _get_equip_entries_for_slot(hero, sel_slot)
		if entries.is_empty():
			return
		var entry: Dictionary = entries[clampi(_pause_sub_cur, 0, entries.size() - 1)]
		_apply_equip_to_slot(int(entry["item_id"]), sel_slot)
	elif _pause_tab == "system":
		var opts := _get_system_menu_options()
		var opt_id := String(opts[clampi(_pause_sub_cur, 0, opts.size() - 1)]["id"])
		match opt_id:
			"save":
				var dlg := await _try_delegate_save_load("save", "pause")
				if bool(dlg["handled"]):
					return
				if bool(dlg["claimed"]):
					await _custom_save_load_finished
					return
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
				_open_slot_picker("pause_save")
			"load":
				var dlg := await _try_delegate_save_load("load", "pause")
				if bool(dlg["handled"]):
					return
				if bool(dlg["claimed"]):
					await _custom_save_load_finished
					return
				if GameRegistry.has_any_save():
					AudioDirector.play_sfx(choice_confirm_sfx, 10)
					_open_slot_picker("pause_load")
				else:
					_pause_msg = "No save file found."
					AudioDirector.play_sfx(error_sfx, 10)
			"battle_msg_speed":
				var cnt := BattleSystem.BATTLE_MSG_SPEED_LABELS.size()
				BattleSystem.battle_message_speed = (BattleSystem.battle_message_speed + 1) % cnt
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
			"music_volume":
				var next_m := 0.0 if AudioDirector.music_volume >= 0.99 else AudioDirector.music_volume + 0.1
				AudioDirector.set_music_volume(next_m)
				AudioDirector.play_sfx(cursor_move_sfx)
			"sfx_volume":
				var next_s := 0.0 if AudioDirector.sfx_volume >= 0.99 else AudioDirector.sfx_volume + 0.1
				AudioDirector.set_sfx_volume(next_s)
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
			"audio":
				AudioDirector.set_audio_enabled(not AudioDirector.audio_enabled)
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
			"touch_controls":
				TouchControls.cycle_display_mode(1)
				AudioDirector.play_sfx(choice_confirm_sfx, 10)
			"playtest_debug":
				if _debug_ui != null:
					_debug_from_pause = true
					_mode = "debug"
					_debug_ui.call("prepare_open", "pause")
					AudioDirector.play_sfx(choice_confirm_sfx, 10)
					_debug_ui.call("render")
					return
			"encounters":
				GameRegistry.set_debug_encounters_override(not GameRegistry.are_encounters_active())
			"title":
				_pause_confirm_kind = "return_title"
				_pause_confirm_cur = 1
				_pause_msg = ""
				AudioDirector.play_sfx(choice_confirm_sfx, 10)


func _resolve_pause_confirm(confirmed: bool) -> void:
	var kind := _pause_confirm_kind
	var iid := _pause_confirm_item_id
	_pause_confirm_kind = ""
	_pause_confirm_cur = 1
	_pause_confirm_item_id = 0
	if not confirmed:
		AudioDirector.play_sfx(cancel_sfx, 10)
		_render_pause_menu()
		return
	if kind == "return_title":
		AudioDirector.play_sfx(choice_confirm_sfx, 10)
		AudioDirector.clear_menu_bgm_pause()
		_hide_menu_overlay()
		modal_closed.emit()
		MapDirector.return_to_title()
	elif kind == "drop_item":
		if GameRegistry.get_item_count(iid) > 0:
			var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
			GameRegistry.add_item(iid, -1)
			_pause_msg = "Dropped %s." % String(it.get("name", ""))
			AudioDirector.play_sfx(choice_confirm_sfx, 10)
			var next_len := GameRegistry.get_inventory_and_equipped_ids().size()
			_pause_sub_cur = clampi(_pause_sub_cur, 0, maxi(0, next_len - 1))
		_render_pause_menu()


func _confirm_pause_target_choice() -> void:
	_pause_target_picking = false
	if GameRegistry.party.is_empty():
		return
	var target_idx := clampi(_pause_target_cur, 0, GameRegistry.party.size() - 1)
	if _pause_target_kind == "item":
		_apply_pause_item_on_hero(_pause_target_id, target_idx, _pause_target_eq_hero_idx)
		var next_ids := GameRegistry.get_inventory_and_equipped_ids()
		_pause_sub_cur = clampi(_pause_sub_cur, 0, maxi(0, next_ids.size() - 1))
	elif _pause_target_kind in ["magic", "satk"]:
		_apply_pause_magic_on_hero(_pause_target_id, target_idx)


func _apply_pause_item_on_hero(iid: int, hero_idx: int, eq_hero_idx: int) -> void:
	if hero_idx < 0 or hero_idx >= GameRegistry.party.size():
		return
	var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
	if it.is_empty():
		return
	var target_hero: Dictionary = GameRegistry.party[hero_idx]
	var tname := String(target_hero.get("name", "Hero"))
	var iname := String(it.get("name", "Item"))
	var itype := int(it.get("item_type", 0))
	if itype == 10:
		var s_idx := int(it.get("sub_type", 0))
		var skeys: Array[String] = ["str", "def", "maxHp", "maxMp", "agi", "luck", "mdef", "exp"]
		var term_keys: Array[String] = ["str", "def", "sta", "int", "agi", "luck", "m_def", "exp"]
		var term_fallbacks: Array[String] = ["STR", "DEF", "STA", "INT", "AGI", "Luck", "M DEF", "EXP"]
		var clamped_idx := clampi(s_idx, 0, skeys.size() - 1)
		var sname: String = skeys[clamped_idx]
		var slabel := GameRegistry.get_term(term_keys[clamped_idx], term_fallbacks[clamped_idx])
		var delta := int(it.get("power", 0))
		GameRegistry.change_hero_stat(int(target_hero.get("id", 1)), sname, delta)
		var brk_res := GameRegistry.roll_item_break(iid, eq_hero_idx)
		var did_break := _did_item_break(brk_res)
		if did_break and show_field_item_break_message:
			_pause_msg = "%s Was Broken! (%s %s %s)" % [iname, tname, slabel, _format_signed_delta(delta)]
			AudioDirector.play_sfx(item_break_sfx, 10)
		else:
			_pause_msg = "%s used %s: %s %s!" % [tname, iname, slabel, _format_signed_delta(delta)]
			AudioDirector.play_sfx(choice_confirm_sfx, 10) if delta >= 0 else AudioDirector.play_sfx(error_sfx, 10)
	elif itype == 7:
		var brk_res := GameRegistry.roll_item_break(iid, eq_hero_idx)
		var did_break := _did_item_break(brk_res)
		var pwr := int(it.get("power", 0))
		var pwr_str := _format_signed_delta(pwr)
		var sub := int(it.get("sub_type", 0))
		var eff_brief := ""
		if sub == 1:
			GameRegistry.change_hero_mp(hero_idx, pwr)
			eff_brief = "%s %s" % [GameRegistry.get_term("mp", "MP"), pwr_str]
			_pause_msg = "%s used %s: %s!" % [tname, iname, eff_brief]
		elif sub in [2, 3, 4, 5, 6, 7, 9]:
			var mask := GameRegistry.get_medicine_cure_mask(sub)
			GameRegistry.cure_hero_status(hero_idx, mask)
			eff_brief = GameRegistry.get_medicine_status_label(sub)
			_pause_msg = "%s used %s: %s!" % [tname, iname, eff_brief]
		elif sub == 8:
			GameRegistry.revive_hero(hero_idx, pwr)
			eff_brief = "Revived"
			_pause_msg = "%s used %s: Revived!" % [tname, iname]
		else:
			GameRegistry.change_hero_hp(hero_idx, pwr)
			eff_brief = "%s %s" % [GameRegistry.get_term("hp", "HP"), pwr_str]
			_pause_msg = "%s used %s: %s!" % [tname, iname, eff_brief]
		if did_break and show_field_item_break_message:
			_pause_msg = "%s Was Broken! (%s %s)" % [iname, tname, eff_brief]
			AudioDirector.play_sfx(item_break_sfx, 10)
		else:
			AudioDirector.play_sfx(choice_confirm_sfx, 10) if pwr >= 0 else AudioDirector.play_sfx(error_sfx, 10)
	elif int(it.get("attached_magic_id", 0)) > 0:
		var mag_id := int(it.get("attached_magic_id", 0))
		var mg: Dictionary = GameRegistry.magics_by_id.get(mag_id, {})
		var eff := int(mg.get("effect_id", 0))
		var rng := int(mg.get("range", 0))
		var target_all := (rng >= 1)
		if eff in [3, 4, 5, 6, 7, 8, 11]:
			var cmask := GameRegistry.get_magic_cure_mask(eff)
			if target_all:
				GameRegistry.cure_party_status(cmask)
			else:
				GameRegistry.cure_hero_status(hero_idx, cmask)
		if eff in [10, 11]:
			if target_all:
				GameRegistry.revive_and_restore_party()
			else:
				GameRegistry.revive_hero(hero_idx)
		elif eff == 36:
			var mp_amt := maxi(1, int(mg.get("power", 10)))
			if target_all:
				GameRegistry.change_party_mp(mp_amt)
			else:
				GameRegistry.change_hero_mp(hero_idx, mp_amt)
		elif eff == 2:
			var hp_amt := maxi(10, int(mg.get("power", 25)))
			if target_all:
				GameRegistry.change_party_hp(hp_amt)
			else:
				GameRegistry.change_hero_hp(hero_idx, hp_amt)
		var brk_res := GameRegistry.roll_item_break(iid, eq_hero_idx)
		var did_break := _did_item_break(brk_res)
		if did_break and show_field_item_break_message:
			_pause_msg = "%s Was Broken! (%s: %s)" % [iname, tname, String(mg.get("name", ""))]
			AudioDirector.play_sfx(item_break_sfx, 10)
		else:
			_pause_msg = "%s used %s (%s)!" % [tname, iname, String(mg.get("name", ""))]
			AudioDirector.play_sfx(choice_confirm_sfx, 10)


func _apply_pause_magic_on_hero(mid: int, target_idx: int) -> void:
	var caster := _selected_pause_hero()
	if caster.is_empty() or target_idx < 0 or target_idx >= GameRegistry.party.size():
		return
	var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
	if mg.is_empty():
		return
	var eff := int(mg.get("effect_id", 0))
	var rng := int(mg.get("range", 0))
	var cost := int(mg.get("mp_cost", 0))
	if not bool(mg.get("is_special_attack", false)) and GameRegistry.hero_has_ability(caster, GameRegistry.ABILITY_HALF_MP_COST):
		cost = maxi(1, cost / 2) if cost > 0 else 0
	if int(caster.get("mp", 0)) < cost:
		_pause_msg = "Cannot use right now."
		AudioDirector.play_sfx(error_sfx, 10)
		return
	caster["mp"] = int(caster["mp"]) - cost
	var target_all := (rng >= 1)
	if eff in [3, 4, 5, 6, 7, 8, 11]:
		var cmask := GameRegistry.get_magic_cure_mask(eff)
		if target_all:
			GameRegistry.cure_party_status(cmask)
		else:
			GameRegistry.cure_hero_status(target_idx, cmask)
	if eff in [10, 11]:
		if target_all:
			GameRegistry.revive_and_restore_party()
		else:
			GameRegistry.revive_hero(target_idx)
	elif eff == 36:
		var mp_amt := maxi(1, int(mg.get("power", 10)))
		if target_all:
			GameRegistry.change_party_mp(mp_amt)
		else:
			GameRegistry.change_hero_mp(target_idx, mp_amt)
	elif eff == 2:
		var hp_amt := maxi(10, int(mg.get("power", 25)))
		if target_all:
			GameRegistry.change_party_hp(hp_amt)
		else:
			GameRegistry.change_hero_hp(target_idx, hp_amt)
	var tname := "Party" if target_all else String(GameRegistry.party[target_idx].get("name", "Hero"))
	_pause_msg = "Cast %s on %s!" % [String(mg.get("name", "")), tname]
	AudioDirector.play_sfx(choice_confirm_sfx, 10)


func _apply_equip_to_slot(item_id: int, slot: String) -> void:
	var hero := _selected_pause_hero()
	var it: Dictionary = GameRegistry.items_by_id.get(item_id, {})
	if GameRegistry.get_item_count(item_id) <= 0:
		_pause_msg = "Already equipped! (No spare copy)"
		AudioDirector.play_sfx(error_sfx, 10)
		return
	if not GameRegistry.can_hero_equip(hero, it):
		_pause_msg = "Cannot equip that item!"
		AudioDirector.play_sfx(error_sfx, 10)
		return
	if GameRegistry.is_slot_cursed(hero, slot):
		_pause_msg = "Slot item is cursed!"
		AudioDirector.play_sfx(error_sfx, 10)
		return
	var eq: Dictionary = hero.get("equip", {})
	var old_id := int(eq.get(slot, 0))
	if old_id == item_id:
		_pause_msg = "Already in %s!" % _format_equip_slot_label(slot)
		AudioDirector.play_sfx(error_sfx, 10)
		return
	if GameRegistry.equip_item_on_hero(_pause_hero_idx, item_id, slot, false):
		_pause_msg = "Equipped %s (%s)!" % [String(it.get("name", "")), _format_equip_slot_label(slot)]
		_equip_stage = "slot"
		AudioDirector.play_sfx(choice_confirm_sfx, 10)
	else:
		_pause_msg = "Cannot equip that item!"
		AudioDirector.play_sfx(error_sfx, 10)


func _handle_shop_input(event: InputEvent) -> void:
	if _shop_mode == "item" and _shop_stage in ["buy_confirm", "sell_confirm"]:
		if event.is_action_pressed("ui_cancel"):
			_shop_stage = "buy" if _shop_stage == "buy_confirm" else "sell"
			_shop_msg = ""
			AudioDirector.play_sfx(cancel_sfx, 10)
			_render_shop()
			return
		for act in ["ui_up", "ui_down", "ui_left", "ui_right"]:
			if event.is_action_pressed(act):
				_reset_scroll_hold(act)
				_step_menu_scroll_action(act, false)
				return
		if event.is_action_pressed("ui_accept"):
			_confirm_shop_action()
			_render_shop()
		return

	if _shop_mode == "item" and _shop_stage == "root":
		if event.is_action_pressed("ui_cancel"):
			AudioDirector.play_sfx(cancel_sfx, 10)
			_hide_menu_overlay()
			modal_closed.emit()
		elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
			var act := "ui_right" if event.is_action_pressed("ui_right") else "ui_left"
			_reset_scroll_hold(act)
			_step_menu_scroll_action(act, false)
		elif event.is_action_pressed("ui_accept"):
			_shop_stage = "sell" if _shop_root_cur == 1 else "buy"
			_shop_sell_tab = (_shop_stage == "sell")
			_shop_cursor = 0
			_shop_msg = ""
			AudioDirector.play_sfx(choice_confirm_sfx, 10)
			_render_shop()
		return

	if event.is_action_pressed("ui_cancel"):
		AudioDirector.play_sfx(cancel_sfx, 10)
		if _shop_mode == "item" and _shop_stage != "root":
			_shop_stage = "root"
			_shop_sell_tab = false
			_shop_cursor = 0
			_shop_msg = ""
			_render_shop()
		else:
			_hide_menu_overlay()
			modal_closed.emit()
		return

	if _shop_mode == "skill" and GameRegistry.party.size() > 1:
		if GameRegistry.is_l1_action_pressed(event):
			_step_menu_scroll_action("ui_left", false)
			return
		elif GameRegistry.is_r1_action_pressed(event):
			_step_menu_scroll_action("ui_right", false)
			return
	elif _shop_mode == "item" and _shop_stage in ["buy", "sell"]:
		var shop_len := _get_sellable_inventory_ids().size() if _shop_stage == "sell" else _shop_items.size()
		if GameRegistry.is_l1_action_pressed(event):
			var next_sl := _step_two_col_page_or_col(_shop_cursor, -1, shop_len, ITEM_MENU_PAGE_SIZE, true) if _shop_stage == "sell" else clampi(_shop_cursor - ITEM_MENU_VISIBLE_ROWS, 0, maxi(0, shop_len - 1))
			if next_sl != _shop_cursor:
				_shop_cursor = next_sl
				_shop_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_shop()
			return
		elif GameRegistry.is_r1_action_pressed(event):
			var next_sr := _step_two_col_page_or_col(_shop_cursor, 1, shop_len, ITEM_MENU_PAGE_SIZE, true) if _shop_stage == "sell" else clampi(_shop_cursor + ITEM_MENU_VISIBLE_ROWS, 0, maxi(0, shop_len - 1))
			if next_sr != _shop_cursor:
				_shop_cursor = next_sr
				_shop_msg = ""
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_shop()
			return

	for act in ["ui_left", "ui_right", "ui_up", "ui_down"]:
		if event.is_action_pressed(act):
			_reset_scroll_hold(act)
			_step_menu_scroll_action(act, false)
			return

	var is_sell_view := (_shop_mode == "item" and _shop_stage == "sell")
	var list_len := _get_sellable_inventory_ids().size() if is_sell_view else _shop_items.size()
	if list_len <= 0:
		return

	if event.is_action_pressed("ui_accept"):
		if _shop_mode == "item" and _shop_stage == "buy":
			var buy_iid := _shop_items[clampi(_shop_cursor, 0, _shop_items.size() - 1)]
			var bit: Dictionary = GameRegistry.items_by_id.get(buy_iid, {})
			var unit_price := int(bit.get("price", 0))
			if GameRegistry.currency < unit_price:
				_shop_msg = "Not enough %s!" % GameRegistry.get_term("currency", "Gold")
				AudioDirector.play_sfx(error_sfx, 10)
			else:
				var max_stack_room := maxi(0, GameRegistry.max_inventory_stack - GameRegistry.get_item_count(buy_iid))
				if max_stack_room <= 0:
					_shop_msg = "Inventory full!"
					AudioDirector.play_sfx(error_sfx, 10)
				else:
					var max_afford := (GameRegistry.currency / unit_price) if unit_price > 0 else 99
					_shop_confirm_max_qty = maxi(1, mini(max_stack_room, max_afford))
					_shop_confirm_item_id = buy_iid
					_shop_confirm_qty = 1
					_shop_stage = "buy_confirm"
					_shop_msg = ""
					AudioDirector.play_sfx(choice_confirm_sfx, 10)
			_render_shop()
			return
		elif _shop_mode == "item" and _shop_stage == "sell":
			var sids := _get_sellable_inventory_ids()
			if not sids.is_empty():
				var sell_iid := sids[clampi(_shop_cursor, 0, sids.size() - 1)]
				var owned := GameRegistry.get_item_count(sell_iid)
				if owned > 0:
					_shop_confirm_item_id = sell_iid
					_shop_confirm_qty = 1
					_shop_confirm_max_qty = owned
					_shop_stage = "sell_confirm"
					_shop_msg = ""
					AudioDirector.play_sfx(choice_confirm_sfx, 10)
			_render_shop()
			return
		_confirm_shop_action()
		_render_shop()


func _confirm_shop_action() -> void:
	if _shop_mode == "skill":
		var sid := _shop_items[clampi(_shop_cursor, 0, _shop_items.size() - 1)]
		var hero := GameRegistry.party[clampi(_shop_hero_idx, 0, maxi(0, GameRegistry.party.size() - 1))] if not GameRegistry.party.is_empty() else {}
		if GameRegistry.can_hero_change_skill(hero, sid):
			var sk: Dictionary = GameRegistry.classes_by_id.get(sid, {})
			GameRegistry.change_hero_skill(int(hero.get("id", 1)), sid)
			var req_item := int(sk.get("req_item_id", 0))
			var did_break := false
			var rit_name := ""
			if req_item > 0:
				var eq_hi := _find_equipped_hero_idx_for_item(req_item) if GameRegistry.get_item_count(req_item) <= 0 else -1
				var brk_res := GameRegistry.roll_item_break(req_item, eq_hi)
				did_break = _did_item_break(brk_res)
				rit_name = String(GameRegistry.items_by_id.get(req_item, {}).get("name", "Item"))
			if did_break and show_field_item_break_message:
				_shop_msg = "%s Was Broken! (%s learned %s)" % [rit_name, String(hero.get("name", "")), String(sk.get("name", ""))]
				AudioDirector.play_sfx(item_break_sfx, 10)
			else:
				_shop_msg = "%s learned %s!" % [String(hero.get("name", "")), String(sk.get("name", ""))]
				AudioDirector.play_sfx(shop_transaction_sfx, 10)
		else:
			_shop_msg = "Requirements not met."
			AudioDirector.play_sfx(error_sfx, 10)
		return

	if _shop_mode == "item" and _shop_stage in ["sell", "sell_confirm"]:
		var sids := _get_sellable_inventory_ids()
		if sids.is_empty():
			_shop_stage = "sell"
			return
		var iid := _shop_confirm_item_id if (_shop_stage == "sell_confirm" and _shop_confirm_item_id > 0) else sids[clampi(_shop_cursor, 0, sids.size() - 1)]
		var owned := GameRegistry.get_item_count(iid)
		if owned <= 0:
			_shop_stage = "sell"
			return
		var qty := clampi(_shop_confirm_qty, 1, owned) if _shop_stage == "sell_confirm" else 1
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		var sname := String(it.get("name", ""))
		GameRegistry.add_item(iid, -qty)
		GameRegistry.change_currency((int(it.get("price", 0)) / 2) * qty)
		_shop_msg = ("Sold %s x%d!" % [sname, qty]) if qty > 1 else ("Sold %s!" % sname)
		_shop_stage = "sell"
		var next_sids := _get_sellable_inventory_ids()
		_shop_cursor = clampi(_shop_cursor, 0, maxi(0, next_sids.size() - 1))
		AudioDirector.play_sfx(shop_transaction_sfx, 10)
		return

	var buy_iid := _shop_confirm_item_id if (_shop_stage == "buy_confirm" and _shop_confirm_item_id > 0) else _shop_items[clampi(_shop_cursor, 0, _shop_items.size() - 1)]
	var bit: Dictionary = GameRegistry.items_by_id.get(buy_iid, {})
	var bprice := int(bit.get("price", 0))

	if _shop_mode == "trade":
		var offers := _get_sellable_inventory_ids()
		if offers.is_empty():
			_shop_msg = "No item to trade."
			AudioDirector.play_sfx(error_sfx, 10)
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
			AudioDirector.play_sfx(shop_transaction_sfx, 10)
		else:
			_shop_msg = "Not enough %s!" % GameRegistry.get_term("currency", "Gold")
			AudioDirector.play_sfx(error_sfx, 10)
		return

	var buy_qty := maxi(1, _shop_confirm_qty) if _shop_stage == "buy_confirm" else 1
	var total_price := bprice * buy_qty
	if _shop_mode == "item":
		_shop_stage = "buy"
	if GameRegistry.currency >= total_price:
		GameRegistry.change_currency(-total_price)
		GameRegistry.add_item(buy_iid, buy_qty)
		var bname := String(bit.get("name", ""))
		_shop_msg = ("Bought %s x%d!" % [bname, buy_qty]) if buy_qty > 1 else ("Bought %s!" % bname)
		AudioDirector.play_sfx(shop_transaction_sfx, 10)
	else:
		_shop_msg = "Not enough %s!" % GameRegistry.get_term("currency", "Gold")
		AudioDirector.play_sfx(error_sfx, 10)
