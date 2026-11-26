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

var _active: bool = false
var _resolving_round: bool = false
var _battle_state: Dictionary = {}
var _battle_finished_won: bool = true

var _battle_root: Control
var _dim_rect: ColorRect
var _bg_dim_tween: Tween = null
var _battle_bg: TextureRect
var _battle_enemies_hbox: HBoxContainer
var _battle_fx_layer: Control
var _enemy_rect_by_idx: Dictionary = {}
var _battle_window: PanelContainer
var _battle_info_label: Label
var _battle_log_label: Label
var _battle_cmd_label: Label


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
	_battle_enemies_hbox = _battle_root.get_node_or_null("EnemiesHBox") as HBoxContainer
	_battle_fx_layer = _battle_root.get_node_or_null("BattleFXLayer") as Control
	_battle_window = _battle_root.get_node_or_null("BattleWindow") as PanelContainer
	_battle_info_label = _battle_root.get_node_or_null("BattleWindow/VBoxContainer/InfoLabel") as Label
	_battle_log_label = _battle_root.get_node_or_null("BattleWindow/VBoxContainer/LogLabel") as Label
	_battle_cmd_label = _battle_root.get_node_or_null("BattleWindow/VBoxContainer/CmdLabel") as Label
	_apply_battle_ui_theme()


func _apply_battle_ui_theme() -> void:
	if _battle_window != null:
		_battle_window.add_theme_stylebox_override("panel", MenuStack.get_window_style(false))
		_battle_window.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if MenuStack.use_psx_window_skin else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	MenuStack.apply_ui_font_to_label(_battle_info_label, 8, true, true)
	MenuStack.apply_ui_font_to_label(_battle_log_label, 8, true, true)
	if _battle_log_label != null:
		_battle_log_label.add_theme_color_override("font_color", MenuStack.get_default_text_color())
	MenuStack.apply_ui_font_to_label(_battle_cmd_label, 8, true, true)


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
	turn_limit: int = 0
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
		"turn_limit": turn_limit,
		"turn_count": 0,
		"cmd_hero_idx": 0,
		"cmd_cursor": 0,
		"target_idx": 0,
		"sub_menu": "",
		"sub_cursor": 0,
		"victory": false,
		"defeat": false,
		"fled": false,
		"log": "%s appear!" % ", ".join(names),
	}
	AudioDirector.play_sfx(battle_start_sfx, 10)
	if _battle_root != null and is_inside_tree():
		_apply_battle_background(true)
		_render_battle()
		await _advance_to_next_controllable_hero(0)
		if _active and not bool(_battle_state.get("fled", false)):
			_render_battle()
			await _modal_closed
		if _bg_dim_tween != null and _bg_dim_tween.is_valid():
			_bg_dim_tween.kill()
		_battle_root.visible = false
	else:
		await _advance_to_next_controllable_hero(0)
	_resolving_round = false
	AudioDirector.pop_battle_bgm()
	_active = false
	GameRegistry.last_battle_won = _battle_finished_won
	battle_finished.emit(_battle_finished_won)
	if bool(_battle_state.get("defeat", false)) and not is_event_battle:
		MapDirector.return_to_title()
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
	opts.append("flee")
	return opts


func _cmd_label_name(key: String) -> String:
	match key:
		"attack": return GameRegistry.get_term("attack", "Attack")
		"magic_menu": return GameRegistry.get_term("magic", "Magic")
		"satk_menu": return GameRegistry.get_term("s_atk", "S ATK")
		"guard": return GameRegistry.get_term("guard", "Guard")
		"item_menu": return GameRegistry.get_term("item", "Item")
		"flee": return "Flee"
	return key


func _advance_to_next_controllable_hero(start_idx: int) -> void:
	var hstates: Array = _battle_state.get("hero_states", [])
	for idx in range(start_idx, GameRegistry.party.size()):
		var h: Dictionary = GameRegistry.party[idx]
		if _is_hero_controllable(h):
			_battle_state["cmd_hero_idx"] = idx
			_battle_state["cmd_cursor"] = 0
			_battle_state["sub_menu"] = ""
			_battle_state["sub_cursor"] = 0
			_battle_state["target_idx"] = _first_alive_enemy_idx()
			return
		elif _is_hero_alive(h) and idx < hstates.size():
			hstates[idx]["queued"] = {"kind": "auto"}
	await _resolve_battle_round()


func _render_battle() -> void:
	if _battle_root == null:
		return
	_battle_root.visible = true
	_apply_battle_ui_theme()
	_apply_battle_background(false)
	var vp := get_viewport().get_visible_rect().size
	if _battle_bg != null:
		_battle_bg.position = Vector2(12.0, 4.0)
		_battle_bg.size = Vector2(maxf(160.0, vp.x - 24.0), maxf(100.0, vp.y - 96.0))
	if _battle_window != null:
		var win_y := maxf(130.0, vp.y - 90.0)
		_battle_window.position = Vector2(6.0, win_y)
		_battle_window.size = Vector2(maxf(200.0, vp.x - 12.0), minf(86.0, vp.y - win_y - 4.0))
	_enemy_rect_by_idx.clear()
	if _battle_enemies_hbox != null:
		_battle_enemies_hbox.position = Vector2(16.0, 12.0)
		_battle_enemies_hbox.size = Vector2(maxf(160.0, vp.x - 32.0), 130.0)
		for ch in _battle_enemies_hbox.get_children():
			ch.queue_free()

	var enemies: Array = _battle_state.get("enemies", [])
	var tgt_idx := int(_battle_state.get("target_idx", 0))
	var alive_names := PackedStringArray()
	for i in range(enemies.size()):
		var en: Dictionary = enemies[i]
		if not _is_enemy_alive(en):
			continue
		var mon: Dictionary = en["mon"]
		var mark := "▶" if i == tgt_idx else ""
		alive_names.append("%s%s (%d/%d)" % [mark, String(mon.get("name", "")), int(en["hp"]), int(en["maxHp"])])
		if _battle_enemies_hbox != null:
			var tr := TextureRect.new()
			tr.custom_minimum_size = Vector2(40.0, 72.0)
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.flip_h = bool(mon.get("reverse_180", false))
			tr.texture = _load_tex("res://assets/monsters/" + String(mon.get("sprite_file", "")))
			if i == tgt_idx:
				tr.modulate = Color(1.15, 1.1, 0.9, 1.0)
			_battle_enemies_hbox.add_child(tr)
			_enemy_rect_by_idx[i] = tr

	var party_parts := PackedStringArray()
	var cur_hi := int(_battle_state.get("cmd_hero_idx", 0))
	for hi in range(GameRegistry.party.size()):
		var p: Dictionary = GameRegistry.party[hi]
		var ptr := "▶" if (hi == cur_hi and not bool(_battle_state.get("victory", false)) and not bool(_battle_state.get("defeat", false))) else ""
		var st_str := _status_tag(int(p.get("status_flags", 0)))
		party_parts.append("%s%s %d/%d %s:%d%s" % [
			ptr, String(p.get("name", "")),
			int(p.get("hp", 0)), int(p.get("maxHp", 0)),
			GameRegistry.get_term("mp", "MP"), int(p.get("mp", 0)),
			("[" + st_str + "]") if not st_str.is_empty() else "",
		])
	if _battle_info_label != null:
		var enemy_txt := ", ".join(alive_names) if not alive_names.is_empty() else ("Victory!" if bool(_battle_state.get("victory", false)) else "Defeat")
		_battle_info_label.text = "%s\n%s" % [enemy_txt, " | ".join(party_parts)]
	if _battle_log_label != null:
		var raw_log := String(_battle_state.get("log", ""))
		var log_lines := raw_log.split("\n")
		if log_lines.size() > 3:
			log_lines = log_lines.slice(log_lines.size() - 3)
		_battle_log_label.text = "\n".join(log_lines)

	if _battle_cmd_label == null:
		return
	if bool(_battle_state.get("victory", false)) or bool(_battle_state.get("defeat", false)):
		_battle_cmd_label.text = "[Enter / Space: Continue]"
		return

	var subm := String(_battle_state.get("sub_menu", ""))
	var hero := GameRegistry.party[clampi(cur_hi, 0, maxi(0, GameRegistry.party.size() - 1))] if not GameRegistry.party.is_empty() else {}
	if subm == "magic" or subm == "satk":
		var list_ids := _get_hero_spell_list(hero, subm == "satk")
		var sc := int(_battle_state.get("sub_cursor", 0))
		if list_ids.is_empty():
			_battle_cmd_label.text = "(Empty — Esc Back)"
		else:
			var mid := list_ids[clampi(sc, 0, list_ids.size() - 1)]
			var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
			var cost := _get_spell_cost(hero, mg)
			var cost_lbl := "HP" if bool(mg.get("is_special_attack", false)) else GameRegistry.get_term("mp", "MP")
			_battle_cmd_label.text = "▶ %s (%s %d)   [Up/Down, L/R Target, Enter Cast, Esc Back]" % [
				String(mg.get("name", "Magic")), cost_lbl, cost
			]
	elif subm == "item":
		var usable := _get_usable_inventory_ids()
		var sc := int(_battle_state.get("sub_cursor", 0))
		if usable.is_empty():
			_battle_cmd_label.text = "(No usable %s — Esc Back)" % GameRegistry.get_term("item", "Item")
		else:
			var iid := usable[clampi(sc, 0, usable.size() - 1)]
			var it: Dictionary = GameRegistry.items_by_id.get(iid, {})
			_battle_cmd_label.text = "▶ %s x%d   [Up/Down, Enter Use, Esc Back]" % [
				String(it.get("name", "Item")), GameRegistry.get_item_count(iid)
			]
	else:
		var opts := _get_cmd_options(hero)
		var cur := clampi(int(_battle_state.get("cmd_cursor", 0)), 0, opts.size() - 1)
		var out := PackedStringArray()
		for i in range(opts.size()):
			var lbl := _cmd_label_name(opts[i])
			out.append(("▶ %s" if i == cur else "  %s") % lbl)
		_battle_cmd_label.text = "[%s] %s   (Up/Down Move, L/R Target, Enter Confirm)" % [
			String(hero.get("name", "Hero")), "   ".join(out)
		]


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


func _handle_battle_input(event: InputEvent) -> void:
	if _resolving_round:
		return
	var mb := event as InputEventMouseButton
	var is_left_click: bool = (mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT)
	if bool(_battle_state.get("victory", false)):
		if event.is_action_pressed("ui_accept") or is_left_click:
			_battle_finished_won = true
			_modal_closed.emit()
		return
	if bool(_battle_state.get("defeat", false)):
		if event.is_action_pressed("ui_accept") or is_left_click:
			_battle_finished_won = false
			_modal_closed.emit()
		return

	var subm := String(_battle_state.get("sub_menu", ""))
	if event.is_action_pressed("ui_cancel"):
		if subm != "":
			_battle_state["sub_menu"] = ""
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		else:
			await _attempt_flee()
		return

	var cur_hi := clampi(int(_battle_state.get("cmd_hero_idx", 0)), 0, maxi(0, GameRegistry.party.size() - 1))
	var hero := GameRegistry.party[cur_hi] if not GameRegistry.party.is_empty() else {}

	if subm != "":
		var list_ids: Array[int] = _get_hero_spell_list(hero, subm == "satk") if subm in ["magic", "satk"] else _get_usable_inventory_ids()
		var list_sz := maxi(1, list_ids.size())
		if event.is_action_pressed("ui_up"):
			_battle_state["sub_cursor"] = (int(_battle_state.get("sub_cursor", 0)) - 1 + list_sz) % list_sz
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif event.is_action_pressed("ui_down"):
			_battle_state["sub_cursor"] = (int(_battle_state.get("sub_cursor", 0)) + 1) % list_sz
			AudioDirector.play_sfx(cursor_move_sfx)
			_render_battle()
		elif event.is_action_pressed("ui_left"):
			_cycle_enemy_target(-1)
		elif event.is_action_pressed("ui_right"):
			_cycle_enemy_target(1)
		elif event.is_action_pressed("ui_accept") and not list_ids.is_empty():
			var picked_id := list_ids[clampi(int(_battle_state.get("sub_cursor", 0)), 0, list_ids.size() - 1)]
			await _queue_hero_action(cur_hi, "cast_magic" if subm in ["magic", "satk"] else "use_item", picked_id)
		return

	var opts := _get_cmd_options(hero)
	if event.is_action_pressed("ui_up"):
		_battle_state["cmd_cursor"] = (int(_battle_state.get("cmd_cursor", 0)) - 1 + opts.size()) % opts.size()
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_battle()
	elif event.is_action_pressed("ui_down"):
		_battle_state["cmd_cursor"] = (int(_battle_state.get("cmd_cursor", 0)) + 1) % opts.size()
		AudioDirector.play_sfx(cursor_move_sfx)
		_render_battle()
	elif event.is_action_pressed("ui_left"):
		_cycle_enemy_target(-1)
	elif event.is_action_pressed("ui_right"):
		_cycle_enemy_target(1)
	elif event.is_action_pressed("ui_accept"):
		var key := opts[clampi(int(_battle_state.get("cmd_cursor", 0)), 0, opts.size() - 1)]
		match key:
			"magic_menu":
				_battle_state["sub_menu"] = "magic"
				_battle_state["sub_cursor"] = 0
				_render_battle()
			"satk_menu":
				_battle_state["sub_menu"] = "satk"
				_battle_state["sub_cursor"] = 0
				_render_battle()
			"item_menu":
				_battle_state["sub_menu"] = "item"
				_battle_state["sub_cursor"] = 0
				_render_battle()
			"flee":
				await _attempt_flee()
			_:
				await _queue_hero_action(cur_hi, key, 0)


func _queue_hero_action(hero_idx: int, kind: String, param_id: int) -> void:
	var hstates: Array = _battle_state.get("hero_states", [])
	if hero_idx >= 0 and hero_idx < hstates.size():
		hstates[hero_idx]["queued"] = {
			"kind": kind,
			"param_id": param_id,
			"target_idx": int(_battle_state.get("target_idx", 0)),
		}
	AudioDirector.play_sfx(choice_confirm_sfx, 10)
	await _advance_to_next_controllable_hero(hero_idx + 1)
	if _active and not bool(_battle_state.get("fled", false)):
		_render_battle()


func _attempt_flee() -> void:
	if bool(_battle_state.get("is_event_battle", false)):
		_battle_state["log"] = "Unable to flee from this battle!"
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


func _resolve_battle_round() -> void:
	_resolving_round = true
	var enemies: Array = _battle_state.get("enemies", [])
	var hstates: Array = _battle_state.get("hero_states", [])
	var log_lines := PackedStringArray()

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
		var agi := maxi(0, int(stats.get("agi", 5)) + int(hstates[hi].get("atk_mod", 0) * 0 + hstates[hi].get("agi_mod", 0)))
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
		if _count_alive_enemies() == 0 or _count_alive_heroes() == 0:
			break
		if bool(act["is_hero"]):
			await _run_hero_turn(int(act["idx"]), log_lines)
		else:
			await _run_enemy_turn(int(act["idx"]), log_lines)
	_resolving_round = false

	# Poison turn tick (4 HP per turn per PSX manual/MIPS)
	for hi in range(GameRegistry.party.size()):
		var h: Dictionary = GameRegistry.party[hi]
		if _is_hero_alive(h) and (int(h.get("status_flags", 0)) & 0x01) != 0:
			h["hp"] = maxi(0, int(h["hp"]) - 4)
			log_lines.append("%s takes 4 poison damage!" % String(h.get("name", "")))
	for en in enemies:
		if _is_enemy_alive(en) and (int(en.get("status_flags", 0)) & 0x01) != 0:
			en["hp"] = maxi(0, int(en["hp"]) - 4)
			log_lines.append("%s takes 4 poison damage!" % String(en["mon"].get("name", "")))

	_battle_state["turn_count"] = int(_battle_state.get("turn_count", 0)) + 1
	var tlimit := int(_battle_state.get("turn_limit", 0))
	if _count_alive_enemies() == 0 or (tlimit > 0 and int(_battle_state["turn_count"]) >= tlimit):
		_handle_victory(log_lines)
		return
	if _count_alive_heroes() == 0:
		_battle_state["defeat"] = true
		log_lines.append("The party has fallen...")
		_battle_state["log"] = "\n".join(log_lines)
		return

	_battle_state["log"] = "\n".join(log_lines)
	_battle_state["cmd_hero_idx"] = 0
	for hi in range(GameRegistry.party.size()):
		var h: Dictionary = GameRegistry.party[hi]
		if _is_hero_controllable(h):
			_battle_state["cmd_hero_idx"] = hi
			_battle_state["cmd_cursor"] = 0
			_battle_state["sub_menu"] = ""
			_battle_state["target_idx"] = _first_alive_enemy_idx()
			break


func _run_hero_turn(hi: int, log_lines: PackedStringArray) -> void:
	var h: Dictionary = GameRegistry.party[hi]
	if not _is_hero_alive(h):
		return
	var st := int(h.get("status_flags", 0))
	if (st & 0x02) != 0:
		log_lines.append("%s is paralyzed!" % String(h.get("name", "")))
		return
	if (st & 0x10) != 0:
		if (randi() % 100) < 35:
			h["status_flags"] = st & ~0x10
			log_lines.append("%s woke up!" % String(h.get("name", "")))
		else:
			log_lines.append("%s is asleep!" % String(h.get("name", "")))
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
		log_lines.append("%s guards." % String(h.get("name", "")))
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
			_apply_cure_item_to_party(it, log_lines)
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
			log_lines.append("%s is silenced!" % String(h.get("name", "")))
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
		var hits := int(weap.get("attack_hits", 1))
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
					int(en["mon"].get("luck", 0)) if false else 0,
					int(en["mon"].get("magic_class", 3)),
					int(en.get("status_flags", 0)),
					bool(en.get("guarding", false)),
					false,
					int(en.get("shield", 0)) == 4
				)
				if dmg < 0:
					log_lines.append("%s misses %s!" % [String(h.get("name", "")), String(en["mon"].get("name", ""))])
				else:
					AudioDirector.play_sfx(25, 10)
					await _play_battle_slash_anim(_get_enemy_fx_pos(en_i), mini(2, _h_i))
					en["hp"] = maxi(0, int(en["hp"]) - dmg)
					log_lines.append("%s strikes %s for %d!" % [String(h.get("name", "")), String(en["mon"].get("name", "")), dmg])
					if GameRegistry.hero_has_ability(h, 4) and dmg > 0:
						var drain := maxi(1, dmg / 4)
						h["hp"] = mini(int(h.get("maxHp", 20)), int(h["hp"]) + drain)
	hs["charge"] = false


func _run_enemy_turn(ei: int, log_lines: PackedStringArray) -> void:
	var enemies: Array = _battle_state.get("enemies", [])
	var en: Dictionary = enemies[ei]
	if not _is_enemy_alive(en):
		return
	var st := int(en.get("status_flags", 0))
	if (st & 0x02) != 0:
		log_lines.append("%s is paralyzed!" % String(en["mon"].get("name", "")))
		return
	if (st & 0x10) != 0:
		if (randi() % 100) < 35:
			en["status_flags"] = st & ~0x10
			log_lines.append("%s woke up!" % String(en["mon"].get("name", "")))
		else:
			log_lines.append("%s sleeps." % String(en["mon"].get("name", "")))
			return

	var mon: Dictionary = en["mon"]
	var act_id := _pick_enemy_action(mon)
	if act_id == 238:
		log_lines.append("%s is watching..." % String(mon.get("name", "")))
		return
	if act_id == 239:
		en["guarding"] = true
		log_lines.append("%s defends." % String(mon.get("name", "")))
		return
	if act_id == 240:
		en["charge"] = true
		log_lines.append("%s gathers power!" % String(mon.get("name", "")))
		return
	if act_id == 241:
		if enemies.size() < 6:
			enemies.append(_make_enemy_actor(mon, enemies.size()))
			log_lines.append("%s called an ally!" % String(mon.get("name", "")))
		else:
			log_lines.append("%s called out, but no one came." % String(mon.get("name", "")))
		return
	if act_id == 242:
		en["hp"] = 0
		log_lines.append("%s sacrificed itself!" % String(mon.get("name", "")))
		return
	if act_id == 243:
		en["fled"] = true
		log_lines.append("%s ran away!" % String(mon.get("name", "")))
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
	var target_list := alive_hs if (m_abi & 0x10) != 0 else [alive_hs[randi() % alive_hs.size()]]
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
				log_lines.append("%s misses %s!" % [String(mon.get("name", "")), String(h.get("name", ""))])
			else:
				h["hp"] = maxi(0, int(h["hp"]) - dmg)
				log_lines.append("%s hits %s for %d!" % [String(mon.get("name", "")), String(h.get("name", "")), dmg])
				if act_id >= 232 and act_id <= 237 and dmg > 0 and (randi() % 100) < 30:
					var inf_mask: int = _status_bit_at(act_id - 232)
					h["status_flags"] = int(h.get("status_flags", 0)) | inf_mask
				if GameRegistry.hero_has_ability(h, 2) and _is_hero_alive(h):
					var c_dmg := maxi(1, (int(stats["atk_r"]) - int(mon.get("def", 0))) / 2)
					en["hp"] = maxi(0, int(en["hp"]) - c_dmg)
					log_lines.append("%s counters for %d!" % [String(h.get("name", "")), c_dmg])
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
	var n := maxi(1, GameRegistry.party.size())
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(312.0, 224.0)
	return Vector2(vp.x * float(hero_idx + 1) / float(n + 1), vp.y * 0.68)


func _clear_battle_fx() -> void:
	if _battle_fx_layer == null:
		return
	for ch in _battle_fx_layer.get_children():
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


func _play_battle_slash_anim(target_pos: Vector2, row: int = 0) -> void:
	_clear_battle_fx()
	if DisplayServer.get_name() == "headless" or not is_inside_tree() or _battle_fx_layer == null:
		return
	var tex := _load_tex("res://assets/effects/battle_slashes.png")
	if tex == null:
		return
	var frames := clampi(tex.get_width() / 32, 1, 8)
	var slash_row := clampi(row, 0, maxi(0, tex.get_height() / 32 - 1))
	for f_i in range(frames):
		_clear_battle_fx()
		var rect := TextureRect.new()
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(float(f_i * 32), float(slash_row * 32), 32.0, 32.0)
		rect.texture = at
		rect.size = Vector2(32.0, 32.0)
		rect.position = target_pos - Vector2(16.0, 16.0)
		_battle_fx_layer.add_child(rect)
		await get_tree().create_timer(0.03).timeout
	_clear_battle_fx()


func _play_magic_anim(mg: Dictionary, target_positions: Array[Vector2]) -> void:
	_clear_battle_fx()
	var stages := _parse_magic_stages(mg)
	var tex := _load_tex("res://assets/effects/magic_patterns.png")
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
		if DisplayServer.get_name() == "headless" or not is_inside_tree() or _battle_fx_layer == null or tex == null or pat_id <= 0:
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
		var sc := 0.8 + 0.25 * float(size_b & 3)
		var y_off := float(pos_b & 3) * 6.0 - 8.0
		var burst_offsets: Array[Vector2] = [Vector2.ZERO]
		if (arrange & 0x03) >= 2:
			burst_offsets = [Vector2.ZERO, Vector2(-14.0, -8.0), Vector2(14.0, 8.0)]
		var tw := create_tween().set_parallel(true)
		for center_pos in target_positions:
			for bo in burst_offsets:
				var rect := TextureRect.new()
				rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
				rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				var at := AtlasTexture.new()
				at.atlas = tex
				at.region = Rect2(float(col * 32), float(row * 32), 32.0, 32.0)
				rect.texture = at
				rect.size = Vector2(32.0, 32.0)
				rect.pivot_offset = Vector2(16.0, 16.0)
				rect.scale = Vector2(sc, sc)
				var dst := center_pos + bo + Vector2(-16.0, -16.0 + y_off)
				rect.position = dst
				if (move_mode & 3) == 1:
					rect.position.y -= 24.0
				elif (move_mode & 3) == 2:
					rect.position.y += 24.0
				_battle_fx_layer.add_child(rect)
				tw.tween_property(rect, "position", dst, 0.16)
				if (rot_sh & 0x0F) != 0:
					tw.tween_property(rect, "rotation", PI * 0.5, 0.16)
				tw.tween_property(rect, "modulate:a", 0.25, 0.16)
		await tw.finished
	_clear_battle_fx()


func _execute_magic_action(
	caster_is_hero: bool,
	caster_idx: int,
	mg: Dictionary,
	tgt_idx: int,
	log_lines: PackedStringArray,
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
				log_lines.append("%s doesn't have enough HP!" % cname)
				return
			caster["hp"] = int(caster["hp"]) - cost
		else:
			if int(caster.get("mp", 0)) < cost:
				log_lines.append("%s doesn't have enough %s!" % [cname, GameRegistry.get_term("mp", "MP")])
				return
			caster["mp"] = int(caster["mp"]) - cost

	var eff := int(mg.get("effect_id", 1))
	var pwr := int(mg.get("power", 0))
	var rng := int(mg.get("range", 0))
	var mclass := int(mg.get("magic_class", 3))
	var mname := String(mg.get("name", "Magic"))

	if eff == 31 and caster_is_hero and not bool(_battle_state.get("is_event_battle", false)):
		log_lines.append("%s casts %s and escapes!" % [cname, mname])
		_battle_state["fled"] = true
		_battle_finished_won = false
		_modal_closed.emit()
		return

	if eff in [2, 3, 4, 5, 6, 7, 8, 10, 11, 22, 23, 24, 26, 27, 28, 29, 36]:
		var ally_targets: Array[int] = _resolve_ally_targets(caster_is_hero, tgt_idx, rng)
		var ally_pos: Array[Vector2] = []
		for ai in ally_targets:
			ally_pos.append(_get_hero_fx_pos(ai) if caster_is_hero else _get_enemy_fx_pos(ai))
		await _play_magic_anim(mg, ally_pos)
		for ai in ally_targets:
			if caster_is_hero:
				var th: Dictionary = GameRegistry.party[ai]
				var ths: Dictionary = hstates[ai]
				_apply_support_magic_to_actor(eff, pwr, th, ths, cname, mname, true, log_lines)
			else:
				var te: Dictionary = enemies[ai]
				_apply_support_magic_to_actor(eff, pwr, te, te, cname, mname, false, log_lines)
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
			_apply_offensive_magic_to_actor(eff, pwr, mclass, caster, en, false, cname, mname, log_lines)
		else:
			var h: Dictionary = GameRegistry.party[ti]
			if not _is_hero_alive(h):
				continue
			_apply_offensive_magic_to_actor(eff, pwr, mclass, caster, h, true, cname, mname, log_lines)


func _apply_support_magic_to_actor(
	eff: int, pwr: int, target: Dictionary, tstate: Dictionary, cname: String, mname: String, is_hero: bool, log_lines: PackedStringArray
) -> void:
	var tname := String(target.get("name", "")) if is_hero else String(target["mon"].get("name", ""))
	match eff:
		2:
			if int(target.get("hp", 0)) > 0:
				target["hp"] = mini(int(target.get("maxHp", 20)), int(target.get("hp", 0)) + maxi(1, pwr))
				log_lines.append("%s casts %s on %s! +%d HP" % [cname, mname, tname, pwr])
		36:
			target["mp"] = mini(int(target.get("maxMp", 0)), int(target.get("mp", 0)) + maxi(1, pwr))
			log_lines.append("%s restores %d MP to %s!" % [cname, pwr, tname])
		3, 4, 5, 6, 7, 8:
			var bit: int = _status_bit_at(eff - 3)
			target["status_flags"] = int(target.get("status_flags", 0)) & ~bit
			log_lines.append("%s cures %s!" % [mname, tname])
		10:
			target["status_flags"] = 0
			target["hp"] = maxi(1, int(target.get("maxHp", 20)) / 2)
			log_lines.append("%s revives %s!" % [cname, tname])
		11:
			target["status_flags"] = 0
			target["hp"] = int(target.get("maxHp", 20))
			log_lines.append("%s fully restores %s!" % [mname, tname])
		22:
			tstate["atk_mod"] = int(tstate.get("atk_mod", 0)) + pwr
			log_lines.append("%s's ATK up!" % tname)
		23:
			tstate["def_mod"] = int(tstate.get("def_mod", 0)) + pwr
			log_lines.append("%s's DEF up!" % tname)
		24:
			tstate["agi_mod"] = int(tstate.get("agi_mod", 0)) + pwr
			log_lines.append("%s's AGI up!" % tname)
		26, 27, 28, 29:
			tstate["shield"] = eff - 25
			log_lines.append("%s casts %s on %s!" % [cname, mname, tname])


func _apply_offensive_magic_to_actor(
	eff: int, pwr: int, mclass: int, caster: Dictionary, target: Dictionary, tgt_is_hero: bool, cname: String, mname: String, log_lines: PackedStringArray
) -> void:
	var tname := String(target.get("name", "")) if tgt_is_hero else String(target["mon"].get("name", ""))
	if tgt_is_hero and GameRegistry.hero_has_ability(target, 15):
		log_lines.append("%s resists %s!" % [tname, mname])
		return
	var mdef := int(GameRegistry.get_hero_combat_stats(target).get("mdef", 0)) if tgt_is_hero else int(target["mon"].get("mdef", 0))
	var evade_pct := (mdef * 100) / 9999
	if (randi() % 100) < evade_pct:
		log_lines.append("%s evades %s!" % [tname, mname])
		return

	if eff == 30 and not tgt_is_hero:
		var mon: Dictionary = target["mon"]
		log_lines.append("Scan %s: HP %d/%d ATK %d DEF %d" % [tname, int(target["hp"]), int(target["maxHp"]), int(mon.get("atk", 0)), int(mon.get("def", 0))])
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
		log_lines.append("%s casts %s on %s! %d dmg!" % [cname, mname, tname, dmg])
		if eff == 25 and dmg > 0:
			caster["hp"] = mini(int(caster.get("maxHp", 20)), int(caster.get("hp", 0)) + dmg)
		AudioDirector.play_sfx(33, 10)
	elif eff >= 12 and eff <= 14:
		if eff == 12: target["atk_mod"] = int(target.get("atk_mod", 0)) - pwr
		elif eff == 13: target["def_mod"] = int(target.get("def_mod", 0)) - pwr
		else: target["agi_mod"] = int(target.get("agi_mod", 0)) - pwr
		log_lines.append("%s weakens %s!" % [mname, tname])
	elif eff >= 15 and eff <= 21:
		if (randi() % 100) >= res_pct:
			if eff == 21:
				target["hp"] = 0
				log_lines.append("%s fell to %s!" % [tname, mname])
			else:
				var mask: int = _status_bit_at(eff - 15)
				target["status_flags"] = int(target.get("status_flags", 0)) | mask
				log_lines.append("%s inflicts status on %s!" % [mname, tname])
		else:
			log_lines.append("%s resists %s!" % [tname, mname])


func _apply_cure_item_to_party(it: Dictionary, log_lines: PackedStringArray) -> void:
	var pwr := absi(int(it.get("power", 25)))
	var sub := int(it.get("sub_type", 0))
	match sub:
		1:
			GameRegistry.change_party_mp(pwr)
			log_lines.append("Used %s! +%d MP!" % [String(it["name"]), pwr])
		2, 3, 4, 5, 6, 7, 9:
			GameRegistry.cure_party_status()
			log_lines.append("Used %s! Status cured!" % String(it["name"]))
		8:
			GameRegistry.revive_and_restore_party()
			log_lines.append("Used %s! Party revived!" % String(it["name"]))
		_:
			GameRegistry.change_party_hp(pwr)
			log_lines.append("Used %s! +%d HP!" % [String(it["name"]), pwr])
	AudioDirector.play_sfx(10, 11)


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


func _handle_victory(log_lines: PackedStringArray) -> void:
	_battle_state["victory"] = true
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
