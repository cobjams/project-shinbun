extends Node2D
## Generated PS1 RPG Maker map script for Map 22: Steve

@export var map_id: int = 22
@export var map_name: String = "Steve"
@export var map_width: int = 27
@export var map_height: int = 27
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_012.png"
@export var encounter_zone: Dictionary = {"sys_index": 23, "map_name": "Steve", "rate": 55, "battle_bg_id": 0, "monster_ids": [19, 7, 24, 25, 3, 4, 9, 27], "monster_names": ["Red MG-28", "Blue Polyrex", "The 'SMELL\"", "The 'NOISE\"", "Cut-Box", "P-3 Box", "Griffin", "Death Flower"], "raw": [55, 44, 4, 9, 19, 7, 24, 25, 0, 0, 0, 0, 3, 54, 54, 3, 4, 9, 27, 19, 0, 0, 0, 0, 0, 3, 62, 27, 2, 8, 19, 7, 24, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 30, 2, 5, 18, 1, 15, 4, 0, 0, 0, 0, 0, 0, 0, 3]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 330}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [], "func_name": "run_intro_p1"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 13, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 12, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 330}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p1"}]}, {"event_index": 2, "event_id": 2, "x": 12, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 330}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p1"}]}, {"event_index": 3, "event_id": 3, "x": 14, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 330}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p1"}]}, {"event_index": 4, "event_id": 4, "x": 13, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 332}], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 77}, {"type": "switch_on", "switch_id": 330}], "func_name": "run_event_004_id_004_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 330}], "func_name": "run_event_004_id_004_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p3"}]}, {"event_index": 5, "event_id": 5, "x": 13, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 77, "conditions": [], "func_name": "run_event_005_id_005_p0"}]}, {"event_index": 6, "event_id": 1, "x": 10, "y": 11, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 54}], "func_name": "run_event_006_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_001_p1"}]}]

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
	ScreenFX.set_screen_tint(1, 72, 128, 128)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 72, 128, 128)
	await EventDirector.call_map_event(1, 1)

func run_event_000_id_000_p0() -> void:
	await GameMain.change_map(27, Vector2i(10, 9), 0)

func run_event_001_id_001_p0() -> void:
	await EventDirector.move_active_event(0, 1, 0)

func run_event_001_id_001_p1() -> void:
	await PartyCaterpillar.move_party_to(Vector2i(13, 15))
	await EventDirector.move_active_event_to(Vector2i(13, 14), 0)
	await MenuStack.show_message("Steve Huddle:\n Please, help...   ...Some-\nthing's happening to me...", 0)
	AudioDirector.play_sfx(74, 0)
	GameRegistry.set_switch(330, true)
	await EventDirector.call_map_event(2, 2)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(65, 0)
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.call_map_event(3, 2)

func run_event_002_id_002_p1() -> void:
	pass

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(65, 0)
	await MenuStack.show_message("James:\n  Oh, gross!!\n\nColby:\n  Can we help him somehow?\n\nCraig:\n  Try the Antidote.", 0)
	await EventDirector.call_map_event(4, 1)

func run_event_003_id_003_p1() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	pass

func run_event_004_id_004_p1() -> void:
	await MenuStack.show_message("HELP ME", 2)
	await MenuStack.show_message("James:\n  Try the Antidote.", 0)

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("HELP ME", 2)
	await MenuStack.show_message("Tim:\nWe need some Antidote.", 0)

func run_event_004_id_004_p3() -> void:
	EventDirector.set_active_event_gfx("builtin_char", 35, "char_builtin_23.png", 3)
	await EventDirector.call_map_event(1, 2)

func run_event_005_id_005_p0() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(20)
	await MenuStack.show_message("Craig:\n  Is it working?\n\nTim:\n  I don't know.\n\nColby:\n  Maybe we should give him\nmore.\nTim:\n  OK-", 0)
	AudioDirector.play_sfx(6, 8)
	AudioDirector.play_sfx(10, 4)
	AudioDirector.play_sfx(18, 7)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(19, 3)
	GameRegistry.revive_and_restore_party()
	await MenuStack.run_battle([36], 3, false)
	GameRegistry.set_switch(332, true)

func run_event_006_id_001_p0() -> void:
	pass

func run_event_006_id_001_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p2.png", 2)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You got the Nether Key!", 0)
	GameRegistry.add_item(50, 1)
