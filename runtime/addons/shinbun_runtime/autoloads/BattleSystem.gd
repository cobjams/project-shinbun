extends CanvasLayer
## PS1 RPG Maker BattleSystem autoload.
## Replicates OVL[15] turn order, dual-wield/weapon hits, Magic Class multipliers,
## physical miss/crit/guard formulas, M DEF & magic resistance, all 36 magic effects,
## Special Attacks, 16 Skill Abilities, Monster AI (actions 1..243), Turn Limits,
## MIPS Flee chance, and exact drop rate tables ([0,1,5,10,30,50,80,100]%).

signal battle_started(monster_ids: Array)
signal battle_finished(won: bool)
signal _modal_closed()

const MAGIC_CLASS_MULT := {
	"same": 0.25,
	"strong": 1.5,
	"weak": 0.5,
	"none": 1.0,
}

@export_group("Battle Background")
@export_enum("Dimmed Map (PS1 Authentic)", "Custom Texture", "Title BG Fallback") var battle_bg_mode: int = 0
@export var battle_map_dim_color: Color = Color(0.0, 0.0, 0.0, 0.50)
@export var battle_enter_dim_sec: float = 0.25
@export var custom_battle_bg_texture: Texture2D = null
@export var fallback_title_bg_id: int = 1

@export_group("Battle Audio & Styling")
@export var battle_scene_path: String = "res://addons/shinbun_runtime/scenes/BattleScene.tscn"
@export var battle_start_sfx: int = 21
@export var battle_victory_sfx: int = 66
@export var battle_flee_sfx: int = 18
@export var choice_confirm_sfx: int = 1
@export var cursor_move_sfx: int = 2

@export_group("Battle Animation & Pacing")
@export var battle_anim_scale: float = 2.0
@export var battle_slash_frame_sec: float = 0.095
@export var battle_magic_stage_sec: float = 0.44
@export var battle_beat_sec: float = 0.50
@export var battle_damage_popup_sec: float = 0.72

var _active: bool = false
var _resolving_round: bool = false
var _battle_state: Dictionary = {}
var _battle_finished_won: bool = true

var _battle_root: Control
var _dim_rect: ColorRect
var _bg_dim_tween: Tween = null
var _battle_bg: TextureRect
var _party_bar_panel: PanelContainer
var _party_hbox: HBoxContainer
var _party_slot_by_idx: Dictionary = {}
var _battle_enemies_hbox: HBoxContainer
var _battle_fx_layer: Control
var _hit_flash_rect: ColorRect = null
var _battle_shake_tween: Tween = null
var _enemy_rect_by_idx: Dictionary = {}
var _command_panel: PanelContainer
var _command_hbox: HBoxContainer
var _command_vbox: VBoxContainer
var _detail_panel: PanelContainer
var _detail_hbox: HBoxContainer
var _detail_vbox: VBoxContainer
var _message_panel: PanelContainer
var _message_label: Label


func _ready() -> void:
	layer = 42
	_build_battle_ui()
	MenuStack.ui_theme_changed.connect(_apply_battle_ui_theme)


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
	_party_bar_panel = _battle_root.get_node_or_null("PartyBarPanel") as PanelContainer
	_party_hbox = _battle_root.get_node_or_null("PartyBarPanel/PartyHBox") as HBoxContainer
	_battle_enemies_hbox = _battle_root.get_node_or_null("EnemiesHBox") as HBoxContainer
	_battle_fx_layer = _battle_root.get_node_or_null("BattleFXLayer") as Control
	_command_panel = _battle_root.get_node_or_null("CommandPanel") as PanelContainer
	_command_hbox = _battle_root.get_node_or_null("CommandPanel/CommandHBox") as HBoxContainer
	_command_vbox = _battle_root.get_node_or_null("CommandPanel/CommandHBox/CommandVBox") as VBoxContainer
	_detail_panel = _battle_root.get_node_or_null("DetailPanel") as PanelContainer
	_detail_hbox = _battle_root.get_node_or_null("DetailPanel/DetailHBox") as HBoxContainer
	_detail_vbox = _battle_root.get_node_or_null("DetailPanel/DetailHBox/DetailVBox") as VBoxContainer
	_message_panel = _battle_root.get_node_or_null("MessagePanel") as PanelContainer
	_message_label = _battle_root.get_node_or_null("MessagePanel/MessageLabel") as Label
	_apply_battle_ui_theme()


func _apply_battle_panel_style(panel: PanelContainer, pad_x: float = 5.0, pad_y: float = 3.0) -> void:
	if panel == null:
		return
	if MenuStack.use_psx_window_skin and MenuStack.psx_window_skin_style == 0:
		panel.add_theme_stylebox_override("panel", MenuStack.make_tinted_window_style(MenuStack.dialogue_bg_color, false, pad_x, pad_y))
		panel.texture_filter = CanvasItem.TEXTURE_FILTER_PARENT_NODE
	else:
		panel.add_theme_stylebox_override("panel", MenuStack.get_window_style(false))
		panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if MenuStack.use_psx_window_skin else CanvasItem.TEXTURE_FILTER_PARENT_NODE


func _apply_battle_ui_theme() -> void:
	_apply_battle_panel_style(_party_bar_panel, 6.0, 2.0)
	_apply_battle_panel_style(_command_panel, 4.0, 3.0)
	_apply_battle_panel_style(_detail_panel, 5.0, 3.0)
	_apply_battle_panel_style(_message_panel, 6.0, 4.0)
	MenuStack.apply_ui_font_to_label(_message_label, 10, false, true)
	if _message_label != null:
		_message_label.add_theme_color_override("font_color", MenuStack.get_default_text_color())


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


func run_battle(
	monster_ids: Array,
	battle_bgm_id: int = 0,
	is_event_battle: bool = false,
	turn_limit: int = 0,
	allow_loss: bool = false
) -> bool:
	var enemies: Array = []
	for raw_id in monster_ids:
		var mid := int(raw_id)
		var mon: Dictionary = GameRegistry.monsters_by_id.get(mid, {})
		if not mon.is_empty():
			enemies.append(_make_enemy_actor(mon, enemies.size()))
	if enemies.is_empty():
		GameRegistry.last_battle_won = true
		return true

	_active = true
	_resolving_round = false
	_battle_finished_won = false
	battle_started.emit(monster_ids)
	AudioDirector.push_battle_bgm(battle_bgm_id)

	var hero_states: Array = []
	for _i in range(GameRegistry.party.size()):
		hero_states.append({"guarding": false, "charge": false, "atk_mod": 0, "def_mod": 0, "agi_mod": 0, "shield": 0, "queued": {}})

	var names := PackedStringArray()
	for en in enemies:
		names.append(String(en["mon"].get("name", "Monster")))

	_battle_state = {
		"enemies": enemies,
		"hero_states": hero_states,
		"is_event_battle": is_event_battle,
		"allow_loss": allow_loss,
		"auto_battle": false,
		"turn_limit": turn_limit,
		"turn_count": 0,
		"phase": "command", # "command" | "magic" | "satk" | "item" | "target" | "resolving" | "victory" | "defeat"
		"cmd_hero_idx": 0,
		"cmd_cursor": 0,
		"target_idx": 0,
		"ally_target_idx": 0,
		"target_scope": "enemy", # "enemy" | "ally"
		"pending_kind": "attack",
		"pending_param": 0,
		"pending_return_phase": "command",
		"sub_menu": "",
		"sub_cursor": 0,
		"feedback": "",
		"victory": false,
		"defeat": false,
		"fled": false,
		"log": "%s appear!" % ", ".join(names),
	}
	if _count_alive_heroes() == 0:
		_battle_state["defeat"] = true
		_battle_state["phase"] = "defeat"
		_battle_state["log"] = "The party has fallen..."
	AudioDirector.play_sfx(battle_start_sfx, 10)
	if _battle_root != null and is_inside_tree():
		_battle_root.position = Vector2.ZERO
		_apply_battle_background(true)
		_render_battle()
		if not bool(_battle_state.get("defeat", false)):
			await _advance_to_next_controllable_hero(0)
		if _active and not bool(_battle_state.get("fled", false)):
			_render_battle()
			await _modal_closed
		if _bg_dim_tween != null and _bg_dim_tween.is_valid():
			_bg_dim_tween.kill()
		if _battle_shake_tween != null and _battle_shake_tween.is_valid():
			_battle_shake_tween.kill()
		_clear_battle_fx()
		_battle_root.position = Vector2.ZERO
		_battle_root.visible = false
	elif not bool(_battle_state.get("defeat", false)):
		await _advance_to_next_controllable_hero(0)
	_resolving_round = false
	AudioDirector.pop_battle_bgm()
	_active = false
	GameRegistry.last_battle_won = _battle_finished_won
	battle_finished.emit(_battle_finished_won)
	if bool(_battle_state.get("defeat", false)) and not allow_loss:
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
	}


func _is_hero_alive(h: Dictionary) -> bool:
	return int(h.get("hp", 0)) > 0 and (int(h.get("status_flags", 0)) & 0x04) == 0


func _is_hero_controllable(h: Dictionary) -> bool:
	if not _is_hero_alive(h):
		return false
	var st := int(h.get("status_flags", 0))
	if (st & 0x02) != 0 or (st & 0x10) != 0 or (st & 0x20) != 0:
		return false
	if GameRegistry.hero_has_ability(h, 14):
		return false
	return true


func _is_enemy_alive(en: Dictionary) -> bool:
	return int(en.get("hp", 0)) > 0 and not bool(en.get("fled", false)) and (int(en.get("status_flags", 0)) & 0x04) == 0


func _first_alive_enemy_idx() -> int:
	var enemies: Array = _battle_state.get("enemies", [])
	for i in range(enemies.size()):
		if _is_enemy_alive(enemies[i]):
			return i
	return 0


func _get_cmd_options(hero: Dictionary) -> Array[String]:
	var opts: Array[String] = ["attack"]
	if GameRegistry.is_game_system_enabled(0):
		opts.append("magic_menu")
	if GameRegistry.hero_has_satk(hero):
		opts.append("satk_menu")
	opts.append("guard")
	opts.append("item_menu")
	opts.append("auto")
	opts.append("flee")
	return opts


func _cmd_label_name(key: String) -> String:
	match key:
		"attack": return GameRegistry.get_term("attack", "Attack")
		"magic_menu": return GameRegistry.get_term("magic", "Magic")
		"satk_menu": return GameRegistry.get_term("s_atk", "S ATK")
		"guard": return GameRegistry.get_term("guard", "Guard")
		"item_menu": return GameRegistry.get_term("item", "Item")
		"auto": return "Auto"
		"flee": return "Flee"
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
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	MenuStack.apply_ui_font_to_label(lbl, fsize, false, true)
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


func _previous_controllable_hero(before_idx: int) -> int:
	for idx in range(before_idx - 1, -1, -1):
		if idx < GameRegistry.party.size() and _is_hero_controllable(GameRegistry.party[idx]):
			return idx
	return -1


func _advance_to_next_controllable_hero(start_idx: int) -> void:
	var idx_start := start_idx
	while _active and not bool(_battle_state.get("fled", false)) and not bool(_battle_state.get("victory", false)) and not bool(_battle_state.get("defeat", false)):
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
				_battle_state["feedback"] = ""
				_battle_state["target_scope"] = "enemy"
				_battle_state["target_idx"] = _first_alive_enemy_idx()
				_battle_state["ally_target_idx"] = idx
				found = true
				break
			elif _is_hero_alive(h) and idx < hstates.size():
				hstates[idx]["queued"] = {"kind": "auto"}
		if found:
			return
		await _resolve_battle_round()
		idx_start = 0
		if _active and DisplayServer.get_name() != "headless" and is_inside_tree():
			await get_tree().process_frame


func _render_battle() -> void:
	if _battle_root == null:
		return
	_battle_root.visible = true
	_apply_battle_background(false)
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(312.0, 204.0)

	var phase := String(_battle_state.get("phase", "command"))
	if _party_bar_panel != null:
		_party_bar_panel.position = Vector2(8.0, 4.0)
		_party_bar_panel.size = Vector2(maxf(180.0, vp.x - 16.0), 34.0)
	var bot_y := maxf(112.0, vp.y - 68.0)
	var bot_h := maxf(54.0, vp.y - bot_y - 4.0)
	if phase == "resolving":
		if _battle_enemies_hbox != null:
			_battle_enemies_hbox.position = Vector2(12.0, 40.0)
			_battle_enemies_hbox.size = Vector2(maxf(160.0, vp.x - 24.0), maxf(64.0, vp.y - 78.0))
		if _message_panel != null:
			_message_panel.position = Vector2(8.0, maxf(100.0, vp.y - 34.0))
			_message_panel.size = Vector2(maxf(180.0, vp.x - 16.0), 30.0)
	elif phase == "victory" or phase == "defeat":
		if _battle_enemies_hbox != null:
			_battle_enemies_hbox.position = Vector2(12.0, 40.0)
			_battle_enemies_hbox.size = Vector2(maxf(160.0, vp.x - 24.0), maxf(64.0, vp.y - 104.0))
		if _message_panel != null:
			_message_panel.position = Vector2(8.0, maxf(100.0, vp.y - 60.0))
			_message_panel.size = Vector2(maxf(180.0, vp.x - 16.0), 56.0)
	else:
		if _battle_enemies_hbox != null:
			_battle_enemies_hbox.position = Vector2(12.0, 40.0)
			_battle_enemies_hbox.size = Vector2(maxf(160.0, vp.x - 24.0), maxf(64.0, bot_y - 42.0))
	if _command_panel != null:
		_command_panel.position = Vector2(8.0, bot_y)
		_command_panel.size = Vector2(88.0, bot_h)
	if _detail_panel != null:
		_detail_panel.position = Vector2(100.0, bot_y)
		_detail_panel.size = Vector2(maxf(120.0, vp.x - 108.0), bot_h)

	var cur_hi := int(_battle_state.get("cmd_hero_idx", 0))
	var tgt_idx := int(_battle_state.get("target_idx", 0))
	var ally_tgt := int(_battle_state.get("ally_target_idx", 0))
	var tgt_scope := String(_battle_state.get("target_scope", "enemy"))
	var hp_term := GameRegistry.get_term("hp", "HP")
	var mp_term := GameRegistry.get_term("mp", "MP")

	# 1. Party Status Bar
	_party_slot_by_idx.clear()
	if _party_hbox != null:
		_clear_children(_party_hbox)
		var shown_party := mini(4, GameRegistry.party.size())
		for hi in range(shown_party):
			var p: Dictionary = GameRegistry.party[hi]
			var is_cur := (hi == cur_hi and phase in ["command", "magic", "satk", "item", "target"])
			var is_ally_tgt := (phase == "target" and tgt_scope == "ally" and hi == ally_tgt)
			var slot_panel := PanelContainer.new()
			slot_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slot_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
			_party_hbox.add_child(slot_panel)
			_party_slot_by_idx[hi] = slot_panel

			var slot_vb := VBoxContainer.new()
			slot_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slot_vb.add_theme_constant_override("separation", 0)
			slot_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot_panel.add_child(slot_vb)

			var alive_h := _is_hero_alive(p)
			var name_col := Color(0.52, 0.54, 0.58, 1.0) if not alive_h else (MenuStack.highlight_color if (is_cur or is_ally_tgt) else MenuStack.get_default_text_color())
			var st_str := _status_tag(int(p.get("status_flags", 0)))
			var nm_txt := ("%s%s" % ["▶" if is_ally_tgt else "", String(p.get("name", ""))])
			if not st_str.is_empty():
				nm_txt += " [%s]" % st_str
			slot_vb.add_child(_make_battle_label(nm_txt, 9, name_col))

			var cur_hp := int(p.get("hp", 0))
			var max_hp := maxi(1, int(p.get("maxHp", 1)))
			var hp_col := Color(0.52, 0.54, 0.58, 1.0) if cur_hp <= 0 else (Color(1.0, 0.45, 0.35, 1.0) if cur_hp * 4 <= max_hp else MenuStack.get_default_text_color())
			var stat_hb := HBoxContainer.new()
			stat_hb.add_theme_constant_override("separation", 4)
			stat_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot_vb.add_child(stat_hb)
			stat_hb.add_child(_make_battle_label("%s %d/%d" % [hp_term, cur_hp, max_hp], 8, hp_col))
			stat_hb.add_child(_make_battle_label("%s %d" % [mp_term, int(p.get("mp", 0))], 8, Color(0.70, 0.90, 1.0, 1.0)))

	# 2. Enemy Sprites Row
	_enemy_rect_by_idx.clear()
	var enemies: Array = _battle_state.get("enemies", [])
	var alive_indices: Array[int] = []
	for i in range(enemies.size()):
		if _is_enemy_alive(enemies[i]):
			alive_indices.append(i)
	if _battle_enemies_hbox != null:
		_clear_children(_battle_enemies_hbox)
		var slot_max_w := clampf(250.0 / float(maxi(1, alive_indices.size())), 32.0, 84.0)
		for i in alive_indices:
			var en: Dictionary = enemies[i]
			var mon: Dictionary = en["mon"]
			var is_tgt := (phase == "target" and tgt_scope == "enemy" and i == tgt_idx)
			var evb := VBoxContainer.new()
			evb.alignment = BoxContainer.ALIGNMENT_END
			evb.add_theme_constant_override("separation", 1)
			evb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_battle_enemies_hbox.add_child(evb)

			var ptr_lbl := _make_battle_label("▼" if is_tgt else " ", 9, MenuStack.highlight_color, HORIZONTAL_ALIGNMENT_CENTER)
			evb.add_child(ptr_lbl)

			var tex := _load_tex("res://assets/monsters/" + String(mon.get("sprite_file", "")))
			var mw := float(mon.get("width", tex.get_width() if tex != null else 48))
			var mh := float(mon.get("height", tex.get_height() if tex != null else 64))
			var scale_f := minf(1.0, minf(slot_max_w / maxf(1.0, mw), 74.0 / maxf(1.0, mh)))
			var tr := TextureRect.new()
			tr.custom_minimum_size = Vector2(maxf(28.0, roundf(mw * scale_f)), maxf(32.0, roundf(mh * scale_f)))
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.flip_h = bool(mon.get("reverse_180", false))
			tr.texture = tex
			if is_tgt:
				tr.modulate = Color(1.22, 1.15, 0.85, 1.0)
			evb.add_child(tr)
			_enemy_rect_by_idx[i] = tr

	# 3. Bottom Windows: Compact MessagePanel during resolving (menus hidden), or CommandPanel + DetailPanel
	var show_msg := (phase in ["resolving", "victory", "defeat"])
	if _message_panel != null:
		_message_panel.visible = show_msg
	if _command_panel != null:
		_command_panel.visible = not show_msg
	if _detail_panel != null:
		_detail_panel.visible = not show_msg

	if show_msg:
		if _message_label != null:
			var raw_log := String(_battle_state.get("log", ""))
			var log_lines := raw_log.split("\n", false)
			if phase == "resolving":
				if log_lines.size() > 2:
					log_lines = log_lines.slice(log_lines.size() - 2)
				var rtxt := "\n".join(log_lines)
				if bool(_battle_state.get("auto_battle", false)):
					rtxt = "[AUTO] " + rtxt if log_lines.size() <= 1 else ("[AUTO - Esc: Cancel]\n" + log_lines[log_lines.size() - 1])
				_message_label.text = rtxt
			else:
				if log_lines.size() > 3:
					log_lines = log_lines.slice(log_lines.size() - 3)
				var txt := "\n".join(log_lines)
				txt += "\n[Press Enter / Space]"
				_message_label.text = txt
		return

	var hero := GameRegistry.party[clampi(cur_hi, 0, maxi(0, GameRegistry.party.size() - 1))] if not GameRegistry.party.is_empty() else {}
	var is_ev_battle := bool(_battle_state.get("is_event_battle", false))

	# 3A. CommandPanel
	if _command_vbox != null:
		_clear_children(_command_vbox)
		_clear_extra_hbox_scrollbars(_command_hbox, _command_vbox)
		var opts := _get_cmd_options(hero)
		var cur := clampi(int(_battle_state.get("cmd_cursor", 0)), 0, opts.size() - 1)
		var cwin := _windowed_bounds(opts.size(), cur, 4)
		for i in range(cwin.x, cwin.y):
			var key := opts[i]
			var is_sel := (i == cur and phase == "command")
			var row := _make_battle_row(is_sel, 12.0)
			var col := Color(0.55, 0.56, 0.60, 0.85) if (key == "flee" and is_ev_battle) else MenuStack.get_default_text_color()
			row.add_child(_make_battle_label(_cmd_label_name(key), 9, col))
			_command_vbox.add_child(row)
		_add_battle_scrollbar(_command_hbox, opts.size(), 4, cwin.x)

	# 3B. DetailPanel
	if _detail_vbox != null:
		_clear_children(_detail_vbox)
		_clear_extra_hbox_scrollbars(_detail_hbox, _detail_vbox)
		var feedback := String(_battle_state.get("feedback", ""))
		if phase == "target":
			if tgt_scope == "ally":
				_detail_vbox.add_child(_make_battle_label("Select Ally (Enter / Esc)", 8, MenuStack.highlight_color))
				var awin := _windowed_bounds(GameRegistry.party.size(), ally_tgt, 3)
				for ai in range(awin.x, awin.y):
					var ah: Dictionary = GameRegistry.party[ai]
					var row := _make_battle_row(ai == ally_tgt, 12.0)
					var rhb := HBoxContainer.new()
					row.add_child(rhb)
					var nm := _make_battle_label(String(ah.get("name", "")), 9)
					nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					rhb.add_child(nm)
					rhb.add_child(_make_battle_label("%s %d/%d" % [hp_term, int(ah.get("hp", 0)), int(ah.get("maxHp", 0))], 8, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT))
					_detail_vbox.add_child(row)
				_add_battle_scrollbar(_detail_hbox, GameRegistry.party.size(), 3, awin.x)
			else:
				_detail_vbox.add_child(_make_battle_label("Select Enemy (Enter / Esc)", 8, MenuStack.highlight_color))
				var alive_pos := maxi(0, alive_indices.find(tgt_idx))
				var ewin := _windowed_bounds(alive_indices.size(), alive_pos, 3)
				for k in range(ewin.x, ewin.y):
					var ei := alive_indices[k]
					var en: Dictionary = enemies[ei]
					var row := _make_battle_row(ei == tgt_idx, 12.0)
					var rhb := HBoxContainer.new()
					row.add_child(rhb)
					var nm := _make_battle_label(String(en["mon"].get("name", "")), 9)
					nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					rhb.add_child(nm)
					rhb.add_child(_make_battle_label("%d/%d" % [int(en["hp"]), int(en["maxHp"])], 8, Color(0.85, 0.90, 0.96, 1.0), HORIZONTAL_ALIGNMENT_RIGHT))
					_detail_vbox.add_child(row)
				_add_battle_scrollbar(_detail_hbox, alive_indices.size(), 3, ewin.x)
		elif phase == "magic" or phase == "satk":
			var hdr_t := "%s  (Esc: Back)" % (GameRegistry.get_term("s_atk", "S ATK") if phase == "satk" else GameRegistry.get_term("magic", "Magic"))
			_detail_vbox.add_child(_make_battle_label(hdr_t, 8, MenuStack.highlight_color))
			var list_ids := _get_hero_spell_list(hero, phase == "satk")
			if list_ids.is_empty():
				_detail_vbox.add_child(_make_battle_label("(None learned)", 9))
			else:
				var sc := clampi(int(_battle_state.get("sub_cursor", 0)), 0, list_ids.size() - 1)
				var swin := _windowed_bounds(list_ids.size(), sc, 3)
				for i in range(swin.x, swin.y):
					var mid := list_ids[i]
					var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
					var cost := _get_spell_cost(hero, mg)
					var is_sa := bool(mg.get("is_special_attack", false))
					var can_pay := (int(hero.get("hp", 0)) > cost) if is_sa else (int(hero.get("mp", 0)) >= cost)
					var tcol := MenuStack.get_default_text_color() if can_pay else Color(0.55, 0.56, 0.60, 0.85)
					var row := _make_battle_row(i == sc, 12.0)
					var rhb := HBoxContainer.new()
					row.add_child(rhb)
					var nm := _make_battle_label(String(mg.get("name", "Magic")), 9, tcol)
					nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					rhb.add_child(nm)
					rhb.add_child(_make_battle_label("%s %d" % ["HP" if is_sa else mp_term, cost], 8, MenuStack.highlight_color if can_pay else tcol, HORIZONTAL_ALIGNMENT_RIGHT))
					_detail_vbox.add_child(row)
				_add_battle_scrollbar(_detail_hbox, list_ids.size(), 3, swin.x)
		elif phase == "item":
			_detail_vbox.add_child(_make_battle_label("%s  (Esc: Back)" % GameRegistry.get_term("item", "Item"), 8, MenuStack.highlight_color))
			var usable := _get_usable_inventory_ids()
			if usable.is_empty():
				_detail_vbox.add_child(_make_battle_label("(No usable items)", 9))
			else:
				var sc := clampi(int(_battle_state.get("sub_cursor", 0)), 0, usable.size() - 1)
				var iwin := _windowed_bounds(usable.size(), sc, 3)
				for i in range(iwin.x, iwin.y):
					var iid := usable[i]
					var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
					var row := _make_battle_row(i == sc, 12.0)
					var rhb := HBoxContainer.new()
					row.add_child(rhb)
					var nm := _make_battle_label(String(it.get("name", "Item")), 9)
					nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					rhb.add_child(nm)
					rhb.add_child(_make_battle_label("x%d" % GameRegistry.get_item_count(iid), 8, Color(-1.0, -1.0, -1.0, -1.0), HORIZONTAL_ALIGNMENT_RIGHT))
					_detail_vbox.add_child(row)
				_add_battle_scrollbar(_detail_hbox, usable.size(), 3, iwin.x)
		else:
			var hdr_txt := feedback if not feedback.is_empty() else ("%s's Turn" % String(hero.get("name", "Hero")))
			_detail_vbox.add_child(_make_battle_label(hdr_txt, 8, MenuStack.highlight_color))
			var ewin := _windowed_bounds(alive_indices.size(), 0, 3)
			for k in range(ewin.x, ewin.y):
				var ei := alive_indices[k]
				var en: Dictionary = enemies[ei]
				var row := _make_battle_row(false, 12.0)
				var rhb := HBoxContainer.new()
				row.add_child(rhb)
				var nm := _make_battle_label(String(en["mon"].get("name", "")), 9)
				nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				rhb.add_child(nm)
				rhb.add_child(_make_battle_label("%d/%d" % [int(en["hp"]), int(en["maxHp"])], 8, Color(0.85, 0.90, 0.96, 1.0), HORIZONTAL_ALIGNMENT_RIGHT))
				_detail_vbox.add_child(row)
			_add_battle_scrollbar(_detail_hbox, alive_indices.size(), 3, ewin.x)


func _status_tag(flags: int) -> String:
	if (flags & 0x04) != 0: return "PET"
	if (flags & 0x02) != 0: return "PAR"
	if (flags & 0x01) != 0: return "PSN"
	if (flags & 0x10) != 0: return "SLP"
	if (flags & 0x20) != 0: return "CNF"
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
	if not bool(mg.get("is_special_attack", false)) and GameRegistry.hero_has_ability(hero, 1):
		c = maxi(1, c / 2) if c > 0 else 0
	return c


func _get_usable_inventory_ids() -> Array[int]:
	var res: Array[int] = []
	for iid in GameRegistry.get_positive_inventory_ids():
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		var itype := int(it.get("item_type", 0))
		if itype in [6, 7]:
			res.append(iid)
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
	for k in range(1, enemies.size() + 1):
		var cand := posmod(cur + step * k, enemies.size())
		if _is_enemy_alive(enemies[cand]):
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


func _handle_battle_input(event: InputEvent) -> void:
	if bool(_battle_state.get("auto_battle", false)) and (event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE)):
		_battle_state["auto_battle"] = false
		_battle_state["feedback"] = "Auto cancelled."
		AudioDirector.play_sfx(cursor_move_sfx)
		if not _resolving_round:
			_render_battle()
		return
	if _resolving_round:
		return
	var mb := event as InputEventMouseButton
	var is_left_click: bool = (mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT)
	var phase := String(_battle_state.get("phase", "command"))
	if bool(_battle_state.get("victory", false)) or phase == "victory":
		if event.is_action_pressed("ui_accept") or is_left_click:
			_battle_finished_won = true
			_modal_closed.emit()
		return
	if bool(_battle_state.get("defeat", false)) or phase == "defeat":
		if event.is_action_pressed("ui_accept") or is_left_click:
			_battle_finished_won = false
			_modal_closed.emit()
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
			var chosen_tgt := int(_battle_state.get("ally_target_idx", cur_hi)) if tgt_scope == "ally" else int(_battle_state.get("target_idx", 0))
			await _queue_hero_action(cur_hi, kind, param_id, chosen_tgt)
		return

	if phase in ["magic", "satk", "item"]:
		if event.is_action_pressed("ui_cancel"):
			_battle_state["phase"] = "command"
			_battle_state["sub_menu"] = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
			return
		var list_ids: Array[int] = _get_hero_spell_list(hero, phase == "satk") if phase in ["magic", "satk"] else _get_usable_inventory_ids()
		var list_sz := maxi(1, list_ids.size())
		if event.is_action_pressed("ui_up"):
			_battle_state["sub_cursor"] = (int(_battle_state.get("sub_cursor", 0)) - 1 + list_sz) % list_sz
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif event.is_action_pressed("ui_down"):
			_battle_state["sub_cursor"] = (int(_battle_state.get("sub_cursor", 0)) + 1) % list_sz
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif event.is_action_pressed("ui_accept") and not list_ids.is_empty():
			var picked_id := list_ids[clampi(int(_battle_state.get("sub_cursor", 0)), 0, list_ids.size() - 1)]
			if phase in ["magic", "satk"]:
				var mg: Dictionary = GameRegistry.magics_by_id.get(picked_id, {})
				var eff := int(mg.get("effect_id", 1))
				var rng := int(mg.get("range", 0))
				if rng == 0 and eff != 31:
					_battle_state["pending_kind"] = "cast_magic"
					_battle_state["pending_param"] = picked_id
					_battle_state["pending_return_phase"] = phase
					_battle_state["target_scope"] = "ally" if _is_support_magic_effect(eff) else "enemy"
					if _battle_state["target_scope"] == "enemy":
						_battle_state["target_idx"] = _first_alive_enemy_idx()
					else:
						_battle_state["ally_target_idx"] = cur_hi
					_battle_state["phase"] = "target"
					AudioDirector.play_sfx(choice_confirm_sfx)
					_render_battle()
				else:
					await _queue_hero_action(cur_hi, "cast_magic", picked_id, cur_hi if _is_support_magic_effect(eff) else _first_alive_enemy_idx())
			else:
				var it: Dictionary = GameRegistry.items_by_id.get(picked_id, {})
				var itype := int(it.get("item_type", 0))
				var mag_id := int(it.get("attached_magic_id", 0))
				if itype == 6 and mag_id > 0:
					var img: Dictionary = GameRegistry.magics_by_id.get(mag_id, {})
					var ieff := int(img.get("effect_id", 1))
					var irng := int(img.get("range", 0))
					if irng == 0 and ieff != 31:
						_battle_state["pending_kind"] = "use_item"
						_battle_state["pending_param"] = picked_id
						_battle_state["pending_return_phase"] = "item"
						_battle_state["target_scope"] = "ally" if _is_support_magic_effect(ieff) else "enemy"
						if _battle_state["target_scope"] == "enemy":
							_battle_state["target_idx"] = _first_alive_enemy_idx()
						else:
							_battle_state["ally_target_idx"] = cur_hi
						_battle_state["phase"] = "target"
						AudioDirector.play_sfx(choice_confirm_sfx)
						_render_battle()
						return
				await _queue_hero_action(cur_hi, "use_item", picked_id, cur_hi)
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
		return

	var opts := _get_cmd_options(hero)
	if event.is_action_pressed("ui_up"):
		_battle_state["cmd_cursor"] = (int(_battle_state.get("cmd_cursor", 0)) - 1 + opts.size()) % opts.size()
		_battle_state["feedback"] = ""
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_battle()
	elif event.is_action_pressed("ui_down"):
		_battle_state["cmd_cursor"] = (int(_battle_state.get("cmd_cursor", 0)) + 1) % opts.size()
		_battle_state["feedback"] = ""
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_battle()
	elif event.is_action_pressed("ui_left"):
		_cycle_enemy_target(-1)
	elif event.is_action_pressed("ui_right"):
		_cycle_enemy_target(1)
	elif event.is_action_pressed("ui_accept"):
		_battle_state["feedback"] = ""
		var key := opts[clampi(int(_battle_state.get("cmd_cursor", 0)), 0, opts.size() - 1)]
		match key:
			"attack":
				_battle_state["pending_kind"] = "attack"
				_battle_state["pending_param"] = 0
				_battle_state["pending_return_phase"] = "command"
				_battle_state["target_scope"] = "enemy"
				var enemies_arr: Array = _battle_state.get("enemies", [])
				var cur_t := int(_battle_state.get("target_idx", 0))
				if enemies_arr.is_empty() or cur_t < 0 or cur_t >= enemies_arr.size() or not _is_enemy_alive(enemies_arr[cur_t]):
					_battle_state["target_idx"] = _first_alive_enemy_idx()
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
			"auto":
				_battle_state["auto_battle"] = true
				await _queue_hero_action(cur_hi, "auto", 0, _first_alive_enemy_idx())
			"flee":
				await _attempt_flee()
			_:
				await _queue_hero_action(cur_hi, key, 0, int(_battle_state.get("target_idx", 0)))


func _queue_hero_action(hero_idx: int, kind: String, param_id: int, chosen_target: int = -1) -> void:
	var hstates: Array = _battle_state.get("hero_states", [])
	var tgt := chosen_target if chosen_target >= 0 else int(_battle_state.get("target_idx", 0))
	if hero_idx >= 0 and hero_idx < hstates.size():
		hstates[hero_idx]["queued"] = {
			"kind": kind,
			"param_id": param_id,
			"target_idx": tgt,
		}
	AudioDirector.play_sfx(choice_confirm_sfx, 10)
	await _advance_to_next_controllable_hero(hero_idx + 1)
	if _active and not bool(_battle_state.get("fled", false)):
		_render_battle()


func _attempt_flee() -> void:
	if bool(_battle_state.get("is_event_battle", false)):
		_battle_state["feedback"] = "Unable to flee!"
		AudioDirector.play_sfx(3, 10)
		_render_battle()
		return
	var p_agi := 0
	for p in GameRegistry.party:
		if _is_hero_alive(p):
			p_agi += int(GameRegistry.get_hero_combat_stats(p).get("agi", 5))
	var e_agi := 0
	for en in _battle_state.get("enemies", []):
		if _is_enemy_alive(en):
			e_agi += int(en["mon"].get("agi", 5))
	var chance := 100
	if e_agi > 0:
		chance = clampi((p_agi * 100) / e_agi - 50, 10, 90)
	if (randi() % 100) < chance:
		AudioDirector.play_sfx(battle_flee_sfx, 10)
		_battle_state["fled"] = true
		_battle_finished_won = false
		_modal_closed.emit()
		return
	_battle_state["log"] = "Couldn't escape!"
	AudioDirector.play_sfx(3, 10)
	var hstates: Array = _battle_state.get("hero_states", [])
	for hs in hstates:
		hs["queued"] = {"kind": "none"}
	await _resolve_battle_round()
	if _active:
		_render_battle()


func _push_battle_log(msg: String, log_lines: Array[String], beat_sec: float = -1.0) -> void:
	var wait_s := battle_beat_sec if beat_sec < 0.0 else beat_sec
	log_lines.append(msg)
	_battle_state["log"] = "\n".join(log_lines)
	_render_battle()
	if wait_s > 0.0 and DisplayServer.get_name() != "headless" and is_inside_tree():
		await get_tree().create_timer(wait_s).timeout


func _spawn_damage_popup(pos: Vector2, text: String, col: Color) -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree() or _battle_fx_layer == null:
		return
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(312.0, 204.0)
	var lbl := _make_battle_label(text, 12, col, HORIZONTAL_ALIGNMENT_CENTER)
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	lbl.add_theme_constant_override("outline_size", 2)
	var clamped_x := clampf(pos.x - 24.0, 4.0, maxf(4.0, vp.x - 52.0))
	var clamped_y := clampf(pos.y - 10.0, 16.0, maxf(16.0, vp.y - 36.0))
	lbl.position = Vector2(clamped_x, clamped_y)
	lbl.size = Vector2(48.0, 18.0)
	lbl.z_index = 20
	_battle_fx_layer.add_child(lbl)
	var dur := maxf(0.30, battle_damage_popup_sec)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 14.0, dur)
	tw.tween_property(lbl, "modulate:a", 0.0, dur * 0.45).set_delay(dur * 0.55)
	tw.finished.connect(func() -> void:
		if is_instance_valid(lbl):
			lbl.queue_free(), CONNECT_ONE_SHOT)


func _flash_enemy(en_idx: int) -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	if _enemy_rect_by_idx.has(en_idx):
		var tr := _enemy_rect_by_idx[en_idx] as TextureRect
		if tr != null and is_instance_valid(tr):
			var orig_x := tr.position.x
			tr.modulate = Color(2.0, 0.70, 0.70, 1.0)
			var tw := create_tween()
			tw.tween_property(tr, "position:x", orig_x - 4.0, 0.045)
			tw.tween_property(tr, "position:x", orig_x + 4.0, 0.045)
			tw.tween_property(tr, "position:x", orig_x - 2.0, 0.045)
			tw.tween_property(tr, "position:x", orig_x, 0.045)
			var tw_c := create_tween()
			tw_c.tween_property(tr, "modulate", Color.WHITE, 0.24)


func _ensure_hit_flash_rect() -> ColorRect:
	if _hit_flash_rect != null and is_instance_valid(_hit_flash_rect):
		return _hit_flash_rect
	if _battle_root == null:
		return null
	_hit_flash_rect = ColorRect.new()
	_hit_flash_rect.name = "HeroHitFlash"
	_hit_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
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


func _play_hero_hit_fx(hero_idx: int, dmg: int, is_magic: bool = false) -> void:
	var hpos := _get_hero_fx_pos(hero_idx)
	if not is_magic and dmg >= 0:
		await _play_battle_slash_anim(Vector2(hpos.x, hpos.y + 18.0), 9)
	if DisplayServer.get_name() != "headless" and is_inside_tree():
		var flash := _ensure_hit_flash_rect()
		if flash != null:
			flash.color = Color(0.88, 0.12, 0.10, 0.34)
			flash.visible = true
			var tw_f := create_tween()
			tw_f.tween_property(flash, "color:a", 0.0, 0.24)
			tw_f.finished.connect(func() -> void:
				if is_instance_valid(flash):
					flash.visible = false, CONNECT_ONE_SHOT)
		if _party_slot_by_idx.has(hero_idx):
			var slot := _party_slot_by_idx[hero_idx] as Control
			if slot != null and is_instance_valid(slot):
				slot.modulate = Color(1.85, 0.42, 0.42, 1.0)
				var tw_s := create_tween()
				tw_s.tween_property(slot, "modulate", Color.WHITE, 0.30)
		_shake_battle_ui(4.0, 0.24)
	_spawn_damage_popup(Vector2(hpos.x, hpos.y + 16.0), str(dmg), Color(1.0, 0.35, 0.25))


func _resolve_battle_round() -> void:
	_resolving_round = true
	_battle_state["phase"] = "resolving"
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
		if GameRegistry.hero_has_ability(h, 7):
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

	if not bool(_battle_state.get("fled", false)):
		# Poison turn tick (4 HP per turn per PSX manual/MIPS)
		for hi in range(GameRegistry.party.size()):
			var h: Dictionary = GameRegistry.party[hi]
			if _is_hero_alive(h) and (int(h.get("status_flags", 0)) & 0x01) != 0:
				h["hp"] = maxi(0, int(h["hp"]) - 4)
				await _push_battle_log("%s takes 4 poison damage!" % String(h.get("name", "")), log_lines, 0.20)
		for en in enemies:
			if _is_enemy_alive(en) and (int(en.get("status_flags", 0)) & 0x01) != 0:
				en["hp"] = maxi(0, int(en["hp"]) - 4)
				await _push_battle_log("%s takes 4 poison damage!" % String(en["mon"].get("name", "")), log_lines, 0.20)

	_resolving_round = false
	if bool(_battle_state.get("fled", false)):
		return

	_battle_state["turn_count"] = int(_battle_state.get("turn_count", 0)) + 1
	var tlimit := int(_battle_state.get("turn_limit", 0))
	if _count_alive_enemies() == 0 or (tlimit > 0 and int(_battle_state["turn_count"]) >= tlimit):
		if bool(_battle_state.get("is_event_battle", false)) and tlimit > 0 and _count_alive_heroes() == 0 and not GameRegistry.party.is_empty():
			GameRegistry.party[0]["hp"] = maxi(1, int(GameRegistry.party[0].get("hp", 0)))
			GameRegistry.party[0]["status_flags"] = int(GameRegistry.party[0].get("status_flags", 0)) & ~0x04
		_handle_victory(log_lines)
		return
	if _count_alive_heroes() == 0:
		_battle_state["defeat"] = true
		_battle_state["phase"] = "defeat"
		log_lines.append("The party has fallen...")
		_battle_state["log"] = "\n".join(log_lines)
		_render_battle()
		return

	_battle_state["log"] = "\n".join(log_lines)
	_battle_state["phase"] = "command"
	_battle_state["cmd_hero_idx"] = 0
	for hi in range(GameRegistry.party.size()):
		var h: Dictionary = GameRegistry.party[hi]
		if _is_hero_controllable(h):
			_battle_state["cmd_hero_idx"] = hi
			_battle_state["cmd_cursor"] = 0
			_battle_state["sub_menu"] = ""
			_battle_state["target_idx"] = _first_alive_enemy_idx()
			break


func _run_hero_turn(hi: int, log_lines: Array[String]) -> void:
	var h: Dictionary = GameRegistry.party[hi]
	if not _is_hero_alive(h):
		return
	var st := int(h.get("status_flags", 0))
	if (st & 0x02) != 0:
		await _push_battle_log("%s is paralyzed!" % String(h.get("name", "")), log_lines, 0.24)
		return
	if (st & 0x10) != 0:
		if (randi() % 100) < 35:
			h["status_flags"] = st & ~0x10
			await _push_battle_log("%s woke up!" % String(h.get("name", "")), log_lines, 0.24)
		else:
			await _push_battle_log("%s is asleep!" % String(h.get("name", "")), log_lines, 0.24)
			return
	if GameRegistry.hero_has_ability(h, 6):
		var heal_turn := maxi(1, int(h.get("maxHp", 20)) / 16)
		h["hp"] = mini(int(h.get("maxHp", 20)), int(h.get("hp", 0)) + heal_turn)

	var hstates: Array = _battle_state.get("hero_states", [])
	var hs: Dictionary = hstates[hi]
	var q: Dictionary = hs.get("queued", {})
	var kind := String(q.get("kind", "attack"))
	if kind == "none":
		return
	if (st & 0x20) != 0 or kind == "auto":
		kind = "attack"
		q = {"kind": "attack", "target_idx": _first_alive_enemy_idx()}

	if kind == "guard":
		hs["guarding"] = true
		await _push_battle_log("%s guards." % String(h.get("name", "")), log_lines, 0.22)
		return

	if kind == "use_item":
		var iid := int(q.get("param_id", 0))
		var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
		if it.is_empty():
			return
		var itype := int(it.get("item_type", 0))
		if itype == 7 and GameRegistry.get_item_count(iid) > 0:
			var brk := int(it.get("break_rate_pct", 100))
			if brk >= 100 or (brk > 0 and (randi() % 100) < brk):
				GameRegistry.add_item(iid, -1)
			await _apply_cure_item_to_party(it, log_lines)
		elif itype == 6 and GameRegistry.get_item_count(iid) > 0:
			var mag_id := int(it.get("attached_magic_id", 0))
			var brk := int(it.get("break_rate_pct", 0))
			if brk >= 100 or (brk > 0 and (randi() % 100) < brk):
				GameRegistry.add_item(iid, -1)
			if mag_id > 0:
				var mg: Dictionary = GameRegistry.magics_by_id.get(mag_id, {})
				if not mg.is_empty():
					await _execute_magic_action(true, hi, mg, int(q.get("target_idx", _first_alive_enemy_idx())), log_lines, false)
		return

	if kind == "cast_magic":
		var mid := int(q.get("param_id", 0))
		var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
		if mg.is_empty():
			return
		if (st & 0x08) != 0 and not bool(mg.get("is_special_attack", false)):
			await _push_battle_log("%s is silenced!" % String(h.get("name", "")), log_lines, 0.24)
			return
		await _execute_magic_action(true, hi, mg, int(q.get("target_idx", _first_alive_enemy_idx())), log_lines, true)
		return

	# Physical attack (with R hand + L hand + multi-hits + weapon range)
	var stats := GameRegistry.get_hero_combat_stats(h)
	var rh: Dictionary = stats["rhand_item"]
	var lh: Dictionary = stats["lhand_item"]
	var atk_hands: Array = []
	atk_hands.append({"atk": int(stats["atk_r"]), "item": rh})
	if not lh.is_empty() and int(lh.get("item_type", 0)) == 1:
		atk_hands.append({"atk": int(stats["atk_l"]), "item": lh})

	var tidx := int(q.get("target_idx", _first_alive_enemy_idx()))
	for hand in atk_hands:
		var weap: Dictionary = hand["item"]
		var hits := maxi(1, int(weap.get("attack_hits", 1)))
		var w_sub := int(weap.get("sub_type", 1))
		var w_range := int(weap.get("attack_range", 0))
		var w_class := int(weap.get("magic_class", 3))
		var targets := _resolve_enemy_targets(tidx, w_range)
		for _h_i in range(hits):
			for en_i in targets:
				var en: Dictionary = _battle_state["enemies"][en_i]
				if not _is_enemy_alive(en):
					continue
				var dmg := _calc_physical_damage(
					int(hand["atk"]) + int(hs.get("atk_mod", 0)),
					int(stats["agi"]),
					0,
					w_class,
					false,
					false,
					false,
					bool(hs.get("charge", false)),
					int(en["mon"].get("def", 0)) + int(en.get("def_mod", 0)),
					int(en["mon"].get("agi", 5)),
					0,
					int(en["mon"].get("magic_class", 3)),
					int(en.get("status_flags", 0)),
					bool(en.get("guarding", false)),
					false,
					int(en.get("shield", 0)) == 4
				)
				if dmg < 0:
					_spawn_damage_popup(_get_enemy_fx_pos(en_i), "MISS", Color(0.85, 0.85, 0.90))
					await _push_battle_log("%s misses %s!" % [String(h.get("name", "")), String(en["mon"].get("name", ""))], log_lines)
				else:
					AudioDirector.play_sfx(25, 10)
					var epos := _get_enemy_fx_pos(en_i)
					await _play_battle_slash_anim(epos, w_sub)
					_flash_enemy(en_i)
					_spawn_damage_popup(epos, str(dmg), Color.WHITE)
					en["hp"] = maxi(0, int(en["hp"]) - dmg)
					if GameRegistry.hero_has_ability(h, 4) and dmg > 0:
						var drain := maxi(1, dmg / 4)
						h["hp"] = mini(int(h.get("maxHp", 20)), int(h["hp"]) + drain)
					await _push_battle_log("%s strikes %s for %d!" % [String(h.get("name", "")), String(en["mon"].get("name", "")), dmg], log_lines)
	hs["charge"] = false


func _run_enemy_turn(ei: int, log_lines: Array[String]) -> void:
	var enemies: Array = _battle_state.get("enemies", [])
	var en: Dictionary = enemies[ei]
	if not _is_enemy_alive(en):
		return
	var st := int(en.get("status_flags", 0))
	if (st & 0x02) != 0:
		await _push_battle_log("%s is paralyzed!" % String(en["mon"].get("name", "")), log_lines, 0.24)
		return
	if (st & 0x10) != 0:
		if (randi() % 100) < 35:
			en["status_flags"] = st & ~0x10
			await _push_battle_log("%s woke up!" % String(en["mon"].get("name", "")), log_lines, 0.24)
		else:
			await _push_battle_log("%s sleeps." % String(en["mon"].get("name", "")), log_lines, 0.24)
			return

	var mon: Dictionary = en["mon"]
	var act_id := _pick_enemy_action(mon)
	if act_id == 238:
		await _push_battle_log("%s is watching..." % String(mon.get("name", "")), log_lines, 0.24)
		return
	if act_id == 239:
		en["guarding"] = true
		await _push_battle_log("%s defends." % String(mon.get("name", "")), log_lines, 0.24)
		return
	if act_id == 240:
		en["charge"] = true
		await _push_battle_log("%s gathers power!" % String(mon.get("name", "")), log_lines, 0.24)
		return
	if act_id == 241:
		if enemies.size() < 6:
			enemies.append(_make_enemy_actor(mon, enemies.size()))
			await _push_battle_log("%s called an ally!" % String(mon.get("name", "")), log_lines, 0.28)
		else:
			await _push_battle_log("%s called out, but no one came." % String(mon.get("name", "")), log_lines, 0.24)
		return
	if act_id == 242:
		en["hp"] = 0
		await _push_battle_log("%s sacrificed itself!" % String(mon.get("name", "")), log_lines, 0.28)
		return
	if act_id == 243:
		en["fled"] = true
		await _push_battle_log("%s ran away!" % String(mon.get("name", "")), log_lines, 0.28)
		return

	if act_id >= 1 and act_id <= 230:
		var mg: Dictionary = GameRegistry.magics_by_id.get(act_id, {})
		if not mg.is_empty():
			var alive_hs := _get_alive_hero_indices()
			if not alive_hs.is_empty():
				var th := alive_hs[randi() % alive_hs.size()]
				await _execute_magic_action(false, ei, mg, th, log_lines, false)
			return

	# Physical enemy action (231..237)
	var m_abi := int(mon.get("abilities_mask", 0))
	var alive_hs := _get_alive_hero_indices()
	if alive_hs.is_empty():
		return
	var target_list: Array[int] = []
	if (m_abi & 0x10) != 0:
		target_list = alive_hs
	else:
		target_list.append(alive_hs[randi() % alive_hs.size()])
	var hits := 2 if (m_abi & 0x08) != 0 else 1
	var hstates: Array = _battle_state.get("hero_states", [])
	for _h_i in range(hits):
		for th in target_list:
			var h: Dictionary = GameRegistry.party[th]
			if not _is_hero_alive(h):
				continue
			var stats := GameRegistry.get_hero_combat_stats(h)
			var hs: Dictionary = hstates[th]
			var dmg := _calc_physical_damage(
				int(mon.get("atk", 5)) + int(en.get("atk_mod", 0)),
				int(mon.get("agi", 5)),
				m_abi,
				int(mon.get("magic_class", 3)),
				(m_abi & 0x04) != 0,
				(m_abi & 0x02) != 0,
				(m_abi & 0x01) != 0,
				bool(en.get("charge", false)),
				int(stats["guard"]) + int(hs.get("def_mod", 0)),
				int(stats["agi"]),
				int(stats["luck"]),
				3,
				int(h.get("status_flags", 0)),
				bool(hs.get("guarding", false)),
				true,
				int(hs.get("shield", 0)) == 4
			)
			if dmg < 0:
				_spawn_damage_popup(_get_hero_fx_pos(th), "MISS", Color(0.85, 0.85, 0.90))
				await _push_battle_log("%s misses %s!" % [String(mon.get("name", "")), String(h.get("name", ""))], log_lines)
			else:
				AudioDirector.play_sfx(25, 8)
				h["hp"] = maxi(0, int(h["hp"]) - dmg)
				if act_id >= 232 and act_id <= 237 and dmg > 0 and (randi() % 100) < 30:
					var inf_mask: int = _status_bit_at(act_id - 232)
					h["status_flags"] = int(h.get("status_flags", 0)) | inf_mask
				_render_battle()
				await _play_hero_hit_fx(th, dmg, false)
				await _push_battle_log("%s hits %s for %d!" % [String(mon.get("name", "")), String(h.get("name", "")), dmg], log_lines)
				if GameRegistry.hero_has_ability(h, 2) and _is_hero_alive(h):
					var c_dmg := maxi(1, (int(stats["atk_r"]) - int(mon.get("def", 0))) / 2)
					en["hp"] = maxi(0, int(en["hp"]) - c_dmg)
					await _push_battle_log("%s counters for %d!" % [String(h.get("name", "")), c_dmg], log_lines)
				if GameRegistry.hero_has_ability(h, 3) and dmg > 0:
					en["hp"] = maxi(0, int(en["hp"]) - maxi(1, dmg / 2))
	en["charge"] = false


func _status_bit_at(idx: int) -> int:
	var bits: Array[int] = [0x01, 0x08, 0x20, 0x10, 0x02, 0x04]
	return bits[clampi(idx, 0, bits.size() - 1)]


func _pick_enemy_action(mon: Dictionary) -> int:
	var entries: Array = mon.get("action_entries", [])
	if entries.is_empty():
		var acts: Array = mon.get("actions", [])
		return int(acts[0]) if not acts.is_empty() else 231
	var roll := randi() % 100
	var acc := 0
	for raw_e in entries:
		var e: Dictionary = raw_e
		acc += int(e.get("prob", 0))
		if roll < acc:
			return int(e.get("action_id", 231))
	return int((entries[0] as Dictionary).get("action_id", 231))


func _calc_physical_damage(
	atk: int,
	atk_agi: int,
	_atk_abi: int,
	atk_class: int,
	miss_half: bool,
	crit_up: bool,
	no_crit: bool,
	charged: bool,
	def_val: int,
	_def_agi: int,
	def_luck: int,
	def_class: int,
	def_status: int,
	def_guarding: bool,
	def_is_hero: bool,
	phys_half_shield: bool
) -> int:
	var auto_hit := (def_status & 0x16) != 0
	if not auto_hit:
		var base_miss := 50 if miss_half else 5
		var miss_pct := base_miss
		if def_is_hero and def_luck > atk_agi:
			miss_pct = 90 if atk_agi <= 0 else clampi((def_luck * 100) / atk_agi - 100 + base_miss, 0, 90)
		if (randi() % 100) < miss_pct:
			return -1

	var diff := maxi(0, atk - def_val)
	var is_crit := false
	if not no_crit:
		var crit_pct := 25 if crit_up else 5
		is_crit = (randi() % 100) < crit_pct
	var base := diff if is_crit else (diff / 2)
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
	return maxi(0, dmg)


func _get_class_multiplier(atk_c: int, def_c: int) -> float:
	if atk_c == 3 or def_c == 3:
		return MAGIC_CLASS_MULT["none"]
	if atk_c == def_c:
		return MAGIC_CLASS_MULT["same"]
	if (atk_c == 0 and def_c == 1) or (atk_c == 1 and def_c == 2) or (atk_c == 2 and def_c == 0):
		return MAGIC_CLASS_MULT["strong"]
	return MAGIC_CLASS_MULT["weak"]


func _get_enemy_fx_pos(en_idx: int) -> Vector2:
	if _enemy_rect_by_idx.has(en_idx):
		var tr := _enemy_rect_by_idx[en_idx] as TextureRect
		if tr != null and is_instance_valid(tr):
			return tr.global_position + tr.size * 0.5
	return Vector2(80.0 + float(en_idx % 4) * 52.0, 76.0)


func _get_hero_fx_pos(hero_idx: int) -> Vector2:
	if _party_slot_by_idx.has(hero_idx):
		var slot := _party_slot_by_idx[hero_idx] as Control
		if slot != null and is_instance_valid(slot):
			return slot.global_position + Vector2(slot.size.x * 0.5, slot.size.y)
	var n := maxi(1, mini(4, GameRegistry.party.size()))
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(312.0, 204.0)
	return Vector2(vp.x * float(hero_idx + 1) / float(n + 1), 38.0)


func _clear_battle_fx() -> void:
	if _hit_flash_rect != null and is_instance_valid(_hit_flash_rect):
		_hit_flash_rect.color = Color(0.88, 0.12, 0.10, 0.0)
		_hit_flash_rect.visible = false
	if _battle_fx_layer == null:
		return
	for ch in _battle_fx_layer.get_children():
		_battle_fx_layer.remove_child(ch)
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


func _get_slash_sequence(weapon_sub_type: int) -> Array:
	match weapon_sub_type:
		0, 1: return [[0, 0], [1, 0], [2, 0]]
		2: return [[3, 0], [4, 0], [5, 0]]
		3: return [[6, 0], [7, 0]]
		4: return [[0, 1], [1, 1], [2, 1]]
		5: return [[3, 1], [4, 1]]
		6: return [[5, 1], [6, 0], [7, 0]]
		7: return [[6, 1], [7, 0]]
		8: return [[0, 2], [6, 0], [7, 0]]
		9: return [[1, 2], [2, 2], [3, 2]]
		10: return [[4, 2], [5, 2], [6, 2]]
		_: return [[0, 0], [1, 0], [2, 0]]


func _play_battle_slash_anim(target_pos: Vector2, weapon_sub_type: int = 1) -> void:
	_clear_battle_fx()
	if DisplayServer.get_name() == "headless" or not is_inside_tree() or _battle_fx_layer == null:
		return
	var tex := _load_tex("res://assets/effects/battle_slashes.png")
	if tex == null:
		return
	var seq := _get_slash_sequence(weapon_sub_type)
	var draw_size := Vector2(32.0, 32.0) * maxf(1.0, battle_anim_scale)
	var half_sz := draw_size * 0.5
	var frame_dt := maxf(0.03, battle_slash_frame_sec)
	for step_pair in seq:
		_clear_battle_fx()
		var col := int((step_pair as Array)[0])
		var row := int((step_pair as Array)[1])
		var rect := TextureRect.new()
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_SCALE
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(float(col * 32), float(row * 32), 32.0, 32.0)
		rect.texture = at
		rect.size = draw_size
		rect.position = target_pos - half_sz
		_battle_fx_layer.add_child(rect)
		await get_tree().create_timer(frame_dt).timeout
	_clear_battle_fx()


func _play_magic_anim(mg: Dictionary, target_positions: Array[Vector2]) -> void:
	_clear_battle_fx()
	var stages := _parse_magic_stages(mg)
	var tex := _load_tex("res://assets/effects/magic_patterns.png")
	var stage_dur := maxf(0.15, battle_magic_stage_sec)
	var base_scale := maxf(1.0, battle_anim_scale)
	for raw_st in stages:
		if typeof(raw_st) != TYPE_DICTIONARY:
			continue
		var st: Dictionary = raw_st
		var sfx_id := int(st.get("sfx_id", 0))
		var pat_id := int(st.get("pattern_id", 0))
		if sfx_id <= 0 and pat_id <= 0:
			continue
		if sfx_id > 0:
			AudioDirector.play_sfx(sfx_id, 10)
		if DisplayServer.get_name() == "headless" or not is_inside_tree() or _battle_fx_layer == null or tex == null or pat_id <= 0 or target_positions.is_empty():
			continue
		_clear_battle_fx()
		var cell := (pat_id - 1) % 30
		var col := cell % 8
		var row := int(cell / 8)
		var arrange := int(st.get("arrange", 0))
		var move_mode := int(st.get("move_mode", 0))
		var size_b := int(st.get("size_byte", 0))
		var pos_b := int(st.get("pos_byte", 0))
		var rot_sh := int(st.get("rot_shake", 0))
		var sc := base_scale * (0.75 + 0.25 * float(size_b & 3))
		var draw_size := Vector2(32.0, 32.0) * sc
		var half_sz := draw_size * 0.5
		var y_off := float(pos_b & 3) * 8.0 - 12.0
		var burst_offsets: Array[Vector2] = [Vector2.ZERO]
		if (arrange & 0x03) >= 2:
			burst_offsets = [Vector2.ZERO, Vector2(-22.0, -12.0), Vector2(22.0, 12.0)]
		if (rot_sh & 0xF0) != 0:
			_shake_battle_ui(3.5, minf(stage_dur, 0.24))
		var tw := create_tween().set_parallel(true)
		for center_pos in target_positions:
			for bo in burst_offsets:
				var rect := TextureRect.new()
				rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
				rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				rect.stretch_mode = TextureRect.STRETCH_SCALE
				var at := AtlasTexture.new()
				at.atlas = tex
				at.region = Rect2(float(col * 32), float(row * 32), 32.0, 32.0)
				rect.texture = at
				rect.size = draw_size
				rect.pivot_offset = half_sz
				var dst := center_pos + bo - half_sz + Vector2(0.0, y_off)
				rect.position = dst
				if (move_mode & 3) == 1:
					rect.position.y -= 36.0
					tw.tween_property(rect, "position", dst, stage_dur)
				elif (move_mode & 3) == 2:
					rect.position.y += 36.0
					tw.tween_property(rect, "position", dst, stage_dur)
				elif (move_mode & 3) == 3:
					rect.position.x -= 28.0
					tw.tween_property(rect, "position", dst, stage_dur)
				else:
					rect.scale = Vector2(0.75, 0.75)
					tw.tween_property(rect, "scale", Vector2(1.12, 1.12), stage_dur * 0.65)
				if (rot_sh & 0x0F) != 0:
					tw.tween_property(rect, "rotation", PI, stage_dur)
				tw.tween_property(rect, "modulate:a", 0.20, stage_dur * 0.35).set_delay(stage_dur * 0.65)
				_battle_fx_layer.add_child(rect)
		if tw != null and tw.is_valid():
			await tw.finished
	_clear_battle_fx()


func _execute_magic_action(
	caster_is_hero: bool,
	caster_idx: int,
	mg: Dictionary,
	tgt_idx: int,
	log_lines: Array[String],
	spend_cost: bool
) -> void:
	var enemies: Array = _battle_state.get("enemies", [])
	var hstates: Array = _battle_state.get("hero_states", [])
	var caster: Dictionary = GameRegistry.party[caster_idx] if caster_is_hero else enemies[caster_idx]
	var cname := String(caster.get("name", "")) if caster_is_hero else String(caster["mon"].get("name", ""))

	if spend_cost and caster_is_hero:
		var cost := _get_spell_cost(caster, mg)
		if bool(mg.get("is_special_attack", false)):
			if int(caster.get("hp", 0)) <= cost:
				await _push_battle_log("%s doesn't have enough HP!" % cname, log_lines, 0.24)
				return
			caster["hp"] = int(caster["hp"]) - cost
		else:
			if int(caster.get("mp", 0)) < cost:
				await _push_battle_log("%s doesn't have enough %s!" % [cname, GameRegistry.get_term("mp", "MP")], log_lines, 0.24)
				return
			caster["mp"] = int(caster["mp"]) - cost

	var eff := int(mg.get("effect_id", 1))
	var pwr := int(mg.get("power", 0))
	var rng := int(mg.get("range", 0))
	var mclass := int(mg.get("magic_class", 3))
	var mname := String(mg.get("name", "Magic"))

	if eff == 31 and caster_is_hero and not bool(_battle_state.get("is_event_battle", false)):
		await _push_battle_log("%s casts %s and escapes!" % [cname, mname], log_lines, 0.28)
		_battle_state["fled"] = true
		_battle_finished_won = false
		_modal_closed.emit()
		return

	if _is_support_magic_effect(eff):
		var ally_targets: Array[int] = _resolve_ally_targets(caster_is_hero, tgt_idx, rng)
		var ally_pos: Array[Vector2] = []
		for ai in ally_targets:
			ally_pos.append(_get_hero_fx_pos(ai) if caster_is_hero else _get_enemy_fx_pos(ai))
		await _play_magic_anim(mg, ally_pos)
		for ai in ally_targets:
			if caster_is_hero:
				var th: Dictionary = GameRegistry.party[ai]
				var ths: Dictionary = hstates[ai]
				await _apply_support_magic_to_actor(eff, pwr, th, ths, cname, mname, true, ai, log_lines)
			else:
				var te: Dictionary = enemies[ai]
				await _apply_support_magic_to_actor(eff, pwr, te, te, cname, mname, false, ai, log_lines)
		return

	var hostiles: Array[int] = _resolve_enemy_targets(tgt_idx, rng) if caster_is_hero else _resolve_ally_targets(true, tgt_idx, rng)
	var hostile_pos: Array[Vector2] = []
	for ti in hostiles:
		hostile_pos.append(_get_enemy_fx_pos(ti) if caster_is_hero else _get_hero_fx_pos(ti))
	await _play_magic_anim(mg, hostile_pos)
	for ti in hostiles:
		if caster_is_hero:
			var en: Dictionary = enemies[ti]
			if not _is_enemy_alive(en):
				continue
			await _apply_offensive_magic_to_actor(eff, pwr, mclass, caster, en, false, ti, cname, mname, log_lines)
		else:
			var h: Dictionary = GameRegistry.party[ti]
			if not _is_hero_alive(h):
				continue
			await _apply_offensive_magic_to_actor(eff, pwr, mclass, caster, h, true, ti, cname, mname, log_lines)


func _apply_support_magic_to_actor(
	eff: int, pwr: int, target: Dictionary, tstate: Dictionary, cname: String, mname: String, is_hero: bool, actor_idx: int, log_lines: Array[String]
) -> void:
	var tname := String(target.get("name", "")) if is_hero else String(target["mon"].get("name", ""))
	var fx_pos := _get_hero_fx_pos(actor_idx) if is_hero else _get_enemy_fx_pos(actor_idx)
	match eff:
		2:
			if int(target.get("hp", 0)) > 0:
				target["hp"] = mini(int(target.get("maxHp", 20)), int(target.get("hp", 0)) + maxi(1, pwr))
				_spawn_damage_popup(fx_pos, "+%d" % maxi(1, pwr), Color(0.45, 1.0, 0.55))
				await _push_battle_log("%s casts %s on %s! +%d HP" % [cname, mname, tname, pwr], log_lines, 0.24)
		36:
			target["mp"] = mini(int(target.get("maxMp", 0)), int(target.get("mp", 0)) + maxi(1, pwr))
			_spawn_damage_popup(fx_pos, "+%d" % maxi(1, pwr), Color(0.55, 0.85, 1.0))
			await _push_battle_log("%s restores %d MP to %s!" % [cname, pwr, tname], log_lines, 0.24)
		3, 4, 5, 6, 7, 8:
			var bit: int = _status_bit_at(eff - 3)
			target["status_flags"] = int(target.get("status_flags", 0)) & ~bit
			await _push_battle_log("%s cures %s!" % [mname, tname], log_lines, 0.24)
		10:
			target["status_flags"] = 0
			target["hp"] = maxi(1, int(target.get("maxHp", 20)) / 2)
			await _push_battle_log("%s revives %s!" % [cname, tname], log_lines, 0.24)
		11:
			target["status_flags"] = 0
			target["hp"] = int(target.get("maxHp", 20))
			await _push_battle_log("%s fully restores %s!" % [mname, tname], log_lines, 0.24)
		22:
			tstate["atk_mod"] = int(tstate.get("atk_mod", 0)) + pwr
			await _push_battle_log("%s's ATK up!" % tname, log_lines, 0.22)
		23:
			tstate["def_mod"] = int(tstate.get("def_mod", 0)) + pwr
			await _push_battle_log("%s's DEF up!" % tname, log_lines, 0.22)
		24:
			tstate["agi_mod"] = int(tstate.get("agi_mod", 0)) + pwr
			await _push_battle_log("%s's AGI up!" % tname, log_lines, 0.22)
		26, 27, 28, 29:
			tstate["shield"] = eff - 25
			await _push_battle_log("%s casts %s on %s!" % [cname, mname, tname], log_lines, 0.22)


func _apply_offensive_magic_to_actor(
	eff: int, pwr: int, mclass: int, caster: Dictionary, target: Dictionary, tgt_is_hero: bool, actor_idx: int, cname: String, mname: String, log_lines: Array[String]
) -> void:
	var tname := String(target.get("name", "")) if tgt_is_hero else String(target["mon"].get("name", ""))
	var fx_pos := _get_hero_fx_pos(actor_idx) if tgt_is_hero else _get_enemy_fx_pos(actor_idx)
	if tgt_is_hero and GameRegistry.hero_has_ability(target, 15):
		await _push_battle_log("%s resists %s!" % [tname, mname], log_lines, 0.24)
		return
	var mdef := int(GameRegistry.get_hero_combat_stats(target).get("mdef", 0)) if tgt_is_hero else int(target["mon"].get("mdef", 0))
	var evade_pct := (mdef * 100) / 9999
	if (randi() % 100) < evade_pct:
		_spawn_damage_popup(fx_pos, "MISS", Color(0.85, 0.85, 0.90))
		await _push_battle_log("%s evades %s!" % [tname, mname], log_lines, 0.24)
		return

	if eff == 30 and not tgt_is_hero:
		var mon: Dictionary = target["mon"]
		await _push_battle_log("Scan %s: HP %d/%d ATK %d DEF %d" % [tname, int(target["hp"]), int(target["maxHp"]), int(mon.get("atk", 0)), int(mon.get("def", 0))], log_lines, 0.35)
		return

	var res_arr: Array = GameRegistry.get_hero_combat_stats(target).get("magic_resist", [0, 0, 0, 0]) if tgt_is_hero else target["mon"].get("magic_resist", [0, 0, 0, 0])
	var res_pct := clampi(int(res_arr[clampi(mclass, 0, 3)]), 0, 100)
	if eff in [1, 25]:
		var tgt_class := 3 if tgt_is_hero else int(target["mon"].get("magic_class", 3))
		var mult := _get_class_multiplier(mclass, tgt_class)
		var base := float(pwr) * (1.0 - float(res_pct) / 100.0) * mult
		var variance := base * randf_range(-0.1, 0.1)
		var dmg := maxi(1, int(round(base + variance))) if pwr > 0 else 0
		target["hp"] = maxi(0, int(target.get("hp", 0)) - dmg)
		if eff == 25 and dmg > 0:
			caster["hp"] = mini(int(caster.get("maxHp", 20)), int(caster.get("hp", 0)) + dmg)
		AudioDirector.play_sfx(33, 10)
		if tgt_is_hero:
			_render_battle()
			await _play_hero_hit_fx(actor_idx, dmg, true)
		else:
			_flash_enemy(actor_idx)
			_spawn_damage_popup(fx_pos, str(dmg), Color.WHITE)
		await _push_battle_log("%s casts %s on %s! %d dmg!" % [cname, mname, tname, dmg], log_lines)
	elif eff >= 12 and eff <= 14:
		if eff == 12: target["atk_mod"] = int(target.get("atk_mod", 0)) - pwr
		elif eff == 13: target["def_mod"] = int(target.get("def_mod", 0)) - pwr
		else: target["agi_mod"] = int(target.get("agi_mod", 0)) - pwr
		await _push_battle_log("%s weakens %s!" % [mname, tname], log_lines, 0.24)
	elif eff >= 15 and eff <= 21:
		if (randi() % 100) >= res_pct:
			if eff == 21:
				target["hp"] = 0
				await _push_battle_log("%s fell to %s!" % [tname, mname], log_lines, 0.28)
			else:
				var mask: int = _status_bit_at(eff - 15)
				target["status_flags"] = int(target.get("status_flags", 0)) | mask
				await _push_battle_log("%s inflicts status on %s!" % [mname, tname], log_lines, 0.24)
		else:
			await _push_battle_log("%s resists %s!" % [tname, mname], log_lines, 0.24)


func _apply_cure_item_to_party(it: Dictionary, log_lines: Array[String]) -> void:
	var pwr := absi(int(it.get("power", 25)))
	var sub := int(it.get("sub_type", 0))
	AudioDirector.play_sfx(10, 11)
	match sub:
		1:
			GameRegistry.change_party_mp(pwr)
			await _push_battle_log("Used %s! +%d MP!" % [String(it["name"]), pwr], log_lines, 0.26)
		2, 3, 4, 5, 6, 7, 9:
			GameRegistry.cure_party_status()
			await _push_battle_log("Used %s! Status cured!" % String(it["name"]), log_lines, 0.26)
		8:
			GameRegistry.revive_and_restore_party()
			await _push_battle_log("Used %s! Party revived!" % String(it["name"]), log_lines, 0.26)
		_:
			GameRegistry.change_party_hp(pwr)
			await _push_battle_log("Used %s! +%d HP!" % [String(it["name"]), pwr], log_lines, 0.26)


func _resolve_enemy_targets(pref_idx: int, rng: int) -> Array[int]:
	var enemies: Array = _battle_state.get("enemies", [])
	var res: Array[int] = []
	if rng >= 1:
		for i in range(enemies.size()):
			if _is_enemy_alive(enemies[i]):
				res.append(i)
	elif pref_idx >= 0 and pref_idx < enemies.size() and _is_enemy_alive(enemies[pref_idx]):
		res.append(pref_idx)
	else:
		for i in range(enemies.size()):
			if _is_enemy_alive(enemies[i]):
				res.append(i)
				break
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
	var c := 0
	for en in _battle_state.get("enemies", []):
		if _is_enemy_alive(en):
			c += 1
	return c


func _count_alive_heroes() -> int:
	return _get_alive_hero_indices().size()


func _handle_victory(log_lines: Array[String]) -> void:
	_battle_state["victory"] = true
	_battle_state["phase"] = "victory"
	var tot_exp := 0
	var tot_gold := 0
	var drops := PackedStringArray()
	var find_bonus := 0
	for h in GameRegistry.party:
		if _is_hero_alive(h) and GameRegistry.hero_has_ability(h, 10):
			find_bonus += 20
	for en in _battle_state.get("enemies", []):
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
		if _is_hero_alive(h) and GameRegistry.hero_has_ability(h, 11):
			has_exp_up = true
			break
	if has_exp_up:
		tot_exp = int(tot_exp * 3 / 2)
	GameRegistry.change_currency(tot_gold)
	GameRegistry.give_party_exp(tot_exp)
	log_lines.append("Victory! +%d %s, +%d %s!" % [
		tot_exp, GameRegistry.get_term("exp", "EXP"),
		tot_gold, GameRegistry.get_term("currency", "Gold"),
	])
	if not drops.is_empty():
		log_lines.append("Obtained: %s!" % ", ".join(drops))
	_battle_state["log"] = "\n".join(log_lines)
	AudioDirector.play_sfx(battle_victory_sfx, 10)
	_render_battle()


func _load_tex(res_path: String) -> Texture2D:
	return GameRegistry.load_texture(res_path)
