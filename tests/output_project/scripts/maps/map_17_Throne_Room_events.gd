extends Node2D
## Generated PS1 RPG Maker map script for Map 17: Throne Room

@export var map_id: int = 17
@export var map_name: String = "Throne Room"
@export var map_width: int = 27
@export var map_height: int = 40
@export var bgm_id: int = 5
@export var tileset_atlas: String = "tileset_rec_163.png"
@export var encounter_zone: Dictionary = {"sys_index": 14, "map_name": "Throne Room", "rate": 19, "battle_bg_id": 0, "monster_ids": [7, 13, 33, 3, 1, 25, 22, 5], "monster_names": ["Blue Polyrex", "Shelob", "Land Shark", "Cut-Box", "Mold", "The 'NOISE\"", "Golden Bat", "I'm VINEMAN!"], "raw": [19, 0, 0, 0, 0, 0, 7, 13, 33, 3, 1, 0, 25, 22, 0, 0, 0, 0, 0, 5, 11, 16, 3, 2, 19, 25, 29, 0, 0, 0, 0, 0, 7, 2, 16, 3, 6, 32, 29, 0, 0, 0, 0, 0, 0, 3, 1, 30, 4, 2, 29, 41, 0, 0, 0, 0, 0, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 13, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 13, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 13, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 13, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}, {"event_index": 4, "event_id": 4, "x": 13, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p0"}]}, {"event_index": 5, "event_id": 5, "x": 13, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p0"}]}, {"event_index": 6, "event_id": 6, "x": 13, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p0"}]}, {"event_index": 7, "event_id": 7, "x": 13, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p0"}]}, {"event_index": 8, "event_id": 8, "x": 17, "y": 17, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 123, "sprite_file": "obj_7B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_008_id_008_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 123, "sprite_file": "obj_7B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_008_id_008_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p2"}]}, {"event_index": 9, "event_id": 9, "x": 8, "y": 17, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 123, "sprite_file": "obj_7B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_009_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 123, "sprite_file": "obj_7B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_009_id_009_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_009_p2"}]}, {"event_index": 10, "event_id": 10, "x": 13, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 17, "sprite_file": "char_builtin_11_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_010_id_010_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 17, "sprite_file": "char_builtin_11_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_010_id_010_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 17, "sprite_file": "char_builtin_11_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 17, "sprite_file": "char_builtin_11_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p3"}]}, {"event_index": 11, "event_id": 11, "x": 13, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_011_id_011_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p1"}]}, {"event_index": 12, "event_id": 12, "x": 13, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_012_id_012_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 28}], "func_name": "run_event_012_id_012_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 3, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 28}], "func_name": "run_event_012_id_012_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 28}], "func_name": "run_event_012_id_012_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 28}], "func_name": "run_event_012_id_012_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_012_p5"}]}]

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
	await PartyCaterpillar.step_sequence(0, 3)
	await EventDirector.call_map_event(12, 1)

func run_event_000_id_000_p0() -> void:
	pass

func run_event_001_id_001_p0() -> void:
	pass

func run_event_002_id_002_p0() -> void:
	pass

func run_event_003_id_003_p0() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	pass

func run_event_006_id_006_p0() -> void:
	GameRegistry.set_switch(29, true)
	await GameMain.change_map(16, Vector2i(19, 16), 0)

func run_event_007_id_007_p0() -> void:
	pass

func run_event_008_id_008_p0() -> void:
	await EventDirector.call_map_event(9, 3)

func run_event_008_id_008_p1() -> void:
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.call_map_event(12, 4)

func run_event_008_id_008_p2() -> void:
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(52, 5)
	await ScreenFX.play_screen_effect(9, 52, 1, 0)
	PartyCaterpillar.set_leader_facing(1)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(25, 10)
	await EventDirector.call_map_event(8, 2)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(76, 10)
	AudioDirector.play_sfx(43, 10)
	PartyCaterpillar.set_hero_visible(false)
	await GameMain.change_map(2, Vector2i(31, 35), 3)

func run_event_009_id_009_p1() -> void:
	await ScreenFX.wait_psx_frames(10)
	PartyCaterpillar.set_leader_facing(0)
	await EventDirector.call_map_event(12, 5)

func run_event_009_id_009_p2() -> void:
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(52, 5)
	await ScreenFX.play_screen_effect(9, 52, 1, 0)
	PartyCaterpillar.set_leader_facing(3)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(25, 10)
	await EventDirector.call_map_event(9, 2)

func run_event_010_id_010_p0() -> void:
	await MenuStack.show_message("Grimbaldi:\n   Hurry! You must decend\ninto the stinking bowels of\nNSK and destroy the 'Keen-\nFine Ball-Bearing of Ulti-\nmate Precision\"!", 0)

func run_event_010_id_010_p1() -> void:
	await MenuStack.show_message("King:\n   Welcome!\nWelcome, my friends! I bid\nyou welcome!\n\nI've been waiting for you.\nTim:\n   You knew we were coming?\n\nKing:\n Indeed! Whom did you think\nit was that saved you from\nthe Vortex of Dispair?\n   I have brought you here\nfor a purpose, Tim.\nTim:\n   I don't understand.\n\nKing:\n   Don't worry! I will\nexplain:\n My name is Milo Grimbaldi.\nMany years ago I lived in\nItaly, where I had a small\nworkshop.\n   There I spent nearly\nfifty years working on a\ndevice that would be\nultimately precise.\n   Then, one day I did it!\nI created THIS-", 0)
	GameRegistry.revive_and_restore_party()
	AudioDirector.play_sfx(57, 10)
	await ScreenFX.flash_screen()
	GameRegistry.revive_and_restore_party()
	await MenuStack.show_message("\n    The BALL-BEARING OF\n    ULTIMATE PRECISION!!\n  But, you see, Tim, the\nuniverse could not contain\nsuch precision.\n So, when the Ring began to\nspin, a new universe came\ninto existance -\n\nThe Realm of Anti-friction!\n\nThe sole purpose of this\nuniverse is to contain the\nBall-Bearing of Ultimate\nPrecision and it's bearer.\n\n\nTim:\n   So that explains why it\nwas assumed that you never\ncompleted the device.\n   From our point of view\nit would have appeared that\nyou just vanished along\nwith your ring.\n\nGrimbaldi:\n   Correct!\n\nTim:\n  But, what's the deal with\nthe talking horses?\nGrimbaldi:\nAn interesting side effect.", 0)
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.call_map_event(8, 1)

func run_event_010_id_010_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(13, 16), 0)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(76, 7)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(165, true)
	await EventDirector.call_map_event(10, 3)

func run_event_010_id_010_p3() -> void:
	await MenuStack.show_message("COME IN!", 2)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("DO COME IN!", 2)
	await ScreenFX.flash_screen()
	await PartyCaterpillar.move_party_to(Vector2i(13, 17))
	GameRegistry.set_switch(28, true)
	await EventDirector.call_map_event(12, 2)

func run_event_011_id_011_p0() -> void:
	pass

func run_event_011_id_011_p1() -> void:
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(10, 1)

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	await MenuStack.show_message("Grimbaldi:\n   This is my only link to\nthe world I left behind.\nThrough these 'windows\" I\nhave witnessed unspeakable\natrocities. But I can only\nwatch. I am unable to\nintervene.\n  That's where you come in,\nTim, do you know what is\nhappening at NSK as we\nspeak?\nAn attempt was made to im-\nprove upon my original\nspecifications for the\nBall-Bearing of Ultimate\nPrecision. But this so-\ncalled 'Keen-Fine Ball-\nBearing\" is far from being\nultimately precise.\n   And it has fallen into\nthe hands of someone who\nwants to use its power for\nevil means.\nJim:\n   MARTY CRABS!\n\nGrimbaldi:\nThat Ring must be destroyed\nbefore it is too late.\nTim:\n   How do I destroy it?\n\nGrimbaldi:\n It must be cast into the\nfires whence it was forged.", 0)
	await MenuStack.show_message("Tim:\n        HEAT-TREAT!\n\nGrimbaldi:\n   Yes, but this is no easy\ntask. To retrieve the Ring,\nyou will have to confront\nMarty Crabs, and I'm afraid\nshe's taken refuge in the\nAnti-realm of Antifriction.\n\n\nTim:\n   Where?\n\nGrimbaldi:\n   The realm created by the\nspinning of that Ring.\nTim:\n   Ahh, the Nether NSK.\nAnd how do I get there?\nGrimbaldi:\n   Remember the red door?\n\nTim:\n  Right! Now, how do we get\nback?\nGrimbaldi:\nJust step into one of these\nportals to return to NSK.", 0)

func run_event_012_id_012_p2() -> void:
	await EventDirector.call_map_event(9, 1)

func run_event_012_id_012_p3() -> void:
	await EventDirector.call_map_event(12, 4)

func run_event_012_id_012_p4() -> void:
	await EventDirector.move_active_event_to(Vector2i(12, 21), 16)
	await EventDirector.move_active_event_to(Vector2i(12, 17), 16)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(10, 2)

func run_event_012_id_012_p5() -> void:
	await EventDirector.move_active_event(0, 1, 16)
	await ScreenFX.restore_screen()
