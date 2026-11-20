extends CanvasLayer
## PS1 RPG Maker BattleSystem autoload.
## Manages front-view turn-based encounters using BattleScene.tscn.
## NOTE: Combat turn order and damage formulas are marked APPROXIMATION pending
## MIPS disassembly of BTL.EXE.

signal battle_started(monster_ids: Array)
signal battle_finished(won: bool)
signal _modal_closed()

@export_group("Battle Audio & Styling")
@export var battle_scene_path: String = "res://addons/shinbun_runtime/scenes/BattleScene.tscn"
@export var battle_start_sfx: int = 21
@export var battle_victory_sfx: int = 66
@export var battle_flee_sfx: int = 18
@export var choice_confirm_sfx: int = 1
@export var cursor_move_sfx: int = 2

var _active: bool = false
var _battle_state: Dictionary = {}
var _battle_finished_won: bool = true

var _battle_root: Control
var _battle_bg: TextureRect
var _battle_enemies_hbox: HBoxContainer
var _battle_window: PanelContainer
var _battle_info_label: Label
var _battle_log_label: Label
var _battle_cmd_label: Label


func _ready() -> void:
	layer = 42
	_build_battle_ui()


func _build_battle_ui() -> void:
	var packed := ResourceLoader.load(battle_scene_path)
	if packed is PackedScene:
		_battle_root = (packed as PackedScene).instantiate() as Control
	if _battle_root == null:
		_battle_root = Control.new()
		_battle_root.name = "BattleUI"
		_battle_root.visible = false
	add_child(_battle_root)
	_battle_bg = _battle_root.get_node_or_null("BattleBG") as TextureRect
	_battle_enemies_hbox = _battle_root.get_node_or_null("EnemiesHBox") as HBoxContainer
	_battle_window = _battle_root.get_node_or_null("BattleWindow") as PanelContainer
	_battle_info_label = _battle_root.get_node_or_null("BattleWindow/VBoxContainer/InfoLabel") as Label
	_battle_log_label = _battle_root.get_node_or_null("BattleWindow/VBoxContainer/LogLabel") as Label
	_battle_cmd_label = _battle_root.get_node_or_null("BattleWindow/VBoxContainer/CmdLabel") as Label


func is_in_battle() -> bool:
	return _active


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

	_active = true
	_battle_finished_won = false
	battle_started.emit(monster_ids)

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
	AudioDirector.play_sfx(battle_start_sfx, 10)
	_render_battle()
	await _modal_closed
	if _battle_root != null:
		_battle_root.visible = false
	_active = false
	GameRegistry.last_battle_won = _battle_finished_won
	battle_finished.emit(_battle_finished_won)
	return _battle_finished_won


func _render_battle() -> void:
	if _battle_root == null:
		return
	_battle_root.visible = true
	var vp := get_viewport().get_visible_rect().size
	if _battle_bg != null:
		_battle_bg.position = Vector2((vp.x - 576.0) * 0.5, 24.0)
		_battle_bg.size = Vector2(576.0, 416.0)
		var bg_file := "res://assets/backgrounds/background_%02d.png" % clampi(int(_battle_state.get("bg_id", 1)), 1, 10)
		_battle_bg.texture = _load_tex(bg_file)
	if _battle_window != null:
		_battle_window.position = Vector2(80.0, maxf(300.0, vp.y - 320.0))
		_battle_window.size = Vector2(maxf(320.0, vp.x - 160.0), 280.0)
	if _battle_enemies_hbox != null:
		_battle_enemies_hbox.position = Vector2(120.0, 80.0)
		_battle_enemies_hbox.size = Vector2(maxf(200.0, vp.x - 240.0), 320.0)
		for ch in _battle_enemies_hbox.get_children():
			ch.queue_free()

	var enemies: Array = _battle_state.get("enemies", [])
	var alive_names := PackedStringArray()
	for en in enemies:
		if int(en["hp"]) <= 0:
			continue
		var mon: Dictionary = en["mon"]
		alive_names.append("%s (%d/%d)" % [String(mon.get("name", "")), int(en["hp"]), int(en["maxHp"])])
		if _battle_enemies_hbox != null:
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
	if _battle_info_label != null:
		_battle_info_label.text = (", ".join(alive_names) if not alive_names.is_empty() else "Victory!") + lead_txt
	if _battle_log_label != null:
		_battle_log_label.text = String(_battle_state.get("log", ""))

	if _battle_cmd_label == null:
		return
	var subm := String(_battle_state.get("sub_menu", ""))
	if bool(_battle_state.get("victory", false)):
		_battle_cmd_label.text = "[Enter / Space: Continue]"
	elif subm == "magic":
		var mgs: Array = GameRegistry.party[0].get("magics", []) if not GameRegistry.party.is_empty() else []
		var sc := int(_battle_state.get("sub_cursor", 0))
		if mgs.is_empty():
			_battle_cmd_label.text = "(No %s — Esc Back)" % GameRegistry.get_term("magic", "Magic")
		else:
			var mid := int(mgs[clampi(sc, 0, mgs.size() - 1)])
			var mg: Dictionary = GameRegistry.magics_by_id.get(mid, {})
			_battle_cmd_label.text = "▶ %s (MP %d)   [Up/Down, Enter Cast, Esc Back]" % [
				String(mg.get("name", "Magic")), int(mg.get("mp_cost", 0))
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
		var cmds := [
			GameRegistry.get_term("attack", "Attack"),
			GameRegistry.get_term("magic", "Magic"),
			GameRegistry.get_term("guard", "Guard"),
			GameRegistry.get_term("item", "Item"),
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


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	_handle_battle_input(event)
	get_viewport().set_input_as_handled()


func _handle_battle_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	var is_left_click: bool = (mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT)
	if bool(_battle_state.get("victory", false)):
		if event.is_action_pressed("ui_accept") or is_left_click:
			_battle_finished_won = true
			_modal_closed.emit()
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
		if subm == "magic" and not GameRegistry.party.is_empty():
			list_sz = maxi(1, GameRegistry.party[0].get("magics", []).size())
		elif subm == "item":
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
			if subm == "magic" and not GameRegistry.party.is_empty():
				var mgs: Array = GameRegistry.party[0].get("magics", [])
				if not mgs.is_empty():
					_execute_battle_turn("cast_magic", int(mgs[mini(int(_battle_state.get("sub_cursor", 0)), mgs.size() - 1)]))
			elif subm == "item":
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
		var acts := ["attack", "magic_menu", "guard", "item_menu", "flee"]
		_execute_battle_turn(acts[int(_battle_state.get("cmd_cursor", 0)) % 5])


func _execute_battle_turn(kind: String, param_id: int = 0) -> void:
	if kind == "magic_menu":
		_battle_state["sub_menu"] = "magic"
		_battle_state["sub_cursor"] = 0
		_render_battle()
		return
	if kind == "item_menu":
		_battle_state["sub_menu"] = "item"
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
		AudioDirector.play_sfx(battle_flee_sfx, 10)
		_modal_closed.emit()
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

	# APPROXIMATION: Placeholder turn execution & damage formulas pending BTL.EXE disassembly.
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
	elif kind == "guard":
		_battle_state["guarding"] = true
		_battle_state["log"] = "Party defends!"
		AudioDirector.play_sfx(choice_confirm_sfx, 8)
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
		_battle_state["log"] = "Victory! +%d %s, +%d %s!" % [
			tot_exp, GameRegistry.get_term("exp", "EXP"),
			tot_gold, GameRegistry.get_term("currency", "Gold"),
		]
		AudioDirector.play_sfx(battle_victory_sfx, 10)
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
	return GameRegistry.load_texture(res_path)
