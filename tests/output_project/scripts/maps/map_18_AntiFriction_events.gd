extends Node2D
## Generated PS1 RPG Maker map script for Map 18: AntiFriction

@export var map_id: int = 18
@export var map_name: String = "AntiFriction"
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 5
@export var tileset_atlas: String = "tileset_rec_001.png"
@export var encounter_zone: Dictionary = {"sys_index": 18, "map_name": "AntiFriction", "rate": 1, "battle_bg_id": 0, "monster_ids": [27, 3, 9, 11, 1, 14, 19, 7, 21], "monster_names": ["Death Flower", "Cut-Box", "Griffin", "Mutant NSKer", "Mold", "Nether Beast", "Red MG-28", "Blue Polyrex", "Orange Bat"], "raw": [1, 13, 19, 7, 27, 0, 0, 0, 0, 0, 3, 9, 11, 1, 14, 19, 7, 21, 0, 0, 0, 0, 0, 3, 17, 17, 1, 13, 19, 7, 27, 0, 0, 0, 0, 0, 3, 25, 12, 1, 6, 19, 7, 0, 0, 0, 0, 0, 0, 5, 28, 49, 3, 9, 21, 19, 9, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 285}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 29}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [], "func_name": "run_intro_p2"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 27, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C.png", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 265}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p1"}]}, {"event_index": 1, "event_id": 1, "x": 35, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C_p3.png", "initial_facing": 0, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 265}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C_p3.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p1"}]}, {"event_index": 2, "event_id": 2, "x": 13, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 285}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p1"}]}, {"event_index": 3, "event_id": 3, "x": 36, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}, {"event_index": 4, "event_id": 4, "x": 42, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C.png", "initial_facing": 3, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 265}], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C.png", "initial_facing": 3, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p1"}]}, {"event_index": 5, "event_id": 5, "x": 35, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 265}], "func_name": "run_event_005_id_005_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p1"}]}, {"event_index": 6, "event_id": 6, "x": 51, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p0"}]}, {"event_index": 7, "event_id": 7, "x": 20, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 44, "sprite_file": "char_builtin_2C_p2.png", "initial_facing": 3, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p0"}]}, {"event_index": 8, "event_id": 8, "x": 37, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 99, "sprite_file": "obj_63_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p0"}]}, {"event_index": 9, "event_id": 9, "x": 35, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 99, "sprite_file": "obj_63_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_009_p0"}]}, {"event_index": 10, "event_id": 10, "x": 35, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 476}], "func_name": "run_event_010_id_010_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 29}], "func_name": "run_event_010_id_010_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 29}], "func_name": "run_event_010_id_010_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p3"}]}, {"event_index": 11, "event_id": 11, "x": 58, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p0"}]}]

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
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	await EventDirector.call_map_event(2, 2)

func run_intro_p1() -> void:
	pass

func run_intro_p2() -> void:
	await EventDirector.call_map_event(2, 1)

func run_event_000_id_000_p0() -> void:
	await EventDirector.call_map_event(5, 2)

func run_event_000_id_000_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(34, 48), 16)
	PartyCaterpillar.set_leader_facing(3)
	await MenuStack.show_message("HALT!", 2)
	await EventDirector.call_map_event(1, 1)

func run_event_001_id_001_p0() -> void:
	await EventDirector.call_map_event(5, 2)

func run_event_001_id_001_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(35, 53), 16)
	PartyCaterpillar.set_leader_facing(2)
	await MenuStack.show_message("HALT!", 2)
	await EventDirector.call_map_event(4, 1)

func run_event_002_id_002_p0() -> void:
	await ScreenFX.wait_psx_frames(90)
	AudioDirector.set_bgm_tempo_index(8)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(6)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(2)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(0)
	await MenuStack.show_message("Grimbaldi:\n  Well done,\n      NSK WARRIORS.", 0)
	AudioDirector.set_bgm_volume_level(4)
	await ScreenFX.wait_psx_frames(20)
	AudioDirector.play_bgm(0)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n...and the following day...", 4)
	await GameMain.change_map(1, Vector2i(18, 21), 0)

func run_event_002_id_002_p1() -> void:
	ScreenFX.set_screen_tint(6, 128, 128, 128)
	await ScreenFX.wait_psx_frames(10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.step_sequence(0, 3)
	await ScreenFX.play_screen_effect(3, 46, 0, 0)
	PartyCaterpillar.set_hero_gfx(1, 69, 0)
	PartyCaterpillar.set_hero_gfx(2, 70, 0)
	PartyCaterpillar.set_hero_gfx(3, 74, 0)
	PartyCaterpillar.set_hero_gfx(4, 75, 0)
	GameRegistry.set_party_by_ids([1, 2, 3, 4])
	PartyCaterpillar.set_hero_visible(true)
	GameRegistry.set_switch(29, true)
	await EventDirector.call_map_event(10, 2)

func run_event_003_id_003_p0() -> void:
	PartyCaterpillar.set_hero_gfx(1, 0, 0)
	await ScreenFX.play_screen_effect(4, 12, 0, 3)
	GameRegistry.set_leader(2)
	await PartyCaterpillar.move_party_to(Vector2i(36, 9))
	await ScreenFX.wait_psx_frames(2)
	PartyCaterpillar.set_hero_gfx(2, 0, 0)
	await ScreenFX.play_screen_effect(4, 12, 0, 3)
	GameRegistry.set_leader(3)
	await PartyCaterpillar.move_party_to(Vector2i(36, 9))
	await ScreenFX.wait_psx_frames(2)
	PartyCaterpillar.set_hero_gfx(3, 0, 0)
	await ScreenFX.play_screen_effect(4, 12, 0, 3)
	GameRegistry.set_leader(4)
	await PartyCaterpillar.move_party_to(Vector2i(36, 9))
	await ScreenFX.wait_psx_frames(2)
	PartyCaterpillar.set_hero_gfx(4, 0, 0)
	await ScreenFX.play_screen_effect(4, 12, 0, 3)
	GameRegistry.set_switch(476, true)
	await EventDirector.call_map_event(10, 4)

func run_event_004_id_004_p0() -> void:
	await EventDirector.call_map_event(5, 2)

func run_event_004_id_004_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(36, 48), 16)
	PartyCaterpillar.set_leader_facing(1)
	await MenuStack.show_message("HALT!", 2)
	await EventDirector.call_map_event(5, 1)

func run_event_005_id_005_p0() -> void:
	await MenuStack.show_message("Horse:\n      HAIL the King of\n      Antifriction!!!", 0)

func run_event_005_id_005_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(35, 47), 16)
	PartyCaterpillar.set_leader_facing(0)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("HALT!", 2)
	await MenuStack.show_message("Horse:\n   Whence hast thou cometh?\n\nColby:\n   Did that horse just ask\nus a question?\nTim:\n   If you're asking where\nwe came from, you know, I'm\nnot really sure. One minute\nwe were at NSK, the next we\nwere trapped in some\nvortex, now we're here.\n\n\nHorse:\n   What thou hast sayeth\nmaketh but little sense to\nmy simple mind, but thou\nseemeth of true motive. If\nthou wisheth, thou may\nstayeth.\n\n\nTim:\n   Thank you.\nBy the way, what is this\nplace?\n\n\nHorse:\n   Why, it beeth the Realm\nof Antifriction!\nTim:\n The Realm of Antifriction?", 0)
	await MenuStack.show_message("Horse:\n   Yes.", 0)
	await MenuStack.show_message("\n   Realm of Antifriction", 4)
	await MenuStack.show_message("Horse:\n   Now, goeth and reporteth\nto the MASTER!\n  He will answereth thouest\nquestions.\n\nTim:\n   Who is the Master?\n\nHorse:\n   Why, 'tis he who hath\ncreated this realm. He is\nthe King of Antifriction.\n\n\n\n      HAIL the King of\n      Antifriction!!!", 0)
	GameRegistry.set_switch(265, true)

func run_event_006_id_006_p0() -> void:
	await EventDirector.call_map_event(5, 2)

func run_event_007_id_007_p0() -> void:
	await MenuStack.show_message("Horse:\n      HAIL the King of\n      Antifriction!!!", 0)
	GameRegistry.revive_and_restore_party()

func run_event_008_id_008_p0() -> void:
	pass

func run_event_009_id_009_p0() -> void:
	pass

func run_event_010_id_010_p0() -> void:
	AudioDirector.play_bgm(16)
	AudioDirector.set_bgm_tempo_index(12)
	await EventDirector.move_active_event_to(Vector2i(36, 9), 16)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await ScreenFX.play_screen_effect(4, 12, 1, 3)
	AudioDirector.play_bgm(5)
	await ScreenFX.wait_psx_frames(2)
	await PartyCaterpillar.step_sequence(0, 8)
	GameRegistry.set_switch_range(28, 29, false)
	await GameMain.change_map(16, Vector2i(20, 32), 1)

func run_event_010_id_010_p1() -> void:
	await MenuStack.show_message("Jim:\n  My knee is feeling mucho\nbetter. Thanks for asking!", 0)

func run_event_010_id_010_p2() -> void:
	EventDirector.set_active_event_gfx("custom_char", 73, "char_custom_49_Jim.png", 0)
	await ScreenFX.play_screen_effect(7, 17, 0, 0)
	await MenuStack.show_message("\n         ????????", 4)
	await ScreenFX.flash_screen()
	PartyCaterpillar.set_leader_facing(2)
	await MenuStack.show_message("Tim:\n   OK, NOW where are we?!\n\nColby:\n        NARNIA!!", 0)
	await MenuStack.show_message("\n          Narnia", 4)
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.call_map_event(0, 1)

func run_event_010_id_010_p3() -> void:
	pass

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(35, Vector2i(13, 23), 0)
