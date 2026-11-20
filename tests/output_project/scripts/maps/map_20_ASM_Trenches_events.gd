extends Node2D
## Generated PS1 RPG Maker map script for Map 20: ASM Trenches

@export var map_id: int = 20
@export var map_name: String = "ASM Trenches"
@export var map_width: int = 63
@export var map_height: int = 65
@export var bgm_id: int = 7
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 19, "map_name": "ASM Trenches", "rate": 12, "battle_bg_id": 0, "monster_ids": [3, 23, 32, 8, 31, 29, 7, 20], "monster_names": ["Cut-Box", "Mart-eeny", "Ferret", "Beard-Wraith", "MILICRON C.", "Brute NSKer", "Blue Polyrex", "HAB Grease"], "raw": [0, 0, 0, 0, 3, 23, 32, 8, 3, 31, 29, 7, 0, 0, 0, 0, 0, 3, 20, 46, 3, 9, 7, 21, 0, 0, 0, 0, 0, 0, 3, 20, 13, 3, 12, 7, 21, 0, 0, 0, 0, 0, 0, 3, 12, 13, 3, 6, 29, 21, 0, 0, 0, 0, 0, 0, 3, 4]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 9, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 59, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 9, "y": 1, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 26, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 451}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p1"}]}, {"event_index": 4, "event_id": 4, "x": 61, "y": 3, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p0"}]}, {"event_index": 5, "event_id": 6, "x": 42, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_006_p0"}]}, {"event_index": 6, "event_id": 7, "x": 61, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_007_p0"}]}, {"event_index": 7, "event_id": 8, "x": 58, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 174}], "func_name": "run_event_007_id_008_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 7}, {"type": "switch_on", "switch_id": 125}], "func_name": "run_event_007_id_008_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 125}], "func_name": "run_event_007_id_008_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 141}, {"type": "switch_on", "switch_id": 343}], "func_name": "run_event_007_id_008_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 141}], "func_name": "run_event_007_id_008_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_008_p5"}]}, {"event_index": 8, "event_id": 9, "x": 43, "y": 27, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_009_p0"}]}, {"event_index": 9, "event_id": 10, "x": 59, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_010_p0"}]}, {"event_index": 10, "event_id": 11, "x": 9, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_011_p0"}]}, {"event_index": 11, "event_id": 12, "x": 39, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_012_p0"}]}, {"event_index": 12, "event_id": 13, "x": 45, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 50, "trigger_dir_mask": 48, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_013_p0"}]}, {"event_index": 13, "event_id": 1, "x": 25, "y": 30, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 77}], "func_name": "run_event_013_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_013_id_001_p1"}]}, {"event_index": 14, "event_id": 1, "x": 26, "y": 29, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 87}], "func_name": "run_event_014_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_014_id_001_p1"}]}, {"event_index": 15, "event_id": 1, "x": 27, "y": 30, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 89}], "func_name": "run_event_015_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_015_id_001_p1"}]}, {"event_index": 16, "event_id": 72, "x": 24, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 115}], "func_name": "run_event_016_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_072_p1"}]}, {"event_index": 17, "event_id": 72, "x": 59, "y": 58, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 88}], "func_name": "run_event_017_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_072_p1"}]}, {"event_index": 18, "event_id": 72, "x": 26, "y": 42, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 107}], "func_name": "run_event_018_id_072_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_072_p1"}]}, {"event_index": 19, "event_id": 42, "x": 39, "y": 43, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 84}], "func_name": "run_event_019_id_042_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_042_p1"}]}, {"event_index": 20, "event_id": 72, "x": 55, "y": 58, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 112}], "func_name": "run_event_020_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_072_p1"}]}, {"event_index": 21, "event_id": 72, "x": 45, "y": 6, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 93}], "func_name": "run_event_021_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_072_p1"}]}]

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func get_event_defs() -> Array:
	return EVENT_DEFS

func run_intro() -> void:
	for pg in INTRO_DEFS:
		if EventDirector.eval_page_conditions(pg):
			var fname := String(pg.get("func_name", ""))
			if fname != "" and has_method(fname):
				await call(fname)
			return

func run_intro_p0() -> void:
	ScreenFX.set_screen_tint(1, 88, 64, 48)
	GameRegistry.set_switch(88, false)
	GameRegistry.set_switch(274, false)
	GameRegistry.set_switch(331, false)

func run_event_000_id_000_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	await GameMain.change_map(7, Vector2i(16, 21), 0)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	await GameMain.change_map(7, Vector2i(61, 41), 0)

func run_event_002_id_002_p0() -> void:
	GameRegistry.set_switch(110, true)
	await GameMain.change_map(8, Vector2i(20, 12), 0)

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.set_switch(452, true)
	await GameMain.change_map(10, Vector2i(33, 19), 2)

func run_event_003_id_003_p1() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.change_party_hp(-5)
	await MenuStack.show_message("You have been bitten by the\n'RED STINGING PLANT OF\nFRUSTRATION\".", 0)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(9, 30))
	AudioDirector.play_sfx(73, 10)
	PartyCaterpillar.set_hero_visible(true)

func run_event_004_id_004_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	GameRegistry.set_switch(88, false)
	await GameMain.change_map(8, Vector2i(62, 46), 0)

func run_event_005_id_006_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	await GameMain.change_map(7, Vector2i(41, 23), 0)

func run_event_006_id_007_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	await GameMain.change_map(7, Vector2i(62, 38), 0)

func run_event_007_id_008_p0() -> void:
	pass

func run_event_007_id_008_p1() -> void:
	pass

func run_event_007_id_008_p2() -> void:
	pass

func run_event_007_id_008_p3() -> void:
	await MenuStack.show_message("Scurvy:\n   Found a way out yet?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Scurvy:\n   Great!", 0)
			GameRegistry.set_switch(125, true)
			GameRegistry.add_hero_by_id(7)
			return
		_:
			pass

func run_event_007_id_008_p4() -> void:
	await MenuStack.show_message("Scurvy:\n   Found a way out yet?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Scurvy:\n  Is it safe?", 0)
			return
		_:
			pass

func run_event_007_id_008_p5() -> void:
	await MenuStack.show_message("Woman:\n  Molder, is that you?\n\nTim:\n   Uh, no.  My name is Tim.\n\nWoman:\n   Oh, I'm sorry. I thought\nyou were my partner. I've\nlost contact with him.\n\n\nTim:\n   I'm sorry to hear that.\nWho are you?", 0)
	AudioDirector.play_bgm(12)
	AudioDirector.set_bgm_tempo_index(14)
	await MenuStack.show_message("Woman:\n  I'm Special Agent Scurvy.\nI was assigned here along\nwith my partner to investi-\ngate some strange phenomena\noccurring here at NSK.\nTim:\n   What kind of phenomema?", 0)
	await MenuStack.show_message("Scurvy:\n  Well, my partner claims\nhe's seen holes in space-\ntime or something, but I'm\nskeptical.\nThere does appear to be\nsome sort of contaminant\nthat's causing mutations in\norganic lifeforms, but also\naffecting some inorganic\nthings.\nI've been down here in the\nASM Trenches looking for a\npossible source of the con-\ntamination, but I haven't\nhad much luck.\n  I need to get back to the\nsurface to confer with my\npartner, but I can't seem\nto find a way out of these\ncursed trenches.\n If you find a safe way out\nof here come back and let\nme know, OK?", 0)
	await MenuStack.show_message("Scurvy:\n  Thanks.  By the way, why\nare YOU down here?\nTim:\n   Oh, I'm on a quest to\nfind stolen janitorial\nequipment.\n\n\nScurvy:\n  Are you looking for a\nbroom?", 0)
	GameRegistry.set_switch(141, true)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Scurvy:\n  I saw a broom down here\nsomewhere, but when I went\nto pick it up a big hairy\nspider frightened me away.\n\n  I'm sorry, but I can't\nremember where I saw it.\n\nTim:\n  Well, at least I know I'm\non the right trail.\nScurvy:\n  Be careful. I'm afraid\nsome strange creatures are\nlurking around down here.\nI must have been down here\ntoo long. I thought I saw a\nlittle girl wandering\naround through the tunnels.\n\nTim:\n   Oooh...  Creepy.", 0)
			AudioDirector.play_bgm(7)
			return
		_:
			AudioDirector.play_bgm(7)

func run_event_008_id_009_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	AudioDirector.play_sfx(30, 13)
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await MenuStack.show_message("Scrap Metal", 0)
			GameRegistry.add_item(138, 1)
			return
		1:
			await MenuStack.show_message("Nutrients", 0)
			GameRegistry.add_item(8, 1)
			return
		_:
			await MenuStack.show_message("Old Shoes!", 0)
			GameRegistry.add_item(22, 1)

func run_event_009_id_010_p0() -> void:
	GameRegistry.set_switch(343, true)

func run_event_010_id_011_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	await GameMain.change_map(8, Vector2i(16, 56), 0)

func run_event_011_id_012_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	await GameMain.change_map(7, Vector2i(38, 40), 0)

func run_event_012_id_013_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(45, 40), 0)

func run_event_013_id_001_p0() -> void:
	pass

func run_event_013_id_001_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_014_id_001_p0() -> void:
	pass

func run_event_014_id_001_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_015_id_001_p0() -> void:
	pass

func run_event_015_id_001_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_016_id_072_p0() -> void:
	pass

func run_event_016_id_072_p1() -> void:
	await EventDirector.call_map_event(9, 1)

func run_event_017_id_072_p0() -> void:
	pass

func run_event_017_id_072_p1() -> void:
	await EventDirector.call_map_event(9, 1)

func run_event_018_id_072_p0() -> void:
	pass

func run_event_018_id_072_p1() -> void:
	await MenuStack.show_message("You found:  Cherry Soda!", 0)
	AudioDirector.play_sfx(30, 13)
	GameRegistry.add_item(49, 1)

func run_event_019_id_042_p0() -> void:
	pass

func run_event_019_id_042_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found 'Crib Key #1\"!", 0)
	GameRegistry.add_item(65, 1)

func run_event_020_id_072_p0() -> void:
	pass

func run_event_020_id_072_p1() -> void:
	await EventDirector.call_map_event(9, 1)

func run_event_021_id_072_p0() -> void:
	pass

func run_event_021_id_072_p1() -> void:
	await EventDirector.call_map_event(9, 1)
