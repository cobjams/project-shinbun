extends Node2D
## Generated PS1 RPG Maker map script for Map 06: Hallways

@export var map_id: int = 6
@export var map_name: String = "Hallways"
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 8
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 6, "map_name": "Hallways", "rate": 2, "battle_bg_id": 6, "monster_ids": [11, 24, 25, 7, 10, 8, 2, 6, 9], "monster_names": ["Mutant NSKer", "The 'SMELL\"", "The 'NOISE\"", "Blue Polyrex", "Green Bat", "Beard-Wraith", "Zombie Plant", "ChevronGreen", "Griffin"], "raw": [2, 6, 7, 9, 11, 24, 25, 0, 0, 7, 10, 48, 8, 2, 6, 7, 9, 11, 24, 25, 0, 0, 3, 6, 47, 4, 6, 24, 6, 0, 0, 0, 0, 0, 0, 3, 51, 12, 6, 8, 7, 25, 11, 0, 0, 0, 0, 0, 3, 15, 2, 2, 51, 9, 4, 7, 11, 24]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 266}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [{"type": "switch_on", "switch_id": 139}], "func_name": "run_intro_p3"}, {"page_index": 4, "conditions": [{"type": "switch_on", "switch_id": 138}, {"type": "switch_on", "switch_id": 299}], "func_name": "run_intro_p4"}, {"page_index": 5, "conditions": [{"type": "switch_on", "switch_id": 112}], "func_name": "run_intro_p5"}, {"page_index": 6, "conditions": [], "func_name": "run_intro_p6"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 32, "y": 1, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 3, "x": 1, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_003_p0"}]}, {"event_index": 2, "event_id": 7, "x": 54, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_007_p0"}]}, {"event_index": 3, "event_id": 10, "x": 57, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_003_id_010_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_010_p1"}]}, {"event_index": 4, "event_id": 12, "x": 64, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_012_p0"}]}, {"event_index": 5, "event_id": 18, "x": 53, "y": 6, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_018_p0"}]}, {"event_index": 6, "event_id": 19, "x": 53, "y": 7, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_019_p0"}]}, {"event_index": 7, "event_id": 20, "x": 54, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 26, "trigger_dir_mask": 24, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_020_p0"}]}, {"event_index": 8, "event_id": 21, "x": 53, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_021_p0"}]}, {"event_index": 9, "event_id": 22, "x": 32, "y": 64, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_022_p0"}]}, {"event_index": 10, "event_id": 24, "x": 25, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_024_p0"}]}, {"event_index": 11, "event_id": 25, "x": 25, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_025_p0"}]}, {"event_index": 12, "event_id": 26, "x": 15, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_026_p0"}]}, {"event_index": 13, "event_id": 27, "x": 15, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_027_p0"}]}, {"event_index": 14, "event_id": 28, "x": 5, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_028_p0"}]}, {"event_index": 15, "event_id": 29, "x": 5, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_029_p0"}]}, {"event_index": 16, "event_id": 30, "x": 62, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 337}], "func_name": "run_event_016_id_030_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_030_p1"}]}, {"event_index": 17, "event_id": 31, "x": 56, "y": 55, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 125, "sprite_file": "obj_7D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 401}, {"type": "hero_in_party", "hero_id": 3}], "func_name": "run_event_017_id_031_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 125, "sprite_file": "obj_7D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 3}, {"type": "switch_off", "switch_id": 401}], "func_name": "run_event_017_id_031_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 125, "sprite_file": "obj_7D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 401}], "func_name": "run_event_017_id_031_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 125, "sprite_file": "obj_7D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_031_p3"}]}, {"event_index": 18, "event_id": 35, "x": 40, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 8, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 140}], "func_name": "run_event_018_id_035_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 3, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 139}], "func_name": "run_event_018_id_035_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 3, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 138}, {"type": "switch_on", "switch_id": 299}], "func_name": "run_event_018_id_035_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_035_p3"}]}, {"event_index": 19, "event_id": 36, "x": 0, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_036_p0"}]}, {"event_index": 20, "event_id": 42, "x": 37, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_042_p0"}]}, {"event_index": 21, "event_id": 43, "x": 19, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 11, "sprite_file": "obj_0B.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_043_p0"}]}, {"event_index": 22, "event_id": 44, "x": 43, "y": 36, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 132}], "func_name": "run_event_022_id_044_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_044_p1"}]}, {"event_index": 23, "event_id": 45, "x": 63, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 106, "sprite_file": "obj_6A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_045_p0"}]}, {"event_index": 24, "event_id": 46, "x": 0, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_046_p0"}]}, {"event_index": 25, "event_id": 47, "x": 24, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}], "func_name": "run_event_025_id_047_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}], "func_name": "run_event_025_id_047_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 338}], "func_name": "run_event_025_id_047_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 338}], "func_name": "run_event_025_id_047_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 1, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 125}, {"type": "switch_on", "switch_id": 367}], "func_name": "run_event_025_id_047_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 141}, {"type": "switch_on", "switch_id": 367}], "func_name": "run_event_025_id_047_p5"}, {"page_index": 6, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 329}], "func_name": "run_event_025_id_047_p6"}, {"page_index": 7, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 367}], "func_name": "run_event_025_id_047_p7"}, {"page_index": 8, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_047_p8"}]}, {"event_index": 26, "event_id": 48, "x": 22, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}], "func_name": "run_event_026_id_048_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 338}], "func_name": "run_event_026_id_048_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 67, "sprite_file": "char_builtin_43_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 338}], "func_name": "run_event_026_id_048_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 67, "sprite_file": "char_builtin_43_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 338}], "func_name": "run_event_026_id_048_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 67, "sprite_file": "char_builtin_43_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 338}], "func_name": "run_event_026_id_048_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 30, "sprite_file": "char_builtin_1E_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 77}, {"type": "switch_on", "switch_id": 125}, {"type": "switch_on", "switch_id": 367}], "func_name": "run_event_026_id_048_p5"}, {"page_index": 6, "sprite_type": "builtin_char", "sprite_id": 30, "sprite_file": "char_builtin_1E_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 125}, {"type": "switch_on", "switch_id": 367}], "func_name": "run_event_026_id_048_p6"}, {"page_index": 7, "sprite_type": "builtin_char", "sprite_id": 30, "sprite_file": "char_builtin_1E_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 367}], "func_name": "run_event_026_id_048_p7"}, {"page_index": 8, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_048_p8"}]}, {"event_index": 27, "event_id": 49, "x": 26, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}], "func_name": "run_event_027_id_049_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 0, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 338}], "func_name": "run_event_027_id_049_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 0, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 338}], "func_name": "run_event_027_id_049_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 125}, {"type": "switch_on", "switch_id": 367}], "func_name": "run_event_027_id_049_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 125}], "func_name": "run_event_027_id_049_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_049_p5"}]}, {"event_index": 28, "event_id": 50, "x": 25, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 338}], "func_name": "run_event_028_id_050_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_050_p1"}]}, {"event_index": 29, "event_id": 53, "x": 23, "y": 40, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 136}], "func_name": "run_event_029_id_053_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_053_p1"}]}, {"event_index": 30, "event_id": 54, "x": 2, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_030_id_054_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_054_p1"}]}, {"event_index": 31, "event_id": 56, "x": 1, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_056_p0"}]}, {"event_index": 32, "event_id": 57, "x": 12, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 11, "sprite_file": "obj_0B_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_057_p0"}]}, {"event_index": 33, "event_id": 58, "x": 11, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 12, "sprite_file": "obj_0C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_058_p0"}]}, {"event_index": 34, "event_id": 60, "x": 8, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 27, "sprite_file": "char_builtin_1B_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 498}], "func_name": "run_event_034_id_060_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 30, "sprite_file": "char_builtin_1E_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 77}], "func_name": "run_event_034_id_060_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 30, "sprite_file": "char_builtin_1E_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_060_p2"}]}, {"event_index": 35, "event_id": 61, "x": 16, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 56, "sprite_file": "char_builtin_38.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 77}], "func_name": "run_event_035_id_061_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 30, "sprite_file": "char_builtin_1E_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 77}], "func_name": "run_event_035_id_061_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 30, "sprite_file": "char_builtin_1E_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_061_p2"}]}, {"event_index": 36, "event_id": 62, "x": 55, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 19, "sprite_file": "char_builtin_13_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 39}], "func_name": "run_event_036_id_062_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 19, "sprite_file": "char_builtin_13_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 363}], "func_name": "run_event_036_id_062_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 30, "sprite_file": "char_builtin_1E_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 77}], "func_name": "run_event_036_id_062_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 30, "sprite_file": "char_builtin_1E_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_062_p3"}]}, {"event_index": 37, "event_id": 63, "x": 32, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_063_p0"}]}, {"event_index": 38, "event_id": 66, "x": 4, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 8, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_066_p0"}]}, {"event_index": 39, "event_id": 67, "x": 14, "y": 3, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_067_p0"}]}, {"event_index": 40, "event_id": 69, "x": 1, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_069_p0"}]}, {"event_index": 41, "event_id": 75, "x": 28, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 32, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_075_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 32, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_075_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_075_p2"}]}, {"event_index": 42, "event_id": 78, "x": 41, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_078_p0"}]}, {"event_index": 43, "event_id": 79, "x": 40, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_079_p0"}]}, {"event_index": 44, "event_id": 81, "x": 33, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_081_p0"}]}, {"event_index": 45, "event_id": 84, "x": 28, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_084_p0"}]}, {"event_index": 46, "event_id": 87, "x": 17, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_087_p0"}]}, {"event_index": 47, "event_id": 94, "x": 4, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_094_p0"}]}, {"event_index": 48, "event_id": 95, "x": 44, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_095_p0"}]}, {"event_index": 49, "event_id": 55, "x": 51, "y": 8, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 100}], "func_name": "run_event_049_id_055_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_055_p1"}]}, {"event_index": 50, "event_id": 72, "x": 19, "y": 60, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 102}], "func_name": "run_event_050_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_072_p1"}]}, {"event_index": 51, "event_id": 72, "x": 4, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 103}], "func_name": "run_event_051_id_072_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_072_p1"}]}, {"event_index": 52, "event_id": 72, "x": 46, "y": 43, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 104}], "func_name": "run_event_052_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_072_p1"}]}, {"event_index": 53, "event_id": 57, "x": 49, "y": 59, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 111, "sprite_file": "obj_6F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_053_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 65, "conditions": [], "func_name": "run_event_053_id_057_p1"}]}, {"event_index": 54, "event_id": 57, "x": 44, "y": 59, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 111, "sprite_file": "obj_6F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 142}], "func_name": "run_event_054_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 66, "conditions": [], "func_name": "run_event_054_id_057_p1"}]}, {"event_index": 55, "event_id": 57, "x": 39, "y": 59, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 111, "sprite_file": "obj_6F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 143}], "func_name": "run_event_055_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 67, "conditions": [], "func_name": "run_event_055_id_057_p1"}]}, {"event_index": 56, "event_id": 57, "x": 4, "y": 6, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 111, "sprite_file": "obj_6F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 148}], "func_name": "run_event_056_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 68, "conditions": [], "func_name": "run_event_056_id_057_p1"}]}, {"event_index": 57, "event_id": 57, "x": 9, "y": 6, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 111, "sprite_file": "obj_6F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 149}], "func_name": "run_event_057_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 69, "conditions": [], "func_name": "run_event_057_id_057_p1"}]}, {"event_index": 58, "event_id": 57, "x": 14, "y": 6, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 111, "sprite_file": "obj_6F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 150}], "func_name": "run_event_058_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 70, "conditions": [], "func_name": "run_event_058_id_057_p1"}]}, {"event_index": 59, "event_id": 57, "x": 39, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 91}], "func_name": "run_event_059_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_059_id_057_p1"}]}, {"event_index": 60, "event_id": 57, "x": 4, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 182}], "func_name": "run_event_060_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_057_p1"}]}, {"event_index": 61, "event_id": 90, "x": 1, "y": 43, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 175}], "func_name": "run_event_061_id_090_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_061_id_090_p1"}]}, {"event_index": 62, "event_id": 6, "x": 54, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}], "func_name": "run_event_062_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_006_p1"}]}, {"event_index": 63, "event_id": 70, "x": 7, "y": 58, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_063_id_070_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_070_p1"}]}, {"event_index": 64, "event_id": 57, "x": 9, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 49}], "func_name": "run_event_064_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_064_id_057_p1"}]}, {"event_index": 65, "event_id": 57, "x": 44, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 12, "sprite_file": "obj_0C_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 151}], "func_name": "run_event_065_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 11, "sprite_file": "obj_0B_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_057_p1"}]}, {"event_index": 66, "event_id": 16, "x": 49, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 170}], "func_name": "run_event_066_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_016_p1"}]}, {"event_index": 67, "event_id": 6, "x": 28, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 62}], "func_name": "run_event_067_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_067_id_006_p1"}]}, {"event_index": 68, "event_id": 35, "x": 7, "y": 50, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 75}], "func_name": "run_event_068_id_035_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_035_p1"}]}, {"event_index": 69, "event_id": 72, "x": 14, "y": 60, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 99}], "func_name": "run_event_069_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_072_p1"}]}, {"event_index": 70, "event_id": 72, "x": 9, "y": 60, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 125}], "func_name": "run_event_070_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_072_p1"}]}, {"event_index": 71, "event_id": 55, "x": 2, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_071_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_055_p1"}]}, {"event_index": 72, "event_id": 55, "x": 1, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_072_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_055_p1"}]}, {"event_index": 73, "event_id": 55, "x": 1, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_073_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_055_p1"}]}, {"event_index": 74, "event_id": 55, "x": 1, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_074_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_055_p1"}]}, {"event_index": 75, "event_id": 55, "x": 1, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_075_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_055_p1"}]}, {"event_index": 76, "event_id": 55, "x": 2, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_076_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_055_p1"}]}, {"event_index": 77, "event_id": 11, "x": 57, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_077_id_011_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_011_p1"}]}, {"event_index": 78, "event_id": 11, "x": 57, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_078_id_011_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_011_p1"}]}, {"event_index": 79, "event_id": 11, "x": 57, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_079_id_011_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_079_id_011_p1"}]}, {"event_index": 80, "event_id": 11, "x": 57, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_080_id_011_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_080_id_011_p1"}]}, {"event_index": 81, "event_id": 84, "x": 29, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_081_id_084_p0"}]}, {"event_index": 82, "event_id": 84, "x": 30, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_084_p0"}]}, {"event_index": 83, "event_id": 94, "x": 5, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_083_id_094_p0"}]}, {"event_index": 84, "event_id": 94, "x": 6, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_084_id_094_p0"}]}, {"event_index": 85, "event_id": 79, "x": 39, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_085_id_079_p0"}]}, {"event_index": 86, "event_id": 78, "x": 42, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_086_id_078_p0"}]}, {"event_index": 87, "event_id": 95, "x": 44, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_087_id_095_p0"}]}, {"event_index": 88, "event_id": 95, "x": 44, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_088_id_095_p0"}]}, {"event_index": 89, "event_id": 40, "x": 0, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_089_id_040_p0"}]}, {"event_index": 90, "event_id": 40, "x": 0, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_090_id_040_p0"}]}, {"event_index": 91, "event_id": 40, "x": 0, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_091_id_040_p0"}]}, {"event_index": 92, "event_id": 40, "x": 0, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_092_id_040_p0"}]}, {"event_index": 93, "event_id": 12, "x": 64, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_093_id_012_p0"}]}, {"event_index": 94, "event_id": 12, "x": 64, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_094_id_012_p0"}]}, {"event_index": 95, "event_id": 12, "x": 64, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_095_id_012_p0"}]}, {"event_index": 96, "event_id": 12, "x": 64, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_096_id_012_p0"}]}, {"event_index": 97, "event_id": 12, "x": 64, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_097_id_012_p0"}]}]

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
	ScreenFX.set_screen_tint(1, 72, 152, 80)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	AudioDirector.play_bgm(17)
	await EventDirector.call_map_event(46, 1)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	AudioDirector.adjust_bgm_speed(10)

func run_intro_p3() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)

func run_intro_p4() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	await PartyCaterpillar.step_sequence(0, 3)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(35, 2)

func run_intro_p5() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	await EventDirector.call_map_event(75, 1)

func run_intro_p6() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)

func run_event_000_id_000_p0() -> void:
	PartyCaterpillar.set_hero_visible(false)

func run_event_001_id_003_p0() -> void:
	pass

func run_event_002_id_007_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(54, 20), 0)

func run_event_003_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_003_id_010_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_004_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(1, 52), 0)

func run_event_005_id_018_p0() -> void:
	AudioDirector.play_sfx(43, 10)
	await EventDirector.move_active_event_to(Vector2i(53, 5), 0)

func run_event_006_id_019_p0() -> void:
	AudioDirector.play_sfx(43, 10)
	await EventDirector.move_active_event_to(Vector2i(54, 7), 0)

func run_event_007_id_020_p0() -> void:
	AudioDirector.play_sfx(43, 10)
	await EventDirector.move_active_event_to(Vector2i(54, 9), 0)

func run_event_008_id_021_p0() -> void:
	AudioDirector.play_sfx(43, 10)
	await EventDirector.move_active_event_to(Vector2i(52, 9), 0)

func run_event_009_id_022_p0() -> void:
	AudioDirector.play_sfx(11, 8)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
	await ScreenFX.wait_psx_frames(5)
	await PartyCaterpillar.step_sequence(2, 1)
	await GameMain.change_map(2, Vector2i(59, 30), 0)

func run_event_010_id_024_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(6, Vector2i(25, 56), 0)

func run_event_011_id_025_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(6, Vector2i(25, 52), 0)

func run_event_012_id_026_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(6, Vector2i(15, 56), 0)

func run_event_013_id_027_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(6, Vector2i(15, 52), 0)

func run_event_014_id_028_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(6, Vector2i(5, 52), 0)

func run_event_015_id_029_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(6, Vector2i(5, 56), 0)

func run_event_016_id_030_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(28, 11), 0)

func run_event_016_id_030_p1() -> void:
	await MenuStack.show_message("Unlock shortcut to the\nOFFICE?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(337, true)
			await EventDirector.call_map_event(30, 2)
			return
		_:
			pass

func run_event_017_id_031_p0() -> void:
	AudioDirector.play_sfx(11, 9)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
	await PartyCaterpillar.step_sequence(0, 5)
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 125, "obj_7D.png", 0)
	GameRegistry.set_switch(401, false)

func run_event_017_id_031_p1() -> void:
	AudioDirector.play_sfx(11, 9)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
	await PartyCaterpillar.step_sequence(2, 5)
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 125, "obj_7D.png", 0)
	GameRegistry.set_switch(401, true)

func run_event_017_id_031_p2() -> void:
	AudioDirector.play_sfx(11, 9)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
	await PartyCaterpillar.step_sequence(0, 4)
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 125, "obj_7D.png", 0)
	GameRegistry.set_switch(401, false)

func run_event_017_id_031_p3() -> void:
	AudioDirector.play_sfx(11, 9)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
	await PartyCaterpillar.step_sequence(2, 4)
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 125, "obj_7D.png", 0)
	GameRegistry.set_switch(401, true)

func run_event_018_id_035_p0() -> void:
	pass

func run_event_018_id_035_p1() -> void:
	AudioDirector.set_bgm_tempo_index(14)
	await MenuStack.show_message("Scientist:\n  Hello again. Can you help\nme?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Scientist:\n   Good! D4M grease has\ndrained into the waste oil\nlines beneath GRIND.\n\nThere are 6 PUMPS located\nthroughout GRIND.  To stop\nthe spread of D4M contami-\nnation all of them need to\nbe turned off.\nBut, they must be deactiva-\nted in proper sequence or\nthe system will reset.\n\n\nThe first is here...", 0)
			await ScreenFX.flash_screen()
			await ScreenFX.flash_screen()
			await ScreenFX.wait_psx_frames(20)
			await ScreenFX.flash_screen()
			await ScreenFX.flash_screen()
			await MenuStack.show_message("Scientist:\n  Please hurry! If the con-\ntamination reaches the\nFILTER ROOM -\n\n Well, let's just pray that\nit doesn't.", 0)
			AudioDirector.play_bgm(8)
			AudioDirector.set_bgm_tempo_index(10)
			await EventDirector.move_active_event_to(Vector2i(47, 50), 16)
			GameRegistry.set_switch(140, true)
			return
		_:
			await MenuStack.show_message("Scientist:\n   OHHH, OHHH!", 0)

func run_event_018_id_035_p2() -> void:
	AudioDirector.play_bgm(32)
	AudioDirector.set_bgm_tempo_index(20)
	await EventDirector.move_active_event_to(Vector2i(29, 50), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.move_active_event_to(Vector2i(34, 50), 16)
	EventDirector.turn_active_event(-1)
	GameRegistry.revive_and_restore_party()
	await EventDirector.move_active_event_to(Vector2i(31, 50), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.move_active_event_to(Vector2i(37, 50), 16)
	EventDirector.turn_active_event(-1)
	EventDirector.turn_active_event(-1)
	EventDirector.turn_active_event(1)
	await MenuStack.show_message("Scientist:\n   OH NO!!\nThe contamination is\nspreading!\n  Will this madness never\ncease?!", 0)
	GameRegistry.set_switch(139, true)
	await ScreenFX.flash_screen()

func run_event_018_id_035_p3() -> void:
	pass

func run_event_019_id_036_p0() -> void:
	await GameMain.change_map(12, Vector2i(63, 50), 0)

func run_event_020_id_042_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(6, Vector2i(1, 3), 0)

func run_event_021_id_043_p0() -> void:
	AudioDirector.play_bgm(15)
	EventDirector.set_active_event_gfx("map_object", 12, "obj_0C.png", 0)
	await ScreenFX.fade_screen_tint(7, 48, 48, 48)
	AudioDirector.set_bgm_tempo_index(2)
	AudioDirector.set_bgm_reverb(4, 4)
	await MenuStack.show_message("SUPERVISOR REPORT -\nSteve Huddle\n\n7/21 -\n   'Today the meeting with\nCorporate Executives really\nstressed me out. The\nconstant criticism wears on\nmy nerves like metal on the\npavement of my soul - I'm\njust sick of it.\"\n\n            -----\n\n8/15 -\n   'There's a very strange\nmood in the plant today.\nEveryone seems depressed\nand no one talked during\nbreak. 8 employees went\nhome sick including 2\nsupervisors. Oh well, I\nfeel fine.\"\n\n           ----\n\n8/27 -\n   'I feel awful. My skin\nkeeps itching and the\nnausea is overwhelming. I\nneed to find a quiet place\nto continue my work. I keep\nhearing screams, and the\nsmell of decay...\nI need to get out.\"", 3)
	await MenuStack.show_message("            -----\n8/? -\n   'What's... happening...\nto ME? -\nTheY locked DOOrs!\n\n   Must get out -\n\n                 GET OUT...\n\n\n           ....!", 3)
	ScreenFX.set_screen_tint(6, 128, 128, 128)
	await ScreenFX.fade_screen_tint(1, 72, 152, 80)
	AudioDirector.play_bgm(8)
	AudioDirector.set_bgm_tempo_index(10)
	AudioDirector.set_bgm_reverb(4, 1)

func run_event_022_id_044_p0() -> void:
	pass

func run_event_022_id_044_p1() -> void:
	pass

func run_event_023_id_045_p0() -> void:
	await MenuStack.show_message("Enter the TOOL ROOM?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(63, 10)
			await GameMain.change_map(5, Vector2i(55, 61), 0)
			return
		_:
			pass

func run_event_024_id_046_p0() -> void:
	await PartyCaterpillar.move_party_to(Vector2i(32, 49))
	GameRegistry.revive_and_restore_party()
	await PartyCaterpillar.move_party_to(Vector2i(32, 62))
	await EventDirector.call_map_event(22, 1)

func run_event_025_id_047_p0() -> void:
	await ScreenFX.flash_screen()
	await EventDirector.move_active_event_to(Vector2i(25, 57), 16)

func run_event_025_id_047_p1() -> void:
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.move_active_event_to(Vector2i(25, 56), 16)
	EventDirector.set_active_event_dir(0)
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(369, true)
	AudioDirector.play_bgm(8)
	await EventDirector.call_map_event(47, 9)

func run_event_025_id_047_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(24, 56), 16)
	EventDirector.set_active_event_dir(1)
	await MenuStack.show_message("Molder:\n  I guess he was over ex-\nposed to the contamination.", 0)
	await MenuStack.show_message("Scurvy:\n  I have to find the source\nof that poison before more\npeople fall victim to its\nhorrendously mutagenic\neffects.", 0)
	await EventDirector.call_map_event(49, 5)

func run_event_025_id_047_p3() -> void:
	EventDirector.set_active_event_dir(0)
	await EventDirector.call_map_event(49, 4)

func run_event_025_id_047_p4() -> void:
	await MenuStack.show_message("Man:\n   Thanks for finding my\npartner.  I guess I should\nintroduce myself.\n My name is Molder and this\nis my partner Scurvy. We're\nF.B.I agents.", 0)
	AudioDirector.play_bgm(12)
	AudioDirector.set_bgm_tempo_index(14)
	await MenuStack.show_message("Tim:\n   WOW!", 0)

func run_event_025_id_047_p5() -> void:
	await MenuStack.show_message("Man:\n  Have you seen my partner?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Man:\n  Please tell her to come\nquickly!", 0)
			return
		_:
			pass

func run_event_025_id_047_p6() -> void:
	await MenuStack.show_message("Man:\n I need to get my partner's\nopinion on that. If you see\na red-haired woman, tell\nher to meet me here.", 0)

func run_event_025_id_047_p7() -> void:
	await MenuStack.show_message("Man:\n  There is some seriously\nbizarre stuff going on\nhere.\n  Look at that.", 0)
	EventDirector.set_active_event_dir(3)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(329, true)
	await EventDirector.call_map_event(48, 2)

func run_event_025_id_047_p8() -> void:
	pass

func run_event_026_id_048_p0() -> void:
	pass

func run_event_026_id_048_p1() -> void:
	pass

func run_event_026_id_048_p2() -> void:
	EventDirector.set_active_event_dir(2)
	AudioDirector.play_bgm(4)
	AudioDirector.set_bgm_tempo_index(8)
	await MenuStack.show_message("Plant Manager:\n  How did you know about\nthat?\nTim:\n  I uhhh...\n\nPlant Manager:\n  It doesn't matter...\nThe Device is...    ummm...\n It's ummm...\n              ...it's g-", 0)
	await ScreenFX.wait_psx_frames(7)
	await MenuStack.show_message("...gone...\n             ...uhhhg...\n...No...        not again-", 0)
	AudioDirector.play_sfx(65, 8)
	EventDirector.set_active_event_gfx("builtin_char", 30, "char_builtin_1E.png", 3)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(54, 10)
	EventDirector.turn_active_event(1)
	AudioDirector.play_sfx(55, 10)
	EventDirector.turn_active_event(-1)
	AudioDirector.play_sfx(45, 8)
	EventDirector.set_active_event_gfx("map_object", 78, "obj_4E_p1.png", 1)
	await EventDirector.call_map_event(47, 7)

func run_event_026_id_048_p3() -> void:
	AudioDirector.play_sfx(26, 11)
	await EventDirector.move_active_event_to(Vector2i(25, 61), 16)
	await EventDirector.move_active_event_to(Vector2i(25, 56), 16)
	await EventDirector.call_map_event(47, 6)

func run_event_026_id_048_p4() -> void:
	await MenuStack.show_message("Plant Manager:\n  Thanks! Man, I'm getting\nout of here!\nTim:\n  Where are you going?\n\nPlant Manager:\n  I don't know...\n                 ...Mexico?", 0)
	await EventDirector.call_map_event(48, 6)

func run_event_026_id_048_p5() -> void:
	await MenuStack.show_message("Use Antidote?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.add_item(77, -1)
			AudioDirector.play_sfx(65, 9)
			await ScreenFX.wait_psx_frames(20)
			AudioDirector.play_sfx(76, 10)
			GameRegistry.set_switch(338, true)
			await EventDirector.call_map_event(48, 5)
			return
		_:
			pass

func run_event_026_id_048_p6() -> void:
	await MenuStack.show_message("...Uugghh...", 2)

func run_event_026_id_048_p7() -> void:
	AudioDirector.play_sfx(54, 10)
	EventDirector.turn_active_event(1)
	AudioDirector.play_sfx(55, 10)
	EventDirector.turn_active_event(-1)
	AudioDirector.play_sfx(54, 10)
	EventDirector.turn_active_event(1)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(47, 3)

func run_event_026_id_048_p8() -> void:
	pass

func run_event_027_id_049_p0() -> void:
	await EventDirector.move_active_event_to(Vector2i(25, 57), 16)
	await EventDirector.call_map_event(47, 8)

func run_event_027_id_049_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(25, 56), 16)
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(369, true)
	await EventDirector.call_map_event(49, 6)

func run_event_027_id_049_p2() -> void:
	await ScreenFX.flash_screen()
	EventDirector.set_active_event_dir(0)
	await EventDirector.move_active_event_to(Vector2i(25, 60), 16)
	await EventDirector.move_active_event_to(Vector2i(25, 58), 16)
	PartyCaterpillar.set_leader_facing(0)
	await MenuStack.show_message("Scurvy:\n  STOP! FEDERAL AGENTS!\n\n I'm sorry, but we need to\nask you some questions.", 0)
	await MenuStack.show_message("Tim:\n  Yeah! Like, what about\nthe 'Device?\"", 0)
	AudioDirector.play_bgm(0)
	await ScreenFX.wait_psx_frames(20)
	await EventDirector.call_map_event(48, 7)

func run_event_027_id_049_p3() -> void:
	await MenuStack.show_message("Scurvy:\n  Molder thinks that blob\nis intelligent. Does it\nlook intelligent to you?", 0)

func run_event_027_id_049_p4() -> void:
	await MenuStack.show_message("Scurvy:\n  Where's Molder?", 0)

func run_event_027_id_049_p5() -> void:
	pass

func run_event_028_id_050_p0() -> void:
	await MenuStack.show_message("Ewwww...", 1)

func run_event_028_id_050_p1() -> void:
	pass

func run_event_029_id_053_p0() -> void:
	pass

func run_event_029_id_053_p1() -> void:
	pass

func run_event_030_id_054_p0() -> void:
	pass

func run_event_030_id_054_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	GameRegistry.revive_and_restore_party()

func run_event_031_id_056_p0() -> void:
	pass

func run_event_032_id_057_p0() -> void:
	await MenuStack.show_message(" 'Trans-dimesional Worm-\n   holes for Dummies\"", 4)

func run_event_033_id_058_p0() -> void:
	await MenuStack.show_message(" 'How to Create Portals in\nthe Fabric of Space Using 5\nOrdinary Household Objects\nand 1 Hypothetical Device\"", 4)

func run_event_034_id_060_p0() -> void:
	await MenuStack.show_message("Thank you!", 2)

func run_event_034_id_060_p1() -> void:
	await MenuStack.show_message("Use Antidote?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.add_item(77, -1)
			AudioDirector.play_sfx(65, 9)
			await ScreenFX.wait_psx_frames(20)
			AudioDirector.play_sfx(76, 10)
			GameRegistry.set_switch(498, true)
			await EventDirector.call_map_event(60, 3)
			return
		_:
			pass

func run_event_034_id_060_p2() -> void:
	await MenuStack.show_message("...Uugghh...", 2)

func run_event_035_id_061_p0() -> void:
	await MenuStack.show_message("Thank you!", 2)

func run_event_035_id_061_p1() -> void:
	await MenuStack.show_message("Use Antidote?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.add_item(77, -1)
			AudioDirector.play_sfx(65, 9)
			await ScreenFX.wait_psx_frames(20)
			AudioDirector.play_sfx(76, 10)
			GameRegistry.set_switch(77, true)
			await EventDirector.call_map_event(61, 3)
			return
		_:
			pass

func run_event_035_id_061_p2() -> void:
	await MenuStack.show_message("...Uugghh...", 2)

func run_event_036_id_062_p0() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Play a game", "Exit"])
	match _branch_0:
		0:
			AudioDirector.play_bgm(25)
			await MenuStack.open_shop([2, 14, 57, 139, 30, 86, 87, 56], false)
			AudioDirector.play_bgm(8)
			return
		1:
			await EventDirector.call_map_event(75, 3)
			return
		_:
			pass

func run_event_036_id_062_p1() -> void:
	await MenuStack.show_message("Crib Keeper:\n  Welcome to my crib.\nHow can I help you?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Play a game", "Exit"])
	match _branch_0:
		0:
			AudioDirector.play_bgm(25)
			await MenuStack.open_shop([2, 14, 57, 39, 30, 86, 87, 56], false)
			AudioDirector.play_bgm(8)
			return
		1:
			await EventDirector.call_map_event(75, 3)
			return
		_:
			pass

func run_event_036_id_062_p2() -> void:
	await MenuStack.show_message("Use Antidote?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.add_item(77, -1)
			AudioDirector.play_sfx(65, 9)
			await ScreenFX.wait_psx_frames(20)
			AudioDirector.play_sfx(76, 10)
			GameRegistry.set_switch(363, true)
			EventDirector.set_active_event_gfx("builtin_char", 19, "char_builtin_13.png", 1)
			await MenuStack.show_message("Crib Keeper:\n  Thank you for curing me!", 0)
			return
		_:
			pass

func run_event_036_id_062_p3() -> void:
	await MenuStack.show_message("Help me!", 2)

func run_event_037_id_063_p0() -> void:
	GameRegistry.set_switch(401, false)
	await GameMain.change_map(11, Vector2i(51, 37), 0)

func run_event_038_id_066_p0() -> void:
	pass

func run_event_039_id_067_p0() -> void:
	await MenuStack.show_message("\n   Old vending machine", 4)
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([92, 93, 99, 94, 98, 95, 96, 97], false)
	AudioDirector.play_bgm(4)

func run_event_040_id_069_p0() -> void:
	PartyCaterpillar.set_leader_facing(2)
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(401, true)
	await GameMain.change_map(6, Vector2i(37, 58), 0)

func run_event_041_id_075_p0() -> void:
	await MenuStack.show_message("Crib Keeper:\n  OK! The game is called:\n'Find the Keys for My Crib\"\n It's simple.\nJust go around the place\nlooking for keys.\nI'll give you a hint:\nThey're numbered 1 to 6 and\nthey're hidden.", 0)
	await MenuStack.show_message(" The only rule is that you\nmust keep whatever you find\nbehind the locked gates.\n But here's the best part:\nIt's free!!\nThat's right, it won't cost\nyou anything to play!\n\n         Except perhaps...\n            ...your lives.\n\n\n\n    AAHA HA HA HA HA HA!", 0)

func run_event_041_id_075_p1() -> void:
	await MenuStack.show_message("You found:", 0)
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_3(33, 33)
			match _branch_1:
				0:
					AudioDirector.play_sfx(46, 10)
					await MenuStack.show_message("A Grease Visor!", 0)
					GameRegistry.add_item(13, 1)
					return
				1:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Trash", 0)
					GameRegistry.add_item(134, 1)
					return
				_:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Nutrients!", 0)
					GameRegistry.add_item(8, 1)
					return
		1:
			AudioDirector.play_sfx(30, 13)
			await MenuStack.show_message("Doritos", 0)
			GameRegistry.add_item(38, 1)
			return
		_:
			AudioDirector.play_sfx(76, 7)
			await MenuStack.show_message("Decroded red gloves", 0)
			GameRegistry.add_item(45, 1)

func run_event_041_id_075_p2() -> void:
	await MenuStack.show_message("\n     HALLWAYS of NSK", 4)
	GameRegistry.set_switch(112, false)

func run_event_042_id_078_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(41, 59), 0)

func run_event_043_id_079_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(40, 59), 0)

func run_event_044_id_081_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(33, 59), 0)

func run_event_045_id_084_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(29, 59), 0)

func run_event_046_id_087_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(17, 59), 0)

func run_event_047_id_094_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(5, 59), 0)

func run_event_048_id_095_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(44, 33), 0)

func run_event_049_id_055_p0() -> void:
	pass

func run_event_049_id_055_p1() -> void:
	await EventDirector.call_map_event(75, 2)

func run_event_050_id_072_p0() -> void:
	pass

func run_event_050_id_072_p1() -> void:
	await EventDirector.call_map_event(75, 2)

func run_event_051_id_072_p0() -> void:
	pass

func run_event_051_id_072_p1() -> void:
	await MenuStack.show_message("You found a grimy, heavily-\nused Broom!", 0)
	AudioDirector.play_sfx(30, 13)
	GameRegistry.add_item(105, 1)

func run_event_052_id_072_p0() -> void:
	pass

func run_event_052_id_072_p1() -> void:
	await EventDirector.call_map_event(75, 2)

func run_event_053_id_057_p0() -> void:
	pass

func run_event_053_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(65, -1)

func run_event_054_id_057_p0() -> void:
	pass

func run_event_054_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(66, -1)

func run_event_055_id_057_p0() -> void:
	pass

func run_event_055_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(67, -1)

func run_event_056_id_057_p0() -> void:
	pass

func run_event_056_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(68, -1)

func run_event_057_id_057_p0() -> void:
	pass

func run_event_057_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(69, -1)

func run_event_058_id_057_p0() -> void:
	pass

func run_event_058_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(70, -1)

func run_event_059_id_057_p0() -> void:
	pass

func run_event_059_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	AudioDirector.play_bgm(20)
	await MenuStack.show_message("You got the 'HEAT-TREAT\nOVER-ALLS\"!!\n\nAt last, you can don the\narmor of a WARRIOR!", 0)
	GameRegistry.add_item(64, 1)

func run_event_060_id_057_p0() -> void:
	pass

func run_event_060_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You got the:\n   'Shipping & Receiving\n        Office Key\"!!", 0)
	GameRegistry.add_item(46, 1)

func run_event_061_id_090_p0() -> void:
	pass

func run_event_061_id_090_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found 'Crib Key #6\"!", 0)
	GameRegistry.add_item(70, 1)

func run_event_062_id_006_p0() -> void:
	pass

func run_event_062_id_006_p1() -> void:
	await EventDirector.call_map_event(75, 2)

func run_event_063_id_070_p0() -> void:
	pass

func run_event_063_id_070_p1() -> void:
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([27, 2, 27], 2, false)

func run_event_064_id_057_p0() -> void:
	pass

func run_event_064_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You got the:\n    'No-slip Shoes\"!!\n\nWith these equipped, your\nenemies will tremble!\n\nAlso, you will be able to\nwalk over slippery floors!", 0)
	GameRegistry.add_item(24, 1)

func run_event_065_id_057_p0() -> void:
	pass

func run_event_065_id_057_p1() -> void:
	await MenuStack.show_message("Avoiding Awkward Encounters\n- Keys to Navigating\nConflict in the Workplace", 4)
	await MenuStack.show_message("Will you read this manual?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			EventDirector.set_active_event_gfx("map_object", 12, "obj_0C_p2.png", 2)
			AudioDirector.play_bgm(29)
			AudioDirector.set_bgm_tempo_index(12)
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			await ScreenFX.wait_psx_frames(40)
			await ScreenFX.fade_screen_tint(7, 72, 152, 80)
			ScreenFX.set_screen_tint(6, 128, 128, 128)
			AudioDirector.play_bgm(8)
			AudioDirector.set_bgm_tempo_index(10)
			await ScreenFX.play_screen_effect(3, 76, 0, 0)
			await MenuStack.show_message("You learned -\n         SIDESTEP!", 0)
			GameRegistry.learn_magic(1, 51)
			return
		_:
			pass

func run_event_066_id_016_p0() -> void:
	pass

func run_event_066_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found:\n  a Sturdy Leather Belt!\n\nThis accessory will enhance\nyour AGILITY and prevent\naccidental depantsings.", 0)
	GameRegistry.add_item(100, 1)

func run_event_067_id_006_p0() -> void:
	pass

func run_event_067_id_006_p1() -> void:
	await MenuStack.show_message("You found a HAZMAT suit!", 0)
	AudioDirector.play_sfx(76, 7)
	GameRegistry.add_item(89, 1)

func run_event_068_id_035_p0() -> void:
	pass

func run_event_068_id_035_p1() -> void:
	await ScreenFX.play_screen_effect(5, 76, 0, 0)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	GameRegistry.cure_party_status()
	GameRegistry.change_party_hp(1000)
	GameRegistry.change_party_mp(1000)

func run_event_069_id_072_p0() -> void:
	pass

func run_event_069_id_072_p1() -> void:
	await EventDirector.call_map_event(75, 2)

func run_event_070_id_072_p0() -> void:
	pass

func run_event_070_id_072_p1() -> void:
	await EventDirector.call_map_event(75, 2)

func run_event_071_id_055_p0() -> void:
	pass

func run_event_071_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	GameRegistry.revive_and_restore_party()

func run_event_072_id_055_p0() -> void:
	pass

func run_event_072_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	GameRegistry.revive_and_restore_party()

func run_event_073_id_055_p0() -> void:
	pass

func run_event_073_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	GameRegistry.revive_and_restore_party()

func run_event_074_id_055_p0() -> void:
	pass

func run_event_074_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	GameRegistry.revive_and_restore_party()

func run_event_075_id_055_p0() -> void:
	pass

func run_event_075_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	GameRegistry.revive_and_restore_party()

func run_event_076_id_055_p0() -> void:
	pass

func run_event_076_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	GameRegistry.revive_and_restore_party()

func run_event_077_id_011_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_077_id_011_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_078_id_011_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_078_id_011_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_079_id_011_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_079_id_011_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_080_id_011_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_080_id_011_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	await GameMain.change_map(9, Vector2i(1, 56), 0)

func run_event_081_id_084_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(29, 59), 0)

func run_event_082_id_084_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(29, 59), 0)

func run_event_083_id_094_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(5, 59), 0)

func run_event_084_id_094_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(5, 59), 0)

func run_event_085_id_079_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(40, 59), 0)

func run_event_086_id_078_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(41, 59), 0)

func run_event_087_id_095_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(44, 33), 0)

func run_event_088_id_095_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(44, 33), 0)

func run_event_089_id_040_p0() -> void:
	await GameMain.change_map(12, Vector2i(63, 50), 0)

func run_event_090_id_040_p0() -> void:
	await GameMain.change_map(12, Vector2i(63, 50), 0)

func run_event_091_id_040_p0() -> void:
	await GameMain.change_map(12, Vector2i(63, 50), 0)

func run_event_092_id_040_p0() -> void:
	await GameMain.change_map(12, Vector2i(63, 50), 0)

func run_event_093_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(1, 52), 0)

func run_event_094_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(1, 52), 0)

func run_event_095_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(1, 52), 0)

func run_event_096_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(1, 52), 0)

func run_event_097_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(1, 52), 0)
