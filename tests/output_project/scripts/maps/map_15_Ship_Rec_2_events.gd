extends Node2D
## Generated PS1 RPG Maker map script for Map 15: Ship.& Rec.2

@export var map_id: int = 15
@export var map_name: String = "Ship.& Rec.2"
@export var map_width: int = 39
@export var map_height: int = 52
@export var bgm_id: int = 8
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 17, "map_name": "Ship.& Rec.2", "rate": 12, "battle_bg_id": 0, "monster_ids": [33, 35, 1, 23, 19, 7, 3, 25, 37], "monster_names": ["Land Shark", "Box Hordes", "Mold", "Mart-eeny", "Red MG-28", "Blue Polyrex", "Cut-Box", "The 'NOISE\"", "TIM"], "raw": [0, 0, 0, 3, 33, 35, 1, 23, 19, 7, 0, 0, 0, 0, 0, 0, 3, 25, 37, 1, 20, 19, 7, 0, 0, 0, 0, 0, 0, 3, 17, 48, 1, 11, 19, 7, 21, 0, 0, 0, 0, 0, 3, 9, 45, 1, 12, 19, 7, 0, 0, 0, 0, 0, 0, 3, 1, 35]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 162}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [], "func_name": "run_intro_p1"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 38, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 37, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 158}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 157}], "func_name": "run_event_001_id_001_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 156}], "func_name": "run_event_001_id_001_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p3"}]}, {"event_index": 2, "event_id": 2, "x": 29, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 158}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 157}], "func_name": "run_event_002_id_002_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p2"}]}, {"event_index": 3, "event_id": 3, "x": 29, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 157}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 45, "sprite_file": "char_builtin_2D_p1.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p1"}]}, {"event_index": 4, "event_id": 8, "x": 23, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_008_p0"}]}, {"event_index": 5, "event_id": 10, "x": 36, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_010_p0"}]}, {"event_index": 6, "event_id": 11, "x": 33, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 113, "sprite_file": "obj_71.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 195}], "func_name": "run_event_006_id_011_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 47}], "func_name": "run_event_006_id_011_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_011_p2"}]}, {"event_index": 7, "event_id": 13, "x": 28, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 387}], "func_name": "run_event_007_id_013_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_013_p1"}]}, {"event_index": 8, "event_id": 14, "x": 28, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 387}], "func_name": "run_event_008_id_014_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_014_p1"}]}, {"event_index": 9, "event_id": 1, "x": 33, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 3, "sprite_file": "obj_03_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 171}], "func_name": "run_event_009_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 2, "sprite_file": "obj_02.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_001_p1"}]}, {"event_index": 10, "event_id": 6, "x": 38, "y": 6, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_006_p0"}]}, {"event_index": 11, "event_id": 6, "x": 38, "y": 7, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_006_p0"}]}]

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
	ScreenFX.set_screen_tint(1, 128, 104, 104)
	await EventDirector.call_map_event(10, 1)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 128, 104, 104)

func run_event_000_id_000_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(1, 6), 0)

func run_event_001_id_001_p0() -> void:
	await GameMain.change_map(13, Vector2i(63, 26), 0)

func run_event_001_id_001_p1() -> void:
	await ScreenFX.wait_psx_frames(5)
	await EventDirector.call_map_event(2, 2)

func run_event_001_id_001_p2() -> void:
	AudioDirector.play_sfx(33, 4)
	await EventDirector.move_active_event_to(Vector2i(37, 28), 0)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(33, 4)
	await EventDirector.move_active_event_to(Vector2i(34, 28), 0)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(33, 4)
	await EventDirector.move_active_event_to(Vector2i(34, 32), 0)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(33, 4)
	await EventDirector.move_active_event_to(Vector2i(33, 32), 0)
	GameRegistry.set_switch(157, true)
	await EventDirector.call_map_event(1, 3)

func run_event_001_id_001_p3() -> void:
	pass

func run_event_002_id_002_p0() -> void:
	GameRegistry.revive_and_restore_party()
	await EventDirector.move_active_event(3, 1, 16)
	await ScreenFX.flash_screen()

func run_event_002_id_002_p1() -> void:
	AudioDirector.play_sfx(36, 10)
	await EventDirector.move_active_event(2, 1, 16)
	AudioDirector.play_sfx(69, 10)
	await EventDirector.call_map_event(3, 2)

func run_event_002_id_002_p2() -> void:
	pass

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(74, 13)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(49, 9)
	AudioDirector.play_sfx(61, 10)
	GameRegistry.set_switch(158, true)
	await EventDirector.call_map_event(2, 3)

func run_event_003_id_003_p1() -> void:
	pass

func run_event_004_id_008_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(5, Vector2i(34, 39), 0)

func run_event_005_id_010_p0() -> void:
	await MenuStack.show_message("\n   SHIPPING & RECEIVING", 4)
	GameRegistry.set_switch(162, false)

func run_event_006_id_011_p0() -> void:
	await GameMain.change_map(15, Vector2i(33, 27), 0)

func run_event_006_id_011_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("\n     ACCESS GRANTED!", 0)
	AudioDirector.play_sfx(30, 10)
	AudioDirector.play_sfx(30, 12)
	AudioDirector.play_sfx(30, 11)
	AudioDirector.play_sfx(30, 9)
	GameRegistry.set_switch(195, true)
	GameRegistry.add_item(47, -1)
	AudioDirector.play_sfx(34, 10)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71.png", 0)

func run_event_006_id_011_p2() -> void:
	AudioDirector.play_sfx(40, 9)
	await MenuStack.show_message("\n     ACCESS DENIED.\n\n\n       ...sorry.", 0)
	AudioDirector.play_sfx(67, 7)

func run_event_007_id_013_p0() -> void:
	await GameMain.change_map(13, Vector2i(54, 26), 0)

func run_event_007_id_013_p1() -> void:
	pass

func run_event_008_id_014_p0() -> void:
	pass

func run_event_008_id_014_p1() -> void:
	pass

func run_event_009_id_001_p0() -> void:
	pass

func run_event_009_id_001_p1() -> void:
	AudioDirector.play_sfx(66, 10)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(156, true)
	await EventDirector.call_map_event(1, 2)

func run_event_010_id_006_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(1, 6), 0)

func run_event_011_id_006_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(1, 6), 0)
