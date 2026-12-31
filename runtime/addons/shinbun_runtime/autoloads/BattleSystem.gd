extends CanvasLayer
## PS1 RPG Maker BattleSystem autoload.
## Replicates OVL[15] turn order, dual-wield/weapon hits, Magic Class multipliers,
## physical miss/crit/guard formulas, M DEF & magic resistance, all 36 magic effects,
## Special Attacks, 16 Skill Abilities, Monster AI (actions 1..243), Turn Limits,
## MIPS Flee chance, and exact drop rate tables ([0,1,5,10,30,50,80,100]%).

signal battle_started(monster_ids: Array)
signal battle_finished(won: bool)
signal _modal_closed()
signal _banner_confirmed()

const BATTLE_MSG_SPEED_CONFIRM := 0
const BATTLE_MSG_SPEED_SLOW := 1
const BATTLE_MSG_SPEED_NORMAL := 2
const BATTLE_MSG_SPEED_FAST := 3
const BATTLE_MSG_SPEED_NONE := 4
const BATTLE_MSG_SPEED_LABELS: Array[String] = ["Confirm", "Slow", "Normal", "Fast", "No Messages"]
const BATTLE_SUBMENU_VISIBLE_ROWS := 4

## RPG3.EXE +0x875D0 (RAM 0x80096E50), read by OVL[15] 0x80128AE8 & 0x801291E4:
const MAGIC_VERB_TEMPLATES: Array[String] = [
	"Summon %s!",       # 0x00
	"Enchant %s!",      # 0x01
	"Invoke %s!",       # 0x02
	"Charm %s!",        # 0x03
	"Call Upon %s!",    # 0x04
	"Hurl %s!",         # 0x05
	"Project %s!",      # 0x06
	"Radiate %s!",      # 0x07
	"Emit %s!",         # 0x08
	"Discharge %s!",    # 0x09
	"Gather %s!",       # 0x0A
	"Command %s!",      # 0x0B
	"Exhale %s!",       # 0x0C
	"Release %s!",      # 0x0D
	"Raise %s!",        # 0x0E
	"Call Forth %s!",   # 0x0F
	"Beckon %s!",       # 0x10
	"Awake %s!",        # 0x11
	"Ignite %s!",       # 0x12
	"%s!",              # 0x13
]

const MAGIC_CLASS_MULT := {
	"same": 0.25,
	"strong": 1.5,
	"weak": 0.5,
	"none": 1.0,
}

## OVL[15] 0x80130048: Built-in Monster gfx_id (0..99) -> attack_sub_type (custom >= 100 defaults to 10).
const MONSTER_GFX_ATTACK_SUBTYPE: Array[int] = [
	3, 3, 3, 3, 3, 3, 3, 9, 3, 3,
	3, 9, 7, 3, 1, 3, 3, 9, 3, 3,
	9, 3, 3, 1, 3, 3, 3, 3, 3, 3,
	9, 1, 3, 6, 3, 3, 3, 3, 3, 3,
	3, 9, 3, 3, 9, 3, 9, 1, 3, 3,
	9, 3, 2, 7, 3, 1, 3, 3, 4, 8,
	3, 3, 3, 3, 3, 3, 3, 3, 4, 3,
	6, 9, 3, 3, 2, 9, 9, 4, 9, 3,
	3, 3, 3, 9, 4, 9, 9, 3, 3, 3,
	3, 1, 5, 3, 9, 9, 10, 10, 3, 10,
]

## RPG3.EXE 0x80065D70..0x80068314: Magic stage start/end size index (0..4) -> percentage scale (100 = 32px).
const MAGIC_SIZE_PCT_TABLE: Array[int] = [800, 400, 200, 100, 50]
const MAGIC_MOTION_DURATION_FRAMES: Dictionary = {
	0: 20,
	1: 24,
	2: 24,
	3: 24,
	4: 24,
	5: 24,
	6: 1,
	7: 2,
	8: 3,
	9: 4,
	10: 5,
	11: 15,
}

## RPG3.EXE 0x80099200 (via 0x80077610): Weapon/Monster sub_type (0..10) -> anim stages + SFX.
const WEAPON_SUBTYPE_STAGES: Dictionary = {
	0: [{"sfx_id": 0, "pattern_id": 0, "move_mode": 18}],
	1: [{"sfx_id": 47, "pattern_id": 32, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 33, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 34, "move_mode": 18}],
	2: [{"sfx_id": 48, "pattern_id": 35, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 36, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 37, "move_mode": 18}],
	3: [{"sfx_id": 49, "pattern_id": 38, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 39, "move_mode": 18}],
	4: [{"sfx_id": 50, "pattern_id": 40, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 41, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 42, "move_mode": 18}],
	5: [{"sfx_id": 57, "pattern_id": 43, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 44, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 45, "move_mode": 18}],
	6: [{"sfx_id": 51, "pattern_id": 46, "move_mode": 17}, {"sfx_id": 52, "pattern_id": 46, "move_mode": 18}],
	7: [{"sfx_id": 42, "pattern_id": 47, "move_mode": 17}, {"sfx_id": 53, "pattern_id": 47, "move_mode": 18}],
	8: [{"sfx_id": 54, "pattern_id": 48, "move_mode": 17}, {"sfx_id": 68, "pattern_id": 48, "move_mode": 18}],
	9: [{"sfx_id": 55, "pattern_id": 49, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 50, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 51, "move_mode": 18}],
	10: [{"sfx_id": 56, "pattern_id": 52, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 53, "move_mode": 18}, {"sfx_id": 0, "pattern_id": 54, "move_mode": 18}],
}

@export_group("Battle Background")
@export_enum("Dimmed Map (PS1 Authentic)", "Custom Texture", "Title BG Fallback") var battle_bg_mode: int = 0
@export var battle_map_dim_color: Color = Color(0.0, 0.0, 0.0, 0.50)
@export var battle_enter_dim_sec: float = 0.25
@export var custom_battle_bg_texture: Texture2D = null
@export var fallback_title_bg_id: int = 1

@export_group("Battle UI & Options")
@export_enum("Confirm", "Slow", "Normal", "Fast", "No Messages") var battle_message_speed: int = BATTLE_MSG_SPEED_NORMAL
@export var start_battle_auto: bool = false
@export var show_party_command_bar: bool = true
@export var show_max_hp_in_cards: bool = false
@export var show_enemy_hp_on_target: bool = false
@export var psx_beveled_party_cards: bool = true
@export var show_critical_hit_banner: bool = true
@export var battle_speed_mult: float = 1.0
@export var battle_bar_font_size: int = 10
@export var battle_message_font_size: int = 9
@export var battle_message_use_compact_font: bool = true
@export var battle_message_fit_width: bool = true
@export var battle_card_font_size: int = 12
@export var battle_submenu_font_size: int = 10
@export var battle_victory_font_size: int = 12

@export_group("Battle Audio & Styling")
@export var battle_scene_path: String = "res://addons/shinbun_runtime/scenes/BattleScene.tscn"
@export var battle_intro_jingle_id: int = 3
@export var event_battle_intro_jingle_id: int = 4
@export var battle_victory_jingle_id: int = 2
@export var battle_defeat_jingle_id: int = 1
@export var battle_enemy_drop_sfx: int = 34
@export var battle_victory_sfx: int = 66
@export var battle_flee_sfx: int = 26
@export var battle_cant_flee_sfx: int = 30
@export var battle_miss_sfx: int = 23
@export var battle_crit_sfx: int = 19
@export var battle_enemy_hit_sfx: int = 17
@export var battle_hero_hit_sfx: int = 18
@export var battle_ally_defeat_sfx: int = 24
@export var battle_enemy_defeat_sfx: int = 39
@export var battle_guard_sfx: int = 58
@export var battle_charge_sfx: int = 76
@export var battle_status_inflict_sfx: int = 45
@export var battle_status_cure_sfx: int = 46
@export var battle_self_destruct_sfx: int = 21
@export var battle_magic_cast_sfx: int = 65
@export var choice_confirm_sfx: int = 1
@export var cursor_move_sfx: int = 2

@export_group("Battle Animation & Pacing")
@export var battle_anim_scale: float = 1.25
@export var battle_slash_frame_sec: float = 0.085
@export var battle_magic_stage_sec: float = 0.36
@export var battle_beat_sec: float = 0.42
@export var battle_damage_popup_sec: float = 0.68
@export var dual_wield_hand_pause_sec: float = 0.28
@export var enemy_drop_offset_px: float = 52.0
@export var enemy_drop_duration_sec: float = 0.27
@export var enemy_drop_stagger_sec: float = 0.12
@export var party_card_slide_in: bool = true
@export var party_card_slide_offset_px: float = 64.0
@export var party_card_slide_duration_sec: float = 0.16
@export var party_card_slide_stagger_sec: float = 0.08
@export var attacker_step_px: float = 8.0
@export var attacker_step_sec: float = 0.08
@export var enemy_target_nudge_px: float = 8.0
@export var enemy_defeat_duration_sec: float = 0.50
@export var enemy_defeat_additive_dissolve: bool = true
@export var enemy_crit_defeat_stretch_y: float = 2.0
@export var enemy_hit_recoil_px: float = 16.0
@export var enemy_crit_recoil_mult: float = 2.25
@export var hero_hit_recoil_px: float = 16.0
@export var hero_crit_recoil_mult: float = 2.0
@export var hero_hit_screen_flash: bool = true
@export var hero_hit_screen_shake: bool = false
@export var status_recover_chance_pct: int = 25

var _active: bool = false
var _resolving_round: bool = false
var _input_busy: bool = false
var _waiting_banner_confirm: bool = false
var _banner_wait_gen: int = 0
var _battle_state: Dictionary = {}
var _battle_finished_won: bool = true
var _battle_ended_cleanly: bool = false

var _battle_root: Control
var _dim_rect: ColorRect
var _bg_dim_tween: Tween = null
var _battle_bg: TextureRect
var _battle_enemies_stage: Control
var _action_strip_panel: PanelContainer
var _action_strip_hbox: HBoxContainer
var _action_banner_label: Label
var _action_banner_tween: Tween = null
var _party_cards_container: Control
var _sub_menu_panel: PanelContainer
var _sub_menu_hbox: HBoxContainer
var _sub_menu_vbox: VBoxContainer
var _party_slot_by_idx: Dictionary = {}
var _hero_slot_rects: Dictionary = {}
var _battle_fx_layer: Control
var _fx_anim_layer: Control = null
var _fx_popup_layer: Control = null
var _hit_flash_rect: ColorRect = null
var _battle_shake_tween: Tween = null
var _enemy_rect_by_idx: Dictionary = {}
var _enemy_slot_nodes: Dictionary = {}
var _enemy_slot_rects: Dictionary = {}
var _monster_used_rect_cache: Dictionary = {}
var _defeating_enemy_indices: Dictionary = {}
var _pending_defeat_enemy_indices: Dictionary = {}
var _shown_banners: Array[String] = []
var _enemy_hit_tweens: Dictionary = {}
var _party_hit_tweens: Dictionary = {}
var _built_enemy_count: int = -1
var _battle_scroll_action: String = ""
var _battle_scroll_timer: float = 0.0


func _ready() -> void:
	layer = 42
	_build_battle_ui()
	MenuStack.ui_theme_changed.connect(_apply_battle_ui_theme)


func _process(delta: float) -> void:
	if not _active or _resolving_round or _input_busy or _waiting_banner_confirm or not MenuStack.menu_continuous_scroll:
		_battle_scroll_action = ""
		_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
		return
	var phase := String(_battle_state.get("phase", ""))
	if not (phase in ["magic", "satk", "item", "plan", "config"]):
		_battle_scroll_action = ""
		_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
		return
	var held := ""
	if Input.is_action_pressed("ui_down"):
		held = "ui_down"
	elif Input.is_action_pressed("ui_up"):
		held = "ui_up"
	elif phase in ["magic", "satk", "item"]:
		if Input.is_action_pressed("ui_right"):
			held = "ui_right"
		elif Input.is_action_pressed("ui_left"):
			held = "ui_left"
	if held.is_empty():
		_battle_scroll_action = ""
		_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
		return
	if held != _battle_scroll_action:
		_battle_scroll_action = held
		_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
		return
	_battle_scroll_timer -= delta
	while _battle_scroll_timer <= 0.0:
		_battle_scroll_timer += maxf(0.03, MenuStack.menu_scroll_repeat_sec)
		var stepped := false
		if held in ["ui_left", "ui_right"]:
			stepped = _page_battle_submenu_scroll(1 if held == "ui_right" else -1, true)
		else:
			stepped = _step_battle_submenu_scroll(1 if held == "ui_down" else -1, true)
		if not stepped:
			break


func format_magic_summon_message(caster_name: String, mg: Dictionary) -> String:
	var mname := String(mg.get("name", "Magic"))
	var tpl := String(mg.get("verb_template", ""))
	if tpl.is_empty() or not tpl.contains("%s"):
		var vid := int(mg.get("verb_id", 0)) & 0x1F
		if vid >= 0 and vid < MAGIC_VERB_TEMPLATES.size():
			tpl = MAGIC_VERB_TEMPLATES[vid]
		else:
			tpl = "Cast %s!"
	var phrase := tpl % mname
	return ("%s: %s" % [caster_name, phrase]) if not caster_name.is_empty() else phrase


func _get_battle_submenu_list_len(phase: String) -> int:
	if phase == "plan":
		return _get_battle_plan_rows().size()
	if phase == "config":
		return 7 if GameRegistry.is_playtest_debug_available() else 5
	var cur_hi := clampi(int(_battle_state.get("cmd_hero_idx", 0)), 0, maxi(0, GameRegistry.party.size() - 1))
	var hero := GameRegistry.party[cur_hi] if not GameRegistry.party.is_empty() else {}
	if phase in ["magic", "satk"]:
		return maxi(1, _get_hero_spell_list(hero, phase == "satk").size())
	if phase == "item":
		return maxi(1, _get_usable_battle_items(hero).size())
	return 1


func _step_battle_submenu_scroll(dy: int, is_repeat: bool) -> bool:
	var phase := String(_battle_state.get("phase", ""))
	var list_sz := _get_battle_submenu_list_len(phase)
	if list_sz <= 1:
		return false
	var cur := clampi(int(_battle_state.get("sub_cursor", 0)), 0, list_sz - 1)
	var next_cur := clampi(cur + dy, 0, list_sz - 1) if is_repeat else ((cur + dy + list_sz) % list_sz)
	if is_repeat and next_cur == cur:
		return false
	_battle_state["sub_cursor"] = next_cur
	AudioDirector.play_sfx(cursor_move_sfx)
	_render_battle()
	return true


func _page_battle_submenu_scroll(dir: int, _is_repeat: bool) -> bool:
	var phase := String(_battle_state.get("phase", ""))
	if not (phase in ["magic", "satk", "item"]):
		return false
	var list_sz := _get_battle_submenu_list_len(phase)
	if list_sz <= 1:
		return false
	var cur := clampi(int(_battle_state.get("sub_cursor", 0)), 0, list_sz - 1)
	var next_cur := clampi(cur + dir * BATTLE_SUBMENU_VISIBLE_ROWS, 0, list_sz - 1)
	if next_cur == cur:
		return false
	_battle_state["sub_cursor"] = next_cur
	AudioDirector.play_sfx(cursor_move_sfx)
	_render_battle()
	return true


func _build_battle_ui() -> void:
	var packed := ResourceLoader.load(battle_scene_path)
	if packed is PackedScene:
		_battle_root = (packed as PackedScene).instantiate() as Control
	if _battle_root == null:
		_battle_root = Control.new()
		_battle_root.name = "BattleUI"
		_battle_root.visible = false
	add_child(_battle_root)
	_dim_rect = _battle_root.get_node_or_null("DimRect") as ColorRect
	_battle_bg = _battle_root.get_node_or_null("BattleBG") as TextureRect
	_battle_enemies_stage = _battle_root.get_node_or_null("EnemiesHBox") as Control
	_action_strip_panel = _battle_root.get_node_or_null("ActionStripPanel") as PanelContainer
	_action_strip_hbox = _battle_root.get_node_or_null("ActionStripPanel/ActionStripHBox") as HBoxContainer
	_action_banner_label = _battle_root.get_node_or_null("ActionStripPanel/ActionBannerLabel") as Label
	_party_cards_container = _battle_root.get_node_or_null("PartyCardsContainer") as Control
	_sub_menu_panel = _battle_root.get_node_or_null("SubMenuPanel") as PanelContainer
	_sub_menu_hbox = _battle_root.get_node_or_null("SubMenuPanel/SubMenuHBox") as HBoxContainer
	_sub_menu_vbox = _battle_root.get_node_or_null("SubMenuPanel/SubMenuHBox/SubMenuVBox") as VBoxContainer
	_battle_fx_layer = _battle_root.get_node_or_null("BattleFXLayer") as Control
	if _battle_fx_layer != null:
		_fx_anim_layer = _battle_fx_layer.get_node_or_null("AnimLayer") as Control
		if _fx_anim_layer == null:
			_fx_anim_layer = Control.new()
			_fx_anim_layer.name = "AnimLayer"
			_fx_anim_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
			_fx_anim_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_battle_fx_layer.add_child(_fx_anim_layer)
		_fx_popup_layer = _battle_fx_layer.get_node_or_null("PopupLayer") as Control
		if _fx_popup_layer == null:
			_fx_popup_layer = Control.new()
			_fx_popup_layer.name = "PopupLayer"
			_fx_popup_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
			_fx_popup_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_battle_fx_layer.add_child(_fx_popup_layer)
	_apply_battle_ui_theme()


func _make_psx_battle_box_style(
	bg_col: Color,
	border_col: Color,
	pad_x: float = 4.0,
	pad_y: float = 2.0,
	border_w: int = 1
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_col
	style.border_color = border_col
	style.set_border_width_all(border_w)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.90)
	style.shadow_size = 1
	style.shadow_offset = Vector2(1.0, 1.0)
	style.content_margin_left = pad_x
	style.content_margin_top = pad_y
	style.content_margin_right = pad_x
	style.content_margin_bottom = pad_y
	return style


func _make_party_card_style(highlighted: bool) -> StyleBox:
	if MenuStack.use_psx_window_skin and MenuStack.psx_window_skin_style != 0:
		var base_sb := MenuStack.get_window_style(highlighted)
		if base_sb != null:
			var sb := base_sb.duplicate() as StyleBox
			sb.content_margin_left = 5.0
			sb.content_margin_top = 3.0
			sb.content_margin_right = 5.0
			sb.content_margin_bottom = 3.0
			return sb
	var border_col := MenuStack.highlight_color if highlighted else Color(0.62, 0.62, 0.66, 1.0)
	return _make_psx_battle_box_style(Color(0.02, 0.02, 0.03, 0.92), border_col, 4.0, 2.0, 1)


func _attach_psx_card_bevel(card: PanelContainer, highlighted: bool) -> void:
	if card == null or not psx_beveled_party_cards:
		return
	if MenuStack.use_psx_window_skin and MenuStack.psx_window_skin_style != 0:
		return
	var card_ref: WeakRef = weakref(card)
	card.draw.connect(func() -> void:
		var c := card_ref.get_ref() as PanelContainer
		if c == null:
			return
		var w := c.size.x
		var h := c.size.y
		if w < 3.0 or h < 3.0:
			return
		var light_col := MenuStack.highlight_color if highlighted else Color(0.75, 0.75, 0.78, 1.0)
		var dark_col := MenuStack.highlight_color.darkened(0.42) if highlighted else Color(0.34, 0.34, 0.38, 1.0)
		c.draw_rect(Rect2(0.0, 0.0, w, 1.0), light_col)
		c.draw_rect(Rect2(0.0, 0.0, 1.0, h), light_col)
		c.draw_rect(Rect2(1.0, h - 1.0, maxf(0.0, w - 1.0), 1.0), dark_col)
		c.draw_rect(Rect2(w - 1.0, 1.0, 1.0, maxf(0.0, h - 1.0)), dark_col))


func _apply_battle_panel_style(panel: PanelContainer, pad_x: float = 5.0, pad_y: float = 3.0) -> void:
	if panel == null:
		return
	if MenuStack.use_psx_window_skin and MenuStack.psx_window_skin_style == 0:
		panel.add_theme_stylebox_override(
			"panel",
			_make_psx_battle_box_style(Color(0.03, 0.03, 0.05, 0.88), Color(0.62, 0.62, 0.66, 1.0), pad_x, pad_y, 1)
		)
		panel.texture_filter = CanvasItem.TEXTURE_FILTER_PARENT_NODE
	else:
		panel.add_theme_stylebox_override("panel", MenuStack.get_window_style(false))
		panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if MenuStack.use_psx_window_skin else CanvasItem.TEXTURE_FILTER_PARENT_NODE


func _apply_battle_ui_theme() -> void:
	_apply_battle_panel_style(_action_strip_panel, 4.0, 1.0)
	_apply_battle_panel_style(_sub_menu_panel, 5.0, 3.0)
	MenuStack.apply_ui_font_to_label(_action_banner_label, battle_message_font_size, battle_message_use_compact_font, true)
	if _action_banner_label != null:
		_action_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_action_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_action_banner_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_action_banner_label.add_theme_color_override("font_color", MenuStack.get_default_text_color())
	if _active:
		_rebuild_enemy_slots(false, true)
		_render_battle()


func _apply_battle_background(animate_enter: bool = false) -> void:
	if _battle_bg == null and _dim_rect == null:
		return
	if battle_bg_mode == 0:
		if _battle_bg != null:
			_battle_bg.visible = false
			_battle_bg.texture = null
		if _dim_rect != null:
			_dim_rect.visible = true
			if animate_enter:
				if _bg_dim_tween != null and _bg_dim_tween.is_valid():
					_bg_dim_tween.kill()
				if battle_enter_dim_sec > 0.0 and DisplayServer.get_name() != "headless" and is_inside_tree():
					_dim_rect.color = Color(battle_map_dim_color.r, battle_map_dim_color.g, battle_map_dim_color.b, 0.0)
					_bg_dim_tween = create_tween()
					_bg_dim_tween.tween_property(_dim_rect, "color", battle_map_dim_color, battle_enter_dim_sec)
				else:
					_dim_rect.color = battle_map_dim_color
			elif _bg_dim_tween == null or not _bg_dim_tween.is_valid() or not _bg_dim_tween.is_running():
				_dim_rect.color = battle_map_dim_color
	elif battle_bg_mode == 1:
		if _dim_rect != null:
			_dim_rect.visible = true
			_dim_rect.color = Color(0.03, 0.04, 0.08, 0.92)
		if _battle_bg != null:
			_battle_bg.texture = custom_battle_bg_texture
			_battle_bg.visible = custom_battle_bg_texture != null
	else:
		if _dim_rect != null:
			_dim_rect.visible = true
			_dim_rect.color = Color(0.03, 0.04, 0.08, 0.92)
		if _battle_bg != null:
			_battle_bg.texture = _load_tex("res://assets/backgrounds/background_%02d.png" % clampi(fallback_title_bg_id, 1, 10))
			_battle_bg.visible = _battle_bg.texture != null


func is_in_battle() -> bool:
	return _active


func _speed_dt(base_sec: float) -> float:
	return maxf(0.01, base_sec * clampf(battle_speed_mult, 0.4, 2.5))


func is_active() -> bool:
	return _active


func _is_debug_god_mode() -> bool:
	return GameRegistry.is_playtest_debug_available() and GameRegistry.debug_battle_god_mode


func _is_debug_instant_win() -> bool:
	return GameRegistry.is_playtest_debug_available() and GameRegistry.debug_battle_instant_win


func run_battle_test(monster_ids: Array, battle_bgm_id: int = 0) -> bool:
	var snap := GameRegistry.capture_battle_test_snapshot()
	if GameRegistry.party.is_empty():
		var hids := GameRegistry.heroes_by_id.keys()
		hids.sort()
		if not hids.is_empty():
			GameRegistry.add_hero_by_id(int(hids[0]))
		else:
			GameRegistry.add_hero_by_id(1)
	var won := await run_battle(monster_ids, battle_bgm_id, false, 0, true)
	GameRegistry.restore_battle_test_snapshot(snap)
	return won


func run_battle(
	monster_ids: Array,
	battle_bgm_id: int = 0,
	is_event_battle: bool = false,
	turn_limit: int = 0,
	allow_loss: bool = false
) -> bool:
	var enemies: Array = []
	var xl_spawned := false
	var total_w := 0
	for raw_id in monster_ids:
		var mid := int(raw_id)
		var mon: Dictionary = GameRegistry.monsters_by_id.get(mid, {})
		if mon.is_empty():
			continue
		var mw := GameRegistry.get_monster_width(mon)
		var is_xl := GameRegistry.is_extra_large_monster(mon)
		if is_xl and xl_spawned:
			continue
		if not enemies.is_empty() and total_w + 2 + mw > 312:
			continue
		enemies.append(_make_enemy_actor(mon, enemies.size()))
		if is_xl:
			xl_spawned = true
		total_w += (2 if enemies.size() > 1 else 0) + mw
	if enemies.is_empty():
		GameRegistry.last_battle_won = true
		return true

	_active = true
	_resolving_round = false
	_input_busy = false
	_battle_finished_won = false
	_battle_ended_cleanly = false
	_defeating_enemy_indices.clear()
	_pending_defeat_enemy_indices.clear()
	_shown_banners.clear()
	battle_started.emit(monster_ids)
	AudioDirector.push_battle_bgm_state()
	var intro_jingle := event_battle_intro_jingle_id if is_event_battle else battle_intro_jingle_id
	if not AudioDirector.play_jingle(intro_jingle, battle_bgm_id):
		if battle_bgm_id > 0:
			AudioDirector.play_bgm(battle_bgm_id, false, -1.0, true)

	var hero_states: Array = []
	for h in GameRegistry.party:
		var rand_ab := 0
		if GameRegistry.hero_has_ability(h, GameRegistry.ABILITY_RANDOM) and not GameRegistry.RANDOM_ABILITY_POOL.is_empty():
			rand_ab = GameRegistry.RANDOM_ABILITY_POOL[randi() % GameRegistry.RANDOM_ABILITY_POOL.size()]
		hero_states.append({"guarding": false, "charge": false, "atk_mod": 0, "def_mod": 0, "agi_mod": 0, "shield": 0, "random_ability_id": rand_ab, "queued": {}})

	var names := PackedStringArray()
	for en in enemies:
		names.append(String(en["mon"].get("name", "Monster")))

	_battle_state = {
		"enemies": enemies,
		"hero_states": hero_states,
		"is_event_battle": is_event_battle,
		"allow_loss": allow_loss,
		"auto_battle": start_battle_auto,
		"auto_hint_shown": false,
		"plan_hero_idx": 0,
		"turn_limit": turn_limit,
		"turn_count": 0,
		"phase": "intro", # "intro" | "party_cmd" | "command" | "magic" | "satk" | "item" | "plan" | "config" | "target" | "resolving" | "victory" | "defeat"
		"party_cmd_cursor": 0,
		"party_page": 0,
		"active_fx_hero_idx": -1,
		"stepping_hero_idx": -1,
		"stepping_enemy_idx": -1,
		"cmd_hero_idx": 0,
		"cmd_cursor": 0,
		"target_idx": 0,
		"target_range": 0,
		"ally_target_idx": 0,
		"target_scope": "enemy", # "enemy" | "ally"
		"pending_kind": "attack",
		"pending_param": 0,
		"pending_return_phase": "command",
		"sub_menu": "",
		"sub_cursor": 0,
		"banner_text": "",
		"feedback": "",
		"victory": false,
		"defeat": false,
		"fled": false,
		"interrupted": false,
		"log": "%s appear!" % ", ".join(names),
	}
	if _count_alive_heroes() == 0:
		_battle_state["defeat"] = true
		_battle_state["phase"] = "defeat"
		var leader_name := String(GameRegistry.party[0].get("name", "Hero")) if not GameRegistry.party.is_empty() else "Hero"
		_battle_state["banner_text"] = "%s's Party was Defeated.." % leader_name
		_battle_state["log"] = _battle_state["banner_text"]
		_battle_ended_cleanly = true
	_built_enemy_count = -1
	if _battle_root != null and is_inside_tree():
		_battle_root.position = Vector2.ZERO
		_apply_battle_background(true)
		_rebuild_enemy_slots(not bool(_battle_state.get("defeat", false)))
		_battle_state["cards_hidden_for_intro"] = (not bool(_battle_state.get("defeat", false))) and party_card_slide_in and DisplayServer.get_name() != "headless"
		_render_battle()
		if not bool(_battle_state.get("defeat", false)):
			await _play_party_enter_anim()
			_battle_state["cards_hidden_for_intro"] = false
			var enter_indices: Array[int] = []
			for ei in range(enemies.size()):
				enter_indices.append(ei)
			await _play_enemy_enter_anim(enter_indices)
			if _active and not bool(_battle_state.get("fled", false)) and not bool(_battle_state.get("interrupted", false)):
				await _enter_round_selection()
		if _active and not _battle_ended_cleanly and not bool(_battle_state.get("fled", false)) and not bool(_battle_state.get("interrupted", false)):
			_render_battle()
			await _modal_closed
		if _bg_dim_tween != null and _bg_dim_tween.is_valid():
			_bg_dim_tween.kill()
		if _battle_shake_tween != null and _battle_shake_tween.is_valid():
			_battle_shake_tween.kill()
		if _action_banner_tween != null and _action_banner_tween.is_valid():
			_action_banner_tween.kill()
		_clear_battle_fx()
		_enemy_slot_nodes.clear()
		_enemy_slot_rects.clear()
		_enemy_rect_by_idx.clear()
		_defeating_enemy_indices.clear()
		_pending_defeat_enemy_indices.clear()
		_built_enemy_count = -1
		_battle_root.position = Vector2.ZERO
		_battle_root.visible = false
	elif not bool(_battle_state.get("defeat", false)):
		_rebuild_enemy_slots(false)
		await _enter_round_selection()
	_resolving_round = false
	_input_busy = false
	_waiting_banner_confirm = false
	_banner_wait_gen += 1
	var fatal_defeat := bool(_battle_state.get("defeat", false)) and not allow_loss
	if not fatal_defeat:
		var temp_status_mask := GameRegistry.STATUS_SLEEP | GameRegistry.STATUS_CONFUSE | GameRegistry.STATUS_SILENCE
		for p in GameRegistry.party:
			p["status_flags"] = int(p.get("status_flags", 0)) & ~temp_status_mask
	if fatal_defeat:
		AudioDirector.discard_battle_bgm()
	else:
		AudioDirector.pop_battle_bgm()
	_active = false
	GameRegistry.last_battle_won = _battle_finished_won
	battle_finished.emit(_battle_finished_won)
	if fatal_defeat:
		await MenuStack.show_game_over()
		return false
	return _battle_finished_won


func _make_enemy_actor(mon: Dictionary, slot_idx: int) -> Dictionary:
	return {
		"slot_idx": slot_idx,
		"mon": mon,
		"hp": int(mon.get("hp", 20)),
		"maxHp": int(mon.get("hp", 20)),
		"mp": int(mon.get("mp", 0)),
		"maxMp": int(mon.get("mp", 0)),
		"status_flags": 0,
		"guarding": false,
		"charge": false,
		"atk_mod": 0,
		"def_mod": 0,
		"agi_mod": 0,
		"shield": 0,
		"fled": false,
		"hidden": false,
	}


func _is_hero_alive(h: Dictionary) -> bool:
	return int(h.get("hp", 0)) > 0 and (int(h.get("status_flags", 0)) & 0x04) == 0


func _is_battle_phase_ended() -> bool:
	return (
		not _active
		or bool(_battle_state.get("fled", false))
		or bool(_battle_state.get("interrupted", false))
		or bool(_battle_state.get("victory", false))
		or bool(_battle_state.get("defeat", false))
	)


func _hero_has_battle_ability(hero: Dictionary, ability_id: int) -> bool:
	if GameRegistry.hero_has_ability(hero, ability_id):
		return true
	if _battle_state.is_empty() or not GameRegistry.hero_has_ability(hero, GameRegistry.ABILITY_RANDOM):
		return false
	var hstates: Array = _battle_state.get("hero_states", [])
	var hid := int(hero.get("id", -1))
	for hi in range(mini(GameRegistry.party.size(), hstates.size())):
		var ph: Dictionary = GameRegistry.party[hi]
		if ph == hero or (hid > 0 and int(ph.get("id", -2)) == hid):
			return int((hstates[hi] as Dictionary).get("random_ability_id", 0)) == ability_id
	return false


func _is_hero_controllable(h: Dictionary) -> bool:
	if not _is_hero_alive(h):
		return false
	var st := int(h.get("status_flags", 0))
	if (st & 0x02) != 0 or (st & 0x10) != 0 or (st & 0x20) != 0:
		return false
	if _hero_has_battle_ability(h, GameRegistry.ABILITY_AI):
		return false
	return true


func _is_enemy_alive(en: Dictionary) -> bool:
	return int(en.get("hp", 0)) > 0 and not bool(en.get("fled", false)) and (int(en.get("status_flags", 0)) & 0x04) == 0


func _is_enemy_targetable(en: Dictionary) -> bool:
	return _is_enemy_alive(en) and not bool(en.get("hidden", false))


func _first_alive_enemy_idx() -> int:
	var enemies: Array = _battle_state.get("enemies", [])
	for i in range(enemies.size()):
		if _is_enemy_targetable(enemies[i]):
			return i
	return -1


func _find_next_alive_enemy_idx(pref_idx: int) -> int:
	var enemies: Array = _battle_state.get("enemies", [])
	if enemies.is_empty():
		return -1
	if pref_idx >= 0 and pref_idx < enemies.size() and _is_enemy_targetable(enemies[pref_idx]):
		return pref_idx
	var start := clampi(pref_idx, 0, enemies.size() - 1)
	for step in range(1, enemies.size() + 1):
		var cand := (start + step) % enemies.size()
		if _is_enemy_targetable(enemies[cand]):
			return cand
	return -1


func _get_party_cmd_options() -> Array[String]:
	return ["fight", "auto", "flee", "plan", "config"]


func _get_cmd_options(hero: Dictionary) -> Array[String]:
	var opts: Array[String] = ["attack"]
	if GameRegistry.is_game_system_enabled(0):
		opts.append("magic_menu")
	if GameRegistry.hero_has_satk(hero):
		opts.append("satk_menu")
	opts.append("guard")
	opts.append("item_menu")
	return opts


func _cmd_label_name(key: String) -> String:
	match key:
		"fight": return "Fight"
		"auto": return "Auto"
		"flee": return "Flee"
		"plan": return "Plan"
		"config": return "Config"
		"attack": return GameRegistry.get_term("attack", "Attack")
		"magic_menu": return GameRegistry.get_term("magic", "Magic")
		"satk_menu": return GameRegistry.get_term("s_atk", "S ATK")
		"guard": return GameRegistry.get_term("guard", "Guard")
		"item_menu": return GameRegistry.get_term("item", "Item")
	return key


func _clear_children(parent: Node) -> void:
	if parent == null:
		return
	for ch in parent.get_children():
		parent.remove_child(ch)
		ch.queue_free()


func _clear_extra_hbox_scrollbars(hbox: HBoxContainer, keep_child: Node) -> void:
	if hbox == null:
		return
	for ch in hbox.get_children():
		if ch != keep_child:
			hbox.remove_child(ch)
			ch.queue_free()


func _make_battle_label(
	text: String,
	fsize: int = 9,
	color: Color = Color(-1.0, -1.0, -1.0, -1.0),
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	compact: bool = false,
	with_fallback: bool = true
) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	MenuStack.apply_ui_font_to_label(lbl, fsize, compact, true, with_fallback)
	if compact:
		lbl.add_theme_constant_override("line_spacing", 0)
	var col := color if color.a >= 0.0 else MenuStack.get_default_text_color()
	lbl.add_theme_color_override("font_color", col)
	return lbl


func _make_battle_row(selected: bool, min_h: float = 12.0) -> PanelContainer:
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(0.0, min_h)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_stylebox_override("panel", MenuStack.make_selection_row_style(selected))
	return row


func _make_strip_item(label_txt: String, selected: bool, text_col: Color) -> PanelContainer:
	var item := PanelContainer.new()
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if selected:
		var st := StyleBoxFlat.new()
		st.bg_color = MenuStack.selection_highlight_color
		st.content_margin_left = 2.0
		st.content_margin_right = 2.0
		st.content_margin_top = 0.0
		st.content_margin_bottom = 0.0
		item.add_theme_stylebox_override("panel", st)
	else:
		var empty := StyleBoxEmpty.new()
		empty.content_margin_left = 2.0
		empty.content_margin_right = 2.0
		empty.content_margin_top = 0.0
		empty.content_margin_bottom = 0.0
		item.add_theme_stylebox_override("panel", empty)
	item.add_child(_make_battle_label(label_txt, battle_bar_font_size, text_col, HORIZONTAL_ALIGNMENT_CENTER))
	return item


func _add_battle_scrollbar(hbox: HBoxContainer, total: int, visible_rows: int, scroll_start: int) -> void:
	if hbox == null or total <= visible_rows or visible_rows <= 0:
		return
	var track := ColorRect.new()
	track.custom_minimum_size = Vector2(4.0, 0.0)
	track.size_flags_vertical = Control.SIZE_EXPAND_FILL
	track.color = Color(0.68, 0.70, 0.72, 0.90)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(track)

	var frac_h := clampf(float(visible_rows) / float(total), 0.14, 1.0)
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


func _windowed_bounds(total: int, cursor: int, max_rows: int) -> Vector2i:
	if total <= max_rows:
		return Vector2i(0, total)
	var start := clampi(cursor - (max_rows / 2), 0, total - max_rows)
	return Vector2i(start, start + max_rows)


func _has_any_controllable_hero() -> bool:
	for h in GameRegistry.party:
		if _is_hero_controllable(h):
			return true
	return false


func _previous_controllable_hero(before_idx: int) -> int:
	for idx in range(before_idx - 1, -1, -1):
		if idx < GameRegistry.party.size() and _is_hero_controllable(GameRegistry.party[idx]):
			return idx
	return -1


func _show_auto_battle_notice_once() -> void:
	if not _active or not bool(_battle_state.get("auto_battle", false)) or bool(_battle_state.get("auto_hint_shown", false)):
		return
	_battle_state["auto_hint_shown"] = true
	await _show_action_banner("Auto Battle (Esc: Cancel)", 0.70, true, true, false, true)


func _enter_round_selection() -> void:
	if _is_battle_phase_ended():
		return
	if bool(_battle_state.get("auto_battle", false)):
		await _show_auto_battle_notice_once()
		if _is_battle_phase_ended():
			return
	if show_party_command_bar and not bool(_battle_state.get("auto_battle", false)) and _has_any_controllable_hero():
		_battle_state["phase"] = "party_cmd"
		_battle_state["party_cmd_cursor"] = 0
		_battle_state["banner_text"] = ""
		_battle_state["feedback"] = ""
		_battle_state["active_fx_hero_idx"] = -1
		_render_battle()
		return
	await _advance_to_next_controllable_hero(0)


func _advance_to_next_controllable_hero(start_idx: int) -> void:
	var idx_start := start_idx
	while not _is_battle_phase_ended():
		var hstates: Array = _battle_state.get("hero_states", [])
		var is_auto := bool(_battle_state.get("auto_battle", false))
		var found := false
		for idx in range(idx_start, GameRegistry.party.size()):
			var h: Dictionary = GameRegistry.party[idx]
			if _is_hero_controllable(h):
				if is_auto:
					if idx < hstates.size():
						hstates[idx]["queued"] = {"kind": "auto"}
					continue
				_battle_state["cmd_hero_idx"] = idx
				_battle_state["cmd_cursor"] = 0
				_battle_state["phase"] = "command"
				_battle_state["sub_menu"] = ""
				_battle_state["sub_cursor"] = 0
				_battle_state["banner_text"] = ""
				_battle_state["feedback"] = ""
				_battle_state["active_fx_hero_idx"] = -1
				_battle_state["target_scope"] = "enemy"
				_battle_state["target_idx"] = _first_alive_enemy_idx()
				_battle_state["ally_target_idx"] = idx
				found = true
				break
			elif _is_hero_alive(h) and idx < hstates.size():
				hstates[idx]["queued"] = {"kind": "auto"}
		if found:
			_render_battle()
			return
		await _resolve_battle_round()
		if _is_battle_phase_ended():
			return
		if show_party_command_bar and not bool(_battle_state.get("auto_battle", false)) and _has_any_controllable_hero():
			_battle_state["phase"] = "party_cmd"
			_battle_state["party_cmd_cursor"] = 0
			_battle_state["banner_text"] = ""
			_battle_state["feedback"] = ""
			_battle_state["active_fx_hero_idx"] = -1
			_render_battle()
			return
		idx_start = 0
		if _active and DisplayServer.get_name() != "headless" and is_inside_tree():
			await get_tree().process_frame


func _get_battle_vp() -> Vector2:
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(312.0, 204.0)
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(312.0, 204.0)
	return vp


func _get_weapon_attack_range(hero: Dictionary) -> int:
	var stats := GameRegistry.get_hero_combat_stats(hero)
	var rh: Dictionary = stats.get("rhand_item", {})
	var lh: Dictionary = stats.get("lhand_item", {})
	var r := int(rh.get("attack_range", 0)) if not rh.is_empty() else 0
	if not lh.is_empty() and int(lh.get("item_type", 0)) == 1:
		r = maxi(r, int(lh.get("attack_range", 0)))
	return r


func _is_enemy_index_targeted(en_idx: int) -> bool:
	var phase := String(_battle_state.get("phase", "party_cmd"))
	var tgt_scope := String(_battle_state.get("target_scope", "enemy"))
	if phase != "target" or tgt_scope != "enemy":
		return false
	var tgt_idx := int(_battle_state.get("target_idx", 0))
	var tgt_range := int(_battle_state.get("target_range", 0))
	var hits := _resolve_enemy_targets(tgt_idx, tgt_range)
	return en_idx in hits


func _get_party_card_row_count() -> int:
	return 4 if GameRegistry.is_game_system_enabled(0) else 3


func _get_effective_party_card_font_size() -> int:
	var cf := MenuStack.get_ui_bitmap_font(true, true)
	if cf != null:
		return battle_card_font_size
	if ThemeDB.fallback_font != null:
		var fh := ThemeDB.fallback_font.get_height(battle_card_font_size)
		if fh > 13.0:
			return maxi(6, int(floor(float(battle_card_font_size) * 12.0 / fh)))
	return battle_card_font_size


func _get_battle_layout(vp: Vector2) -> Dictionary:
	var card_sb := _make_party_card_style(false)
	var card_pad_v := 0.0
	if card_sb is StyleBoxTexture:
		var sbt := card_sb as StyleBoxTexture
		card_pad_v = maxf(sbt.get_margin(SIDE_TOP), sbt.texture_margin_top) + maxf(sbt.get_margin(SIDE_BOTTOM), sbt.texture_margin_bottom)
	else:
		card_pad_v = card_sb.get_margin(SIDE_TOP) + card_sb.get_margin(SIDE_BOTTOM)
	var eff_card_fs := _get_effective_party_card_font_size()
	var cf := MenuStack.get_ui_bitmap_font(true, true)
	var card_row_h := 0.0
	if cf != null:
		card_row_h = ceilf(cf.get_height(eff_card_fs))
	elif ThemeDB.fallback_font != null:
		card_row_h = ceilf(ThemeDB.fallback_font.get_height(eff_card_fs))
	else:
		card_row_h = float(eff_card_fs) + 4.0
	var card_rows := _get_party_card_row_count()
	var min_card_h := 52.0 if card_rows >= 4 else 40.0
	var card_h := maxf(min_card_h, ceilf(card_pad_v + float(card_rows) * card_row_h))
	var cards_y := maxf(108.0, vp.y - card_h - 3.0)
	var strip_h := 20.0
	if _action_strip_panel != null:
		var sbox := _action_strip_panel.get_theme_stylebox("panel")
		if sbox != null:
			var pad_v := sbox.get_margin(SIDE_TOP) + sbox.get_margin(SIDE_BOTTOM)
			var f: Font = null
			if _action_banner_label != null:
				f = _action_banner_label.get_theme_font("font")
			if f == null:
				f = MenuStack.get_ui_bitmap_font(false, true)
			var font_h := ceilf(f.get_height(battle_bar_font_size)) if f != null else float(battle_bar_font_size) + 4.0
			strip_h = maxf(20.0, ceilf(pad_v + font_h))
	var strip_gap := maxf(4.0, attacker_step_px + 2.0)
	var strip_y := maxf(72.0, cards_y - strip_h - strip_gap)
	var arena_top := 2.0
	var arena_h := maxf(120.0, strip_y - arena_top)
	var visible_arena_h := maxf(64.0, strip_y - arena_top)
	return {
		"card_h": card_h,
		"cards_y": cards_y,
		"strip_h": strip_h,
		"strip_y": strip_y,
		"arena_top": arena_top,
		"arena_h": arena_h,
		"visible_arena_h": visible_arena_h,
	}


func _get_texture_used_rect(tex: Texture2D) -> Rect2i:
	if tex == null:
		return Rect2i()
	var key := tex.resource_path
	if not key.is_empty() and _monster_used_rect_cache.has(key):
		return _monster_used_rect_cache[key] as Rect2i
	var img := tex.get_image()
	var used := img.get_used_rect() if (img != null and not img.is_empty()) else Rect2i()
	if not key.is_empty():
		_monster_used_rect_cache[key] = used
	return used


func _rebuild_enemy_slots(start_hidden_for_drop: bool = false, preserve_existing_visible: bool = false) -> void:
	var enemies: Array = _battle_state.get("enemies", [])
	var n := enemies.size()
	var vp := _get_battle_vp()
	var layout := _get_battle_layout(vp)
	var arena_top := float(layout["arena_top"])
	var arena_h := float(layout["arena_h"])
	var visible_arena_h := float(layout["visible_arena_h"])
	var cards_y := float(layout["cards_y"])
	var eff_cards_y := cards_y
	if _party_cards_container != null and _party_cards_container.position.y > 0.0:
		eff_cards_y = minf(cards_y, _party_cards_container.position.y)
	if _battle_enemies_stage != null:
		_battle_enemies_stage.position = Vector2(0.0, arena_top)
		_battle_enemies_stage.size = Vector2(vp.x, arena_h)
		_battle_enemies_stage.clip_contents = false
		if not preserve_existing_visible:
			_clear_children(_battle_enemies_stage)
	if not preserve_existing_visible:
		_enemy_slot_nodes.clear()
		_enemy_rect_by_idx.clear()
	_enemy_slot_rects.clear()
	_built_enemy_count = n
	if n <= 0:
		return

	var raw_sizes: Array[Vector2] = []
	var textures: Array = []
	var raw_total_w := 0.0
	var max_raw_h := 1.0
	for i in range(n):
		var en: Dictionary = enemies[i]
		var mon: Dictionary = en["mon"]
		var tex := _load_tex("res://assets/monsters/" + String(mon.get("sprite_file", "")))
		textures.append(tex)
		var mw := float(mon.get("width", tex.get_width() if tex != null else 48))
		var mh := float(mon.get("height", tex.get_height() if tex != null else 64))
		raw_sizes.append(Vector2(mw, mh))
		raw_total_w += mw
		max_raw_h = maxf(max_raw_h, mh)

	var min_gap := 2.0
	var avail_w := maxf(64.0, vp.x - 4.0 - min_gap * float(maxi(0, n - 1)))
	var avail_h := arena_h
	var uniform_scale := minf(1.0, minf(avail_w / maxf(1.0, raw_total_w), avail_h / maxf(1.0, max_raw_h)))

	var sizes: Array[Vector2] = []
	var total_w := 0.0
	for i in range(n):
		var dw := maxf(16.0, roundf(raw_sizes[i].x * uniform_scale))
		var dh := maxf(16.0, roundf(raw_sizes[i].y * uniform_scale))
		sizes.append(Vector2(dw, dh))
		total_w += dw

	var gap := clampf((vp.x - total_w) / float(n + 1), 2.0, 28.0)
	var span_w := total_w + gap * float(maxi(0, n - 1))
	var cur_x := roundf((vp.x - span_w) * 0.5)

	var lbl_font := MenuStack.get_ui_bitmap_font(battle_message_use_compact_font, false)
	if lbl_font == null:
		lbl_font = ThemeDB.fallback_font
	var lbl_h := maxf(12.0, ceilf(lbl_font.get_height(battle_message_font_size)) + 2.0) if lbl_font != null else 14.0

	for i in range(n):
		var sz := sizes[i]
		var en_i: Dictionary = enemies[i]
		var mon_i: Dictionary = en_i["mon"]
		var tex_i: Texture2D = textures[i] as Texture2D
		var vis_bottom := sz.y
		var vis_center_x := sz.x * 0.5
		if tex_i != null:
			var tex_w := float(tex_i.get_width())
			var tex_h := float(tex_i.get_height())
			var used := _get_texture_used_rect(tex_i)
			if tex_w > 0.0 and tex_h > 0.0 and used.has_area():
				var draw_scale := minf(sz.x / tex_w, sz.y / tex_h)
				var draw_off_x := (sz.x - tex_w * draw_scale) * 0.5
				var draw_off_y := (sz.y - tex_h * draw_scale) * 0.5
				vis_bottom = draw_off_y + float(used.end.y) * draw_scale
				var used_cx := float(used.position.x) + float(used.size.x) * 0.5
				if bool(mon_i.get("reverse_180", false)):
					used_cx = tex_w - used_cx
				vis_center_x = draw_off_x + used_cx * draw_scale
		var sprite_y := maxf(0.0, roundf((visible_arena_h - sz.y) * 0.5))
		var card_max_lbl_y := maxf(0.0, (eff_cards_y - arena_top) - lbl_h - 1.0)
		var avail_below_cards := card_max_lbl_y - (sprite_y + vis_bottom + 2.0)
		var eff_nudge := enemy_target_nudge_px if avail_below_cards >= enemy_target_nudge_px else maxf(minf(enemy_target_nudge_px, 4.0), avail_below_cards)
		var min_lbl_y := sprite_y + vis_bottom + eff_nudge
		var vp_max_lbl_y := maxf(0.0, (vp.y - arena_top) - lbl_h - 2.0)
		var max_stage_lbl_y := card_max_lbl_y if card_max_lbl_y >= min_lbl_y else vp_max_lbl_y
		var lbl_y := minf(min_lbl_y + 2.0, max_stage_lbl_y)
		var base_name := String(mon_i.get("name", "Monster"))
		var sample_txt := "%s (%d/%d)" % [base_name, int(en_i.get("maxHp", 999)), int(en_i.get("maxHp", 999))] if show_enemy_hp_on_target else base_name
		var txt_w := ceilf(lbl_font.get_string_size(sample_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, battle_message_font_size).x) + 8.0 if lbl_font != null else 82.0
		var lbl_w := clampf(maxf(sz.x, txt_w), 48.0, vp.x - 4.0)
		var lbl_x := clampf(cur_x + roundf(vis_center_x - lbl_w * 0.5), 2.0, maxf(2.0, vp.x - lbl_w - 2.0)) - cur_x
		_enemy_slot_rects[i] = Rect2(Vector2(cur_x, arena_top + sprite_y), sz)
		if _battle_enemies_stage != null:
			if preserve_existing_visible and _enemy_slot_nodes.has(i):
				var existing: Dictionary = _enemy_slot_nodes[i]
				var eroot := existing.get("root") as Control
				var etr := existing.get("tex") as TextureRect
				var ename := existing.get("name_lbl") as Label
				if eroot != null and is_instance_valid(eroot):
					eroot.position = Vector2(cur_x, 0.0)
					eroot.size = Vector2(sz.x, arena_h)
				if etr != null and is_instance_valid(etr):
					etr.position = Vector2(0.0, sprite_y)
					etr.size = sz
				if ename != null and is_instance_valid(ename):
					MenuStack.apply_ui_font_to_label(ename, battle_message_font_size, battle_message_use_compact_font, true, MenuStack.text_needs_bitmap_fallback(ename.text))
					ename.position = Vector2(lbl_x, lbl_y)
					ename.size = Vector2(lbl_w, lbl_h)
					ename.z_index = 5
				existing["base_y"] = sprite_y
				existing["nudge_y"] = eff_nudge
				existing["lbl_y"] = lbl_y
				existing["vis_bottom"] = vis_bottom
				_enemy_slot_nodes[i] = existing
			else:
				var en: Dictionary = enemies[i]
				var mon: Dictionary = en["mon"]
				var slot_root := Control.new()
				slot_root.name = "EnemySlot_%d" % i
				slot_root.position = Vector2(cur_x, 0.0)
				slot_root.size = Vector2(sz.x, arena_h)
				slot_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
				slot_root.visible = _is_enemy_targetable(en)
				_battle_enemies_stage.add_child(slot_root)

				var tr := TextureRect.new()
				tr.name = "EnemySprite_%d" % i
				tr.position = Vector2(0.0, sprite_y - enemy_drop_offset_px if start_hidden_for_drop else sprite_y)
				tr.size = sz
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tr.flip_h = bool(mon.get("reverse_180", false))
				tr.texture = textures[i]
				if start_hidden_for_drop:
					tr.modulate = Color(1.0, 1.0, 1.0, 0.0)
				slot_root.add_child(tr)

				var name_lbl := _make_battle_label(
					String(mon.get("name", "Monster")),
					battle_message_font_size,
					Color(0.35, 0.88, 1.0, 1.0),
					HORIZONTAL_ALIGNMENT_CENTER,
					battle_message_use_compact_font,
					MenuStack.text_needs_bitmap_fallback(String(mon.get("name", "Monster")))
				)
				name_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
				name_lbl.add_theme_constant_override("outline_size", 2)
				name_lbl.z_index = 5
				name_lbl.visible = false
				slot_root.add_child(name_lbl)
				name_lbl.position = Vector2(lbl_x, lbl_y)
				name_lbl.size = Vector2(lbl_w, lbl_h)

				_enemy_rect_by_idx[i] = tr
				_enemy_slot_nodes[i] = {"root": slot_root, "tex": tr, "name_lbl": name_lbl, "base_y": sprite_y, "nudge_y": eff_nudge, "lbl_y": lbl_y, "vis_bottom": vis_bottom}
		cur_x += sz.x + gap


func _play_enemy_enter_anim(indices: Array[int]) -> void:
	if indices.is_empty():
		return
	var enemies: Array = _battle_state.get("enemies", [])
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		for ei in indices:
			if _enemy_slot_nodes.has(ei):
				var entry: Dictionary = _enemy_slot_nodes[ei]
				var tr := entry.get("tex") as TextureRect
				var base_y := float(entry.get("base_y", 12.0))
				if tr != null and is_instance_valid(tr):
					tr.position.y = base_y
					tr.modulate = Color.WHITE
		return

	var dur := maxf(0.10, enemy_drop_duration_sec)
	var stagger := maxf(0.02, enemy_drop_stagger_sec)
	var last_tw: Tween = null
	for ei in indices:
		if ei < 0 or ei >= enemies.size() or not _is_enemy_alive(enemies[ei]):
			continue
		if not _enemy_slot_nodes.has(ei):
			continue
		var entry: Dictionary = _enemy_slot_nodes[ei]
		var tr := entry.get("tex") as TextureRect
		var base_y := float(entry.get("base_y", 12.0))
		if tr == null or not is_instance_valid(tr):
			continue
		tr.position.y = base_y - enemy_drop_offset_px
		tr.modulate = Color(1.0, 1.0, 1.0, 0.0)
		AudioDirector.play_sfx(battle_enemy_drop_sfx, 10)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(tr, "position:y", base_y, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(tr, "modulate:a", 1.0, dur)
		last_tw = tw
		if stagger > 0.0:
			await get_tree().create_timer(stagger).timeout
	if last_tw != null and last_tw.is_valid() and last_tw.is_running():
		await last_tw.finished


func _play_party_enter_anim() -> void:
	var indices: Array[int] = []
	for k in _party_slot_by_idx.keys():
		indices.append(int(k))
	indices.sort()
	if indices.is_empty():
		return
	if not party_card_slide_in or DisplayServer.get_name() == "headless" or not is_inside_tree():
		for hi in indices:
			var card := _party_slot_by_idx.get(hi) as Control
			if card != null and is_instance_valid(card):
				card.position.y = 0.0
				card.modulate = Color.WHITE
		return

	for hi in indices:
		var card := _party_slot_by_idx.get(hi) as Control
		if card != null and is_instance_valid(card):
			card.position.y = party_card_slide_offset_px
			card.modulate = Color(1.0, 1.0, 1.0, 0.0)

	var dur := maxf(0.06, _speed_dt(party_card_slide_duration_sec))
	var stagger := maxf(0.0, _speed_dt(party_card_slide_stagger_sec))
	var last_tw: Tween = null
	for hi in indices:
		var card := _party_slot_by_idx.get(hi) as Control
		if card == null or not is_instance_valid(card):
			continue
		AudioDirector.play_sfx(battle_enemy_drop_sfx, 10)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(card, "position:y", 0.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(card, "modulate:a", 1.0, dur)
		last_tw = tw
		if stagger > 0.0:
			await get_tree().create_timer(stagger).timeout
	if last_tw != null and last_tw.is_valid() and last_tw.is_running():
		await last_tw.finished


func _sync_enemy_slots_visuals() -> void:
	var enemies: Array = _battle_state.get("enemies", [])
	var phase := String(_battle_state.get("phase", "party_cmd"))
	if _built_enemy_count != enemies.size() or _enemy_slot_rects.size() != enemies.size():
		_rebuild_enemy_slots(false)
	for i in range(enemies.size()):
		var en: Dictionary = enemies[i]
		var alive := _is_enemy_alive(en)
		var hidden := bool(en.get("hidden", false))
		var defeating := _defeating_enemy_indices.has(i)
		var pending_defeat := _pending_defeat_enemy_indices.has(i)
		var recoiling := _enemy_hit_tweens.has(i) and (_enemy_hit_tweens[i] is Tween) and (_enemy_hit_tweens[i] as Tween).is_valid() and (_enemy_hit_tweens[i] as Tween).is_running()
		var is_tgt := alive and not hidden and _is_enemy_index_targeted(i)
		if _enemy_slot_nodes.has(i):
			var entry: Dictionary = _enemy_slot_nodes[i]
			var sroot := entry.get("root") as Control
			var tr := entry.get("tex") as TextureRect
			var name_lbl := entry.get("name_lbl") as Label
			if sroot != null and is_instance_valid(sroot):
				sroot.visible = (alive and not hidden) or defeating or pending_defeat
			if name_lbl != null and is_instance_valid(name_lbl):
				var base_name := String(en["mon"].get("name", "Monster"))
				name_lbl.text = "%s (%d/%d)" % [base_name, int(en["hp"]), int(en["maxHp"])] if show_enemy_hp_on_target else base_name
				var target_lbl_y := float(entry.get("lbl_y", name_lbl.position.y))
				if _party_cards_container != null and _battle_enemies_stage != null and _party_cards_container.position.y > 0.0:
					var min_lbl_y := float(entry.get("base_y", 0.0)) + float(entry.get("vis_bottom", 0.0)) + float(entry.get("nudge_y", 0.0))
					var card_top_in_stage := _party_cards_container.position.y - _battle_enemies_stage.position.y
					var card_max_y := maxf(0.0, card_top_in_stage - name_lbl.size.y - 1.0)
					if card_max_y >= min_lbl_y:
						target_lbl_y = minf(target_lbl_y, card_max_y)
				name_lbl.position.y = target_lbl_y
				name_lbl.visible = is_tgt and not defeating and not pending_defeat and not hidden
			if tr != null and is_instance_valid(tr) and phase != "intro" and not defeating and not recoiling:
				var base_y := float(entry.get("base_y", 12.0))
				var step_off := 0.0
				if i == int(_battle_state.get("stepping_enemy_idx", -1)):
					step_off = attacker_step_px
				elif is_tgt:
					step_off = float(entry.get("nudge_y", enemy_target_nudge_px))
				tr.position.y = base_y + step_off
				var cur_a := tr.modulate.a
				if is_tgt:
					tr.modulate = Color(1.22, 1.15, 0.85, cur_a)
				else:
					tr.modulate = Color(1.0, 1.0, 1.0, cur_a)


func _ensure_hero_card_visible(hero_idx: int) -> void:
	if GameRegistry.party.is_empty():
		return
	var clamped := clampi(hero_idx, 0, GameRegistry.party.size() - 1)
	_battle_state["active_fx_hero_idx"] = clamped
	var needed_page := clamped / 4
	if needed_page != int(_battle_state.get("party_page", 0)) or not _hero_slot_rects.has(clamped):
		_battle_state["party_page"] = needed_page
		_render_battle()


func _render_battle() -> void:
	if _battle_root == null:
		return
	_battle_root.visible = true
	_apply_battle_background(false)
	var vp := _get_battle_vp()
	var phase := String(_battle_state.get("phase", "party_cmd"))
	var layout := _get_battle_layout(vp)
	var card_h := float(layout["card_h"])
	var cards_y := float(layout["cards_y"])
	var strip_h := float(layout["strip_h"])
	var strip_y := float(layout["strip_y"])
	var arena_top := float(layout["arena_top"])
	var arena_h := float(layout["arena_h"])
	if _battle_enemies_stage != null:
		_battle_enemies_stage.position = Vector2(0.0, arena_top)
		_battle_enemies_stage.size = Vector2(vp.x, arena_h)
		_battle_enemies_stage.clip_contents = false

	if _action_strip_panel != null:
		_action_strip_panel.position = Vector2(10.0, strip_y)
		_action_strip_panel.size = Vector2(maxf(180.0, vp.x - 20.0), strip_h)
		_action_strip_panel.pivot_offset = _action_strip_panel.size * 0.5
		if _action_banner_tween == null or not _action_banner_tween.is_valid() or not _action_banner_tween.is_running():
			_action_strip_panel.scale = Vector2.ONE

	if _party_cards_container != null:
		_party_cards_container.position = Vector2(0.0, cards_y)
		_party_cards_container.size = Vector2(vp.x, card_h + 2.0)
		_party_cards_container.clip_contents = false

	if _sub_menu_panel != null:
		var is_vic_def := (phase == "victory") or (phase == "defeat" and bool(_battle_state.get("allow_loss", false)))
		_apply_battle_panel_style(_sub_menu_panel, 8.0 if is_vic_def else 5.0, 6.0 if is_vic_def else 3.0)
		if phase == "plan":
			var plan_w := clampf(vp.x - 16.0, 220.0, 296.0)
			var plan_h := minf(134.0, maxf(116.0, cards_y - 8.0))
			_sub_menu_panel.position = Vector2(roundf((vp.x - plan_w) * 0.5), 4.0)
			_sub_menu_panel.size = Vector2(plan_w, plan_h)
		elif is_vic_def:
			var vsum: Dictionary = _battle_state.get("victory_summary", {})
			var vdrops: Array = vsum.get("drops", [])
			var vlups: Array = vsum.get("level_ups", [])
			var vic_w := clampf(vp.x - 36.0, 224.0, 276.0)
			var est_h := 78.0
			if phase == "victory":
				if not vdrops.is_empty():
					est_h += 17.0
				est_h += float(mini(3, vlups.size())) * 17.0
			var vic_h := clampf(est_h, 78.0, maxf(78.0, cards_y - 10.0))
			_sub_menu_panel.position = Vector2(roundf((vp.x - vic_w) * 0.5), roundf(maxf(6.0, (cards_y - vic_h) * 0.5)))
			_sub_menu_panel.size = Vector2(vic_w, vic_h)
		else:
			var sub_w := clampf(vp.x - 64.0, 192.0, 268.0)
			var sub_h := 88.0 if phase == "config" else 80.0
			_sub_menu_panel.position = Vector2(roundf((vp.x - sub_w) * 0.5), maxf(16.0, strip_y - sub_h - 4.0))
			_sub_menu_panel.size = Vector2(sub_w, sub_h)

	var cur_hi := int(_battle_state.get("cmd_hero_idx", 0))
	var plan_hi := int(_battle_state.get("plan_hero_idx", 0))
	var ally_tgt := int(_battle_state.get("ally_target_idx", 0))
	var tgt_scope := String(_battle_state.get("target_scope", "enemy"))
	var hp_term := GameRegistry.get_term("hp", "HP")
	var mp_term := GameRegistry.get_term("mp", "MP")

	# 1. Bottom Party Member Cards (individual centered dark cards, paged in groups of 4 if party > 4)
	_party_slot_by_idx.clear()
	_hero_slot_rects.clear()
	var total_party := GameRegistry.party.size()
	if total_party > 0:
		plan_hi = clampi(plan_hi, 0, total_party - 1)
		_battle_state["plan_hero_idx"] = plan_hi
		var focus_hi := int(_battle_state.get("active_fx_hero_idx", -1))
		if focus_hi < 0 or focus_hi >= total_party:
			if phase == "plan":
				focus_hi = plan_hi
			elif phase == "target" and tgt_scope == "ally":
				focus_hi = ally_tgt
			elif phase in ["command", "magic", "satk", "item"]:
				focus_hi = cur_hi
			else:
				focus_hi = clampi(int(_battle_state.get("party_page", 0)) * 4, 0, total_party - 1)
		var page := clampi(focus_hi / 4, 0, maxi(0, (total_party - 1) / 4))
		_battle_state["party_page"] = page
		var p_start := page * 4
		var p_end := mini(total_party, p_start + 4)
		var shown_count := maxi(1, p_end - p_start)
		var card_w := clampf(70.0, 58.0, (vp.x - 16.0) / float(shown_count) - 4.0)
		var card_gap := clampf((vp.x - float(shown_count) * card_w) / float(shown_count + 1), 4.0, 26.0)
		var span_cards := float(shown_count) * card_w + float(maxi(0, shown_count - 1)) * card_gap
		var cur_card_x := roundf((vp.x - span_cards) * 0.5)

		if _party_cards_container != null:
			for ptw in _party_hit_tweens.values():
				if ptw is Tween and (ptw as Tween).is_valid():
					(ptw as Tween).kill()
			_party_hit_tweens.clear()
			_clear_children(_party_cards_container)
		var step_hi := int(_battle_state.get("stepping_hero_idx", -1))
		var hide_cards_intro := bool(_battle_state.get("cards_hidden_for_intro", false))
		var max_actual_h := card_h
		for idx_off in range(shown_count):
			var hi := p_start + idx_off
			if hi >= total_party:
				break
			var p: Dictionary = GameRegistry.party[hi]
			var is_cur := (hi == cur_hi and phase in ["command", "magic", "satk", "item"]) or (hi == plan_hi and phase == "plan")
			var is_ally_tgt := (phase == "target" and tgt_scope == "ally" and hi == ally_tgt)
			var step_y := -attacker_step_px if hi == step_hi else 0.0
			var card_rect := Rect2(cur_card_x, cards_y + step_y, card_w, card_h)
			_hero_slot_rects[hi] = card_rect

			if _party_cards_container != null:
				var card := PanelContainer.new()
				card.name = "PartyCard_%d" % hi
				card.position = Vector2(cur_card_x, party_card_slide_offset_px if hide_cards_intro else step_y)
				if hide_cards_intro:
					card.modulate = Color(1.0, 1.0, 1.0, 0.0)
				card.custom_minimum_size = Vector2(card_w, card_h)
				card.size = Vector2(card_w, card_h)
				card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if MenuStack.use_psx_window_skin else CanvasItem.TEXTURE_FILTER_PARENT_NODE
				card.add_theme_stylebox_override("panel", _make_party_card_style(is_cur or is_ally_tgt))
				_attach_psx_card_bevel(card, is_cur or is_ally_tgt)
				_party_cards_container.add_child(card)
				_party_slot_by_idx[hi] = card

				var vb := VBoxContainer.new()
				vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
				vb.add_theme_constant_override("separation", 0)
				vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				card.add_child(vb)

				var cur_hp := int(p.get("hp", 0))
				var max_hp := maxi(1, int(p.get("maxHp", 1)))
				var st_flags := int(p.get("status_flags", 0))
				var alive_h := _is_hero_alive(p)
				var card_col := MenuStack.get_default_text_color()
				if not alive_h or cur_hp <= 0:
					card_col = Color(0.95, 0.24, 0.22, 1.0)
				elif cur_hp * 4 <= max_hp:
					card_col = Color(0.96, 0.90, 0.25, 1.0)

				var card_fs := _get_effective_party_card_font_size()
				var nm_txt := ("%s%s" % [">" if is_ally_tgt else "", String(p.get("name", ""))])
				vb.add_child(_make_battle_label(nm_txt, card_fs, MenuStack.highlight_color if is_ally_tgt else card_col, HORIZONTAL_ALIGNMENT_LEFT, true))

				var hp_hb := HBoxContainer.new()
				hp_hb.add_theme_constant_override("separation", 2)
				hp_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				vb.add_child(hp_hb)
				var hp_lbl := _make_battle_label(hp_term, card_fs, card_col, HORIZONTAL_ALIGNMENT_LEFT, true)
				hp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hp_hb.add_child(hp_lbl)
				var hp_val_txt := ("%d/%d" % [cur_hp, max_hp]) if show_max_hp_in_cards else str(cur_hp)
				hp_hb.add_child(_make_battle_label(hp_val_txt, card_fs, card_col, HORIZONTAL_ALIGNMENT_RIGHT, true))

				if GameRegistry.is_game_system_enabled(0):
					var mp_hb := HBoxContainer.new()
					mp_hb.add_theme_constant_override("separation", 2)
					mp_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
					vb.add_child(mp_hb)
					var mp_lbl := _make_battle_label(mp_term, card_fs, card_col, HORIZONTAL_ALIGNMENT_LEFT, true)
					mp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					mp_hb.add_child(mp_lbl)
					mp_hb.add_child(_make_battle_label(str(int(p.get("mp", 0))), card_fs, card_col, HORIZONTAL_ALIGNMENT_RIGHT, true))

				var st_txt := "DTH" if cur_hp <= 0 else _status_tag(st_flags)
				if st_txt.is_empty():
					st_txt = " "
				vb.add_child(_make_battle_label(st_txt, card_fs, card_col, HORIZONTAL_ALIGNMENT_LEFT, true))
				var actual_h := card.get_combined_minimum_size().y
				if actual_h > card.size.y:
					card.size.y = actual_h
				max_actual_h = maxf(max_actual_h, actual_h)
			cur_card_x += card_w + card_gap

		if _party_cards_container != null and max_actual_h > card_h:
			var adj_cards_y := minf(cards_y, vp.y - max_actual_h - 3.0)
			_party_cards_container.position.y = adj_cards_y
			_party_cards_container.size.y = max_actual_h + 2.0
			for hi_key in _hero_slot_rects.keys():
				var hr_old: Rect2 = _hero_slot_rects[hi_key]
				var hi_step_y := -attacker_step_px if int(hi_key) == step_hi else 0.0
				_hero_slot_rects[hi_key] = Rect2(hr_old.position.x, adj_cards_y + hi_step_y, hr_old.size.x, max_actual_h)

		if total_party > 4 and _party_cards_container != null:
			var page_lbl := _make_battle_label("%d/%d" % [page + 1, (total_party + 3) / 4], 8, Color(0.80, 0.85, 0.92, 0.85), HORIZONTAL_ALIGNMENT_RIGHT, true)
			page_lbl.position = Vector2(vp.x - 28.0, max_actual_h - 12.0)
			page_lbl.size = Vector2(24.0, 12.0)
			_party_cards_container.add_child(page_lbl)

	# 2. Persistent Centered Enemy Slots
	_sync_enemy_slots_visuals()

	# 3. Action Strip & Compact Overlay Sub-Menu
	var hero := GameRegistry.party[clampi(cur_hi, 0, maxi(0, total_party - 1))] if total_party > 0 else {}
	var is_ev_battle := bool(_battle_state.get("is_event_battle", false))
	var banner_txt := String(_battle_state.get("banner_text", ""))
	var feedback := String(_battle_state.get("feedback", ""))

	var show_sub := (phase in ["magic", "satk", "item", "plan", "config", "victory"]) or (phase == "defeat" and bool(_battle_state.get("allow_loss", false)))
	if _sub_menu_panel != null:
		_sub_menu_panel.visible = show_sub

	if _action_strip_panel != null:
		if phase == "target" or show_sub:
			_action_strip_panel.visible = false
		elif not banner_txt.is_empty() or not feedback.is_empty():
			var msg_txt := feedback if not feedback.is_empty() else banner_txt
			_action_strip_panel.visible = true
			if _action_strip_hbox != null:
				_action_strip_hbox.visible = false
			if _action_banner_label != null:
				_action_banner_label.visible = true
				_action_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				_action_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				_action_banner_label.text = msg_txt
			var sbox := _action_strip_panel.get_theme_stylebox("panel")
			var pad_v := 4.0
			var pad_h := 10.0
			if sbox != null:
				pad_v = sbox.get_margin(SIDE_TOP) + sbox.get_margin(SIDE_BOTTOM)
				pad_h = sbox.get_margin(SIDE_LEFT) + sbox.get_margin(SIDE_RIGHT)
			var msg_font: Font = _action_banner_label.get_theme_font("font") if _action_banner_label != null else null
			if msg_font == null:
				msg_font = MenuStack.get_ui_bitmap_font(battle_message_use_compact_font, true)
			var msg_font_h := ceilf(msg_font.get_height(battle_message_font_size)) if msg_font != null else float(battle_message_font_size) + 2.0
			var min_sz := _action_strip_panel.get_combined_minimum_size()
			var msg_h := maxf(min_sz.y, clampf(ceilf(pad_v + msg_font_h), 15.0, strip_h))
			var full_w := maxf(180.0, vp.x - 20.0)
			var msg_w := full_w
			if battle_message_fit_width:
				var str_w := msg_font.get_string_size(msg_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, battle_message_font_size).x if msg_font != null else float(msg_txt.length() * maxi(4, battle_message_font_size - 2))
				msg_w = clampf(ceilf(str_w + pad_h + 18.0), 84.0, full_w)
			msg_w = maxf(msg_w, min_sz.x)
			var bottom_limit := cards_y - attacker_step_px
			var msg_y := maxf(2.0, minf(strip_y + strip_h - msg_h, bottom_limit - msg_h))
			_action_strip_panel.position = Vector2(roundf((vp.x - msg_w) * 0.5), msg_y)
			_action_strip_panel.size = Vector2(msg_w, msg_h)
			_action_strip_panel.pivot_offset = _action_strip_panel.size * 0.5
		elif phase == "party_cmd":
			_action_strip_panel.visible = true
			if _action_banner_label != null:
				_action_banner_label.visible = false
			if _action_strip_hbox != null:
				_action_strip_hbox.visible = true
				_clear_children(_action_strip_hbox)
				var popts := _get_party_cmd_options()
				var pcur := clampi(int(_battle_state.get("party_cmd_cursor", 0)), 0, popts.size() - 1)
				for i in range(popts.size()):
					var key := popts[i]
					var col := Color(0.55, 0.56, 0.60, 0.85) if (key == "flee" and is_ev_battle) else MenuStack.get_default_text_color()
					var item := _make_strip_item(_cmd_label_name(key), i == pcur, col)
					item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					_action_strip_hbox.add_child(item)
		elif phase == "command":
			_action_strip_panel.visible = true
			if _action_banner_label != null:
				_action_banner_label.visible = false
			if _action_strip_hbox != null:
				_action_strip_hbox.visible = true
				_clear_children(_action_strip_hbox)
				if total_party > 1:
					var htag := _make_battle_label("%s:" % String(hero.get("name", "Hero")), battle_bar_font_size, MenuStack.highlight_color, HORIZONTAL_ALIGNMENT_LEFT, true)
					_action_strip_hbox.add_child(htag)
				var opts := _get_cmd_options(hero)
				var cur := clampi(int(_battle_state.get("cmd_cursor", 0)), 0, opts.size() - 1)
				for i in range(opts.size()):
					var key := opts[i]
					var item := _make_strip_item(_cmd_label_name(key), i == cur, MenuStack.get_default_text_color())
					item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					_action_strip_hbox.add_child(item)
		else:
			_action_strip_panel.visible = false

	# 4. Populate SubMenuPanel when open
	if show_sub and _sub_menu_vbox != null:
		_clear_children(_sub_menu_vbox)
		_clear_extra_hbox_scrollbars(_sub_menu_hbox, _sub_menu_vbox)
		_sub_menu_vbox.add_theme_constant_override("separation", 4 if (phase == "victory" or phase == "defeat") else (0 if phase == "plan" else 1))
		if phase == "victory":
			var vic_font := clampi(battle_victory_font_size, 9, 18)
			var vic_title_font := vic_font + 2
			var vic_prompt_font := maxi(10, vic_font - 2)
			var vsum: Dictionary = _battle_state.get("victory_summary", {})
			var v_exp := int(vsum.get("exp", 0))
			var v_gold := int(vsum.get("gold", 0))
			var v_drops: Array = vsum.get("drops", [])
			var v_lups: Array = vsum.get("level_ups", [])
			_sub_menu_vbox.add_child(_make_battle_label("VICTORY!", vic_title_font, MenuStack.highlight_color, HORIZONTAL_ALIGNMENT_CENTER, true))
			var vsep := ColorRect.new()
			vsep.custom_minimum_size = Vector2(0.0, 1.0)
			vsep.color = Color(0.62, 0.66, 0.74, 0.55)
			vsep.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_sub_menu_vbox.add_child(vsep)
			var rew_hb := HBoxContainer.new()
			rew_hb.add_theme_constant_override("separation", 8)
			rew_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var exp_lbl := _make_battle_label("%s  +%d" % [GameRegistry.get_term("exp", "EXP"), v_exp], vic_font, MenuStack.get_default_text_color(), HORIZONTAL_ALIGNMENT_LEFT, true)
			exp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rew_hb.add_child(exp_lbl)
			if GameRegistry.is_game_system_enabled(9) or v_gold > 0:
				rew_hb.add_child(_make_battle_label("%s  +%d" % [GameRegistry.get_term("currency", "Gold"), v_gold], vic_font, MenuStack.highlight_color, HORIZONTAL_ALIGNMENT_RIGHT, true))
			_sub_menu_vbox.add_child(rew_hb)
			if not v_drops.is_empty():
				var drop_names := PackedStringArray()
				for d in v_drops:
					drop_names.append(String(d))
				var drop_lbl := _make_battle_label("Found: %s" % ", ".join(drop_names), vic_font, MenuStack.get_default_text_color(), HORIZONTAL_ALIGNMENT_LEFT, true)
				drop_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				_sub_menu_vbox.add_child(drop_lbl)
			var lv_term := GameRegistry.get_term("level", "Lv")
			for li in range(mini(3, v_lups.size())):
				var lu: Dictionary = v_lups[li]
				var lu_txt := "%s -> %s %d!" % [String(lu.get("name", "Hero")), lv_term, int(lu.get("level", 1))]
				var lmgs: Array = lu.get("new_magics", [])
				if not lmgs.is_empty():
					var m_strs := PackedStringArray()
					for m in lmgs:
						m_strs.append(String(m))
					lu_txt += " (+%s)" % ", ".join(m_strs)
				var lu_lbl := _make_battle_label(lu_txt, vic_font, MenuStack.highlight_color, HORIZONTAL_ALIGNMENT_LEFT, true)
				lu_lbl.clip_text = true
				_sub_menu_vbox.add_child(lu_lbl)
			var prompt_col := MenuStack.get_default_text_color()
			prompt_col.a = 0.85
			_sub_menu_vbox.add_child(_make_battle_label("Press OK to continue", vic_prompt_font, prompt_col, HORIZONTAL_ALIGNMENT_CENTER, true))
			if _sub_menu_panel != null:
				var fitted_h := clampf(maxf(_sub_menu_panel.size.y, _sub_menu_panel.get_combined_minimum_size().y), 78.0, maxf(78.0, cards_y - 10.0))
				_sub_menu_panel.size.y = fitted_h
				_sub_menu_panel.position.y = roundf(maxf(6.0, (cards_y - fitted_h) * 0.5))
		elif phase == "defeat" and bool(_battle_state.get("allow_loss", false)):
			var def_font := clampi(battle_victory_font_size, 9, 18)
			var def_title_font := def_font + 2
			var def_prompt_font := maxi(10, def_font - 2)
			var leader_name_d := String(GameRegistry.party[0].get("name", "Hero")) if not GameRegistry.party.is_empty() else "Hero"
			_sub_menu_vbox.add_child(_make_battle_label("DEFEATED", def_title_font, Color(0.95, 0.35, 0.30, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true))
			var dsep := ColorRect.new()
			dsep.custom_minimum_size = Vector2(0.0, 1.0)
			dsep.color = Color(0.62, 0.66, 0.74, 0.55)
			dsep.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_sub_menu_vbox.add_child(dsep)
			_sub_menu_vbox.add_child(_make_battle_label("%s's Party was Defeated.." % leader_name_d, def_font, MenuStack.get_default_text_color(), HORIZONTAL_ALIGNMENT_CENTER, true))
			_sub_menu_vbox.add_child(_make_battle_label("Press OK to continue", def_prompt_font, MenuStack.highlight_color, HORIZONTAL_ALIGNMENT_CENTER, true))
			if _sub_menu_panel != null:
				var fitted_h := clampf(maxf(_sub_menu_panel.size.y, _sub_menu_panel.get_combined_minimum_size().y), 78.0, maxf(78.0, cards_y - 10.0))
				_sub_menu_panel.size.y = fitted_h
				_sub_menu_panel.position.y = roundf(maxf(6.0, (cards_y - fitted_h) * 0.5))
		elif phase == "magic" or phase == "satk":
			var hdr_t := "%s  (Esc: Back)" % (GameRegistry.get_term("s_atk", "S ATK") if phase == "satk" else GameRegistry.get_term("magic", "Magic"))
			_sub_menu_vbox.add_child(_make_battle_label(hdr_t, 9, MenuStack.highlight_color))
			var list_ids := _get_hero_spell_list(hero, phase == "satk")
			if list_ids.is_empty():
				_sub_menu_vbox.add_child(_make_battle_label("(None learned)", battle_submenu_font_size))
			else:
				var sc := clampi(int(_battle_state.get("sub_cursor", 0)), 0, list_ids.size() - 1)
				var swin := _windowed_bounds(list_ids.size(), sc, 4)
				for i in range(swin.x, swin.y):
					var mid := list_ids[i]
					var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
					var cost := _get_spell_cost(hero, mg)
					var is_sa := bool(mg.get("is_special_attack", false))
					var can_pay := (int(hero.get("hp", 0)) > cost) if is_sa else (int(hero.get("mp", 0)) >= cost)
					var tcol := MenuStack.get_default_text_color() if can_pay else Color(0.55, 0.56, 0.60, 0.85)
					var row := _make_battle_row(i == sc, 13.0)
					var rhb := HBoxContainer.new()
					row.add_child(rhb)
					var nm := _make_battle_label(String(mg.get("name", "Magic")), battle_submenu_font_size, tcol)
					nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					rhb.add_child(nm)
					rhb.add_child(_make_battle_label("%s %d" % ["HP" if is_sa else mp_term, cost], 9, MenuStack.highlight_color if can_pay else tcol, HORIZONTAL_ALIGNMENT_RIGHT))
					_sub_menu_vbox.add_child(row)
				_add_battle_scrollbar(_sub_menu_hbox, list_ids.size(), 4, swin.x)
		elif phase == "item":
			_sub_menu_vbox.add_child(_make_battle_label("%s  (Esc: Back)" % GameRegistry.get_term("item", "Item"), 9, MenuStack.highlight_color))
			var usable := _get_usable_battle_items(hero)
			if usable.is_empty():
				_sub_menu_vbox.add_child(_make_battle_label("(No usable items)", battle_submenu_font_size))
			else:
				var sc := clampi(int(_battle_state.get("sub_cursor", 0)), 0, usable.size() - 1)
				var iwin := _windowed_bounds(usable.size(), sc, 4)
				for i in range(iwin.x, iwin.y):
					var entry: Dictionary = usable[i]
					var iid := int(entry["item_id"])
					var from_eq := bool(entry.get("from_equip", false))
					var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
					var row := _make_battle_row(i == sc, 13.0)
					var rhb := HBoxContainer.new()
					row.add_child(rhb)
					var nm := _make_battle_label(String(it.get("name", "Item")), battle_submenu_font_size)
					nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					rhb.add_child(nm)
					var qty_txt := "[E]" if from_eq else ("x%d" % GameRegistry.get_item_count(iid))
					var qty_col := MenuStack.highlight_color if from_eq else Color(-1.0, -1.0, -1.0, -1.0)
					rhb.add_child(_make_battle_label(qty_txt, 9, qty_col, HORIZONTAL_ALIGNMENT_RIGHT))
					_sub_menu_vbox.add_child(row)
				_add_battle_scrollbar(_sub_menu_hbox, usable.size(), 4, iwin.x)
		elif phase == "plan":
			var plan_hero := GameRegistry.party[plan_hi] if total_party > 0 else {}
			var hdr_hb := HBoxContainer.new()
			hdr_hb.custom_minimum_size = Vector2(0.0, 11.0)
			hdr_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var l1_lbl := _make_battle_label("< L1", 9, Color(0.85, 0.90, 0.96, 1.0), HORIZONTAL_ALIGNMENT_LEFT, true)
			l1_lbl.custom_minimum_size = Vector2(36.0, 11.0)
			hdr_hb.add_child(l1_lbl)
			var title_lbl := _make_battle_label("Settings: %s" % String(plan_hero.get("name", "Hero")), 9, MenuStack.highlight_color, HORIZONTAL_ALIGNMENT_CENTER, true)
			title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hdr_hb.add_child(title_lbl)
			var r1_lbl := _make_battle_label("R1 >", 9, Color(0.85, 0.90, 0.96, 1.0), HORIZONTAL_ALIGNMENT_RIGHT, true)
			r1_lbl.custom_minimum_size = Vector2(36.0, 11.0)
			hdr_hb.add_child(r1_lbl)
			_sub_menu_vbox.add_child(hdr_hb)

			var plan_rows := _get_battle_plan_rows()
			var sc := clampi(int(_battle_state.get("sub_cursor", 0)), 0, maxi(0, plan_rows.size() - 1))
			var on_col := MenuStack.get_default_text_color()
			var off_col := Color(0.48, 0.50, 0.56, 0.85)
			for i in range(plan_rows.size()):
				var entry: Dictionary = plan_rows[i]
				var enabled := GameRegistry.is_hero_plan_enabled(plan_hero, int(entry["bit"]))
				var row_hb := HBoxContainer.new()
				row_hb.custom_minimum_size = Vector2(0.0, 11.0)
				row_hb.add_theme_constant_override("separation", 6)
				row_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var sel_box := _make_battle_row(i == sc, 11.0)
				sel_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sel_box.add_child(_make_battle_label(String(entry["label"]), 9, on_col, HORIZONTAL_ALIGNMENT_LEFT, true))
				row_hb.add_child(sel_box)
				var yes_lbl := _make_battle_label("Yes", 9, on_col if enabled else off_col, HORIZONTAL_ALIGNMENT_CENTER, true)
				yes_lbl.custom_minimum_size = Vector2(32.0, 11.0)
				row_hb.add_child(yes_lbl)
				var no_lbl := _make_battle_label("No", 9, off_col if enabled else on_col, HORIZONTAL_ALIGNMENT_CENTER, true)
				no_lbl.custom_minimum_size = Vector2(28.0, 11.0)
				row_hb.add_child(no_lbl)
				_sub_menu_vbox.add_child(row_hb)
		elif phase == "config":
			_sub_menu_vbox.add_child(_make_battle_label("Config  (L/R/Enter | Esc: Back)", 9, MenuStack.highlight_color))
			var msg_spd_txt := BATTLE_MSG_SPEED_LABELS[clampi(battle_message_speed, 0, BATTLE_MSG_SPEED_LABELS.size() - 1)]
			var cfg_rows := [
				["Message Speed", msg_spd_txt],
				["Start Battle", "Auto" if start_battle_auto else "Manual"],
				["Show Max HP", "On" if show_max_hp_in_cards else "Off"],
				["Target Enemy HP", "On" if show_enemy_hp_on_target else "Off"],
				["Audio", "On" if AudioDirector.audio_enabled else "Off"],
			]
			if GameRegistry.is_playtest_debug_available():
				cfg_rows.append(["[Dbg] God Mode", "On" if GameRegistry.debug_battle_god_mode else "Off"])
				cfg_rows.append(["[Dbg] One-Hit KO", "On" if GameRegistry.debug_battle_instant_win else "Off"])
			var sc := clampi(int(_battle_state.get("sub_cursor", 0)), 0, cfg_rows.size() - 1)
			var win_start := clampi(sc - 2, 0, maxi(0, cfg_rows.size() - 5))
			var win_end := mini(cfg_rows.size(), win_start + 5)
			for i in range(win_start, win_end):
				var row := _make_battle_row(i == sc, 12.0)
				var rhb := HBoxContainer.new()
				row.add_child(rhb)
				var nm := _make_battle_label(String(cfg_rows[i][0]), battle_submenu_font_size)
				nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				rhb.add_child(nm)
				rhb.add_child(_make_battle_label(String(cfg_rows[i][1]), 9, MenuStack.highlight_color, HORIZONTAL_ALIGNMENT_RIGHT))
				_sub_menu_vbox.add_child(row)


func _is_offensive_magic_effect(eff: int) -> bool:
	return eff in [1, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 25]


func _is_cure_magic_effect(eff: int) -> bool:
	return eff in [2, 3, 4, 5, 6, 7, 8, 10, 11, 36]


func _is_aid_magic_effect(eff: int) -> bool:
	return eff in [22, 23, 24, 26, 27, 28, 29]


func _can_hero_cast_magic(hero: Dictionary, mg: Dictionary) -> bool:
	if hero.is_empty() or mg.is_empty():
		return false
	var is_sa := bool(mg.get("is_special_attack", false)) or bool(mg.get("is_satk", false))
	var cost := _get_spell_cost(hero, mg)
	if is_sa:
		return GameRegistry.is_game_system_enabled(GameRegistry.SYS_FLAG_SKILL) and int(hero.get("hp", 0)) > cost
	if not GameRegistry.is_game_system_enabled(0):
		return false
	if (int(hero.get("status_flags", 0)) & 0x08) != 0:
		return false
	return int(hero.get("mp", 0)) >= cost


func _estimate_hero_attack_action(hi: int, hero: Dictionary) -> Dictionary:
	var enemies: Array = _battle_state.get("enemies", [])
	var hstates: Array = _battle_state.get("hero_states", [])
	var hs: Dictionary = hstates[hi] if hi >= 0 and hi < hstates.size() else {}
	var stats := GameRegistry.get_hero_combat_stats(hero)
	var rh: Dictionary = stats["rhand_item"]
	var lh: Dictionary = stats["lhand_item"]
	var rh_is_weap := not rh.is_empty() and int(rh.get("item_type", 0)) == 1
	var lh_is_weap := not lh.is_empty() and int(lh.get("item_type", 0)) == 1
	var atk_hands: Array = []
	if rh_is_weap and lh_is_weap:
		atk_hands.append({"atk": int(stats["atk_r"]), "item": rh})
		atk_hands.append({"atk": int(stats["atk_l"]), "item": lh})
	elif lh_is_weap:
		atk_hands.append({"atk": int(stats["atk_l"]), "item": lh})
	else:
		atk_hands.append({"atk": int(stats["atk_r"]), "item": rh if rh_is_weap else {}})

	var best_tgt := -1
	var best_dmg := -1.0
	var best_kills := -1
	for en_idx in range(enemies.size()):
		var cand_en: Dictionary = enemies[en_idx]
		if not _is_enemy_targetable(cand_en):
			continue
		var total_dmg := 0.0
		var kills := 0
		var per_enemy_dmg: Dictionary = {}
		for hand in atk_hands:
			var weap: Dictionary = hand["item"]
			var hits := maxi(1, int(weap.get("attack_hits", 1)))
			var w_range := int(weap.get("attack_range", 0))
			var w_class := int(weap.get("magic_class", 3))
			var atk_val := int(hand["atk"]) + int(hs.get("atk_mod", 0))
			for tidx in _resolve_enemy_targets(en_idx, w_range):
				var ten: Dictionary = enemies[tidx]
				var def_val := int(ten["mon"].get("def", 0)) + int(ten.get("def_mod", 0))
				var base := float(maxi(0, atk_val - def_val)) * (1.0 if bool(hs.get("charge", false)) else 0.5)
				var cmult := _get_class_multiplier(w_class, int(ten["mon"].get("magic_class", 3)))
				var hdmg := maxf(1.0, base * cmult)
				if bool(ten.get("guarding", false)):
					hdmg *= 0.5
				if int(ten.get("shield", 0)) == 4:
					hdmg *= 0.5
				var sum_d := hdmg * float(hits)
				total_dmg += sum_d
				per_enemy_dmg[tidx] = float(per_enemy_dmg.get(tidx, 0.0)) + sum_d
		for tidx in per_enemy_dmg.keys():
			if float(per_enemy_dmg[tidx]) >= float(int(enemies[tidx].get("hp", 0))):
				kills += 1
		if kills > best_kills or (kills == best_kills and total_dmg > best_dmg):
			best_kills = kills
			best_dmg = total_dmg
			best_tgt = en_idx
	if best_tgt < 0:
		return {}
	return {
		"action": {"kind": "attack", "target_idx": best_tgt},
		"dmg": best_dmg,
		"score": best_dmg + (0.5 if best_kills > 0 else 0.0),
		"cost_penalty": 0.0,
	}


func _estimate_magic_offense_action(mg: Dictionary, action_kind: String, param_id: int, equip_slot: String, extra_cost_penalty: float) -> Dictionary:
	var eff := int(mg.get("effect_id", 1))
	if not _is_offensive_magic_effect(eff):
		return {}
	var enemies: Array = _battle_state.get("enemies", [])
	var pwr := int(mg.get("power", 0))
	var rng := int(mg.get("range", 0))
	var mclass := int(mg.get("magic_class", 3))
	var best_tgt := -1
	var best_dmg := 0.0
	var best_score := 0.0
	var max_cand := 1 if rng >= 2 else enemies.size()
	for en_idx in range(max_cand):
		if rng < 2 and not _is_enemy_targetable(enemies[en_idx]):
			continue
		var tgts := _resolve_enemy_targets(en_idx, rng)
		if tgts.is_empty():
			continue
		var sum_dmg := 0.0
		var sum_score := 0.0
		for tidx in tgts:
			var en: Dictionary = enemies[tidx]
			if not _is_enemy_targetable(en):
				continue
			var res_arr: Array = en["mon"].get("magic_resist", [0, 0, 0, 0])
			var res_pct := clampi(int(res_arr[clampi(mclass, 0, 3)]), 0, 100)
			if eff in [1, 25]:
				var tgt_class := int(en["mon"].get("magic_class", 3))
				var mult := _get_class_multiplier(mclass, tgt_class)
				var edmg := float(pwr) * (1.0 - float(res_pct) / 100.0) * mult
				if pwr > 0:
					edmg = maxf(1.0, edmg)
				sum_dmg += edmg
				sum_score += edmg
			elif eff >= 12 and eff <= 14:
				var mod_k := "atk_mod" if eff == 12 else ("def_mod" if eff == 13 else "agi_mod")
				if int(en.get(mod_k, 0)) == 0 and res_pct < 100:
					sum_score += maxf(6.0, float(pwr) * 0.6)
			elif eff >= 15 and eff <= 20:
				var bit := _status_bit_at(eff - 15)
				if (int(en.get("status_flags", 0)) & bit) == 0 and res_pct < 100:
					sum_score += (20.0 if eff in [18, 19, 20] else 12.0) * (1.0 - float(res_pct) / 100.0)
			elif eff == 21 and res_pct < 100:
				sum_score += float(int(en.get("hp", 20))) * (1.0 - float(res_pct) / 100.0) * 0.65
		if sum_score > best_score:
			best_score = sum_score
			best_dmg = sum_dmg
			best_tgt = tgts[0]
	if best_tgt < 0 or best_score <= 0.0:
		return {}
	return {
		"action": {"kind": action_kind, "param_id": param_id, "target_idx": best_tgt, "equip_slot": equip_slot},
		"dmg": best_dmg,
		"score": best_score,
		"cost_penalty": extra_cost_penalty,
	}


func _pick_auto_offense(hi: int, hero: Dictionary) -> Dictionary:
	var cands: Array[Dictionary] = []
	if GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_NORMAL_ATTACK):
		var atk_est := _estimate_hero_attack_action(hi, hero)
		if not atk_est.is_empty():
			cands.append(atk_est)
	for mid in _get_hero_spell_list(hero, false):
		if not GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_USE_MAGIC):
			break
		var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
		if _can_hero_cast_magic(hero, mg):
			var pen := 0.25 + float(_get_spell_cost(hero, mg)) * 0.02
			var est := _estimate_magic_offense_action(mg, "cast_magic", mid, "", pen)
			if not est.is_empty():
				cands.append(est)
	for sid in _get_hero_spell_list(hero, true):
		if not GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_USE_SATK):
			break
		var smg: Dictionary = GameRegistry.magics_by_id.get(sid, {})
		if _can_hero_cast_magic(hero, smg):
			var pen := 0.25 + float(_get_spell_cost(hero, smg)) * 0.02
			var est := _estimate_magic_offense_action(smg, "cast_magic", sid, "", pen)
			if not est.is_empty():
				cands.append(est)
	if GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_USE_ITEM):
		for entry in _get_usable_battle_items(hero):
			var iid := int(entry["item_id"])
			var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
			var mag_id := int(it.get("attached_magic_id", 0))
			if int(it.get("item_type", 0)) == 7 or mag_id <= 0:
				continue
			var img: Dictionary = GameRegistry.magics_by_id.get(mag_id, {})
			var brk := GameRegistry.get_item_break_rate_pct(it)
			var pen := 0.05 if brk == 0 else (0.5 + float(brk) * 0.02)
			var est := _estimate_magic_offense_action(img, "use_item", iid, String(entry.get("slot", "")), pen)
			if not est.is_empty():
				cands.append(est)
	if cands.is_empty():
		return {}
	cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa := float(a["score"]) - float(a["cost_penalty"])
		var sb := float(b["score"]) - float(b["cost_penalty"])
		return sa > sb
	)
	return cands[0]


func _find_best_cure_action(hero: Dictionary, req_kind: String, status_bit: int, prefer_all: bool) -> Dictionary:
	var allow_magic := GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_CURE_MAGIC)
	var allow_satk := GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_CURE_SATK)
	var allow_item := GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_CURE_ITEM)
	var cands: Array[Dictionary] = []

	for is_sa in [false, true]:
		if (is_sa and not allow_satk) or (not is_sa and not allow_magic):
			continue
		for mid in _get_hero_spell_list(hero, is_sa):
			var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
			if not _can_hero_cast_magic(hero, mg):
				continue
			var eff := int(mg.get("effect_id", 0))
			if not _is_cure_magic_effect(eff):
				continue
			var rng := int(mg.get("range", 0))
			var pwr := int(mg.get("power", 0))
			var matches := false
			var val := 0.0
			match req_kind:
				"revive":
					matches = (eff == 10)
					val = 100.0
				"petrify":
					matches = (eff == 8 or eff == 11)
					val = 100.0 if eff == 8 else 110.0
				"hp":
					matches = (eff == 2 or eff == 11)
					val = float(pwr if eff == 2 else 999) + (50.0 if (prefer_all and rng >= 1) else 0.0)
				"mp":
					matches = (eff == 36)
					val = float(pwr) + (25.0 if (prefer_all and rng >= 1) else 0.0)
				"status":
					matches = (eff == 11) or (GameRegistry.get_magic_cure_mask(eff) & status_bit) != 0
					val = 80.0 if eff != 11 else 75.0
			if matches:
				cands.append({"kind": "cast_magic", "param_id": mid, "equip_slot": "", "val": val, "pen": 0.2 + float(_get_spell_cost(hero, mg)) * 0.02})

	if allow_item:
		for entry in _get_usable_battle_items(hero):
			var iid := int(entry["item_id"])
			var slot := String(entry.get("slot", ""))
			var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
			var itype := int(it.get("item_type", 0))
			var brk := GameRegistry.get_item_break_rate_pct(it)
			var pen := 0.05 if brk == 0 else (0.6 + float(brk) * 0.02)
			if itype == 7:
				var sub := int(it.get("sub_type", 0))
				var pwr := int(it.get("power", 0))
				var matches := false
				var val := 0.0
				match req_kind:
					"revive":
						matches = (sub == 8)
						val = 100.0
					"petrify":
						matches = (sub == 7 or sub == 9)
						val = 100.0
					"hp":
						matches = (sub == 0 and pwr > 0)
						val = float(pwr)
					"mp":
						matches = (sub == 1 and pwr > 0)
						val = float(pwr)
					"status":
						matches = (GameRegistry.get_medicine_cure_mask(sub) & status_bit) != 0
						val = 80.0
				if matches:
					cands.append({"kind": "use_item", "param_id": iid, "equip_slot": slot, "val": val, "pen": pen})
			elif int(it.get("attached_magic_id", 0)) > 0:
				var img: Dictionary = GameRegistry.magics_by_id.get(int(it.get("attached_magic_id", 0)), {})
				var eff := int(img.get("effect_id", 0))
				var rng := int(img.get("range", 0))
				var pwr := int(img.get("power", 0))
				var matches := false
				var val := 0.0
				if req_kind == "revive" and eff == 10:
					matches = true; val = 100.0
				elif req_kind == "petrify" and eff in [8, 11]:
					matches = true; val = 100.0
				elif req_kind == "hp" and eff in [2, 11]:
					matches = true; val = float(pwr if eff == 2 else 999) + (50.0 if (prefer_all and rng >= 1) else 0.0)
				elif req_kind == "mp" and eff == 36:
					matches = true; val = float(pwr)
				elif req_kind == "status" and (eff == 11 or (GameRegistry.get_magic_cure_mask(eff) & status_bit) != 0):
					matches = true; val = 80.0
				if matches:
					cands.append({"kind": "use_item", "param_id": iid, "equip_slot": slot, "val": val, "pen": pen})

	if cands.is_empty():
		return {}
	cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return (float(a["val"]) - float(a["pen"])) > (float(b["val"]) - float(b["pen"]))
	)
	return cands[0]


func _pick_auto_cure(hero: Dictionary) -> Dictionary:
	# 1. Dead allies
	for ai in range(GameRegistry.party.size()):
		var ally: Dictionary = GameRegistry.party[ai]
		if int(ally.get("hp", 0)) <= 0:
			var act := _find_best_cure_action(hero, "revive", 0, false)
			if not act.is_empty():
				act["target_idx"] = ai
				return act
	# 2. Petrified allies
	for ai in range(GameRegistry.party.size()):
		var ally: Dictionary = GameRegistry.party[ai]
		if int(ally.get("hp", 0)) > 0 and (int(ally.get("status_flags", 0)) & GameRegistry.STATUS_PETRIFY) != 0:
			var act := _find_best_cure_action(hero, "petrify", GameRegistry.STATUS_PETRIFY, false)
			if not act.is_empty():
				act["target_idx"] = ai
				return act
	# 3. Hurt alive allies (HP <= 50% maxHp)
	var hurt_indices: Array[int] = []
	var lowest_idx := -1
	var lowest_ratio := 2.0
	for ai in range(GameRegistry.party.size()):
		var ally: Dictionary = GameRegistry.party[ai]
		if not _is_hero_alive(ally):
			continue
		var cur_hp := int(ally.get("hp", 0))
		var max_hp := maxi(1, int(ally.get("maxHp", 1)))
		if cur_hp * 2 <= max_hp:
			hurt_indices.append(ai)
			var ratio := float(cur_hp) / float(max_hp)
			if ratio < lowest_ratio:
				lowest_ratio = ratio
				lowest_idx = ai
	if lowest_idx >= 0:
		var act := _find_best_cure_action(hero, "hp", 0, hurt_indices.size() >= 2)
		if not act.is_empty():
			act["target_idx"] = lowest_idx
			return act
	# 4. Low MP allies (MP <= 25% maxMp)
	for ai in range(GameRegistry.party.size()):
		var ally: Dictionary = GameRegistry.party[ai]
		if not _is_hero_alive(ally):
			continue
		var max_mp := int(ally.get("maxMp", 0))
		var cur_mp := int(ally.get("mp", 0))
		if max_mp > 0 and cur_mp * 4 <= max_mp and not _get_hero_spell_list(ally, false).is_empty():
			var act := _find_best_cure_action(hero, "mp", 0, false)
			if not act.is_empty():
				act["target_idx"] = ai
				return act
	# 5. Debilitating status effects
	for bit in [GameRegistry.STATUS_PARALYZE, GameRegistry.STATUS_SLEEP, GameRegistry.STATUS_CONFUSE, GameRegistry.STATUS_SILENCE, GameRegistry.STATUS_POISON]:
		for ai in range(GameRegistry.party.size()):
			var ally: Dictionary = GameRegistry.party[ai]
			if _is_hero_alive(ally) and (int(ally.get("status_flags", 0)) & bit) != 0:
				var act := _find_best_cure_action(hero, "status", bit, false)
				if not act.is_empty():
					act["target_idx"] = ai
					return act
	return {}


func _find_aid_target_for_effect(eff: int) -> int:
	var hstates: Array = _battle_state.get("hero_states", [])
	for ai in range(GameRegistry.party.size()):
		if not _is_hero_alive(GameRegistry.party[ai]):
			continue
		var ahs: Dictionary = hstates[ai] if ai < hstates.size() else {}
		if eff == 22 and int(ahs.get("atk_mod", 0)) <= 0:
			return ai
		if eff == 23 and int(ahs.get("def_mod", 0)) <= 0:
			return ai
		if eff == 24 and int(ahs.get("agi_mod", 0)) <= 0:
			return ai
		if eff >= 26 and eff <= 29 and int(ahs.get("shield", 0)) == 0:
			return ai
	return -1


func _pick_auto_aid(hero: Dictionary) -> Dictionary:
	var allow_magic := GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_AID_MAGIC)
	var allow_satk := GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_AID_SATK)
	var allow_item := GameRegistry.is_hero_plan_enabled(hero, GameRegistry.PLAN_AID_ITEM)
	for is_sa in [false, true]:
		if (is_sa and not allow_satk) or (not is_sa and not allow_magic):
			continue
		for mid in _get_hero_spell_list(hero, is_sa):
			var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
			if not _can_hero_cast_magic(hero, mg):
				continue
			var eff := int(mg.get("effect_id", 0))
			if not _is_aid_magic_effect(eff):
				continue
			var tgt := _find_aid_target_for_effect(eff)
			if tgt >= 0:
				return {"kind": "cast_magic", "param_id": mid, "target_idx": tgt, "equip_slot": ""}
	if allow_item:
		for entry in _get_usable_battle_items(hero):
			var iid := int(entry["item_id"])
			var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
			var mag_id := int(it.get("attached_magic_id", 0))
			if int(it.get("item_type", 0)) == 7 or mag_id <= 0:
				continue
			var img: Dictionary = GameRegistry.magics_by_id.get(mag_id, {})
			var eff := int(img.get("effect_id", 0))
			if not _is_aid_magic_effect(eff):
				continue
			var tgt := _find_aid_target_for_effect(eff)
			if tgt >= 0:
				return {"kind": "use_item", "param_id": iid, "target_idx": tgt, "equip_slot": String(entry.get("slot", ""))}
	return {}


func _choose_auto_hero_action(hi: int) -> Dictionary:
	if hi < 0 or hi >= GameRegistry.party.size():
		return {"kind": "guard"}
	var hero: Dictionary = GameRegistry.party[hi]
	var total_enemy_hp := 0
	for en in _battle_state.get("enemies", []):
		if _is_enemy_alive(en):
			total_enemy_hp += int(en.get("hp", 0))

	var best_offense := _pick_auto_offense(hi, hero)
	var kill_ratio := 0.0
	if not best_offense.is_empty() and total_enemy_hp > 0:
		kill_ratio = float(best_offense.get("dmg", 0.0)) / float(total_enemy_hp)

	# PS1 OVL[15] 0x80121bc0: finish off weak enemies immediately when offense >= 95% of remaining HP.
	if not best_offense.is_empty() and kill_ratio >= 0.95:
		return best_offense["action"] as Dictionary

	var cure_act := _pick_auto_cure(hero)
	if not cure_act.is_empty():
		return cure_act

	if kill_ratio < 0.50:
		var aid_act := _pick_auto_aid(hero)
		if not aid_act.is_empty():
			return aid_act

	if not best_offense.is_empty():
		return best_offense["action"] as Dictionary
	return {"kind": "guard"}


func _status_tag(flags: int) -> String:
	if (flags & 0x04) != 0: return "PET"
	if (flags & 0x02) != 0: return "PAR"
	if (flags & 0x01) != 0: return "POS"
	if (flags & 0x10) != 0: return "SLP"
	if (flags & 0x20) != 0: return "CON"
	if (flags & 0x08) != 0: return "SIL"
	return ""


func _get_hero_spell_list(hero: Dictionary, satk_only: bool) -> Array[int]:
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


func _get_spell_cost(hero: Dictionary, mg: Dictionary) -> int:
	var c := int(mg.get("mp_cost", 0))
	if not bool(mg.get("is_special_attack", false)) and _hero_has_battle_ability(hero, GameRegistry.ABILITY_HALF_MP_COST):
		c = maxi(1, c / 2) if c > 0 else 0
	return c


func _get_usable_inventory_ids() -> Array[int]:
	var res: Array[int] = []
	for iid in GameRegistry.get_positive_inventory_ids():
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		var itype := int(it.get("item_type", 0))
		if itype in [6, 7] or (itype in [1, 2, 3, 4, 5] and int(it.get("attached_magic_id", 0)) > 0):
			res.append(iid)
	return res


func _get_usable_battle_items(hero: Dictionary) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	var eq_var: Variant = hero.get("equip", {})
	if typeof(eq_var) == TYPE_DICTIONARY:
		var eq := eq_var as Dictionary
		for slot in GameRegistry.EQUIP_SLOT_NAMES:
			var eid := int(eq.get(slot, 0))
			if eid <= 0:
				continue
			var eit: Dictionary = GameRegistry.items_by_id.get(eid, {})
			if int(eit.get("attached_magic_id", 0)) > 0:
				res.append({"item_id": eid, "from_equip": true, "slot": slot})
	for iid in _get_usable_inventory_ids():
		res.append({"item_id": iid, "from_equip": false, "slot": ""})
	return res


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	_handle_battle_input(event)
	get_viewport().set_input_as_handled()


func _cycle_enemy_target(step: int) -> void:
	var enemies: Array = _battle_state.get("enemies", [])
	if enemies.is_empty():
		return
	var cur := int(_battle_state.get("target_idx", 0))
	var tgt_range := int(_battle_state.get("target_range", 0))
	if tgt_range == 1 and cur >= 0 and cur < enemies.size():
		var cur_mid := int(enemies[cur]["mon"].get("id", -1))
		for k in range(1, enemies.size() + 1):
			var cand := posmod(cur + step * k, enemies.size())
			if _is_enemy_targetable(enemies[cand]) and int(enemies[cand]["mon"].get("id", -1)) != cur_mid:
				_battle_state["target_idx"] = cand
				AudioDirector.play_sfx(cursor_move_sfx)
				_render_battle()
				return
	for k in range(1, enemies.size() + 1):
		var cand := posmod(cur + step * k, enemies.size())
		if _is_enemy_targetable(enemies[cand]):
			_battle_state["target_idx"] = cand
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
			return


func _cycle_ally_target(step: int) -> void:
	if GameRegistry.party.is_empty():
		return
	var cur := int(_battle_state.get("ally_target_idx", 0))
	_battle_state["ally_target_idx"] = posmod(cur + step, GameRegistry.party.size())
	AudioDirector.play_sfx(cursor_move_sfx)
	_render_battle()


func _is_support_magic_effect(eff: int) -> bool:
	return eff in [2, 3, 4, 5, 6, 7, 8, 10, 11, 22, 23, 24, 26, 27, 28, 29, 36]


func _get_battle_plan_rows() -> Array[Dictionary]:
	var m_term := GameRegistry.get_term("magic", "Magic")
	var s_term := GameRegistry.get_term("s_atk", "S ATK")
	var i_term := GameRegistry.get_term("item", "Item")
	return [
		{"bit": GameRegistry.PLAN_NORMAL_ATTACK, "label": "Normal Attack"},
		{"bit": GameRegistry.PLAN_USE_MAGIC, "label": "Use %s" % m_term},
		{"bit": GameRegistry.PLAN_USE_SATK, "label": "Use %s" % s_term},
		{"bit": GameRegistry.PLAN_USE_ITEM, "label": "Use %s" % i_term},
		{"bit": GameRegistry.PLAN_CURE_MAGIC, "label": "Cure by %s" % m_term},
		{"bit": GameRegistry.PLAN_CURE_SATK, "label": "Cure by %s" % s_term},
		{"bit": GameRegistry.PLAN_CURE_ITEM, "label": "Cure by %s" % i_term},
		{"bit": GameRegistry.PLAN_AID_MAGIC, "label": "Aid by %s" % m_term},
		{"bit": GameRegistry.PLAN_AID_SATK, "label": "Aid by %s" % s_term},
		{"bit": GameRegistry.PLAN_AID_ITEM, "label": "Aid by %s" % i_term},
	]


func _handle_battle_input(event: InputEvent) -> void:
	if bool(_battle_state.get("auto_battle", false)) and (event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE)):
		_battle_state["auto_battle"] = false
		_battle_state["auto_hint_shown"] = false
		_battle_state["feedback"] = "Auto cancelled."
		AudioDirector.play_sfx(cursor_move_sfx)
		if _waiting_banner_confirm:
			_waiting_banner_confirm = false
			_banner_confirmed.emit()
		if not _resolving_round:
			_render_battle()
		return
	if _waiting_banner_confirm:
		var mb_w := event as InputEventMouseButton
		var clicked_w: bool = (mb_w != null and mb_w.pressed and mb_w.button_index == MOUSE_BUTTON_LEFT)
		if event.is_action_pressed("ui_accept") or clicked_w:
			_waiting_banner_confirm = false
			_banner_confirmed.emit()
		return
	if _resolving_round or _input_busy:
		return
	var mb := event as InputEventMouseButton
	var is_left_click: bool = (mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT)
	var phase := String(_battle_state.get("phase", "party_cmd"))
	if bool(_battle_state.get("interrupted", false)) or phase == "interrupted":
		return
	if bool(_battle_state.get("victory", false)) or phase == "victory":
		if event.is_action_pressed("ui_accept") or is_left_click:
			_battle_finished_won = true
			_battle_ended_cleanly = true
			_modal_closed.emit()
		return
	if bool(_battle_state.get("defeat", false)) or phase == "defeat":
		if event.is_action_pressed("ui_accept") or is_left_click:
			_battle_finished_won = false
			_battle_ended_cleanly = true
			_modal_closed.emit()
		return

	if phase == "party_cmd":
		var popts := _get_party_cmd_options()
		if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
			_battle_state["party_cmd_cursor"] = (int(_battle_state.get("party_cmd_cursor", 0)) - 1 + popts.size()) % popts.size()
			_battle_state["feedback"] = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
			_battle_state["party_cmd_cursor"] = (int(_battle_state.get("party_cmd_cursor", 0)) + 1) % popts.size()
			_battle_state["feedback"] = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif event.is_action_pressed("ui_accept"):
			_battle_state["feedback"] = ""
			var pkey := popts[clampi(int(_battle_state.get("party_cmd_cursor", 0)), 0, popts.size() - 1)]
			match pkey:
				"fight":
					AudioDirector.play_sfx(choice_confirm_sfx, 10)
					_input_busy = true
					await _advance_to_next_controllable_hero(0)
					_input_busy = false
				"auto":
					AudioDirector.play_sfx(choice_confirm_sfx, 10)
					_battle_state["auto_battle"] = true
					_input_busy = true
					await _show_auto_battle_notice_once()
					if not _active or not bool(_battle_state.get("auto_battle", false)):
						_input_busy = false
						if _active:
							_render_battle()
						return
					await _advance_to_next_controllable_hero(0)
					_input_busy = false
				"flee":
					_input_busy = true
					await _attempt_flee()
					_input_busy = false
				"plan":
					_battle_state["phase"] = "plan"
					_battle_state["sub_cursor"] = 0
					_battle_state["plan_hero_idx"] = clampi(int(_battle_state.get("plan_hero_idx", 0)), 0, maxi(0, GameRegistry.party.size() - 1))
					AudioDirector.play_sfx(choice_confirm_sfx)
					_render_battle()
				"config":
					_battle_state["phase"] = "config"
					_battle_state["sub_cursor"] = 0
					AudioDirector.play_sfx(choice_confirm_sfx)
					_render_battle()
		return

	if phase == "plan":
		if event.is_action_pressed("ui_cancel"):
			_battle_state["phase"] = "party_cmd"
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
			return
		var plan_rows := _get_battle_plan_rows()
		var rsz := plan_rows.size()
		var psz := maxi(1, GameRegistry.party.size())
		var hero_step := 0
		if GameRegistry.is_l1_action_pressed(event):
			hero_step = -1
		elif GameRegistry.is_r1_action_pressed(event):
			hero_step = 1
		if hero_step != 0:
			_battle_state["plan_hero_idx"] = posmod(int(_battle_state.get("plan_hero_idx", 0)) + hero_step, psz)
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
			return
		if event.is_action_pressed("ui_up"):
			_battle_scroll_action = "ui_up"
			_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_step_battle_submenu_scroll(-1, false)
		elif event.is_action_pressed("ui_down"):
			_battle_scroll_action = "ui_down"
			_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_step_battle_submenu_scroll(1, false)
		elif event.is_action_pressed("ui_left") or GameRegistry.is_l1_action_pressed(event):
			if event.is_action_pressed("ui_left"):
				_battle_scroll_action = "ui_left"
				_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_page_battle_submenu_scroll(-1, false)
		elif event.is_action_pressed("ui_right") or GameRegistry.is_r1_action_pressed(event):
			if event.is_action_pressed("ui_right"):
				_battle_scroll_action = "ui_right"
				_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_page_battle_submenu_scroll(1, false)
		elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept"):
			var sc := clampi(int(_battle_state.get("sub_cursor", 0)), 0, rsz - 1)
			var phi := clampi(int(_battle_state.get("plan_hero_idx", 0)), 0, psz - 1)
			if phi < GameRegistry.party.size():
				var phero := GameRegistry.party[phi]
				var bit := int(plan_rows[sc]["bit"])
				if event.is_action_pressed("ui_left"):
					GameRegistry.set_hero_plan_enabled(phero, bit, true)
				elif event.is_action_pressed("ui_right"):
					GameRegistry.set_hero_plan_enabled(phero, bit, false)
				else:
					GameRegistry.toggle_hero_plan_bit(phero, bit)
			AudioDirector.play_sfx(choice_confirm_sfx)
			_render_battle()
		return

	if phase == "config":
		if event.is_action_pressed("ui_cancel"):
			_battle_state["phase"] = "party_cmd"
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
			return
		var cfg_cnt := _get_battle_submenu_list_len("config")
		if event.is_action_pressed("ui_up"):
			_battle_scroll_action = "ui_up"
			_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_step_battle_submenu_scroll(-1, false)
		elif event.is_action_pressed("ui_down"):
			_battle_scroll_action = "ui_down"
			_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_step_battle_submenu_scroll(1, false)
		elif event.is_action_pressed("ui_left") or GameRegistry.is_l1_action_pressed(event):
			if event.is_action_pressed("ui_left"):
				_battle_scroll_action = "ui_left"
				_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_page_battle_submenu_scroll(-1, false)
		elif event.is_action_pressed("ui_right") or GameRegistry.is_r1_action_pressed(event):
			if event.is_action_pressed("ui_right"):
				_battle_scroll_action = "ui_right"
				_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_page_battle_submenu_scroll(1, false)
		elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept"):
			var sc := clampi(int(_battle_state.get("sub_cursor", 0)), 0, cfg_cnt - 1)
			match sc:
				0:
					var spd_cnt := BATTLE_MSG_SPEED_LABELS.size()
					var step := -1 if event.is_action_pressed("ui_left") else 1
					battle_message_speed = posmod(battle_message_speed + step, spd_cnt)
				1:
					start_battle_auto = not start_battle_auto
				2:
					show_max_hp_in_cards = not show_max_hp_in_cards
				3:
					show_enemy_hp_on_target = not show_enemy_hp_on_target
				4:
					AudioDirector.set_audio_enabled(not AudioDirector.audio_enabled)
				5:
					GameRegistry.set_debug_battle_god_mode(not GameRegistry.debug_battle_god_mode)
				6:
					GameRegistry.set_debug_battle_instant_win(not GameRegistry.debug_battle_instant_win)
			AudioDirector.play_sfx(choice_confirm_sfx)
			_render_battle()
		return

	var cur_hi := clampi(int(_battle_state.get("cmd_hero_idx", 0)), 0, maxi(0, GameRegistry.party.size() - 1))
	var hero := GameRegistry.party[cur_hi] if not GameRegistry.party.is_empty() else {}

	if phase == "target":
		var tgt_scope := String(_battle_state.get("target_scope", "enemy"))
		if event.is_action_pressed("ui_cancel"):
			_battle_state["phase"] = String(_battle_state.get("pending_return_phase", "command"))
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
			if tgt_scope == "ally":
				_cycle_ally_target(-1)
			else:
				_cycle_enemy_target(-1)
		elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
			if tgt_scope == "ally":
				_cycle_ally_target(1)
			else:
				_cycle_enemy_target(1)
		elif event.is_action_pressed("ui_accept"):
			var kind := String(_battle_state.get("pending_kind", "attack"))
			var param_id := int(_battle_state.get("pending_param", 0))
			var pending_slot := String(_battle_state.get("pending_equip_slot", ""))
			var chosen_tgt := int(_battle_state.get("ally_target_idx", cur_hi)) if tgt_scope == "ally" else int(_battle_state.get("target_idx", 0))
			_input_busy = true
			await _queue_hero_action(cur_hi, kind, param_id, chosen_tgt, pending_slot)
			_input_busy = false
		return

	if phase in ["magic", "satk", "item"]:
		if event.is_action_pressed("ui_cancel"):
			_battle_state["phase"] = "command"
			_battle_state["sub_menu"] = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
			return
		var spell_ids: Array[int] = []
		var battle_items: Array[Dictionary] = []
		if phase in ["magic", "satk"]:
			spell_ids = _get_hero_spell_list(hero, phase == "satk")
		else:
			battle_items = _get_usable_battle_items(hero)
		var list_sz := maxi(1, spell_ids.size() if phase in ["magic", "satk"] else battle_items.size())
		if event.is_action_pressed("ui_up"):
			_battle_scroll_action = "ui_up"
			_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_step_battle_submenu_scroll(-1, false)
		elif event.is_action_pressed("ui_down"):
			_battle_scroll_action = "ui_down"
			_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_step_battle_submenu_scroll(1, false)
		elif event.is_action_pressed("ui_left") or GameRegistry.is_l1_action_pressed(event):
			if event.is_action_pressed("ui_left"):
				_battle_scroll_action = "ui_left"
				_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_page_battle_submenu_scroll(-1, false)
		elif event.is_action_pressed("ui_right") or GameRegistry.is_r1_action_pressed(event):
			if event.is_action_pressed("ui_right"):
				_battle_scroll_action = "ui_right"
				_battle_scroll_timer = MenuStack.menu_scroll_initial_delay_sec
			_page_battle_submenu_scroll(1, false)
		elif event.is_action_pressed("ui_accept"):
			if phase in ["magic", "satk"] and not spell_ids.is_empty():
				var picked_id := spell_ids[clampi(int(_battle_state.get("sub_cursor", 0)), 0, spell_ids.size() - 1)]
				var mg: Dictionary = GameRegistry.magics_by_id.get(picked_id, {})
				var eff := int(mg.get("effect_id", 1))
				var rng := int(mg.get("range", 0))
				if rng < 2 and eff != 31 and (not _is_support_magic_effect(eff) or rng == 0):
					_battle_state["pending_kind"] = "cast_magic"
					_battle_state["pending_param"] = picked_id
					_battle_state["pending_equip_slot"] = ""
					_battle_state["pending_return_phase"] = phase
					_battle_state["target_scope"] = "ally" if _is_support_magic_effect(eff) else "enemy"
					_battle_state["target_range"] = rng if _battle_state["target_scope"] == "enemy" else 0
					if _battle_state["target_scope"] == "enemy":
						_battle_state["target_idx"] = _first_alive_enemy_idx()
					else:
						_battle_state["ally_target_idx"] = cur_hi
					_battle_state["phase"] = "target"
					AudioDirector.play_sfx(choice_confirm_sfx)
					_render_battle()
				else:
					_input_busy = true
					await _queue_hero_action(cur_hi, "cast_magic", picked_id, cur_hi if _is_support_magic_effect(eff) else _first_alive_enemy_idx())
					_input_busy = false
			elif phase == "item" and not battle_items.is_empty():
				var entry: Dictionary = battle_items[clampi(int(_battle_state.get("sub_cursor", 0)), 0, battle_items.size() - 1)]
				var picked_id := int(entry["item_id"])
				var equip_slot := String(entry.get("slot", ""))
				var it: Dictionary = GameRegistry.items_by_id.get(picked_id, {})
				var itype := int(it.get("item_type", 0))
				var mag_id := int(it.get("attached_magic_id", 0))
				var queue_tgt := cur_hi
				if itype == 7:
					_battle_state["pending_kind"] = "use_item"
					_battle_state["pending_param"] = picked_id
					_battle_state["pending_equip_slot"] = equip_slot
					_battle_state["pending_return_phase"] = "item"
					_battle_state["target_scope"] = "ally"
					_battle_state["target_range"] = 0
					_battle_state["ally_target_idx"] = cur_hi
					_battle_state["phase"] = "target"
					AudioDirector.play_sfx(choice_confirm_sfx)
					_render_battle()
					return
				if itype != 7 and mag_id > 0:
					var img: Dictionary = GameRegistry.magics_by_id.get(mag_id, {})
					var ieff := int(img.get("effect_id", 1))
					var irng := int(img.get("range", 0))
					var is_sup := _is_support_magic_effect(ieff)
					if irng < 2 and ieff != 31 and (not is_sup or irng == 0):
						_battle_state["pending_kind"] = "use_item"
						_battle_state["pending_param"] = picked_id
						_battle_state["pending_equip_slot"] = equip_slot
						_battle_state["pending_return_phase"] = "item"
						_battle_state["target_scope"] = "ally" if is_sup else "enemy"
						_battle_state["target_range"] = irng if _battle_state["target_scope"] == "enemy" else 0
						if _battle_state["target_scope"] == "enemy":
							_battle_state["target_idx"] = _first_alive_enemy_idx()
						else:
							_battle_state["ally_target_idx"] = cur_hi
						_battle_state["phase"] = "target"
						AudioDirector.play_sfx(choice_confirm_sfx)
						_render_battle()
						return
					if not is_sup:
						queue_tgt = _first_alive_enemy_idx()
				_input_busy = true
				await _queue_hero_action(cur_hi, "use_item", picked_id, queue_tgt, equip_slot)
				_input_busy = false
		return

	if phase != "command":
		return

	# phase == "command"
	if event.is_action_pressed("ui_cancel"):
		var prev_hi := _previous_controllable_hero(cur_hi)
		if prev_hi >= 0:
			_battle_state["cmd_hero_idx"] = prev_hi
			_battle_state["cmd_cursor"] = 0
			_battle_state["feedback"] = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif show_party_command_bar:
			_battle_state["phase"] = "party_cmd"
			_battle_state["feedback"] = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		return

	var opts := _get_cmd_options(hero)
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
		_battle_state["cmd_cursor"] = (int(_battle_state.get("cmd_cursor", 0)) - 1 + opts.size()) % opts.size()
		_battle_state["feedback"] = ""
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_battle()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
		_battle_state["cmd_cursor"] = (int(_battle_state.get("cmd_cursor", 0)) + 1) % opts.size()
		_battle_state["feedback"] = ""
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_battle()
	elif event.is_action_pressed("ui_accept"):
		_battle_state["feedback"] = ""
		var key := opts[clampi(int(_battle_state.get("cmd_cursor", 0)), 0, opts.size() - 1)]
		match key:
			"attack":
				var w_range := _get_weapon_attack_range(hero)
				var enemies_arr: Array = _battle_state.get("enemies", [])
				var cur_t := int(_battle_state.get("target_idx", 0))
				if enemies_arr.is_empty() or cur_t < 0 or cur_t >= enemies_arr.size() or not _is_enemy_targetable(enemies_arr[cur_t]):
					cur_t = _first_alive_enemy_idx()
					_battle_state["target_idx"] = cur_t
				if w_range >= 2:
					_input_busy = true
					await _queue_hero_action(cur_hi, "attack", 0, cur_t)
					_input_busy = false
				else:
					_battle_state["pending_kind"] = "attack"
					_battle_state["pending_param"] = 0
					_battle_state["pending_equip_slot"] = ""
					_battle_state["pending_return_phase"] = "command"
					_battle_state["target_scope"] = "enemy"
					_battle_state["target_range"] = w_range
					_battle_state["phase"] = "target"
					AudioDirector.play_sfx(choice_confirm_sfx)
					_render_battle()
			"magic_menu":
				_battle_state["phase"] = "magic"
				_battle_state["sub_menu"] = "magic"
				_battle_state["sub_cursor"] = 0
				AudioDirector.play_sfx(choice_confirm_sfx)
				_render_battle()
			"satk_menu":
				_battle_state["phase"] = "satk"
				_battle_state["sub_menu"] = "satk"
				_battle_state["sub_cursor"] = 0
				AudioDirector.play_sfx(choice_confirm_sfx)
				_render_battle()
			"item_menu":
				_battle_state["phase"] = "item"
				_battle_state["sub_menu"] = "item"
				_battle_state["sub_cursor"] = 0
				AudioDirector.play_sfx(choice_confirm_sfx)
				_render_battle()
			_:
				_input_busy = true
				await _queue_hero_action(cur_hi, key, 0, int(_battle_state.get("target_idx", 0)))
				_input_busy = false


func _queue_hero_action(hero_idx: int, kind: String, param_id: int, chosen_target: int = -1, equip_slot: String = "") -> void:
	var hstates: Array = _battle_state.get("hero_states", [])
	var tgt := chosen_target if chosen_target >= 0 else int(_battle_state.get("target_idx", 0))
	if hero_idx >= 0 and hero_idx < hstates.size():
		hstates[hero_idx]["queued"] = {
			"kind": kind,
			"param_id": param_id,
			"target_idx": tgt,
			"equip_slot": equip_slot,
		}
	AudioDirector.play_sfx(choice_confirm_sfx, 10)
	await _advance_to_next_controllable_hero(hero_idx + 1)
	if _active and not bool(_battle_state.get("fled", false)) and not bool(_battle_state.get("interrupted", false)):
		_render_battle()


func _attempt_flee() -> void:
	if bool(_battle_state.get("is_event_battle", false)):
		AudioDirector.play_sfx(battle_cant_flee_sfx, 10)
		await _show_action_banner("Unable to Flee!", 0.50, true, true)
		if _active:
			_render_battle()
		return
	var p_agi := 0
	for p in GameRegistry.party:
		if _is_hero_alive(p):
			p_agi += int(GameRegistry.get_hero_combat_stats(p).get("agi", 5))
	var e_agi := 0
	for en in _battle_state.get("enemies", []):
		if _is_enemy_targetable(en):
			e_agi += int(en["mon"].get("agi", 5))
	var chance := 100
	if e_agi > 0:
		chance = clampi((p_agi * 100) / e_agi - 50, 10, 90)
	if (randi() % 100) < chance:
		AudioDirector.play_sfx(battle_flee_sfx, 10)
		_battle_state["fled"] = true
		_battle_finished_won = false
		_battle_ended_cleanly = true
		_modal_closed.emit()
		return
	AudioDirector.play_sfx(battle_cant_flee_sfx, 10)
	await _show_action_banner("Unable to Flee!", 0.45, true, true)
	var hstates: Array = _battle_state.get("hero_states", [])
	for hs in hstates:
		hs["queued"] = {"kind": "none"}
	await _resolve_battle_round()
	if not _is_battle_phase_ended():
		await _enter_round_selection()


func _show_action_banner(text: String, hold_sec: float = 0.44, close_after: bool = true, essential: bool = false, append_to_log: bool = true, auto_dismiss: bool = false) -> void:
	if append_to_log:
		var raw_log := String(_battle_state.get("log", ""))
		_battle_state["log"] = text if raw_log.is_empty() else (raw_log + "\n" + text)
	if battle_message_speed == BATTLE_MSG_SPEED_NONE and not essential:
		return
	_shown_banners.append(text)
	_battle_state["banner_text"] = (text + " ▼") if (battle_message_speed == BATTLE_MSG_SPEED_CONFIRM and not auto_dismiss) else text
	_render_battle()
	if DisplayServer.get_name() == "headless" or not is_inside_tree() or _action_strip_panel == null:
		if close_after:
			_battle_state["banner_text"] = ""
		return
	if _action_banner_tween != null and _action_banner_tween.is_valid():
		_action_banner_tween.kill()
	_action_strip_panel.pivot_offset = _action_strip_panel.size * 0.5
	_action_strip_panel.scale = Vector2(0.15, 1.0)
	_action_banner_tween = create_tween()
	_action_banner_tween.tween_property(_action_strip_panel, "scale:x", 1.0, _speed_dt(0.07))
	await _action_banner_tween.finished
	if battle_message_speed == BATTLE_MSG_SPEED_CONFIRM and not auto_dismiss:
		_waiting_banner_confirm = true
		await _banner_confirmed
		_waiting_banner_confirm = false
	else:
		var wait_dur := 0.0
		if auto_dismiss:
			wait_dur = _speed_dt(maxf(0.25, hold_sec))
		else:
			match battle_message_speed:
				BATTLE_MSG_SPEED_SLOW:
					wait_dur = maxf(_speed_dt(hold_sec), _speed_dt(90.0 / 60.0))
				BATTLE_MSG_SPEED_NORMAL:
					wait_dur = _speed_dt(60.0 / 60.0 if hold_sec >= 0.35 else maxf(hold_sec, 0.45))
				BATTLE_MSG_SPEED_FAST:
					wait_dur = _speed_dt(30.0 / 60.0 if hold_sec >= 0.35 else maxf(hold_sec * 0.6, 0.25))
				_:
					wait_dur = _speed_dt(maxf(0.45, hold_sec))
		if wait_dur > 0.0:
			_banner_wait_gen += 1
			var my_gen := _banner_wait_gen
			var tmr := get_tree().create_timer(wait_dur)
			_waiting_banner_confirm = true
			tmr.timeout.connect(func() -> void:
				if _banner_wait_gen == my_gen and _waiting_banner_confirm:
					_waiting_banner_confirm = false
					_banner_confirmed.emit(), CONNECT_ONE_SHOT)
			await _banner_confirmed
			_waiting_banner_confirm = false
	if close_after and is_instance_valid(_action_strip_panel):
		_action_banner_tween = create_tween()
		_action_banner_tween.tween_property(_action_strip_panel, "scale:x", 0.15, _speed_dt(0.06))
		await _action_banner_tween.finished
		_action_strip_panel.scale = Vector2.ONE
		_battle_state["banner_text"] = ""
		_render_battle()


func _append_battle_log(msg: String, log_lines: Array[String]) -> void:
	log_lines.append(msg)
	_battle_state["log"] = "\n".join(log_lines)


func _battle_visual_beat(sec: float = 0.26) -> void:
	if DisplayServer.get_name() != "headless" and is_inside_tree() and sec > 0.0:
		await get_tree().create_timer(_speed_dt(sec)).timeout


func _push_battle_log(msg: String, log_lines: Array[String], beat_sec: float = -1.0) -> void:
	_append_battle_log(msg, log_lines)
	if battle_message_speed == BATTLE_MSG_SPEED_NONE:
		_render_battle()
		return
	var wait_sec := battle_beat_sec if beat_sec < 0.0 else beat_sec
	await _show_action_banner(msg, wait_sec, true, false, false)


func _spawn_damage_popup(pos: Vector2, text: String, col: Color) -> void:
	var target_parent := _fx_popup_layer if _fx_popup_layer != null else _battle_fx_layer
	if DisplayServer.get_name() == "headless" or not is_inside_tree() or target_parent == null:
		return
	var vp := _get_battle_vp()
	var dur := maxf(0.28, _speed_dt(battle_damage_popup_sec))
	var digits_tex := _load_tex("res://assets/ui/ui_digits.png")
	var cell_indices: Array[int] = []
	var is_miss := (text == "MISS")
	if digits_tex != null:
		if is_miss:
			cell_indices = [11, 12, 13, 13, 10]
		elif not text.is_empty():
			var all_ok := true
			for i in range(text.length()):
				var code := text.unicode_at(i)
				if code >= 48 and code <= 57:
					cell_indices.append(code - 48)
				elif code == 33:
					cell_indices.append(10)
				else:
					all_ok = false
					break
			if not all_ok:
				cell_indices.clear()

	if not cell_indices.is_empty() and digits_tex != null:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 0)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.z_index = 20
		hb.modulate = Color.WHITE if is_miss else col
		for cidx in cell_indices:
			var tr := TextureRect.new()
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tr.custom_minimum_size = Vector2(8.0, 16.0)
			tr.stretch_mode = TextureRect.STRETCH_KEEP
			var at := AtlasTexture.new()
			at.atlas = digits_tex
			at.region = Rect2(float(cidx * 8), 0.0, 8.0, 16.0)
			tr.texture = at
			hb.add_child(tr)
		var tot_w := float(cell_indices.size()) * 8.0
		var clamped_x := clampf(roundf(pos.x - tot_w * 0.5), 4.0, maxf(4.0, vp.x - tot_w - 4.0))
		var clamped_y := clampf(roundf(pos.y - 8.0), 8.0, maxf(8.0, vp.y - 18.0))
		hb.position = Vector2(clamped_x, clamped_y)
		hb.size = Vector2(tot_w, 16.0)
		target_parent.add_child(hb)
		var tw := hb.create_tween()
		tw.tween_property(hb, "position:y", clamped_y - 7.0, dur * 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(hb, "position:y", clamped_y, dur * 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_interval(dur * 0.36)
		tw.tween_property(hb, "modulate:a", 0.0, dur * 0.20)
		tw.tween_callback(hb.queue_free)
		return

	var lbl := _make_battle_label(text, 11, col, HORIZONTAL_ALIGNMENT_CENTER)
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	lbl.add_theme_constant_override("outline_size", 2)
	var clamped_lx := clampf(pos.x - 24.0, 4.0, maxf(4.0, vp.x - 52.0))
	var clamped_ly := clampf(pos.y - 10.0, 8.0, maxf(8.0, vp.y - 22.0))
	lbl.position = Vector2(clamped_lx, clamped_ly)
	lbl.size = Vector2(48.0, 18.0)
	lbl.z_index = 20
	target_parent.add_child(lbl)
	var ltw := lbl.create_tween().set_parallel(true)
	ltw.tween_property(lbl, "position:y", lbl.position.y - 10.0, dur)
	ltw.tween_property(lbl, "modulate:a", 0.0, dur * 0.45).set_delay(dur * 0.55)
	ltw.chain().tween_callback(lbl.queue_free)


func _flash_enemy(en_idx: int, is_crit: bool = false) -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree() or _defeating_enemy_indices.has(en_idx):
		return
	if not _enemy_slot_nodes.has(en_idx):
		return
	var entry: Dictionary = _enemy_slot_nodes[en_idx]
	var tr := entry.get("tex") as TextureRect
	if tr == null or not is_instance_valid(tr):
		return
	if _enemy_hit_tweens.has(en_idx):
		var old_tw: Variant = _enemy_hit_tweens[en_idx]
		if old_tw is Tween and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()
	var base_y := float(entry.get("base_y", 12.0))
	var rest_y := base_y + (attacker_step_px if en_idx == int(_battle_state.get("stepping_enemy_idx", -1)) else 0.0)
	var recoil_px := enemy_hit_recoil_px * (enemy_crit_recoil_mult if is_crit else 1.0)
	var up_sec := _speed_dt(0.035)
	var down_sec := _speed_dt(0.16 if is_crit else 0.075)
	tr.position.y = rest_y
	tr.modulate = Color(2.0, 1.85, 1.15, 1.0) if is_crit else Color(1.75, 0.72, 0.72, 1.0)
	var tw := tr.create_tween()
	tw.tween_property(tr, "position:y", rest_y - recoil_px, up_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(tr, "position:y", rest_y, down_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(tr, "modulate", Color.WHITE, _speed_dt(0.20))
	_enemy_hit_tweens[en_idx] = tw
	tw.finished.connect(func() -> void:
		if _enemy_hit_tweens.get(en_idx) == tw:
			_enemy_hit_tweens.erase(en_idx), CONNECT_ONE_SHOT)


func _play_single_enemy_defeat_anim(en_idx: int, is_crit: bool = false, play_sfx: bool = true) -> void:
	await _play_enemy_defeat_anim([{"idx": en_idx, "crit": is_crit}], play_sfx)


func _play_enemy_defeat_anim(entries: Array, play_sfx: bool = true) -> void:
	if entries.is_empty():
		return
	if play_sfx:
		AudioDirector.play_sfx(battle_enemy_defeat_sfx, 10)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		for raw_item in entries:
			var h_idx := int((raw_item as Dictionary).get("idx", -1)) if raw_item is Dictionary else int(raw_item)
			_pending_defeat_enemy_indices.erase(h_idx)
		_sync_enemy_slots_visuals()
		return

	var dur := maxf(0.12, _speed_dt(enemy_defeat_duration_sec))
	var animated_indices: Array[int] = []
	var tw := create_tween().set_parallel(true)
	for raw_item in entries:
		var en_idx := -1
		var is_crit := false
		if raw_item is Dictionary:
			en_idx = int((raw_item as Dictionary).get("idx", -1))
			is_crit = bool((raw_item as Dictionary).get("crit", false))
		else:
			en_idx = int(raw_item)
		_pending_defeat_enemy_indices.erase(en_idx)
		if en_idx < 0 or not _enemy_slot_nodes.has(en_idx):
			continue
		var slot_entry: Dictionary = _enemy_slot_nodes[en_idx]
		var sroot := slot_entry.get("root") as Control
		var tr := slot_entry.get("tex") as TextureRect
		var name_lbl := slot_entry.get("name_lbl") as Label
		if tr == null or not is_instance_valid(tr):
			continue
		if _enemy_hit_tweens.has(en_idx):
			var old_tw: Variant = _enemy_hit_tweens[en_idx]
			if old_tw is Tween and (old_tw as Tween).is_valid():
				(old_tw as Tween).kill()
			_enemy_hit_tweens.erase(en_idx)
		_defeating_enemy_indices[en_idx] = true
		animated_indices.append(en_idx)
		if sroot != null and is_instance_valid(sroot):
			sroot.visible = true
		if name_lbl != null and is_instance_valid(name_lbl):
			name_lbl.visible = false
		var base_y := float(slot_entry.get("base_y", 12.0))
		tr.position = Vector2(0.0, base_y)
		tr.scale = Vector2.ONE
		tr.pivot_offset = Vector2(tr.size.x * 0.5, tr.size.y)
		if enemy_defeat_additive_dissolve:
			var mat := CanvasItemMaterial.new()
			mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			tr.material = mat
			tr.modulate = Color(1.0, 1.0, 1.0, 1.0)
			tw.tween_property(tr, "modulate", Color(0.0, 0.0, 0.0, 0.0), dur)
		else:
			tr.material = null
			tr.modulate = Color.WHITE
			tw.tween_property(tr, "modulate:a", 0.0, dur)
		if is_crit:
			tw.tween_property(tr, "scale:y", maxf(1.2, enemy_crit_defeat_stretch_y), dur)

	if animated_indices.is_empty():
		tw.kill()
		_sync_enemy_slots_visuals()
		return
	if tw.is_running():
		await tw.finished
	for en_idx in animated_indices:
		_defeating_enemy_indices.erase(en_idx)
		if _enemy_slot_nodes.has(en_idx):
			var slot_entry: Dictionary = _enemy_slot_nodes[en_idx]
			var sroot := slot_entry.get("root") as Control
			var tr := slot_entry.get("tex") as TextureRect
			var base_y := float(slot_entry.get("base_y", 12.0))
			if tr != null and is_instance_valid(tr):
				tr.material = null
				tr.scale = Vector2.ONE
				tr.modulate = Color.WHITE
				tr.position = Vector2(0.0, base_y)
			if sroot != null and is_instance_valid(sroot):
				sroot.visible = false
	_sync_enemy_slots_visuals()


func _step_hero_card(hero_idx: int, forward: bool) -> void:
	_battle_state["stepping_hero_idx"] = hero_idx if forward else -1
	if forward:
		_ensure_hero_card_visible(hero_idx)
	var target_y := -attacker_step_px if forward else 0.0
	if _hero_slot_rects.has(hero_idx):
		var hr: Rect2 = _hero_slot_rects[hero_idx]
		var cards_y := float(_get_battle_layout(_get_battle_vp())["cards_y"])
		_hero_slot_rects[hero_idx] = Rect2(hr.position.x, cards_y + target_y, hr.size.x, hr.size.y)
	if _party_slot_by_idx.has(hero_idx):
		var card := _party_slot_by_idx[hero_idx] as Control
		if card != null and is_instance_valid(card):
			if DisplayServer.get_name() == "headless" or not is_inside_tree():
				card.position.y = target_y
			else:
				var tw := create_tween()
				tw.tween_property(card, "position:y", target_y, _speed_dt(attacker_step_sec)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				await tw.finished


func _step_enemy_sprite(en_idx: int, forward: bool) -> void:
	_battle_state["stepping_enemy_idx"] = en_idx if forward else -1
	if not _enemy_slot_nodes.has(en_idx):
		return
	var entry: Dictionary = _enemy_slot_nodes[en_idx]
	var tr := entry.get("tex") as TextureRect
	var base_y := float(entry.get("base_y", 12.0))
	var target_y := base_y + (attacker_step_px if forward else 0.0)
	if tr != null and is_instance_valid(tr):
		if DisplayServer.get_name() == "headless" or not is_inside_tree():
			tr.position.y = target_y
		else:
			var tw := create_tween()
			tw.tween_property(tr, "position:y", target_y, _speed_dt(attacker_step_sec)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			await tw.finished


func _shake_party_card(hero_idx: int, is_crit: bool = false) -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	if not _party_slot_by_idx.has(hero_idx):
		return
	var card := _party_slot_by_idx[hero_idx] as Control
	if card == null or not is_instance_valid(card):
		return
	if _party_hit_tweens.has(hero_idx):
		var old_tw: Variant = _party_hit_tweens[hero_idx]
		if old_tw is Tween and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()
	var rest_y := -attacker_step_px if hero_idx == int(_battle_state.get("stepping_hero_idx", -1)) else 0.0
	var recoil_px := hero_hit_recoil_px * (hero_crit_recoil_mult if is_crit else 1.0)
	var down_sec := _speed_dt(0.035)
	var up_sec := _speed_dt(0.16 if is_crit else 0.075)
	card.position.y = rest_y
	card.modulate = Color(1.45, 0.72, 0.72, 1.0)
	var tw := create_tween()
	tw.tween_property(card, "position:y", rest_y + recoil_px, down_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(card, "position:y", rest_y, up_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(card, "modulate", Color.WHITE, _speed_dt(0.20))
	_party_hit_tweens[hero_idx] = tw
	await tw.finished
	if _party_hit_tweens.get(hero_idx) == tw:
		_party_hit_tweens.erase(hero_idx)
	if is_instance_valid(card):
		card.modulate = Color.WHITE


func _ensure_hit_flash_rect() -> ColorRect:
	if _hit_flash_rect != null and is_instance_valid(_hit_flash_rect):
		return _hit_flash_rect
	if _battle_root == null:
		return null
	_hit_flash_rect = ColorRect.new()
	_hit_flash_rect.name = "HeroHitFlash"
	_hit_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hit_flash_rect.offset_left = -16.0
	_hit_flash_rect.offset_top = -16.0
	_hit_flash_rect.offset_right = 16.0
	_hit_flash_rect.offset_bottom = 16.0
	_hit_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_flash_rect.color = Color(0.88, 0.12, 0.10, 0.0)
	_hit_flash_rect.visible = false
	_battle_root.add_child(_hit_flash_rect)
	return _hit_flash_rect


func _shake_battle_ui(intensity_px: float = 4.0, duration_sec: float = 0.24) -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree() or _battle_root == null:
		return
	if _battle_shake_tween != null and _battle_shake_tween.is_valid():
		_battle_shake_tween.kill()
	_battle_root.position = Vector2.ZERO
	_battle_shake_tween = create_tween()
	var steps := maxi(3, int(round(duration_sec / 0.04)))
	for i in range(steps):
		var dx := intensity_px if (i % 2 == 0) else -intensity_px
		var dy := (intensity_px * 0.5) if (i % 3 == 0) else -(intensity_px * 0.5)
		_battle_shake_tween.tween_property(_battle_root, "position", Vector2(dx, dy), 0.04)
	_battle_shake_tween.tween_property(_battle_root, "position", Vector2.ZERO, 0.03)


func _play_hero_hit_fx(hero_idx: int, dmg: int, is_magic: bool = false, slash_sub_type: int = -1, is_crit: bool = false) -> void:
	_ensure_hero_card_visible(hero_idx)
	var hpos := _get_hero_fx_pos(hero_idx)
	if not is_magic and slash_sub_type >= 0 and dmg >= 0:
		var spos_arr: Array[Vector2] = [hpos]
		await _play_battle_slash_anim(spos_arr, slash_sub_type, false, false)
	if DisplayServer.get_name() != "headless" and is_inside_tree():
		if hero_hit_screen_flash:
			var flash := _ensure_hit_flash_rect()
			if flash != null:
				flash.color = Color(0.88, 0.12, 0.10, 0.32 if is_crit else 0.24)
				flash.visible = true
				var tw_f := flash.create_tween()
				tw_f.tween_property(flash, "color:a", 0.0, 0.22)
				tw_f.tween_callback(flash.hide)
		if hero_hit_screen_shake:
			_shake_battle_ui(3.5, 0.20)
		await _shake_party_card(hero_idx, is_crit)
	_spawn_damage_popup(
		_get_hero_popup_pos(hero_idx),
		str(dmg),
		MenuStack.highlight_color if is_crit else Color.WHITE
	)


func _resolve_battle_round() -> void:
	if _resolving_round or _is_battle_phase_ended() or _count_alive_heroes() == 0:
		return
	if _count_alive_enemies() == 0:
		var empty_logs: Array[String] = []
		_handle_victory(empty_logs)
		return
	_resolving_round = true
	_shown_banners.clear()
	_battle_state["phase"] = "resolving"
	_battle_state["banner_text"] = ""
	_battle_state["feedback"] = ""
	var enemies: Array = _battle_state.get("enemies", [])
	var hstates: Array = _battle_state.get("hero_states", [])
	var log_lines: Array[String] = []
	_battle_state["log"] = ""
	_render_battle()

	for hs in hstates:
		hs["guarding"] = (String(hs.get("queued", {}).get("kind", "")) == "guard")
	for en in enemies:
		en["guarding"] = false

	var actors: Array = []
	for hi in range(GameRegistry.party.size()):
		var h: Dictionary = GameRegistry.party[hi]
		if not _is_hero_alive(h):
			continue
		var stats := GameRegistry.get_hero_combat_stats(h)
		var agi := maxi(0, int(stats.get("agi", 5)) + int(hstates[hi].get("agi_mod", 0)))
		if _hero_has_battle_ability(h, GameRegistry.ABILITY_FIRST_ATTACK):
			agi += 10000
		actors.append({"is_hero": true, "idx": hi, "agi": agi})

	for ei in range(enemies.size()):
		var en: Dictionary = enemies[ei]
		if not _is_enemy_alive(en):
			continue
		var agi := maxi(0, int(en["mon"].get("agi", 5)) + int(en.get("agi_mod", 0)))
		actors.append({"is_hero": false, "idx": ei, "agi": agi})

	actors.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["agi"]) > int(b["agi"]))

	for act in actors:
		if _count_alive_enemies() == 0 or _count_alive_heroes() == 0 or bool(_battle_state.get("fled", false)):
			break
		if bool(act["is_hero"]):
			await _run_hero_turn(int(act["idx"]), log_lines)
		else:
			await _run_enemy_turn(int(act["idx"]), log_lines)

	if not bool(_battle_state.get("fled", false)) and _count_alive_heroes() > 0 and _count_alive_enemies() > 0:
		# Poison turn tick (4 HP per turn per PSX manual/MIPS)
		for hi in range(GameRegistry.party.size()):
			if _count_alive_heroes() == 0:
				break
			var h: Dictionary = GameRegistry.party[hi]
			if _is_hero_alive(h) and (int(h.get("status_flags", 0)) & 0x01) != 0:
				var pdmg := 0 if _is_debug_god_mode() else 4
				h["hp"] = maxi(0, int(h["hp"]) - pdmg)
				_ensure_hero_card_visible(hi)
				AudioDirector.play_sfx(battle_hero_hit_sfx, 10)
				_render_battle()
				_spawn_damage_popup(_get_hero_popup_pos(hi), str(pdmg), Color(0.75, 0.45, 1.0))
				_append_battle_log("%s takes %d poison damage!" % [String(h.get("name", "")), pdmg], log_lines)
				await _shake_party_card(hi, false)
				if not _is_hero_alive(h):
					AudioDirector.play_sfx(battle_ally_defeat_sfx, 10)
					_render_battle()
					await _show_action_banner("%s Has Been Defeated!" % String(h.get("name", "")), 0.55, true)
		if _count_alive_heroes() > 0:
			for ei in range(enemies.size()):
				var en: Dictionary = enemies[ei]
				if _is_enemy_alive(en) and (int(en.get("status_flags", 0)) & 0x01) != 0:
					en["hp"] = maxi(0, int(en["hp"]) - 4)
					if not _is_enemy_alive(en):
						_pending_defeat_enemy_indices[ei] = true
					AudioDirector.play_sfx(battle_enemy_hit_sfx, 10)
					_flash_enemy(ei)
					_spawn_damage_popup(_get_enemy_popup_pos(ei), "4", Color(0.75, 0.45, 1.0))
					_append_battle_log("%s takes 4 poison damage!" % String(en["mon"].get("name", "")), log_lines)
					await _battle_visual_beat(0.24)
					if not _is_enemy_alive(en):
						await _play_single_enemy_defeat_anim(ei, false, true)

	_battle_state["active_fx_hero_idx"] = -1
	_battle_state["stepping_hero_idx"] = -1
	_battle_state["stepping_enemy_idx"] = -1
	if bool(_battle_state.get("fled", false)):
		_resolving_round = false
		return

	_battle_state["turn_count"] = int(_battle_state.get("turn_count", 0)) + 1
	var tlimit := int(_battle_state.get("turn_limit", 0))
	if _count_alive_enemies() == 0:
		_handle_victory(log_lines)
		_resolving_round = false
		return
	if tlimit > 0 and int(_battle_state["turn_count"]) >= tlimit:
		if bool(_battle_state.get("is_event_battle", false)) and _count_alive_heroes() == 0 and not GameRegistry.party.is_empty():
			GameRegistry.party[0]["hp"] = maxi(1, int(GameRegistry.party[0].get("hp", 0)))
			GameRegistry.party[0]["status_flags"] = int(GameRegistry.party[0].get("status_flags", 0)) & ~0x04
		_handle_turn_limit_interrupt(log_lines)
		_resolving_round = false
		return
	if _count_alive_heroes() == 0:
		_battle_state["defeat"] = true
		_battle_state["phase"] = "defeat"
		var leader_name := String(GameRegistry.party[0].get("name", "Hero")) if not GameRegistry.party.is_empty() else "Hero"
		var defeat_msg := "%s's Party was Defeated.." % leader_name
		log_lines.append(defeat_msg)
		_battle_state["log"] = "\n".join(log_lines)
		AudioDirector.play_jingle(battle_defeat_jingle_id, 0)
		if not bool(_battle_state.get("allow_loss", false)):
			await _show_action_banner(defeat_msg, 1.10, false, true)
			await AudioDirector.await_jingle_finished()
			if DisplayServer.get_name() != "headless" and is_inside_tree():
				if AudioDirector.is_bgm_playing():
					await AudioDirector.fade_out_bgm(0.55)
				await ScreenFX.fade_to_black(0.65)
			else:
				ScreenFX.set_blackout_immediate(true)
			_battle_finished_won = false
			_battle_ended_cleanly = true
			_resolving_round = false
			_modal_closed.emit()
		else:
			_resolving_round = false
			if DisplayServer.get_name() == "headless" or not is_inside_tree():
				_battle_finished_won = false
				_battle_ended_cleanly = true
				_modal_closed.emit()
			else:
				_render_battle()
		return

	_battle_state["log"] = "\n".join(log_lines)
	_battle_state["phase"] = "party_cmd" if show_party_command_bar else "command"
	_battle_state["cmd_hero_idx"] = 0
	for hi in range(GameRegistry.party.size()):
		var h: Dictionary = GameRegistry.party[hi]
		if _is_hero_controllable(h):
			_battle_state["cmd_hero_idx"] = hi
			_battle_state["cmd_cursor"] = 0
			_battle_state["sub_menu"] = ""
			_battle_state["target_idx"] = _first_alive_enemy_idx()
			break
	_resolving_round = false


func _run_hero_turn(hi: int, log_lines: Array[String]) -> void:
	var h: Dictionary = GameRegistry.party[hi]
	if not _is_hero_alive(h):
		return
	var hname := String(h.get("name", "Hero"))
	var st := int(h.get("status_flags", 0))
	if (st & 0x02) != 0:
		if (randi() % 100) < status_recover_chance_pct:
			h["status_flags"] = st & ~0x02
			st = int(h["status_flags"])
			AudioDirector.play_sfx(battle_status_cure_sfx, 10)
			_render_battle()
			await _show_action_banner("%s can now Move!" % hname, 0.36, true)
		else:
			_append_battle_log("%s is paralyzed!" % hname, log_lines)
			return
	if (st & 0x10) != 0:
		if (randi() % 100) < status_recover_chance_pct:
			h["status_flags"] = st & ~0x10
			st = int(h["status_flags"])
			AudioDirector.play_sfx(battle_status_cure_sfx, 10)
			_render_battle()
			await _show_action_banner("%s woke up!" % hname, 0.36, true)
		else:
			_append_battle_log("%s is asleep!" % hname, log_lines)
			return
	if _hero_has_battle_ability(h, GameRegistry.ABILITY_BATTLE_HEAL):
		var heal_turn := maxi(1, int(h.get("maxHp", 20)) / 16)
		h["hp"] = mini(int(h.get("maxHp", 20)), int(h.get("hp", 0)) + heal_turn)

	var hstates: Array = _battle_state.get("hero_states", [])
	var hs: Dictionary = hstates[hi]
	var q: Dictionary = hs.get("queued", {})
	var kind := String(q.get("kind", "attack"))
	if kind == "none":
		return
	if (st & 0x20) != 0:
		if (randi() % 100) < status_recover_chance_pct:
			h["status_flags"] = st & ~0x20
			st = int(h["status_flags"])
			AudioDirector.play_sfx(battle_status_cure_sfx, 10)
			_render_battle()
			await _show_action_banner("%s is no longer Confused!" % hname, 0.36, true)
		else:
			var alive_allies := _get_alive_hero_indices()
			if not alive_allies.is_empty() and (randi() % 2) == 0:
				var ally_idx := alive_allies[randi() % alive_allies.size()]
				await _run_confused_ally_attack(hi, ally_idx, log_lines)
				return
			else:
				var alive_ens := _resolve_enemy_targets(0, 2)
				var rand_en := alive_ens[randi() % alive_ens.size()] if not alive_ens.is_empty() else _first_alive_enemy_idx()
				kind = "attack"
				q = {"kind": "attack", "target_idx": rand_en}
	if (st & 0x20) == 0 and kind == "auto":
		q = _choose_auto_hero_action(hi)
		kind = String(q.get("kind", "guard"))

	if kind == "guard":
		await _step_hero_card(hi, true)
		hs["guarding"] = true
		AudioDirector.play_sfx(battle_guard_sfx, 10)
		await _show_action_banner("%s has begun guarding!" % hname, 0.34, true)
		await _step_hero_card(hi, false)
		return

	if kind == "use_item":
		var iid := int(q.get("param_id", 0))
		var equip_slot := String(q.get("equip_slot", ""))
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		if it.is_empty():
			return
		var itype := int(it.get("item_type", 0))
		var has_from_eq := (equip_slot != "" and int(h.get("equip", {}).get(equip_slot, 0)) == iid)
		if not has_from_eq and GameRegistry.get_item_count(iid) <= 0:
			return
		await _step_hero_card(hi, true)
		var brk_res := GameRegistry.roll_item_break(iid, hi if has_from_eq else -1, equip_slot)
		if itype == 7:
			await _apply_cure_item_to_hero(it, int(q.get("target_idx", hi)), log_lines)
		else:
			var mag_id := int(it.get("attached_magic_id", 0))
			if mag_id > 0:
				var mg: Dictionary = GameRegistry.magics_by_id.get(mag_id, {})
				if not mg.is_empty():
					await _show_action_banner("%s uses %s!" % [hname, String(it.get("name", "Item"))], 0.34, true)
					await _execute_magic_action(true, hi, mg, int(q.get("target_idx", _first_alive_enemy_idx())), log_lines, false)
		if bool(brk_res.get("broke", false)) or (has_from_eq and bool(brk_res.get("consumed", false))):
			AudioDirector.play_sfx(battle_cant_flee_sfx, 10)
			await _show_action_banner("%s Was Broken!" % String(it.get("name", "Item")), 0.45, true)
		await _step_hero_card(hi, false)
		return

	if kind == "cast_magic":
		var mid := int(q.get("param_id", 0))
		var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
		if mg.is_empty():
			return
		if (st & 0x08) != 0 and not bool(mg.get("is_special_attack", false)):
			await _show_action_banner("%s is silenced!" % hname, 0.36, true)
			return
		await _step_hero_card(hi, true)
		await _show_action_banner(format_magic_summon_message(hname, mg), 0.34, true)
		var hero_magic_2x := not bool(mg.get("is_special_attack", false)) and _hero_has_battle_ability(h, GameRegistry.ABILITY_DOUBLE_MAGIC_DAMAGE)
		await _execute_magic_action(true, hi, mg, int(q.get("target_idx", _first_alive_enemy_idx())), log_lines, true, hero_magic_2x)
		await _step_hero_card(hi, false)
		return

	# Physical attack (with R hand + L hand + multi-hits + weapon range + mirrored slash + retargeting)
	var stats := GameRegistry.get_hero_combat_stats(h)
	var rh: Dictionary = stats["rhand_item"]
	var lh: Dictionary = stats["lhand_item"]
	var rh_is_weap := not rh.is_empty() and int(rh.get("item_type", 0)) == 1
	var lh_is_weap := not lh.is_empty() and int(lh.get("item_type", 0)) == 1
	var atk_hands: Array = []
	if rh_is_weap and lh_is_weap:
		atk_hands.append({"atk": int(stats["atk_r"]), "item": rh, "flip_h": true})
		atk_hands.append({"atk": int(stats["atk_l"]), "item": lh, "flip_h": false})
	elif lh_is_weap:
		atk_hands.append({"atk": int(stats["atk_l"]), "item": lh, "flip_h": false})
	else:
		atk_hands.append({"atk": int(stats["atk_r"]), "item": rh if rh_is_weap else {}, "flip_h": true})

	await _step_hero_card(hi, true)
	await _show_action_banner("%s's Attack!" % hname, 0.38, true)

	var cur_tidx := int(q.get("target_idx", _first_alive_enemy_idx()))
	for hand_idx in range(atk_hands.size()):
		if _count_alive_enemies() == 0:
			break
		var hand: Dictionary = atk_hands[hand_idx]
		var weap: Dictionary = hand["item"]
		var hits := maxi(1, int(weap.get("attack_hits", 1)))
		if hand_idx == 0 and _hero_has_battle_ability(h, GameRegistry.ABILITY_ATTACK_PLUS_1):
			hits += 1
		var w_sub := int(weap.get("sub_type", 1)) if not weap.is_empty() else 3
		var w_range := int(weap.get("attack_range", 0))
		var w_class := 3 if _hero_has_battle_ability(h, GameRegistry.ABILITY_NO_CLASS) else int(weap.get("magic_class", 3))
		var hand_flip_h := bool(hand.get("flip_h", true))
		for _h_i in range(hits):
			var next_alive := _find_next_alive_enemy_idx(cur_tidx)
			if next_alive < 0:
				break
			cur_tidx = next_alive
			var alive_targets := _resolve_enemy_targets(cur_tidx, w_range)
			if alive_targets.is_empty():
				break
			var slash_positions: Array[Vector2] = []
			var hit_rolls: Array[Dictionary] = []
			var any_crit := false
			for en_i in alive_targets:
				var en: Dictionary = _battle_state["enemies"][en_i]
				if not _is_enemy_targetable(en):
					continue
				slash_positions.append(_get_enemy_fx_pos(en_i))
				var res := _calc_physical_damage(
					int(hand["atk"]) + int(hs.get("atk_mod", 0)),
					int(stats["agi"]),
					0,
					w_class,
					false,
					_hero_has_battle_ability(h, GameRegistry.ABILITY_CRITICAL_HIT_UP),
					false,
					bool(hs.get("charge", false)),
					false,
					int(en["mon"].get("def", 0)) + int(en.get("def_mod", 0)),
					int(en["mon"].get("agi", 5)),
					0,
					int(en["mon"].get("magic_class", 3)),
					int(en.get("status_flags", 0)),
					bool(en.get("guarding", false)),
					false,
					int(en.get("shield", 0)) == 4
				)
				var dmg := int(res.get("dmg", -1))
				var is_crit := bool(res.get("crit", false))
				if _is_debug_instant_win():
					dmg = maxi(9999, int(en.get("hp", 1)))
					is_crit = true
				if dmg >= 0 and is_crit:
					any_crit = true
				hit_rolls.append({"en_i": en_i, "dmg": dmg, "crit": is_crit})
			if any_crit:
				AudioDirector.play_sfx(battle_crit_sfx, 10)
				if show_critical_hit_banner:
					await _show_action_banner("Critical Hit!", 0.34, true, false, false)
			await _play_battle_slash_anim(slash_positions, w_sub, true, hand_flip_h)
			var defeated_on_hit: Array[Dictionary] = []
			for hr in hit_rolls:
				var en_i := int(hr["en_i"])
				var dmg := int(hr["dmg"])
				var is_crit := bool(hr["crit"])
				var en: Dictionary = _battle_state["enemies"][en_i]
				if not _is_enemy_alive(en):
					continue
				var pop_pos := _get_enemy_popup_pos(en_i)
				if dmg < 0:
					AudioDirector.play_sfx(battle_miss_sfx, 10)
					_spawn_damage_popup(pop_pos, "MISS", Color(0.85, 0.85, 0.90))
					log_lines.append("%s misses %s!" % [hname, String(en["mon"].get("name", ""))])
				else:
					if not is_crit:
						AudioDirector.play_sfx(battle_enemy_hit_sfx, 10)
					_flash_enemy(en_i, is_crit)
					_spawn_damage_popup(pop_pos, str(dmg), MenuStack.highlight_color if is_crit else Color.WHITE)
					en["hp"] = maxi(0, int(en["hp"]) - dmg)
					if not _is_enemy_alive(en):
						_pending_defeat_enemy_indices[en_i] = true
						defeated_on_hit.append({"idx": en_i, "crit": is_crit})
						log_lines.append("%s has been defeated!" % String(en["mon"].get("name", "")))
					if _hero_has_battle_ability(h, GameRegistry.ABILITY_HP_DRAIN) and dmg > 0:
						var drain := maxi(1, dmg / 4)
						h["hp"] = mini(int(h.get("maxHp", 20)), int(h["hp"]) + drain)
						_spawn_damage_popup(_get_hero_popup_pos(hi), str(drain), Color(0.45, 1.0, 0.55))
						_render_battle()
					if is_crit:
						log_lines.append("Critical Hit! %s takes %d!" % [String(en["mon"].get("name", "")), dmg])
					else:
						log_lines.append("%s strikes %s for %d!" % [hname, String(en["mon"].get("name", "")), dmg])
			_battle_state["log"] = "\n".join(log_lines)
			await _battle_visual_beat(0.26)
			if not defeated_on_hit.is_empty():
				await _play_enemy_defeat_anim(defeated_on_hit, true)
		if hand_idx + 1 < atk_hands.size() and _count_alive_enemies() > 0 and dual_wield_hand_pause_sec > 0.0 and DisplayServer.get_name() != "headless" and is_inside_tree():
			await get_tree().create_timer(_speed_dt(dual_wield_hand_pause_sec)).timeout
	await _step_hero_card(hi, false)
	hs["charge"] = false


func _run_confused_ally_attack(hi: int, ally_idx: int, log_lines: Array[String]) -> void:
	var h: Dictionary = GameRegistry.party[hi]
	var hname := String(h.get("name", "Hero"))
	var hstates: Array = _battle_state.get("hero_states", [])
	var hs: Dictionary = hstates[hi]
	var ally: Dictionary = GameRegistry.party[ally_idx]
	var aname := String(ally.get("name", "Hero"))
	var astats := GameRegistry.get_hero_combat_stats(ally)
	var h_stats := GameRegistry.get_hero_combat_stats(h)
	var ahs: Dictionary = hstates[ally_idx]
	var ally_has_reflect := _hero_has_battle_ability(ally, GameRegistry.ABILITY_REFLECT_ATTACK)
	await _step_hero_card(hi, true)
	await _show_action_banner("%s's Attack!" % hname, 0.38, true)
	_ensure_hero_card_visible(ally_idx)
	var res_c := _calc_physical_damage(
		int(h_stats["atk_r"]) + int(hs.get("atk_mod", 0)),
		int(h_stats["agi"]),
		0,
		3,
		false,
		false,
		false,
		false,
		false,
		int(astats["guard"]) + int(ahs.get("def_mod", 0)),
		int(astats["agi"]),
		int(astats["luck"]),
		3,
		int(ally.get("status_flags", 0)),
		bool(ahs.get("guarding", false)),
		true,
		false
	)
	var cdmg := int(res_c.get("dmg", -1))
	if _is_debug_god_mode() and cdmg > 0:
		cdmg = 0
	if cdmg < 0:
		AudioDirector.play_sfx(battle_miss_sfx, 10)
		_spawn_damage_popup(_get_hero_popup_pos(ally_idx), "MISS", Color(0.85, 0.85, 0.90))
		_append_battle_log("%s misses %s!" % [hname, aname], log_lines)
		await _battle_visual_beat(0.24)
	else:
		var rolled_cdmg := cdmg
		var taken_cdmg := 0 if ally_has_reflect else cdmg
		var c_crit := bool(res_c.get("crit", false))
		if c_crit:
			AudioDirector.play_sfx(battle_crit_sfx, 10)
			if show_critical_hit_banner:
				await _show_action_banner("Critical Hit!", 0.34, true, false, false)
		else:
			AudioDirector.play_sfx(battle_hero_hit_sfx, 10)
		ally["hp"] = maxi(0, int(ally["hp"]) - taken_cdmg)
		_render_battle()
		await _play_hero_hit_fx(ally_idx, taken_cdmg, false, -1, c_crit)
		_append_battle_log("%s hits %s for %d!" % [hname, aname, taken_cdmg], log_lines)
		if not _is_hero_alive(ally):
			AudioDirector.play_sfx(battle_ally_defeat_sfx, 10)
			_render_battle()
			await _show_action_banner("%s Has Been Defeated!" % aname, 0.55, true)
		elif ally_has_reflect and (int(ally.get("status_flags", 0)) & 0x16) == 0 and _is_hero_alive(h):
			# OVL[15] 0x801268b4..0x80126e24: Reflect Attack negates incoming damage and reflects 100% (0 if attacker also has Reflect)
			await _show_action_banner("%s Reflects Attack!" % aname, 0.34, true)
			var rh_c: Dictionary = h_stats["rhand_item"]
			var c_sub := int(rh_c.get("sub_type", 1)) if (not rh_c.is_empty() and int(rh_c.get("item_type", 0)) == 1) else 3
			_ensure_hero_card_visible(hi)
			await _play_battle_slash_anim([_get_hero_fx_pos(hi)], c_sub, false, false)
			var r_cdmg := 0 if _hero_has_battle_ability(h, GameRegistry.ABILITY_REFLECT_ATTACK) else maxi(0, rolled_cdmg)
			h["hp"] = maxi(0, int(h["hp"]) - r_cdmg)
			_render_battle()
			AudioDirector.play_sfx(battle_hero_hit_sfx, 10)
			await _play_hero_hit_fx(hi, r_cdmg, false, -1, false)
			_append_battle_log("%s reflects %d damage to %s!" % [aname, r_cdmg, hname], log_lines)
			if not _is_hero_alive(h):
				AudioDirector.play_sfx(battle_ally_defeat_sfx, 10)
				_render_battle()
				await _show_action_banner("%s Has Been Defeated!" % hname, 0.55, true)
	await _step_hero_card(hi, false)


func _get_monster_attack_sub_type(mon: Dictionary) -> int:
	if mon.has("attack_sub_type"):
		return clampi(int(mon.get("attack_sub_type", 10)), 0, 10)
	var gfx_id := int(mon.get("gfx_id", 0))
	if gfx_id >= 0 and gfx_id < MONSTER_GFX_ATTACK_SUBTYPE.size():
		return MONSTER_GFX_ATTACK_SUBTYPE[gfx_id]
	return 10


func _run_enemy_turn(ei: int, log_lines: Array[String]) -> void:
	var enemies: Array = _battle_state.get("enemies", [])
	var en: Dictionary = enemies[ei]
	if not _is_enemy_alive(en):
		return
	var mname := String(en["mon"].get("name", "Monster"))
	var st := int(en.get("status_flags", 0))
	if (st & 0x02) != 0:
		if (randi() % 100) < status_recover_chance_pct:
			en["status_flags"] = st & ~0x02
			st = int(en["status_flags"])
			AudioDirector.play_sfx(battle_status_cure_sfx, 10)
			await _show_action_banner("%s can now Move!" % mname, 0.34, true)
		else:
			_append_battle_log("%s is paralyzed!" % mname, log_lines)
			return
	if (st & 0x10) != 0:
		if (randi() % 100) < status_recover_chance_pct:
			en["status_flags"] = st & ~0x10
			st = int(en["status_flags"])
			AudioDirector.play_sfx(battle_status_cure_sfx, 10)
			await _show_action_banner("%s is no longer drowsy!" % mname, 0.34, true)
		else:
			_append_battle_log("%s sleeps." % mname, log_lines)
			return
	if bool(en.get("hidden", false)):
		if (randi() % 100) < 25:
			en["hidden"] = false
			_render_battle()
			AudioDirector.play_sfx(battle_enemy_drop_sfx, 10)
			await _show_action_banner("%s Has Appeared!" % mname, 0.38, true)
		return
	var force_confused_attack := false
	if (st & 0x20) != 0:
		if (randi() % 100) < status_recover_chance_pct:
			en["status_flags"] = st & ~0x20
			st = int(en["status_flags"])
			AudioDirector.play_sfx(battle_status_cure_sfx, 10)
			await _show_action_banner("%s is no longer Confused!" % mname, 0.34, true)
		else:
			var alive_en := _resolve_enemy_targets(0, 2)
			if not alive_en.is_empty() and (randi() % 2) == 0:
				var target_ei := alive_en[randi() % alive_en.size()]
				var ten: Dictionary = enemies[target_ei]
				var tmon: Dictionary = ten["mon"]
				var tname := String(tmon.get("name", "Monster"))
				var mon_c: Dictionary = en["mon"]
				await _step_enemy_sprite(ei, true)
				await _show_action_banner("%s's Attack!" % mname, 0.38, true)
				var res_ec := _calc_physical_damage(
					int(mon_c.get("atk", 5)) + int(en.get("atk_mod", 0)),
					int(mon_c.get("agi", 5)),
					0,
					int(mon_c.get("magic_class", 3)),
					false,
					false,
					false,
					false,
					false,
					int(tmon.get("def", 0)) + int(ten.get("def_mod", 0)),
					int(tmon.get("agi", 5)),
					0,
					int(tmon.get("magic_class", 3)),
					int(ten.get("status_flags", 0)),
					bool(ten.get("guarding", false)),
					false,
					false
				)
				var edmg := int(res_ec.get("dmg", -1))
				if edmg < 0:
					AudioDirector.play_sfx(battle_miss_sfx, 10)
					_spawn_damage_popup(_get_enemy_popup_pos(target_ei), "MISS", Color(0.85, 0.85, 0.90))
					_append_battle_log("%s misses %s!" % [mname, tname], log_lines)
					await _battle_visual_beat(0.24)
				else:
					AudioDirector.play_sfx(battle_enemy_hit_sfx, 10)
					_flash_enemy(target_ei)
					_spawn_damage_popup(_get_enemy_popup_pos(target_ei), str(edmg), Color.WHITE)
					ten["hp"] = maxi(0, int(ten["hp"]) - edmg)
					if not _is_enemy_alive(ten):
						_pending_defeat_enemy_indices[target_ei] = true
						_append_battle_log("%s has been defeated!" % tname, log_lines)
					_append_battle_log("%s strikes %s for %d!" % [mname, tname, edmg], log_lines)
					await _battle_visual_beat(0.24)
					if not _is_enemy_alive(ten):
						await _play_single_enemy_defeat_anim(target_ei, false, true)
				await _step_enemy_sprite(ei, false)
				return
			else:
				force_confused_attack = true

	var mon: Dictionary = en["mon"]
	var m_abi := int(mon.get("abilities_mask", 0))
	var actions_per_turn := 1 if force_confused_attack else (3 if (m_abi & 0x20) != 0 else (2 if (m_abi & 0x10) != 0 else 1))
	for _act_i in range(actions_per_turn):
		if not _is_enemy_alive(en) or _count_alive_heroes() == 0 or bool(_battle_state.get("fled", false)):
			break
		await _run_single_enemy_action(ei, log_lines, 231 if force_confused_attack else -1)


func _run_single_enemy_action(ei: int, log_lines: Array[String], forced_act_id: int = -1) -> void:
	var enemies: Array = _battle_state.get("enemies", [])
	var en: Dictionary = enemies[ei]
	if not _is_enemy_alive(en):
		return
	var mon: Dictionary = en["mon"]
	var m_abi := int(mon.get("abilities_mask", 0))
	var mname := String(mon.get("name", "Monster"))
	var act_id := forced_act_id if forced_act_id > 0 else _pick_enemy_action(en)

	if act_id == 238:
		_append_battle_log("%s is watching..." % mname, log_lines)
		return
	if act_id == 239:
		en["guarding"] = true
		AudioDirector.play_sfx(battle_guard_sfx, 10)
		await _show_action_banner("%s has begun guarding!" % mname, 0.34, true)
		return
	if act_id == 240:
		# OVL[15] 0x80129EEC: Monster Flee (50% roll; blocked in event battles)
		await _step_enemy_sprite(ei, true)
		await _show_action_banner("%s Has Begun to Flee.." % mname, 0.38, true)
		if not bool(_battle_state.get("is_event_battle", false)) and (randi() % 100) < 50:
			en["fled"] = true
			_pending_defeat_enemy_indices[ei] = true
			_battle_state["stepping_enemy_idx"] = -1
			AudioDirector.play_sfx(battle_flee_sfx, 10)
			await _play_single_enemy_defeat_anim(ei, false, false)
		else:
			AudioDirector.play_sfx(battle_cant_flee_sfx, 10)
			await _show_action_banner("%s Unable to Flee!" % mname, 0.36, true)
			await _step_enemy_sprite(ei, false)
		return
	if act_id == 241:
		# OVL[15] 0x80117814 / 0x80128f04: Self-Destruct!
		await _step_enemy_sprite(ei, true)
		await _show_action_banner("%s Has Self-Destruct!" % mname, 0.38, true)
		AudioDirector.play_sfx(battle_self_destruct_sfx, 10)
		var alive_sd := _get_alive_hero_indices()
		var blast_pwr := maxi(int(en.get("hp", 0)), int(mon.get("atk", 10)) * 2)
		var card_positions: Array[Vector2] = []
		for th in alive_sd:
			_ensure_hero_card_visible(th)
			card_positions.append(_get_hero_fx_pos(th))
		if not card_positions.is_empty():
			await _play_battle_slash_anim(card_positions, 3, false, false)
		if DisplayServer.get_name() != "headless" and is_inside_tree():
			if hero_hit_screen_flash:
				var sd_flash := _ensure_hit_flash_rect()
				if sd_flash != null:
					sd_flash.color = Color(0.88, 0.12, 0.10, 0.30)
					sd_flash.visible = true
					var tw_sdf := sd_flash.create_tween()
					tw_sdf.tween_property(sd_flash, "color:a", 0.0, 0.24)
					tw_sdf.tween_callback(sd_flash.hide)
			if hero_hit_screen_shake:
				_shake_battle_ui(6.0, 0.28)
		var fallen_heroes: Array[int] = []
		for th in alive_sd:
			var h: Dictionary = GameRegistry.party[th]
			if not _is_hero_alive(h):
				continue
			var stats := GameRegistry.get_hero_combat_stats(h)
			var dmg := 0 if _is_debug_god_mode() else maxi(1, blast_pwr - int(stats.get("guard", 0)))
			h["hp"] = maxi(0, int(h["hp"]) - dmg)
			_ensure_hero_card_visible(th)
			_shake_party_card(th, true)
			_spawn_damage_popup(_get_hero_popup_pos(th), str(dmg), Color.WHITE)
			if not _is_hero_alive(h):
				fallen_heroes.append(th)
		en["hp"] = 0
		_pending_defeat_enemy_indices[ei] = true
		_battle_state["stepping_enemy_idx"] = -1
		_render_battle()
		await _play_single_enemy_defeat_anim(ei, false, false)
		for fhi in fallen_heroes:
			AudioDirector.play_sfx(battle_ally_defeat_sfx, 10)
			_ensure_hero_card_visible(fhi)
			await _show_action_banner("%s Has Been Defeated!" % String(GameRegistry.party[fhi].get("name", "Hero")), 0.55, true)
		return
	if act_id == 242:
		# OVL[15] 0x80128658 / 0x80128D5C: Steal MP (SFX 76, power 25, 2x if MG 2x or 20% crit)
		await _step_enemy_sprite(ei, true)
		AudioDirector.play_sfx(battle_charge_sfx, 10)
		var mp_term := GameRegistry.get_term("mp", "MP")
		var alive_steal := _get_alive_hero_indices()
		if alive_steal.is_empty():
			await _show_action_banner("%s Stolen %s!" % [mname, mp_term], 0.38, true)
			await _step_enemy_sprite(ei, false)
			return
		var th_s := alive_steal[randi() % alive_steal.size()]
		var target_h: Dictionary = GameRegistry.party[th_s]
		var steal_mult := 2 if ((m_abi & 0x08) != 0 or (randi() % 100) < 20) else 1
		var steal_amt := 25 * steal_mult
		var stolen := 0 if _is_debug_god_mode() else mini(int(target_h.get("mp", 0)), steal_amt)
		target_h["mp"] = maxi(0, int(target_h.get("mp", 0)) - stolen)
		en["mp"] = mini(int(en.get("maxMp", 0)), int(en.get("mp", 0)) + stolen)
		_ensure_hero_card_visible(th_s)
		_render_battle()
		if stolen > 0:
			_spawn_damage_popup(_get_hero_popup_pos(th_s), "-%d" % stolen, Color(0.45, 0.85, 1.0))
		await _show_action_banner("%s Stolen %s!" % [mname, mp_term], 0.38, true)
		log_lines.append("%s steals %d %s from %s!" % [mname, stolen, mp_term, String(target_h.get("name", "Hero"))])
		_battle_state["log"] = "\n".join(log_lines)
		await _step_enemy_sprite(ei, false)
		return
	if act_id == 243:
		# OVL[15] 0x80129C2C / 0x80129AC0: Hide (sets hidden state until 25% per-turn reappear)
		await _step_enemy_sprite(ei, true)
		en["hidden"] = true
		_render_battle()
		await _show_action_banner("%s Is Hiding!" % mname, 0.38, true)
		await _step_enemy_sprite(ei, false)
		return

	if act_id >= 1 and act_id <= 230:
		var mg: Dictionary = GameRegistry.magics_by_id.get(act_id, {})
		if not mg.is_empty():
			if (int(en.get("status_flags", 0)) & 0x08) != 0 and not bool(mg.get("is_special_attack", false)):
				await _show_action_banner("%s is silenced!" % mname, 0.34, true)
				return
			var alive_hs := _get_alive_hero_indices()
			if not alive_hs.is_empty():
				var th := alive_hs[randi() % alive_hs.size()]
				await _step_enemy_sprite(ei, true)
				await _show_action_banner(format_magic_summon_message(mname, mg), 0.34, true)
				if not _active or _count_alive_heroes() == 0:
					await _step_enemy_sprite(ei, false)
					return
				await _execute_magic_action(false, ei, mg, th, log_lines, false, (m_abi & 0x08) != 0)
				await _step_enemy_sprite(ei, false)
			return

	# Physical & Status Enemy Action (231..237 per OVL[15] 0x80117874 & 0x801279b0)
	var alive_hs := _get_alive_hero_indices()
	if alive_hs.is_empty():
		return
	var th := alive_hs[randi() % alive_hs.size()]
	var h: Dictionary = GameRegistry.party[th]
	if not _is_hero_alive(h):
		return
	var hstates: Array = _battle_state.get("hero_states", [])
	var stats := GameRegistry.get_hero_combat_stats(h)
	var hs: Dictionary = hstates[th]
	var is_crit_blow := (act_id == 232)
	var m_sub := _get_monster_attack_sub_type(mon)
	var hname := String(h.get("name", "Hero"))

	await _step_enemy_sprite(ei, true)
	await _show_action_banner("Charge Attack by %s!" % mname if is_crit_blow else "%s's Attack!" % mname, 0.38, true)
	if not _active or _count_alive_heroes() == 0 or not _is_hero_alive(h):
		await _step_enemy_sprite(ei, false)
		return

	var res := _calc_physical_damage(
		int(mon.get("atk", 5)) + int(en.get("atk_mod", 0)),
		int(mon.get("agi", 5)),
		m_abi,
		int(mon.get("magic_class", 3)),
		(m_abi & 0x04) != 0,
		(m_abi & 0x02) != 0,
		(m_abi & 0x01) != 0,
		bool(en.get("charge", false)),
		is_crit_blow,
		int(stats["guard"]) + int(hs.get("def_mod", 0)),
		int(stats["agi"]),
		int(stats["luck"]),
		3,
		int(h.get("status_flags", 0)),
		bool(hs.get("guarding", false)),
		true,
		int(hs.get("shield", 0)) == 4
	)
	var dmg := int(res.get("dmg", -1))
	var is_crit := bool(res.get("crit", false)) or is_crit_blow
	if _is_debug_god_mode() and dmg >= 0:
		dmg = 0
		is_crit = false
	# OVL[15] 0x801273b8 / 0x8012674c: suppress Critical Hit! banner on Charge Attack (232) and show before slash/recoil
	if dmg >= 0 and is_crit and not is_crit_blow:
		AudioDirector.play_sfx(battle_crit_sfx, 10)
		if show_critical_hit_banner:
			await _show_action_banner("Critical Hit!", 0.34, true, false, false)

	_ensure_hero_card_visible(th)
	var hpos := _get_hero_fx_pos(th)
	var spos_arr: Array[Vector2] = [hpos]
	await _play_battle_slash_anim(spos_arr, m_sub, false, false)
	if not _active or _count_alive_heroes() == 0 or not _is_hero_alive(h):
		await _step_enemy_sprite(ei, false)
		return

	if dmg < 0:
		AudioDirector.play_sfx(battle_miss_sfx, 10)
		_spawn_damage_popup(_get_hero_popup_pos(th), "MISS", Color(0.85, 0.85, 0.90))
		_append_battle_log("%s misses %s!" % [mname, hname], log_lines)
		await _battle_visual_beat(0.32)
	else:
		# OVL[15] 0x801268b4..0x801268e0: Reflect Attack (0x2000) accumulates full rolled damage then zeroes defender damage
		var has_reflect := _hero_has_battle_ability(h, GameRegistry.ABILITY_REFLECT_ATTACK)
		var rolled_dmg := dmg
		var taken_dmg := 0 if has_reflect else dmg
		if is_crit_blow:
			AudioDirector.play_sfx(battle_crit_sfx, 10)
		elif not is_crit:
			AudioDirector.play_sfx(battle_hero_hit_sfx, 10)
		h["hp"] = maxi(0, int(h["hp"]) - taken_dmg)
		_render_battle()
		await _play_hero_hit_fx(th, taken_dmg, false, -1, is_crit)
		if is_crit:
			_append_battle_log("Critical Hit! %s takes %d!" % [hname, taken_dmg], log_lines)
		else:
			_append_battle_log("%s hits %s for %d!" % [mname, hname, taken_dmg], log_lines)
		await _battle_visual_beat(0.34)

		# OVL[15] 0x8012695c / 0x801279b0: monster actions 233..237 roll whenever hit did not miss (rolled_dmg >= 0), even if Reflect zeroed damage
		var deadly_blow_announced := false
		if act_id >= 233 and act_id <= 237 and _is_hero_alive(h) and rolled_dmg >= 0 and not _is_debug_god_mode() and (randi() % 100) < 35:
			AudioDirector.play_sfx(battle_status_inflict_sfx, 10)
			match act_id:
				233:
					h["status_flags"] = int(h.get("status_flags", 0)) | 0x01
					_render_battle()
					await _show_action_banner("%s Feels Sick!" % hname, 0.36, true)
				234:
					h["status_flags"] = int(h.get("status_flags", 0)) | 0x02
					_render_battle()
					await _show_action_banner("%s Can no longer Move!" % hname, 0.36, true)
				235:
					h["status_flags"] = int(h.get("status_flags", 0)) | 0x10
					_render_battle()
					await _show_action_banner("%s Is now Drowsy!" % hname, 0.36, true)
				236:
					h["status_flags"] = int(h.get("status_flags", 0)) | 0x04
					_render_battle()
					await _show_action_banner("%s Has turned to Stone!" % hname, 0.38, true)
				237:
					h["hp"] = 0
					_render_battle()
					deadly_blow_announced = true
					await _show_action_banner("%s Is hit by a Deadly Blow!" % hname, 0.40, true)

		if not _is_hero_alive(h):
			AudioDirector.play_sfx(battle_ally_defeat_sfx, 10)
			_render_battle()
			if not deadly_blow_announced:
				await _show_action_banner("%s Has Been Defeated!" % hname, 0.58, true)
		elif has_reflect and not is_crit_blow and (int(h.get("status_flags", 0)) & 0x16) == 0 and _is_enemy_alive(en):
			# OVL[15] 0x801271d0..0x80127278 / 0x8012781c..0x8012786c / 0x80126b90..0x80126dd8:
			# Reflect Attack (0x2000) takes priority over Counter Attack, replays attacker slash, and deals 100% of accumulated damage.
			await _show_action_banner("%s Reflects Attack!" % hname, 0.34, true)
			await _play_battle_slash_anim([_get_enemy_fx_pos(ei)], m_sub, true, false)
			var r_dmg := maxi(0, rolled_dmg)
			en["hp"] = maxi(0, int(en["hp"]) - r_dmg)
			if not _is_enemy_alive(en):
				_pending_defeat_enemy_indices[ei] = true
			AudioDirector.play_sfx(battle_enemy_hit_sfx, 10)
			_flash_enemy(ei)
			_spawn_damage_popup(_get_enemy_popup_pos(ei), str(r_dmg), Color.WHITE)
			_append_battle_log("%s reflects %d damage to %s!" % [hname, r_dmg, mname], log_lines)
			await _battle_visual_beat(0.26)
			if not _is_enemy_alive(en):
				await _play_single_enemy_defeat_anim(ei, false, true)
		elif _hero_has_battle_ability(h, GameRegistry.ABILITY_COUNTER_ATTACK) and not is_crit_blow and (int(h.get("status_flags", 0)) & 0x16) == 0 and _is_enemy_alive(en):
			await _show_action_banner("Counter Attack by %s!" % hname, 0.34, true)
			var c_dmg := maxi(1, (int(stats["atk_r"]) - int(mon.get("def", 0))) / 2)
			en["hp"] = maxi(0, int(en["hp"]) - c_dmg)
			if not _is_enemy_alive(en):
				_pending_defeat_enemy_indices[ei] = true
			AudioDirector.play_sfx(battle_enemy_hit_sfx, 10)
			_flash_enemy(ei)
			_spawn_damage_popup(_get_enemy_popup_pos(ei), str(c_dmg), Color.WHITE)
			await _battle_visual_beat(0.26)
			if not _is_enemy_alive(en):
				await _play_single_enemy_defeat_anim(ei, false, true)
	await _step_enemy_sprite(ei, false)
	en["charge"] = false


func _status_bit_at(idx: int) -> int:
	var bits: Array[int] = [0x01, 0x08, 0x20, 0x10, 0x02, 0x04]
	return bits[clampi(idx, 0, bits.size() - 1)]


func _pick_enemy_action(en: Dictionary) -> int:
	var mon: Dictionary = en.get("mon", {})
	var raw_acts: Array = mon.get("actions", [])
	var raw_probs: Array = mon.get("action_probs", [])
	var pairs: Array = []
	if not raw_acts.is_empty() and raw_acts.size() == raw_probs.size():
		for i in range(raw_acts.size()):
			pairs.append({"action_id": int(raw_acts[i]), "prob": int(raw_probs[i])})
	else:
		pairs = mon.get("action_entries", [])
	if pairs.is_empty():
		return 231

	var m_abi := int(mon.get("abilities_mask", 0))
	var auto_ai := (m_abi & 0x40) != 0
	var cur_hp := int(en.get("hp", 0))
	var max_hp := maxi(1, int(en.get("maxHp", 1)))
	var cur_mp := int(en.get("mp", 0))
	var silenced := (int(en.get("status_flags", 0)) & 0x08) != 0

	var eligible: Array = []
	var total_prob := 0
	for raw_e in pairs:
		var e: Dictionary = raw_e
		var act_id := int(e.get("action_id", 0))
		var prob := int(e.get("prob", 0))
		if act_id <= 0 or prob <= 0:
			continue
		if act_id == 241 and cur_hp > int(max_hp / 2):
			continue
		if auto_ai and act_id >= 1 and act_id <= 230:
			var mg: Dictionary = GameRegistry.magics_by_id.get(act_id, {})
			if mg.is_empty():
				continue
			var cost := int(mg.get("mp_cost", 0))
			if bool(mg.get("is_special_attack", false)):
				if cur_hp <= cost:
					continue
			else:
				if cur_mp < cost or silenced:
					continue
		eligible.append({"action_id": act_id, "prob": prob})
		total_prob += prob

	if total_prob <= 0 or eligible.is_empty():
		return 238
	var roll := randi() % total_prob
	var acc := 0
	for raw_e in eligible:
		var e: Dictionary = raw_e
		acc += int(e.get("prob", 0))
		if roll < acc:
			return int(e.get("action_id", 231))
	return int((eligible[0] as Dictionary).get("action_id", 231))


func _calc_physical_damage(
	atk: int,
	atk_agi: int,
	_atk_abi: int,
	atk_class: int,
	miss_half: bool,
	crit_up: bool,
	no_crit: bool,
	charged: bool,
	force_crit_blow: bool,
	def_val: int,
	_def_agi: int,
	def_luck: int,
	def_class: int,
	def_status: int,
	def_guarding: bool,
	def_is_hero: bool,
	phys_half_shield: bool
) -> Dictionary:
	var auto_hit := (def_status & 0x16) != 0
	if not auto_hit:
		var base_miss := 50 if miss_half else 5
		var miss_pct := base_miss
		if def_is_hero and def_luck > atk_agi:
			miss_pct = 90 if atk_agi <= 0 else clampi((def_luck * 100) / atk_agi - 100 + base_miss, 0, 90)
		if (randi() % 100) < miss_pct:
			return {"dmg": -1, "crit": false}

	var diff := maxi(0, atk - def_val)
	var is_crit := false
	if not force_crit_blow and not no_crit:
		var crit_pct := 16 if crit_up else 6
		is_crit = (randi() % 100) < crit_pct
	var base := diff if (is_crit or force_crit_blow) else (diff / 2)
	var spread := maxi(0, base / 10)
	var dmg := base + randi_range(-spread, spread)
	if charged:
		dmg *= 2
	var cmult := _get_class_multiplier(atk_class, def_class)
	dmg = int(round(float(dmg) * cmult))
	if def_guarding:
		dmg /= 2
	if phys_half_shield:
		dmg /= 2
	if dmg < 2:
		dmg = randi_range(0, 2)
	return {"dmg": maxi(0, dmg), "crit": is_crit or force_crit_blow}


func _get_class_multiplier(atk_c: int, def_c: int) -> float:
	if atk_c == 3 or def_c == 3:
		return MAGIC_CLASS_MULT["none"]
	if atk_c == def_c:
		return MAGIC_CLASS_MULT["same"]
	if (atk_c == 0 and def_c == 1) or (atk_c == 1 and def_c == 2) or (atk_c == 2 and def_c == 0):
		return MAGIC_CLASS_MULT["strong"]
	return MAGIC_CLASS_MULT["weak"]


func _get_enemy_fx_pos(en_idx: int) -> Vector2:
	if _enemy_slot_rects.has(en_idx):
		var sr: Rect2 = _enemy_slot_rects[en_idx]
		return sr.position + sr.size * 0.5
	var n := maxi(1, (_battle_state.get("enemies", []) as Array).size())
	var vp := _get_battle_vp()
	var slot_w := vp.x / float(n)
	return Vector2(slot_w * (float(en_idx) + 0.5), 68.0)


func _get_enemy_popup_pos(en_idx: int) -> Vector2:
	if _enemy_slot_rects.has(en_idx):
		var sr: Rect2 = _enemy_slot_rects[en_idx]
		return Vector2(sr.position.x + sr.size.x * 0.5, sr.position.y + sr.size.y - 10.0)
	return _get_enemy_fx_pos(en_idx) + Vector2(0.0, 18.0)


func _get_hero_fx_pos(hero_idx: int) -> Vector2:
	if _hero_slot_rects.has(hero_idx):
		var hr: Rect2 = _hero_slot_rects[hero_idx]
		return hr.position + hr.size * 0.5
	var vp := _get_battle_vp()
	var n := maxi(1, mini(4, GameRegistry.party.size()))
	var slot_w := vp.x / float(n)
	return Vector2(slot_w * (float(hero_idx % 4) + 0.5), vp.y - 32.0)


func _get_hero_popup_pos(hero_idx: int) -> Vector2:
	if _hero_slot_rects.has(hero_idx):
		var hr: Rect2 = _hero_slot_rects[hero_idx]
		return Vector2(hr.position.x + hr.size.x * 0.5, hr.position.y + hr.size.y - 10.0)
	return _get_hero_fx_pos(hero_idx) + Vector2(0.0, 14.0)


func _clear_battle_anim_fx() -> void:
	if _fx_anim_layer != null:
		for ch in _fx_anim_layer.get_children():
			_fx_anim_layer.remove_child(ch)
			ch.queue_free()


func _clear_battle_fx() -> void:
	for tw in _enemy_hit_tweens.values():
		if tw is Tween and (tw as Tween).is_valid():
			(tw as Tween).kill()
	_enemy_hit_tweens.clear()
	for ptw in _party_hit_tweens.values():
		if ptw is Tween and (ptw as Tween).is_valid():
			(ptw as Tween).kill()
	_party_hit_tweens.clear()
	_defeating_enemy_indices.clear()
	_pending_defeat_enemy_indices.clear()
	if _hit_flash_rect != null and is_instance_valid(_hit_flash_rect):
		_hit_flash_rect.color = Color(0.88, 0.12, 0.10, 0.0)
		_hit_flash_rect.visible = false
	_clear_battle_anim_fx()
	if _fx_popup_layer != null:
		for ch in _fx_popup_layer.get_children():
			_fx_popup_layer.remove_child(ch)
			ch.queue_free()


func _parse_magic_stages(mg: Dictionary) -> Array:
	var raw_stages: Variant = mg.get("anim_stages", [])
	if typeof(raw_stages) == TYPE_ARRAY and not (raw_stages as Array).is_empty():
		return raw_stages as Array
	var hex_str := String(mg.get("anim_stages_hex", ""))
	var parsed: Array = []
	if hex_str.length() >= 42:
		for s_i in range(3):
			var b := PackedByteArray()
			for k in range(7):
				var off := (s_i * 7 + k) * 2
				b.append(hex_str.substr(off, 2).hex_to_int())
			parsed.append({
				"sfx_id": int(b[0]),
				"arrange": int(b[1]),
				"pattern_id": int(b[2]),
				"move_mode": int(b[3]),
				"size_byte": int(b[4]),
				"pos_byte": int(b[5]),
				"rot_shake": int(b[6]),
			})
	return parsed


func _play_battle_slash_anim(target_positions: Array[Vector2], sub_type: int = 1, from_hero_side: bool = true, flip_h: bool = false) -> void:
	_clear_battle_anim_fx()
	var stages: Array = WEAPON_SUBTYPE_STAGES.get(clampi(sub_type, 0, 10), WEAPON_SUBTYPE_STAGES[1])
	var anim_parent := _fx_anim_layer if _fx_anim_layer != null else _battle_fx_layer
	var tex := _load_tex("res://assets/effects/battle_slashes.png")
	var draw_size := Vector2(32.0, 32.0) * maxf(1.0, battle_anim_scale)
	var half_sz := draw_size * 0.5
	var frame_dt := maxf(0.025, _speed_dt(battle_slash_frame_sec))
	for raw_st in stages:
		var st: Dictionary = raw_st
		var sfx_id := int(st.get("sfx_id", 0))
		var pat_id := int(st.get("pattern_id", 0))
		var move_mode := int(st.get("move_mode", 18))
		if sfx_id > 0:
			AudioDirector.play_sfx(sfx_id, 10)
		if DisplayServer.get_name() == "headless" or not is_inside_tree() or anim_parent == null or tex == null or pat_id < 32 or target_positions.is_empty():
			continue
		_clear_battle_anim_fx()
		var cell := (pat_id - 32) % 24
		var col := cell % 8
		var row := int(cell / 8)
		var tw: Tween = create_tween().set_parallel(true) if move_mode == 17 else null
		for tpos in target_positions:
			var rect := TextureRect.new()
			rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_SCALE
			rect.flip_h = flip_h
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(float(col * 32), float(row * 32), 32.0, 32.0)
			rect.texture = at
			rect.size = draw_size
			var dst := tpos - half_sz
			if move_mode == 17:
				rect.position = dst + Vector2(0.0, 26.0 if from_hero_side else -26.0)
				tw.tween_property(rect, "position", dst, frame_dt)
			else:
				rect.position = dst
			anim_parent.add_child(rect)
		if tw != null:
			await tw.finished
		else:
			await get_tree().create_timer(frame_dt).timeout
	_clear_battle_anim_fx()


func _decode_magic_stage(st: Dictionary) -> Dictionary:
	if st.has("arrange_mode") and st.has("motion_mode") and st.has("start_size_pct"):
		var m_mode := int(st.get("motion_mode", 0))
		return {
			"sfx_id": int(st.get("sfx_id", 0)),
			"arrange_mode": int(st.get("arrange_mode", 0)) & 0x07,
			"pattern_id": int(st.get("pattern_id", 0)) & 0x3F,
			"start_size_pct": int(st.get("start_size_pct", 100)),
			"end_size_pct": int(st.get("end_size_pct", 100)),
			"start_pos": int(st.get("start_pos", 1)) & 0x0F,
			"end_pos": int(st.get("end_pos", 1)) & 0x0F,
			"motion_mode": m_mode,
			"fade_mode": int(st.get("fade_mode", 0)) & 0x07,
			"rotate_mode": int(st.get("rotate_mode", 0)) & 0x07,
			"duration_frames": int(st.get("duration_frames", MAGIC_MOTION_DURATION_FRAMES.get(m_mode, 20))),
		}

	var b0 := int(st.get("sfx_id", 0))
	var b1 := int(st.get("arrange", 0))
	var b2 := int(st.get("pattern_id", 0))
	var b3 := int(st.get("move_mode", 0))
	var b4 := int(st.get("size_byte", 0))
	var b5 := int(st.get("pos_byte", 0))
	var b6 := int(st.get("rot_shake", 0))
	var raw_var: Variant = st.get("raw_bytes", [])
	if typeof(raw_var) == TYPE_ARRAY and (raw_var as Array).size() >= 7:
		var rb := raw_var as Array
		b0 = int(rb[0])
		b1 = int(rb[1])
		b2 = int(rb[2])
		b3 = int(rb[3])
		b4 = int(rb[4])
		b5 = int(rb[5])
		b6 = int(rb[6])

	var s_idx := clampi(b3 & 0x07, 0, MAGIC_SIZE_PCT_TABLE.size() - 1)
	var e_idx := clampi((b3 >> 3) & 0x07, 0, MAGIC_SIZE_PCT_TABLE.size() - 1)
	var m_mode := b5 & 0x0F
	return {
		"sfx_id": b0,
		"arrange_mode": b1 & 0x07,
		"pattern_id": b2 & 0x3F,
		"start_size_pct": MAGIC_SIZE_PCT_TABLE[s_idx],
		"end_size_pct": MAGIC_SIZE_PCT_TABLE[e_idx],
		"start_pos": b4 & 0x0F,
		"end_pos": (b4 >> 4) & 0x0F,
		"motion_mode": m_mode,
		"fade_mode": (b5 >> 4) & 0x07,
		"rotate_mode": b6 & 0x07,
		"duration_frames": int(MAGIC_MOTION_DURATION_FRAMES.get(m_mode, 20)),
	}


func _resolve_magic_stage_pos(pos_code: int, target_pos: Vector2, vp: Vector2) -> Vector2:
	match pos_code:
		0:
			return target_pos + Vector2(0.0, -32.0)
		1:
			return target_pos
		2:
			return target_pos + Vector2(0.0, 28.0)
		3:
			return Vector2(target_pos.x, 16.0)
		4:
			return Vector2(target_pos.x, vp.y - 16.0)
		5:
			return Vector2(16.0, target_pos.y)
		6:
			return Vector2(vp.x - 16.0, target_pos.y)
		7:
			return target_pos + Vector2(-40.0, -32.0)
		8:
			return target_pos + Vector2(40.0, -32.0)
		9:
			return target_pos + Vector2(-40.0, 28.0)
		10:
			return target_pos + Vector2(40.0, 28.0)
		11:
			return Vector2(target_pos.x, -16.0)
	return target_pos


func _magic_arrange_offsets(arrange_mode: int) -> Array[Vector2]:
	match arrange_mode:
		1:
			return [Vector2.ZERO]
		2:
			return [Vector2(-0.5, 0.0), Vector2(0.5, 0.0)]
		3:
			return [Vector2(-1.0, 0.0), Vector2.ZERO, Vector2(1.0, 0.0)]
		4:
			return [Vector2(0.0, -0.5), Vector2(0.0, 0.5)]
		5:
			return [Vector2(0.0, -1.0), Vector2.ZERO, Vector2(0.0, 1.0)]
	return []


func _update_magic_stage_nodes(t: float, stage_items: Array[Dictionary], dec: Dictionary, vp: Vector2, base_scale: float) -> void:
	var dur_frames := maxi(1, int(dec.get("duration_frames", 20)))
	var f := t * float(dur_frames)
	var start_pct := float(dec.get("start_size_pct", 100))
	var end_pct := float(dec.get("end_size_pct", 100))
	var cur_pct := lerpf(start_pct, end_pct, t)
	var sc := maxf(0.25, (cur_pct / 100.0) * base_scale)
	var sz := 32.0 * sc

	var start_pos_code := int(dec.get("start_pos", 1))
	var end_pos_code := int(dec.get("end_pos", 1))
	var motion_mode := int(dec.get("motion_mode", 0))
	var fade_mode := int(dec.get("fade_mode", 0))
	var rotate_mode := int(dec.get("rotate_mode", 0))

	var moff := Vector2.ZERO
	var tri := 1.0 - absf(fmod(f, 12.0) / 6.0 - 1.0) * 2.0
	var orbit_ang := deg_to_rad(fmod(f, 12.0) * 30.0)
	match motion_mode:
		1:
			moff = Vector2(0.0, tri * sz * 0.25)
		2:
			moff = Vector2(tri * sz * 0.25, 0.0)
		3:
			moff = Vector2(cos(orbit_ang), sin(orbit_ang)) * sz
		4:
			moff = Vector2(cos(orbit_ang), sin(orbit_ang)) * (sz * t)
		5:
			moff = Vector2(cos(orbit_ang), sin(orbit_ang)) * (sz * (1.0 - t))

	var n_scale := Vector2(sc, sc)
	var n_rot := 0.0
	match rotate_mode:
		1:
			n_scale = Vector2(sc, sc * cos(t * TAU))
		2:
			n_scale = Vector2(sc * cos(t * TAU), sc)
		3:
			n_rot = t * TAU
		4:
			n_scale = Vector2(-sc, sc)

	var is_vis := true
	var alpha := 1.0
	match fade_mode:
		1:
			alpha = clampf(t, 0.0, 1.0)
		2:
			alpha = clampf(1.0 - t, 0.0, 1.0)
		3:
			is_vis = (int(floor(f)) & 2) == 0
		4:
			alpha = clampf(1.0 - t, 0.0, 1.0)

	for item in stage_items:
		var root := item.get("root") as Node2D
		if root == null or not is_instance_valid(root):
			continue
		var target_pos := item["target"] as Vector2
		var copy_mult := item["copy_mult"] as Vector2
		var p0 := _resolve_magic_stage_pos(start_pos_code, target_pos, vp)
		var p1 := _resolve_magic_stage_pos(end_pos_code, target_pos, vp)
		root.position = p0.lerp(p1, t) + copy_mult * sz + moff
		root.scale = n_scale
		root.rotation = n_rot
		root.visible = is_vis
		root.modulate.a = alpha
		if fade_mode == 4:
			var quads: Array = item.get("quads", [])
			for q in quads:
				var qd: Dictionary = q
				var qspr := qd.get("spr") as Sprite2D
				if qspr != null and is_instance_valid(qspr):
					qspr.position = (qd["base"] as Vector2) + (qd["dir"] as Vector2) * (16.0 * t)


func _play_magic_anim(mg: Dictionary, target_positions: Array[Vector2]) -> void:
	_clear_battle_anim_fx()
	var stages := _parse_magic_stages(mg)
	var anim_parent := _fx_anim_layer if _fx_anim_layer != null else _battle_fx_layer
	var magic_tex := _load_tex("res://assets/effects/magic_patterns.png")
	var slash_tex := _load_tex("res://assets/effects/battle_slashes.png")
	var base_scale := maxf(1.0, battle_anim_scale)
	var vp := _get_battle_vp()
	var played_any_sfx := false
	for raw_st in stages:
		if typeof(raw_st) != TYPE_DICTIONARY:
			continue
		var dec := _decode_magic_stage(raw_st as Dictionary)
		var sfx_id := int(dec.get("sfx_id", 0))
		var arrange_mode := int(dec.get("arrange_mode", 0))
		var pat_id := int(dec.get("pattern_id", 0))
		if sfx_id > 0:
			AudioDirector.play_sfx(sfx_id, 10)
			played_any_sfx = true
		if DisplayServer.get_name() == "headless" or not is_inside_tree() or anim_parent == null or target_positions.is_empty():
			continue
		if arrange_mode <= 0 or pat_id <= 0:
			continue
		var stage_tex: Texture2D = null
		var cell := 0
		if pat_id >= 1 and pat_id <= 30:
			stage_tex = magic_tex
			cell = pat_id - 1
		elif pat_id >= 32 and pat_id <= 55:
			stage_tex = slash_tex
			cell = pat_id - 32
		else:
			continue
		if stage_tex == null:
			continue
		var copy_mults := _magic_arrange_offsets(arrange_mode)
		if copy_mults.is_empty():
			continue

		_clear_battle_anim_fx()
		var col := cell % 8
		var row := int(cell / 8)
		var rx := float(col * 32)
		var ry := float(row * 32)
		var full_region := Rect2(rx, ry, 32.0, 32.0)
		var fade_mode := int(dec.get("fade_mode", 0))
		var dur_frames := maxi(1, int(dec.get("duration_frames", 20)))
		var dur_sec := maxf(0.03, _speed_dt(float(dur_frames) / 60.0))

		var stage_items: Array[Dictionary] = []
		for center_pos in target_positions:
			for cm in copy_mults:
				var holder := Node2D.new()
				var quads: Array[Dictionary] = []
				if fade_mode == 4:
					var qdefs: Array[Array] = [
						[Rect2(rx, ry, 16.0, 16.0), Vector2(-8.0, -8.0), Vector2(-1.0, -1.0)],
						[Rect2(rx + 16.0, ry, 16.0, 16.0), Vector2(8.0, -8.0), Vector2(1.0, -1.0)],
						[Rect2(rx, ry + 16.0, 16.0, 16.0), Vector2(-8.0, 8.0), Vector2(-1.0, 1.0)],
						[Rect2(rx + 16.0, ry + 16.0, 16.0, 16.0), Vector2(8.0, 8.0), Vector2(1.0, 1.0)],
					]
					for qd in qdefs:
						var qspr := Sprite2D.new()
						qspr.texture = stage_tex
						qspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
						qspr.centered = true
						qspr.region_enabled = true
						qspr.region_rect = qd[0] as Rect2
						qspr.position = qd[1] as Vector2
						holder.add_child(qspr)
						quads.append({"spr": qspr, "base": qd[1] as Vector2, "dir": qd[2] as Vector2})
				else:
					var spr := Sprite2D.new()
					spr.texture = stage_tex
					spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					spr.centered = true
					spr.region_enabled = true
					spr.region_rect = full_region
					holder.add_child(spr)
				anim_parent.add_child(holder)
				stage_items.append({"root": holder, "target": center_pos, "copy_mult": cm, "quads": quads})

		_update_magic_stage_nodes(0.0, stage_items, dec, vp, base_scale)
		var tw := create_tween()
		tw.tween_method(_update_magic_stage_nodes.bind(stage_items, dec, vp, base_scale), 0.0, 1.0, dur_sec)
		await tw.finished
		_clear_battle_anim_fx()
	if not played_any_sfx and battle_magic_cast_sfx > 0:
		AudioDirector.play_sfx(battle_magic_cast_sfx, 10)
	_clear_battle_anim_fx()


func _execute_magic_action(
	caster_is_hero: bool,
	caster_idx: int,
	mg: Dictionary,
	tgt_idx: int,
	log_lines: Array[String],
	spend_cost: bool,
	caster_magic_2x: bool = false
) -> void:
	var enemies: Array = _battle_state.get("enemies", [])
	var hstates: Array = _battle_state.get("hero_states", [])
	var caster: Dictionary = GameRegistry.party[caster_idx] if caster_is_hero else enemies[caster_idx]
	var cname := String(caster.get("name", "")) if caster_is_hero else String(caster["mon"].get("name", ""))

	if spend_cost and caster_is_hero:
		var cost := _get_spell_cost(caster, mg)
		if bool(mg.get("is_special_attack", false)):
			if int(caster.get("hp", 0)) <= cost:
				await _show_action_banner("%s doesn't have enough HP!" % cname, 0.36, true)
				return
			caster["hp"] = int(caster["hp"]) - cost
		else:
			if int(caster.get("mp", 0)) < cost:
				await _show_action_banner("%s doesn't have enough %s!" % [cname, GameRegistry.get_term("mp", "MP")], 0.36, true)
				return
			caster["mp"] = int(caster["mp"]) - cost
		_render_battle()

	var eff := int(mg.get("effect_id", 1))
	var pwr := int(mg.get("power", 0))
	var rng := int(mg.get("range", 0))
	var mclass := 3 if (caster_is_hero and _hero_has_battle_ability(caster, GameRegistry.ABILITY_NO_CLASS)) else int(mg.get("magic_class", 3))
	var mname := String(mg.get("name", "Magic"))
	var is_satk := bool(mg.get("is_special_attack", false)) or bool(mg.get("is_satk", false))
	var summon_msg := format_magic_summon_message(cname, mg)

	if eff == 31 and caster_is_hero and not bool(_battle_state.get("is_event_battle", false)):
		AudioDirector.play_sfx(battle_flee_sfx, 10)
		await _show_action_banner("%s Escaped!" % summon_msg, 0.38, true)
		_battle_state["fled"] = true
		_battle_finished_won = false
		_battle_ended_cleanly = true
		_modal_closed.emit()
		return

	if _is_support_magic_effect(eff):
		var ally_targets: Array[int] = _resolve_ally_targets(caster_is_hero, tgt_idx, rng)
		var ally_pos: Array[Vector2] = []
		for ai in ally_targets:
			if caster_is_hero:
				_ensure_hero_card_visible(ai)
			ally_pos.append(_get_hero_fx_pos(ai) if caster_is_hero else _get_enemy_fx_pos(ai))
		await _play_magic_anim(mg, ally_pos)
		for ai in ally_targets:
			if caster_is_hero:
				var th: Dictionary = GameRegistry.party[ai]
				var ths: Dictionary = hstates[ai]
				await _apply_support_magic_to_actor(eff, pwr, th, ths, cname, mname, summon_msg, true, ai, log_lines)
			else:
				var te: Dictionary = enemies[ai]
				await _apply_support_magic_to_actor(eff, pwr, te, te, cname, mname, summon_msg, false, ai, log_lines)
		if eff in [2, 36]:
			await _battle_visual_beat(0.28)
		return

	var hostiles: Array[int] = []
	if caster_is_hero:
		hostiles = _resolve_enemy_targets(tgt_idx, rng)
	else:
		for ti in _resolve_ally_targets(true, tgt_idx, rng):
			if ti >= 0 and ti < GameRegistry.party.size() and _is_hero_alive(GameRegistry.party[ti]):
				hostiles.append(ti)
	if hostiles.is_empty():
		return
	var hostile_pos: Array[Vector2] = []
	for ti in hostiles:
		if not caster_is_hero:
			_ensure_hero_card_visible(ti)
		hostile_pos.append(_get_enemy_fx_pos(ti) if caster_is_hero else _get_hero_fx_pos(ti))
	await _play_magic_anim(mg, hostile_pos)
	var magic_batch: Dictionary = {"active": true, "did_miss_sfx": false, "did_hit_sfx": false, "any_visual": false, "defeated_enemies": []}
	for ti in hostiles:
		if caster_is_hero:
			var en: Dictionary = enemies[ti]
			if not _is_enemy_alive(en):
				continue
			await _apply_offensive_magic_to_actor(eff, pwr, mclass, caster, en, en, false, ti, caster_idx, true, cname, mname, summon_msg, log_lines, caster_magic_2x, is_satk, false, magic_batch)
		else:
			if _count_alive_heroes() == 0:
				break
			var h: Dictionary = GameRegistry.party[ti]
			if not _is_hero_alive(h):
				continue
			await _apply_offensive_magic_to_actor(eff, pwr, mclass, caster, h, hstates[ti], true, ti, caster_idx, false, cname, mname, summon_msg, log_lines, caster_magic_2x, is_satk, false, magic_batch)
	if bool(magic_batch.get("any_visual", false)):
		await _battle_visual_beat(0.26)
	var defeated_list: Array = magic_batch.get("defeated_enemies", [])
	if not defeated_list.is_empty():
		await _play_enemy_defeat_anim(defeated_list, true)


func _apply_support_magic_to_actor(
	eff: int, pwr: int, target: Dictionary, tstate: Dictionary, cname: String, mname: String, _summon_msg: String, is_hero: bool, actor_idx: int, log_lines: Array[String]
) -> void:
	var tname := String(target.get("name", "")) if is_hero else String(target["mon"].get("name", ""))
	if is_hero:
		_ensure_hero_card_visible(actor_idx)
	var fx_pos := _get_hero_popup_pos(actor_idx) if is_hero else _get_enemy_popup_pos(actor_idx)
	var hp_term := GameRegistry.get_term("hp", "HP")
	var mp_term := GameRegistry.get_term("mp", "MP")
	var str_term := GameRegistry.get_term("str", "STR")
	var def_term := GameRegistry.get_term("def", "DEF")
	var agi_term := GameRegistry.get_term("agi", "AGI")
	var mag_term := GameRegistry.get_term("magic", "Magic")
	var satk_term := GameRegistry.get_term("s_atk", "S ATK")
	match eff:
		2:
			if int(target.get("hp", 0)) > 0:
				target["hp"] = mini(int(target.get("maxHp", 20)), int(target.get("hp", 0)) + maxi(1, pwr))
				_render_battle()
				_spawn_damage_popup(fx_pos, str(maxi(1, pwr)), Color(0.45, 1.0, 0.55))
				_append_battle_log("%s recovers %d %s!" % [tname, maxi(1, pwr), hp_term], log_lines)
		36:
			target["mp"] = mini(int(target.get("maxMp", 0)), int(target.get("mp", 0)) + maxi(1, pwr))
			_render_battle()
			_spawn_damage_popup(fx_pos, str(maxi(1, pwr)), Color(0.55, 0.85, 1.0))
			_append_battle_log("%s recovers %d %s!" % [tname, maxi(1, pwr), mp_term], log_lines)
		3, 4, 5, 6, 7, 8:
			var bit: int = _status_bit_at(eff - 3)
			target["status_flags"] = int(target.get("status_flags", 0)) & ~bit
			_render_battle()
			var cure_msg := "%s's status is cured!" % tname
			match eff:
				3: cure_msg = "%s is no longer Poisoned!" % tname
				4: cure_msg = "%s is no longer Silenced!" % tname
				5: cure_msg = "%s is no longer Confused!" % tname
				6: cure_msg = "%s is no longer Asleep!" % tname
				7: cure_msg = "%s can now Move!" % tname
				8: cure_msg = "%s is no longer Petrified!" % tname
			await _push_battle_log(cure_msg, log_lines, 0.24)
		10:
			target["status_flags"] = 0
			target["hp"] = maxi(1, int(target.get("maxHp", 20)) / 2)
			_render_battle()
			await _push_battle_log("%s has been Revived!" % tname, log_lines, 0.24)
		11:
			target["status_flags"] = 0
			target["hp"] = int(target.get("maxHp", 20))
			_render_battle()
			await _push_battle_log("%s's status is restored!" % tname, log_lines, 0.24)
		22:
			tstate["atk_mod"] = int(tstate.get("atk_mod", 0)) + pwr
			await _push_battle_log("%s's %s increased (+%d)!" % [tname, str_term, pwr], log_lines, 0.22)
		23:
			tstate["def_mod"] = int(tstate.get("def_mod", 0)) + pwr
			await _push_battle_log("%s's %s increased (+%d)!" % [tname, def_term, pwr], log_lines, 0.22)
		24:
			tstate["agi_mod"] = int(tstate.get("agi_mod", 0)) + pwr
			await _push_battle_log("%s's %s increased (+%d)!" % [tname, agi_term, pwr], log_lines, 0.22)
		26:
			tstate["shield"] = 1
			await _push_battle_log("%s can now Reflect %s!" % [tname, mag_term], log_lines, 0.22)
		27:
			tstate["shield"] = 2
			await _push_battle_log("%s can now Resist %s!" % [tname, mag_term], log_lines, 0.22)
		28:
			tstate["shield"] = 3
			await _push_battle_log("%s resists %s 50%%!" % [tname, mag_term], log_lines, 0.22)
		29:
			tstate["shield"] = 4
			await _push_battle_log("%s resists %s 50%%!" % [tname, satk_term], log_lines, 0.22)


func _apply_offensive_magic_to_actor(
	eff: int, pwr: int, mclass: int, caster: Dictionary, target: Dictionary, tstate: Dictionary, tgt_is_hero: bool, actor_idx: int, caster_idx: int, caster_is_hero: bool, cname: String, mname: String, summon_msg: String, log_lines: Array[String], magic_2x: bool = false, is_satk: bool = false, reflected: bool = false, batch_out: Dictionary = {}
) -> void:
	var tname := String(target.get("name", "")) if tgt_is_hero else String(target["mon"].get("name", ""))
	if tgt_is_hero:
		_ensure_hero_card_visible(actor_idx)
	var fx_pos := _get_hero_popup_pos(actor_idx) if tgt_is_hero else _get_enemy_popup_pos(actor_idx)
	var is_batched := bool(batch_out.get("active", false))
	if not tgt_is_hero and bool(target.get("hidden", false)):
		if not is_batched or not bool(batch_out.get("did_miss_sfx", false)):
			AudioDirector.play_sfx(battle_miss_sfx, 10)
			if is_batched:
				batch_out["did_miss_sfx"] = true
		_spawn_damage_popup(fx_pos, "MISS", Color(0.85, 0.85, 0.90))
		_append_battle_log("%s evaded %s!" % [tname, mname], log_lines)
		if is_batched:
			batch_out["any_visual"] = true
		else:
			await _battle_visual_beat(0.24)
		return
	if eff == 30 and not tgt_is_hero:
		var mon: Dictionary = target["mon"]
		await _show_action_banner("Scan %s: HP %d/%d ATK %d DEF %d" % [tname, int(target["hp"]), int(target["maxHp"]), int(mon.get("atk", 0)), int(mon.get("def", 0))], 0.72, true, true)
		return

	var shield := int(tstate.get("shield", 0))
	if shield == 1 and not is_satk and not reflected:
		await _push_battle_log("%s reflected %s!" % [tname, mname], log_lines, 0.24)
		var enemies: Array = _battle_state.get("enemies", [])
		var hstates: Array = _battle_state.get("hero_states", [])
		if caster_is_hero and caster_idx >= 0 and caster_idx < GameRegistry.party.size() and _is_hero_alive(caster):
			await _apply_offensive_magic_to_actor(eff, pwr, mclass, target, caster, hstates[caster_idx], true, caster_idx, actor_idx, false, tname, mname, summon_msg, log_lines, magic_2x, is_satk, true)
		elif not caster_is_hero and caster_idx >= 0 and caster_idx < enemies.size() and _is_enemy_alive(caster):
			await _apply_offensive_magic_to_actor(eff, pwr, mclass, target, caster, caster, false, caster_idx, actor_idx, true, tname, mname, summon_msg, log_lines, magic_2x, is_satk, true)
		return
	if shield == 2 and not is_satk:
		await _push_battle_log("%s resisted %s!" % [tname, mname], log_lines, 0.24)
		return
	var shield_mult := 0.5 if ((shield == 3 and not is_satk) or (shield == 4 and is_satk)) else 1.0

	if tgt_is_hero and _hero_has_battle_ability(target, GameRegistry.ABILITY_RESIST_MAGIC):
		await _push_battle_log("%s resisted %s!" % [tname, mname], log_lines, 0.24)
		return
	var mdef := int(GameRegistry.get_hero_combat_stats(target).get("mdef", 0)) if tgt_is_hero else int(target["mon"].get("mdef", 0))
	var evade_pct := (mdef * 100) / 9999
	if (randi() % 100) < evade_pct:
		if not is_batched or not bool(batch_out.get("did_miss_sfx", false)):
			AudioDirector.play_sfx(battle_miss_sfx, 10)
			if is_batched:
				batch_out["did_miss_sfx"] = true
		_spawn_damage_popup(fx_pos, "MISS", Color(0.85, 0.85, 0.90))
		_append_battle_log("%s evaded %s!" % [tname, mname], log_lines)
		if is_batched:
			batch_out["any_visual"] = true
		else:
			await _battle_visual_beat(0.24)
		return

	var res_arr: Array = GameRegistry.get_hero_combat_stats(target).get("magic_resist", [0, 0, 0, 0]) if tgt_is_hero else target["mon"].get("magic_resist", [0, 0, 0, 0])
	var res_pct := clampi(int(res_arr[clampi(mclass, 0, 3)]), 0, 100)
	if eff in [1, 25]:
		var tgt_class := 3 if tgt_is_hero else int(target["mon"].get("magic_class", 3))
		var mult := _get_class_multiplier(mclass, tgt_class)
		var base := float(pwr) * (1.0 - float(res_pct) / 100.0) * mult * (2.0 if magic_2x else 1.0) * shield_mult
		var variance := base * randf_range(-0.1, 0.1)
		var dmg := maxi(1, int(round(base + variance))) if pwr > 0 else 0
		if tgt_is_hero and _is_debug_god_mode():
			dmg = 0
		elif not tgt_is_hero and caster_is_hero and _is_debug_instant_win():
			dmg = maxi(9999, int(target.get("hp", 1)))
		target["hp"] = maxi(0, int(target.get("hp", 0)) - dmg)
		if not tgt_is_hero and not _is_enemy_alive(target):
			_pending_defeat_enemy_indices[actor_idx] = true
		if eff == 25 and dmg > 0:
			caster["hp"] = mini(int(caster.get("maxHp", 20)), int(caster.get("hp", 0)) + dmg)
			if caster_is_hero and caster_idx >= 0 and caster_idx < GameRegistry.party.size():
				_ensure_hero_card_visible(caster_idx)
				_spawn_damage_popup(_get_hero_popup_pos(caster_idx), str(dmg), Color(0.45, 1.0, 0.55))
			elif not caster_is_hero and caster_idx >= 0:
				_spawn_damage_popup(_get_enemy_popup_pos(caster_idx), str(dmg), Color(0.45, 1.0, 0.55))
		var dmg_msg := ("%s drains %d %s from %s!" % [cname, dmg, GameRegistry.get_term("hp", "HP"), tname]) if eff == 25 else ("%s takes %d damage!" % [tname, dmg])
		_append_battle_log(dmg_msg, log_lines)
		if tgt_is_hero:
			AudioDirector.play_sfx(battle_hero_hit_sfx, 10)
			_render_battle()
			await _play_hero_hit_fx(actor_idx, dmg, true, -1)
			if not _is_hero_alive(target):
				AudioDirector.play_sfx(battle_ally_defeat_sfx, 10)
				_render_battle()
				await _show_action_banner("%s Has Been Defeated!" % tname, 0.55, true)
		else:
			if not is_batched or not bool(batch_out.get("did_hit_sfx", false)):
				AudioDirector.play_sfx(battle_enemy_hit_sfx, 10)
				if is_batched:
					batch_out["did_hit_sfx"] = true
			if eff == 25 and dmg > 0 and caster_is_hero:
				_render_battle()
			_flash_enemy(actor_idx)
			_spawn_damage_popup(fx_pos, str(dmg), Color.WHITE)
			if not _is_enemy_alive(target):
				_append_battle_log("%s has been defeated!" % tname, log_lines)
			if is_batched:
				batch_out["any_visual"] = true
				if not _is_enemy_alive(target):
					var def_arr: Array = batch_out.get("defeated_enemies", [])
					def_arr.append({"idx": actor_idx, "crit": false})
					batch_out["defeated_enemies"] = def_arr
			else:
				await _battle_visual_beat(0.26)
				if not _is_enemy_alive(target):
					await _play_single_enemy_defeat_anim(actor_idx, false, true)
	elif eff >= 12 and eff <= 14:
		var stat_lbl := GameRegistry.get_term("str", "STR")
		if eff == 12:
			tstate["atk_mod"] = int(tstate.get("atk_mod", 0)) - pwr
		elif eff == 13:
			tstate["def_mod"] = int(tstate.get("def_mod", 0)) - pwr
			stat_lbl = GameRegistry.get_term("def", "DEF")
		else:
			tstate["agi_mod"] = int(tstate.get("agi_mod", 0)) - pwr
			stat_lbl = GameRegistry.get_term("agi", "AGI")
		await _push_battle_log("%s's %s decreased (-%d)!" % [tname, stat_lbl, pwr], log_lines, 0.24)
	elif eff >= 15 and eff <= 21:
		if tgt_is_hero and _is_debug_god_mode():
			await _push_battle_log("%s resisted %s!" % [tname, mname], log_lines, 0.24)
		elif (randi() % 100) >= res_pct:
			AudioDirector.play_sfx(battle_status_inflict_sfx, 10)
			if eff == 21:
				target["hp"] = 0
				if not tgt_is_hero:
					_pending_defeat_enemy_indices[actor_idx] = true
				_render_battle()
				await _push_battle_log("%s Is hit by a Deadly Blow!" % tname, log_lines, 0.36)
				if tgt_is_hero:
					AudioDirector.play_sfx(battle_ally_defeat_sfx, 10)
				else:
					await _play_single_enemy_defeat_anim(actor_idx, false, true)
			else:
				var mask: int = _status_bit_at(eff - 15)
				target["status_flags"] = int(target.get("status_flags", 0)) | mask
				if not tgt_is_hero and not _is_enemy_alive(target):
					_pending_defeat_enemy_indices[actor_idx] = true
				_render_battle()
				var inf_msg := "%s is afflicted with %s!" % [tname, mname]
				match eff:
					15: inf_msg = "%s is Poisoned!" % tname
					16: inf_msg = "%s is Silenced!" % tname
					17: inf_msg = "%s is Confused!" % tname
					18: inf_msg = "%s fell Asleep!" % tname
					19: inf_msg = "%s is Paralyzed!" % tname
					20: inf_msg = "%s turned to Stone!" % tname
				await _push_battle_log(inf_msg, log_lines, 0.24)
				if not tgt_is_hero and not _is_enemy_alive(target):
					await _play_single_enemy_defeat_anim(actor_idx, false, true)
		else:
			await _push_battle_log("%s resisted %s!" % [tname, mname], log_lines, 0.24)


func _apply_cure_item_to_hero(it: Dictionary, target_idx: int, log_lines: Array[String]) -> void:
	if GameRegistry.party.is_empty():
		return
	var tidx := clampi(target_idx, 0, GameRegistry.party.size() - 1)
	var tname := String(GameRegistry.party[tidx].get("name", "Hero"))
	var iname := String(it.get("name", "Item"))
	var pwr := int(it.get("power", 0))
	var sub := int(it.get("sub_type", 0))
	_ensure_hero_card_visible(tidx)
	var pop_pos := _get_hero_popup_pos(tidx)
	AudioDirector.play_sfx(10, 11)
	match sub:
		1:
			GameRegistry.change_hero_mp(tidx, pwr)
			_render_battle()
			_spawn_damage_popup(pop_pos, str(abs(pwr)), Color(0.55, 0.85, 1.0))
			await _show_action_banner("Used %s!" % iname, 0.34, true)
		2, 3, 4, 5, 6, 7, 9:
			var mask := GameRegistry.get_medicine_cure_mask(sub)
			GameRegistry.cure_hero_status(tidx, mask)
			_render_battle()
			await _show_action_banner("%s: %s (%s)!" % [iname, GameRegistry.get_medicine_status_label(sub), tname], 0.34, true)
		8:
			GameRegistry.revive_hero(tidx, pwr)
			_render_battle()
			await _show_action_banner("Used %s! %s revived!" % [iname, tname], 0.34, true)
		_:
			GameRegistry.change_hero_hp(tidx, pwr)
			_render_battle()
			if pwr >= 0:
				_spawn_damage_popup(pop_pos, str(pwr), Color(0.45, 0.96, 0.45))
			else:
				_spawn_damage_popup(pop_pos, str(abs(pwr)), Color.WHITE)
			await _show_action_banner("Used %s!" % iname, 0.34, true)
	_append_battle_log("Used %s on %s!" % [iname, tname], log_lines)


func _resolve_enemy_targets(pref_idx: int, rng: int) -> Array[int]:
	var enemies: Array = _battle_state.get("enemies", [])
	var res: Array[int] = []
	if rng >= 2:
		for i in range(enemies.size()):
			if _is_enemy_targetable(enemies[i]):
				res.append(i)
		return res
	var ref_idx := _find_next_alive_enemy_idx(pref_idx)
	if ref_idx < 0:
		return res
	if rng == 1:
		var grp_mon_id := int(enemies[ref_idx]["mon"].get("id", -1))
		for i in range(enemies.size()):
			if _is_enemy_targetable(enemies[i]) and int(enemies[i]["mon"].get("id", -1)) == grp_mon_id:
				res.append(i)
		return res
	res.append(ref_idx)
	return res


func _resolve_ally_targets(is_hero_team: bool, pref_idx: int, rng: int) -> Array[int]:
	var res: Array[int] = []
	if is_hero_team:
		if rng >= 1:
			for i in range(GameRegistry.party.size()):
				res.append(i)
		elif not GameRegistry.party.is_empty():
			res.append(clampi(pref_idx, 0, GameRegistry.party.size() - 1))
	else:
		var enemies: Array = _battle_state.get("enemies", [])
		if rng >= 1:
			for i in range(enemies.size()):
				if _is_enemy_alive(enemies[i]):
					res.append(i)
		elif not enemies.is_empty():
			res.append(clampi(pref_idx, 0, enemies.size() - 1))
	return res


func _get_alive_hero_indices() -> Array[int]:
	var res: Array[int] = []
	for i in range(GameRegistry.party.size()):
		if _is_hero_alive(GameRegistry.party[i]):
			res.append(i)
	return res


func _count_alive_enemies() -> int:
	# OVL[15] 0x80125f18: active enemy count excludes dead (0x08), petrified (0x04), fled, and hidden (0x80)
	var c := 0
	for en in _battle_state.get("enemies", []):
		if _is_enemy_targetable(en):
			c += 1
	return c


func _count_alive_heroes() -> int:
	return _get_alive_hero_indices().size()


func _handle_turn_limit_interrupt(log_lines: Array[String]) -> void:
	_battle_state["interrupted"] = true
	_battle_state["phase"] = "interrupted"
	_battle_state["banner_text"] = ""
	_battle_state["log"] = "\n".join(log_lines)
	_battle_finished_won = true
	_battle_ended_cleanly = true
	_modal_closed.emit()


func _handle_victory(log_lines: Array[String]) -> void:
	_battle_state["victory"] = true
	_battle_state["phase"] = "victory"
	_battle_state["banner_text"] = ""
	var tot_exp := 0
	var tot_gold := 0
	var drops := PackedStringArray()
	var find_bonus := 0
	for h in GameRegistry.party:
		if _is_hero_alive(h) and _hero_has_battle_ability(h, GameRegistry.ABILITY_TREASURE_FIND_UP):
			find_bonus += 20
	for en in _battle_state.get("enemies", []):
		# OVL[15] 0x8012a04c / 0x8012ee64: fled monsters clear slot presence and grant no EXP/Gold/Drops
		if bool(en.get("fled", false)):
			continue
		var mon: Dictionary = en["mon"]
		tot_exp += int(mon.get("exp", 0))
		tot_gold += int(mon.get("gold", 0))
		var did := int(mon.get("drop_item_id", 0))
		var dr_pct := int(mon.get("drop_rate_pct", 0))
		if did > 0 and dr_pct > 0 and (randi() % 100) < clampi(dr_pct + find_bonus, 0, 100):
			GameRegistry.add_item(did, 1)
			drops.append(String(GameRegistry.items_by_id.get(did, {}).get("name", "Item#%d" % did)))
	var has_exp_up := false
	for h in GameRegistry.party:
		if _is_hero_alive(h) and _hero_has_battle_ability(h, GameRegistry.ABILITY_EXP_UP):
			has_exp_up = true
			break
	if has_exp_up:
		tot_exp = int(tot_exp * 3 / 2)
	var pre_lv: Array[int] = []
	var pre_mgs: Array[Array] = []
	for h in GameRegistry.party:
		pre_lv.append(int(h.get("level", 1)))
		pre_mgs.append((h.get("magics", []) as Array).duplicate())
	GameRegistry.change_currency(tot_gold)
	GameRegistry.give_party_exp(tot_exp)
	var level_ups: Array[Dictionary] = []
	for hi in range(GameRegistry.party.size()):
		var h: Dictionary = GameRegistry.party[hi]
		var new_lv := int(h.get("level", 1))
		if new_lv > pre_lv[hi]:
			var learned_names: Array[String] = []
			var old_arr: Array = pre_mgs[hi]
			for raw_mid in h.get("magics", []):
				var mid := int(raw_mid)
				if not old_arr.has(mid):
					var mname := String(GameRegistry.magics_by_id.get(mid, {}).get("name", ""))
					if not mname.is_empty():
						learned_names.append(mname)
			level_ups.append({
				"name": String(h.get("name", "Hero")),
				"level": new_lv,
				"new_magics": learned_names,
			})
	_battle_state["victory_summary"] = {
		"exp": tot_exp,
		"gold": tot_gold,
		"drops": Array(drops),
		"level_ups": level_ups,
	}
	log_lines.append("Victory! +%d %s, +%d %s!" % [
		tot_exp, GameRegistry.get_term("exp", "EXP"),
		tot_gold, GameRegistry.get_term("currency", "Gold"),
	])
	if not drops.is_empty():
		log_lines.append("Obtained: %s!" % ", ".join(drops))
	_battle_state["log"] = "\n".join(log_lines)
	if not AudioDirector.play_jingle(battle_victory_jingle_id, 0):
		AudioDirector.play_sfx(battle_victory_sfx, 10)
	_render_battle()


func _load_tex(res_path: String) -> Texture2D:
	return GameRegistry.load_texture(res_path)
