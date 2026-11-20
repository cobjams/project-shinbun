extends Node2D
## Generated PS1 RPG Maker map script for Map 11: Warp Ducts

@export var map_id: int = 11
@export var map_name: String = "Warp Ducts"
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 35
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 11, "map_name": "Warp Ducts", "rate": 4, "battle_bg_id": 0, "monster_ids": [5, 16, 41, 2, 15, 11, 7, 10], "monster_names": ["I'm VINEMAN!", "Dinosaur", "H.T. Gnome", "Zombie Plant", "Marty Crabs", "Mutant NSKer", "Blue Polyrex", "Green Bat"], "raw": [4, 25, 24, 0, 0, 0, 0, 0, 0, 5, 16, 41, 2, 15, 11, 7, 10, 0, 0, 0, 0, 0, 3, 19, 2, 4, 62, 2, 2, 24, 25, 0, 0, 0, 0, 0, 0, 7, 7, 61, 4, 1, 32, 0, 0, 0, 0, 0, 0, 0, 5, 13, 61, 2, 3, 25, 19, 22]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 39, "y": 1, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 64, "y": 64, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 33, "y": 64, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 27, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}, {"event_index": 4, "event_id": 4, "x": 14, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 378}], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p1"}]}, {"event_index": 5, "event_id": 5, "x": 35, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p0"}]}, {"event_index": 6, "event_id": 6, "x": 6, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p0"}]}, {"event_index": 7, "event_id": 7, "x": 24, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 245}], "func_name": "run_event_007_id_007_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p1.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p1"}]}, {"event_index": 8, "event_id": 8, "x": 35, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p0"}]}, {"event_index": 9, "event_id": 9, "x": 40, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 202}], "func_name": "run_event_009_id_009_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_009_p1"}]}, {"event_index": 10, "event_id": 10, "x": 40, "y": 64, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p0"}]}, {"event_index": 11, "event_id": 11, "x": 57, "y": 64, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p0"}]}, {"event_index": 12, "event_id": 12, "x": 7, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_event_012_id_012_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 32}], "func_name": "run_event_012_id_012_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_012_p2"}]}, {"event_index": 13, "event_id": 13, "x": 0, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_event_013_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 32}], "func_name": "run_event_013_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_013_p2"}]}, {"event_index": 14, "event_id": 14, "x": 9, "y": 27, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 11, "sprite_file": "obj_0B_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p0"}]}, {"event_index": 15, "event_id": 15, "x": 14, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_015_p0"}]}, {"event_index": 16, "event_id": 17, "x": 35, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 400}], "func_name": "run_event_016_id_017_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 399}], "func_name": "run_event_016_id_017_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [], "func_name": "run_event_016_id_017_p2"}]}, {"event_index": 17, "event_id": 18, "x": 35, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_018_p0"}]}, {"event_index": 18, "event_id": 19, "x": 12, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 401}], "func_name": "run_event_018_id_019_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_019_p1"}]}, {"event_index": 19, "event_id": 20, "x": 51, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_020_p0"}]}, {"event_index": 20, "event_id": 12, "x": 64, "y": 0, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 29}], "func_name": "run_event_020_id_012_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_012_p1"}]}, {"event_index": 21, "event_id": 12, "x": 15, "y": 55, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 195}], "func_name": "run_event_021_id_012_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_012_p1"}]}]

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
	ScreenFX.set_screen_tint(1, 80, 80, 120)
	AudioDirector.set_bgm_reverb(4, 1)

func run_event_000_id_000_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(5, Vector2i(38, 7), 0)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(5, Vector2i(4, 1), 0)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(2, Vector2i(25, 38), 0)

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(12, Vector2i(59, 54), 0)

func run_event_004_id_004_p0() -> void:
	await MenuStack.show_message("Play Duane's 'sick\" piano?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.set_bgm_volume_level(3)
			AudioDirector.play_sfx(44, 7)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 11)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 11)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 11)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 8)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 10)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 13)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 9)
			AudioDirector.play_sfx(44, 11)
			AudioDirector.play_sfx(44, 11)
			AudioDirector.play_sfx(44, 11)
			AudioDirector.play_sfx(44, 11)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 14)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 9)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 10)
			await ScreenFX.wait_psx_frames(10)
			AudioDirector.play_sfx(44, 7)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.set_bgm_volume_level(9)
			return
		_:
			pass

func run_event_004_id_004_p1() -> void:
	await MenuStack.show_message("Play Duane's 'sick\" piano?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.set_bgm_volume_level(3)
			AudioDirector.play_sfx(44, 7)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 11)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 11)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 11)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 8)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 10)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			AudioDirector.play_sfx(44, 14)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 13)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 9)
			AudioDirector.play_sfx(44, 11)
			AudioDirector.play_sfx(44, 11)
			AudioDirector.play_sfx(44, 11)
			AudioDirector.play_sfx(44, 11)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(6)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			AudioDirector.play_sfx(44, 13)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 14)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 9)
			AudioDirector.play_sfx(44, 12)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(44, 10)
			await ScreenFX.wait_psx_frames(10)
			AudioDirector.play_sfx(44, 7)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			AudioDirector.play_sfx(44, 10)
			await ScreenFX.wait_psx_frames(15)
			AudioDirector.play_sfx(49, 10)
			await MenuStack.show_message("A piano key has fallen to\nthe floor.  Will you take\nit?", 0)
			var _branch_1: int = await MenuStack.show_choices(["Yes", "No"])
			match _branch_1:
				0:
					AudioDirector.play_sfx(46, 10)
					GameRegistry.add_item(84, 1)
					await MenuStack.show_message("You took the:  Piano Key!", 0)
					GameRegistry.set_switch(378, true)
					AudioDirector.set_bgm_volume_level(9)
					return
				_:
					return
		_:
			pass

func run_event_005_id_005_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(5, Vector2i(44, 24), 0)

func run_event_007_id_007_p0() -> void:
	pass

func run_event_007_id_007_p1() -> void:
	await MenuStack.show_message("Tim:\n   Who are you?\n\nGirl:\n   I'm with the CIA. We're\nlooking for something\ncalled: The 'DEVICE\".\n\n\nTim:\n   Oh, I read something\nabout that somewhere. I\nthink they're building it\nhere.\n\nGirl:\n   Have you seen it?\n\nTim:\n   No. We've been too busy\nsearching for janitorial\nsupplies.\n   Hey, why don't you join\nus in our quest?\nGirl:\n   No thanks- I mean, I'm\nsure being a janitor is\ncool and all, but c'mon, I\nwork for the CIA.", 0)
	await EventDirector.move_active_event_to(Vector2i(10, 4), 16)
	await EventDirector.move_active_event_to(Vector2i(10, 0), 16)
	await EventDirector.move_active_event_to(Vector2i(3, 0), 16)
	GameRegistry.set_switch(245, true)
	await EventDirector.call_map_event(7, 2)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(71, 10)
	AudioDirector.play_sfx(36, 8)
	await GameMain.change_map(3, Vector2i(4, 12), 0)

func run_event_009_id_009_p1() -> void:
	GameRegistry.set_switch(202, true)
	await EventDirector.call_map_event(9, 2)

func run_event_010_id_010_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(3, Vector2i(15, 40), 0)

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(3, Vector2i(31, 44), 0)

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	pass

func run_event_012_id_012_p2() -> void:
	AudioDirector.play_sfx(43, 7)
	await PartyCaterpillar.step_sequence(1, 1)
	await MenuStack.show_message("A 'stiff rushing breeze\" is\nhindering passage.\n\nIf only you had a heavier\npair of boots...", 0)

func run_event_013_id_013_p0() -> void:
	pass

func run_event_013_id_013_p1() -> void:
	pass

func run_event_013_id_013_p2() -> void:
	AudioDirector.play_sfx(43, 7)
	await PartyCaterpillar.step_sequence(0, 1)
	await MenuStack.show_message("A 'stiff rushing breeze\" is\nhindering passage.\n\nIf only you had a heavier\npair of boots...", 0)

func run_event_014_id_014_p0() -> void:
	await MenuStack.show_message("You found Duane's journal.\nWill you read it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			EventDirector.set_active_event_gfx("map_object", 12, "obj_0C_p3.png", 3)
			AudioDirector.play_bgm(34)
			await MenuStack.show_message("   The trash was especially\nintense today.\n   I was 'scooping the\nloop\" in GRIND, towing the\nlast load back to the\ndumpster with my trusty\nhook when I slipped in a\npuddle of grease.\n   My hook and the trash it\nwas dragging were flung\nhigh overhead. Many employ-\nees laughed at me.\n   Hanging my huge head in\nshame, I slowly retreated.\nIn the embarassment I neg-\nlected to pick up my hook.\nOnly much later did I\nreturn to search for it.\nHowever, my beloved hook\nwas nowhere to be found.\nIt must have shattered to\npieces. All that was left\nof that once magnificent\ntool is a memory.\n   Now I feel an emptiness\nin my soul. A void that can\nnever be filled.\n   One thing is for sure:\nIf that hook still exists\nanywhere in any form, he\nwho wields it will smite\nhis foes with unparalleled\nmenace...", 4)
			AudioDirector.play_bgm(14)
			AudioDirector.set_bgm_reverb(4, 1)
			return
		_:
			pass

func run_event_015_id_015_p0() -> void:
	await MenuStack.show_message("\n'How to Make a Killing off\n  Medieval Weapon Sales\"", 4)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n      'Weapon-Forging\n       for Dummies\"", 4)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n'Competive Glove Marketing\n  for the 21st Century\"", 4)

func run_event_016_id_017_p0() -> void:
	pass

func run_event_016_id_017_p1() -> void:
	await MenuStack.show_message("You have cracked open an\nEagle's Egg.\n\nWill you ingest its\ncontents?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(75, 10)
			await MenuStack.show_message("CONGRATULATIONS!!!\n  You gained EAGLE POWERS!!", 0)
			GameRegistry.learn_magic(1, 37)
			GameRegistry.set_switch(400, true)
			return
		_:
			pass

func run_event_016_id_017_p2() -> void:
	AudioDirector.play_sfx(15, 8)
	EventDirector.set_active_event_gfx("map_object", 21, "obj_15_p2.png", 2)
	GameRegistry.set_switch(399, true)

func run_event_017_id_018_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_018_id_019_p0() -> void:
	AudioDirector.play_sfx(10, 16)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71.png", 0)
	await PartyCaterpillar.step_sequence(0, 5)
	AudioDirector.play_sfx(17, 7)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70.png", 0)
	GameRegistry.set_switch(401, false)
	AudioDirector.play_bgm(35)
	AudioDirector.set_bgm_reverb(4, 1)

func run_event_018_id_019_p1() -> void:
	AudioDirector.play_sfx(10, 16)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71.png", 0)
	await PartyCaterpillar.step_sequence(2, 5)
	AudioDirector.play_sfx(17, 7)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70.png", 0)
	GameRegistry.set_switch(401, true)
	AudioDirector.play_bgm(14)
	AudioDirector.set_bgm_reverb(4, 1)
	await MenuStack.show_message("\n       DUANE'S LAIR", 4)

func run_event_019_id_020_p0() -> void:
	AudioDirector.play_sfx(58, 10)
	AudioDirector.play_sfx(11, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	await GameMain.change_map(6, Vector2i(32, 3), 0)

func run_event_020_id_012_p0() -> void:
	pass

func run_event_020_id_012_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p3.png", 3)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found a:\n     LAVA SOAP RING!!!", 0)
	GameRegistry.add_item(30, 1)

func run_event_021_id_012_p0() -> void:
	pass

func run_event_021_id_012_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p3.png", 3)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found a:\n     FROST-B HOOK!!!", 0)
	GameRegistry.add_item(4, 1)
