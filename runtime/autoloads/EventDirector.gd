extends Node
## PS1 RPG Maker EventDirector autoload.
## Evaluates P0..P(N-1) event page conditions strictly top-down, enforces
## turn-to-face retention across mid-dialogue page switches, 48px multi-tile
## map object hitboxes (sprite_id >= 0x72), and one-shot treasure disabling.

signal event_started(event_id: int, page_index: int)
signal event_finished(event_id: int)
signal unhandled_opcode_encountered(opcode: int, offset: int)

@export_group("Event Runtime Rules")
@export var allow_npc_turn_to_face: bool = true
@export var wide_object_sprite_threshold: int = 0x72

var _event_facings: Dictionary = {}
var _speaking_event_id: int = -1


func eval_page_conditions(page: Dictionary) -> bool:
	for cond in page.get("conditions", []):
		if typeof(cond) != TYPE_DICTIONARY:
			continue
		var ctype := String(cond.get("type", ""))
		match ctype:
			"switch_on":
				if not GameRegistry.get_switch(int(cond.get("switch_id", 0))):
					return false
			"switch_off":
				if GameRegistry.get_switch(int(cond.get("switch_id", 0))):
					return false
			"has_item":
				if GameRegistry.get_item_count(int(cond.get("item_id", 0))) <= 0:
					return false
			"not_has_item":
				if GameRegistry.get_item_count(int(cond.get("item_id", 0))) > 0:
					return false
			"hero_in_party":
				if not GameRegistry.has_hero_in_party(int(cond.get("hero_id", 0))):
					return false
			"hero_not_in_party":
				if GameRegistry.has_hero_in_party(int(cond.get("hero_id", 0))):
					return false
			"gold_gte":
				if GameRegistry.currency < int(cond.get("amount", 0)):
					return false
			"gold_lt":
				if GameRegistry.currency >= int(cond.get("amount", 0)):
					return false
			"party_size_eq":
				if GameRegistry.party.size() != int(cond.get("amount", 1)):
					return false
	return true


func get_active_page(event_data: Dictionary) -> Dictionary:
	for page in event_data.get("pages", []):
		if typeof(page) == TYPE_DICTIONARY and eval_page_conditions(page):
			return page
	return {}


func get_event_footprint_tiles(event_data: Dictionary, page: Dictionary) -> int:
	var stype := String(page.get("sprite_type", "none"))
	var sprite_id := int(page.get("sprite_id", 0))
	if stype == "map_object" and sprite_id >= wide_object_sprite_threshold:
		return 2
	return 1


func turn_event_toward_player(event_id: int, player_dir: int, page: Dictionary) -> void:
	if not allow_npc_turn_to_face:
		return
	if bool(page.get("fixed_facing", false)):
		return
	_event_facings[event_id] = (player_dir + 2) & 3


func get_event_facing(event_id: int, page: Dictionary) -> int:
	if _speaking_event_id == event_id and _event_facings.has(event_id):
		return int(_event_facings[event_id])
	return int(_event_facings.get(event_id, int(page.get("initial_facing", 2)) & 3))


func run_event(event_data: Dictionary) -> void:
	var event_id := int(event_data.get("event_id", -1))
	if bool(GameRegistry.disabled_events.get(event_id, false)):
		return
	var page := get_active_page(event_data)
	if page.is_empty():
		return
	_speaking_event_id = event_id
	event_started.emit(event_id, int(page.get("page_index", 0)))
	await run_command_list(page.get("commands", []), event_id)
	if bool(event_data.get("is_treasure", false)):
		GameRegistry.disabled_events[event_id] = true
	_speaking_event_id = -1
	event_finished.emit(event_id)


func stub_change_class(hero_id: int, class_id: int) -> void:
	var cls_info: Dictionary = GameRegistry.classes_by_id.get(class_id, {})
	var cls_name := String(cls_info.get("name", "Class#%d" % class_id))
	var updated := false
	for member in GameRegistry.party:
		if int(member.get("id", -1)) == hero_id:
			member["class_id"] = class_id
			member["class_name"] = cls_name
			updated = true
	if updated:
		GameRegistry.party_changed.emit(GameRegistry.party)


func stub_inflict_status(status_mask: int) -> void:
	for member in GameRegistry.party:
		var cur := int(member.get("status_flags", 0))
		if status_mask == 0x04:
			member["status_flags"] = (cur | 0x04) & ~0x02
			member["hp"] = 0
		else:
			member["status_flags"] = cur | status_mask
	GameRegistry.party_changed.emit(GameRegistry.party)


func stub_sell_shop(item_ids: Array) -> void:
	MenuStack.push_menu("sell_shop")
	var options: Array[String] = []
	var sell_candidates: Array[int] = []
	for raw_id in item_ids:
		var iid := int(raw_id)
		var count := GameRegistry.get_item_count(iid)
		if count > 0:
			var it_info: Dictionary = GameRegistry.items_by_id.get(iid, {})
			var iname := String(it_info.get("name", "Item#%d" % iid))
			var price := int(it_info.get("price", 0)) / 2
			options.append("Sell %s x%d (%d)" % [iname, count, price])
			sell_candidates.append(iid)
	options.append("Cancel")
	var sel := await MenuStack.show_choices(options)
	if sel >= 0 and sel < sell_candidates.size():
		var chosen_id := sell_candidates[sel]
		var refund := int(GameRegistry.items_by_id.get(chosen_id, {}).get("price", 0)) / 2
		GameRegistry.add_item(chosen_id, -1)
		GameRegistry.change_currency(refund)
	MenuStack.pop_menu()


func stub_restore_map_bgm() -> void:
	AudioDirector.restore_map_bgm()


func stub_recall_bgm() -> void:
	AudioDirector.recall_bgm()


func stub_snap_camera_to_hero() -> void:
	var vp := get_viewport()
	if vp != null:
		var cam := vp.get_camera_2d()
		if cam != null:
			cam.position = Vector2(PartyCaterpillar.leader_tile * PartyCaterpillar.tile_size)


func stub_remove_equip(hero_id: int) -> void:
	var updated := false
	for member in GameRegistry.party:
		if int(member.get("id", -1)) == hero_id:
			var equip_dict: Variant = member.get("equip", {})
			if typeof(equip_dict) == TYPE_DICTIONARY:
				for slot in equip_dict.keys():
					var iid := int(equip_dict[slot])
					if iid > 0:
						GameRegistry.add_item(iid, 1)
					equip_dict[slot] = 0
			updated = true
	if updated:
		GameRegistry.party_changed.emit(GameRegistry.party)


func stub_display_text_card(text: String) -> void:
	await ScreenFX.fade_to_black(0.6)
	await MenuStack.show_message(text, 4)
	await ScreenFX.restore_screen(0.6)


func run_command_list(commands: Array, event_id: int = -1) -> void:
	var pc := 0
	while pc < commands.size():
		var cmd: Dictionary = commands[pc]
		var op := String(cmd.get("op", ""))
		pc += 1
		match op:
			"END", "END_BRANCH", "ELSE_BRANCH":
				break
			"EXIT_EVENT":
				if event_id >= 0:
					GameRegistry.disabled_events[event_id] = true
				break
			"WAIT":
				await ScreenFX.wait_psx_frames(int(cmd.get("frames", 0)))
			"SET_SWITCH":
				GameRegistry.set_switch(int(cmd.get("switch_id", 0)), true)
			"CLEAR_SWITCH":
				GameRegistry.set_switch(int(cmd.get("switch_id", 0)), false)
			"SET_SWITCH_RANGE":
				GameRegistry.set_switch_range(int(cmd.get("start_id", 0)), int(cmd.get("end_id", 0)), true)
			"CLEAR_SWITCH_RANGE":
				GameRegistry.set_switch_range(int(cmd.get("start_id", 0)), int(cmd.get("end_id", 0)), false)
			"GIVE_ITEM":
				GameRegistry.add_item(int(cmd.get("item_id", 0)), 1)
			"TAKE_ITEM":
				GameRegistry.add_item(int(cmd.get("item_id", 0)), -1)
			"CHANGE_GOLD":
				GameRegistry.change_currency(int(cmd.get("amount", 0)))
			"PLAY_BGM":
				AudioDirector.play_bgm(int(cmd.get("bgm_id", 0)))
			"PLAY_SFX":
				AudioDirector.play_sfx(int(cmd.get("sfx_id", 0)), int(cmd.get("param", 10)))
			"FADE_OUT":
				await ScreenFX.fade_to_black()
			"RESTORE_SCREEN":
				await ScreenFX.restore_screen()
			"MESSAGE":
				await MenuStack.show_message(String(cmd.get("text", "")), int(cmd.get("style", 0)))
			"OPEN_SAVE_MENU":
				AudioDirector.save_bgm()
			"CHANGE_CLASS":
				stub_change_class(int(cmd.get("hero_id", 1)), int(cmd.get("class_id", 1)))
			"INFLICT_PARALYSIS":
				stub_inflict_status(0x02)
			"INFLICT_KO":
				stub_inflict_status(0x04)
			"SELL_SHOP":
				await stub_sell_shop(cmd.get("item_ids", []))
			"RESTORE_MAP_BGM":
				stub_restore_map_bgm()
			"RECALL_BGM":
				stub_recall_bgm()
			"SNAP_CAMERA_TO_HERO":
				stub_snap_camera_to_hero()
			"REMOVE_EQUIP":
				stub_remove_equip(int(cmd.get("hero_id", 1)))
			"DISPLAY_TEXT_CARD":
				await stub_display_text_card(String(cmd.get("text", "")))
			_:
				var raw_op := int(cmd.get("opcode", -1))
				if raw_op >= 0:
					unhandled_opcode_encountered.emit(raw_op, int(cmd.get("offset", 0)))
