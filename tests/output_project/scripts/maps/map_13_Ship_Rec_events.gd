extends Node2D
## Generated PS1 RPG Maker map script for Map 13: Ship. & Rec.

@export var map_id: int = 13
@export var map_name: String = "Ship. & Rec."
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 8
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 13, "map_name": "Ship. & Rec.", "rate": 9, "battle_bg_id": 0, "monster_ids": [29, 22, 41, 7, 6, 24, 4, 25], "monster_names": ["Brute NSKer", "Golden Bat", "H.T. Gnome", "Blue Polyrex", "ChevronGreen", "The 'SMELL\"", "P-3 Box", "The 'NOISE\""], "raw": [9, 31, 1, 6, 0, 29, 22, 41, 0, 0, 0, 0, 7, 6, 24, 4, 4, 29, 24, 25, 22, 41, 0, 0, 0, 5, 17, 24, 1, 9, 29, 25, 41, 0, 0, 0, 0, 0, 3, 13, 24, 2, 2, 19, 24, 32, 41, 0, 0, 0, 0, 5, 12, 28, 1, 3, 29, 41]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "hero_in_party", "hero_id": 2}, {"type": "hero_in_party", "hero_id": 3}, {"type": "switch_off", "switch_id": 155}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 162}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [], "func_name": "run_intro_p2"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 47, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 153}], "func_name": "run_event_000_id_000_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p2"}]}, {"event_index": 1, "event_id": 1, "x": 48, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 109, "sprite_file": "obj_6D_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 109, "sprite_file": "obj_6D_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 109, "sprite_file": "obj_6D_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 153}], "func_name": "run_event_001_id_001_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 109, "sprite_file": "obj_6D_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p3"}]}, {"event_index": 2, "event_id": 2, "x": 64, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p1"}]}, {"event_index": 3, "event_id": 7, "x": 48, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_007_p0"}]}, {"event_index": 4, "event_id": 8, "x": 54, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 387}], "func_name": "run_event_004_id_008_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_008_p1"}]}, {"event_index": 5, "event_id": 9, "x": 48, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 155}], "func_name": "run_event_005_id_009_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 154}], "func_name": "run_event_005_id_009_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_009_p2"}]}, {"event_index": 6, "event_id": 10, "x": 48, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 154}, {"type": "has_item", "item_id": 137}], "func_name": "run_event_006_id_010_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 4}], "func_name": "run_event_006_id_010_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 2}, {"type": "hero_in_party", "hero_id": 3}], "func_name": "run_event_006_id_010_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_010_p3"}]}, {"event_index": 7, "event_id": 11, "x": 63, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 49, "trigger_dir_mask": 48, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 158}], "func_name": "run_event_007_id_011_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_011_p1"}]}, {"event_index": 8, "event_id": 14, "x": 56, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 68, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 46, "conditions": [{"type": "has_item", "item_id": 46}], "func_name": "run_event_008_id_014_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 68, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 1, "conditions": [], "func_name": "run_event_008_id_014_p1"}]}, {"event_index": 9, "event_id": 15, "x": 58, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_015_p0"}]}, {"event_index": 10, "event_id": 16, "x": 54, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 387}], "func_name": "run_event_010_id_016_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_016_p1"}]}, {"event_index": 11, "event_id": 17, "x": 58, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_017_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_017_p1"}]}, {"event_index": 12, "event_id": 22, "x": 61, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 98, "trigger_dir_mask": 96, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_022_p0"}]}, {"event_index": 13, "event_id": 23, "x": 60, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 98, "trigger_dir_mask": 96, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_023_p0"}]}, {"event_index": 14, "event_id": 24, "x": 56, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 50, "trigger_dir_mask": 48, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_024_p0"}]}, {"event_index": 15, "event_id": 25, "x": 57, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 50, "trigger_dir_mask": 48, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_025_p0"}]}, {"event_index": 16, "event_id": 26, "x": 58, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_026_p0"}]}, {"event_index": 17, "event_id": 27, "x": 46, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 114, "trigger_dir_mask": 112, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_027_p0"}]}, {"event_index": 18, "event_id": 29, "x": 48, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 106, "trigger_dir_mask": 104, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 193}], "func_name": "run_event_018_id_029_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_029_p1"}]}, {"event_index": 19, "event_id": 30, "x": 56, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 58, "trigger_dir_mask": 56, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_030_p0"}]}, {"event_index": 20, "event_id": 31, "x": 53, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 26, "trigger_dir_mask": 24, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_031_p0"}]}, {"event_index": 21, "event_id": 32, "x": 54, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 98, "trigger_dir_mask": 96, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_032_p0"}]}, {"event_index": 22, "event_id": 33, "x": 53, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 26, "trigger_dir_mask": 24, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 61}], "func_name": "run_event_022_id_033_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_033_p1"}]}, {"event_index": 23, "event_id": 34, "x": 47, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 50, "trigger_dir_mask": 48, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_034_p0"}]}, {"event_index": 24, "event_id": 35, "x": 50, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 114, "trigger_dir_mask": 112, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_035_p0"}]}, {"event_index": 25, "event_id": 36, "x": 52, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 98, "trigger_dir_mask": 96, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_036_p0"}]}, {"event_index": 26, "event_id": 37, "x": 48, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 98, "trigger_dir_mask": 96, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_037_p0"}]}, {"event_index": 27, "event_id": 38, "x": 45, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 3, "sprite_file": "obj_03_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 154}], "func_name": "run_event_027_id_038_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 2, "sprite_file": "obj_02.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 2}, {"type": "hero_in_party", "hero_id": 3}], "func_name": "run_event_027_id_038_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 2, "sprite_file": "obj_02.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_038_p2"}]}, {"event_index": 28, "event_id": 39, "x": 45, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_028_id_039_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 67}], "func_name": "run_event_028_id_039_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_039_p2"}]}, {"event_index": 29, "event_id": 40, "x": 49, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 29, "conditions": [{"type": "has_item", "item_id": 29}], "func_name": "run_event_029_id_040_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_040_p1"}]}, {"event_index": 30, "event_id": 41, "x": 64, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_041_p0"}]}, {"event_index": 31, "event_id": 43, "x": 50, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_043_p0"}]}, {"event_index": 32, "event_id": 45, "x": 56, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_045_p0"}]}, {"event_index": 33, "event_id": 46, "x": 54, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_046_p0"}]}, {"event_index": 34, "event_id": 49, "x": 46, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_049_p0"}]}, {"event_index": 35, "event_id": 50, "x": 57, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 192}], "func_name": "run_event_035_id_050_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_050_p1"}]}, {"event_index": 36, "event_id": 2, "x": 49, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 193}], "func_name": "run_event_036_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_036_id_002_p1"}]}, {"event_index": 37, "event_id": 14, "x": 60, "y": 60, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 184}], "func_name": "run_event_037_id_014_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_014_p1"}]}, {"event_index": 38, "event_id": 34, "x": 45, "y": 36, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 128}], "func_name": "run_event_038_id_034_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 250, "conditions": [], "func_name": "run_event_038_id_034_p1"}]}, {"event_index": 39, "event_id": 34, "x": 45, "y": 35, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 130}], "func_name": "run_event_039_id_034_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 250, "conditions": [], "func_name": "run_event_039_id_034_p1"}]}, {"event_index": 40, "event_id": 34, "x": 45, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 153}], "func_name": "run_event_040_id_034_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 250, "conditions": [], "func_name": "run_event_040_id_034_p1"}]}, {"event_index": 41, "event_id": 34, "x": 45, "y": 33, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_041_id_034_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 250, "conditions": [], "func_name": "run_event_041_id_034_p1"}]}, {"event_index": 42, "event_id": 39, "x": 45, "y": 32, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 154}], "func_name": "run_event_042_id_039_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_039_p1"}]}, {"event_index": 43, "event_id": 6, "x": 51, "y": 59, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_043_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_006_p1"}]}, {"event_index": 44, "event_id": 20, "x": 60, "y": 43, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 11, "sprite_file": "obj_0B_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 203}], "func_name": "run_event_044_id_020_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 12, "sprite_file": "obj_0C_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_020_p1"}]}, {"event_index": 45, "event_id": 40, "x": 56, "y": 25, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 18}], "func_name": "run_event_045_id_040_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_040_p1"}]}, {"event_index": 46, "event_id": 72, "x": 63, "y": 44, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 47}], "func_name": "run_event_046_id_072_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_072_p1"}]}, {"event_index": 47, "event_id": 10, "x": 47, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 154}, {"type": "has_item", "item_id": 137}], "func_name": "run_event_047_id_010_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 4}], "func_name": "run_event_047_id_010_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 2}, {"type": "hero_in_party", "hero_id": 3}], "func_name": "run_event_047_id_010_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_010_p3"}]}, {"event_index": 48, "event_id": 44, "x": 64, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_044_p0"}]}, {"event_index": 49, "event_id": 44, "x": 64, "y": 27, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_044_p0"}]}, {"event_index": 50, "event_id": 44, "x": 64, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_044_p0"}]}, {"event_index": 51, "event_id": 2, "x": 64, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}], "func_name": "run_event_051_id_002_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_002_p1"}]}, {"event_index": 52, "event_id": 2, "x": 64, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}], "func_name": "run_event_052_id_002_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_002_p1"}]}, {"event_index": 53, "event_id": 2, "x": 64, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}], "func_name": "run_event_053_id_002_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_002_p1"}]}, {"event_index": 54, "event_id": 2, "x": 64, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}], "func_name": "run_event_054_id_002_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_002_p1"}]}]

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
	await EventDirector.call_map_event(17, 2)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 128, 104, 104)
	await EventDirector.call_map_event(17, 1)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(1, 128, 104, 104)

func run_event_000_id_000_p0() -> void:
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 110, "obj_6E_p1.png", 1)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(42, 11)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 108, "obj_6C_p1.png", 1)
	await EventDirector.call_map_event(1, 4)

func run_event_000_id_000_p1() -> void:
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 110, "obj_6E_p1.png", 1)
	await EventDirector.call_map_event(1, 2)

func run_event_000_id_000_p2() -> void:
	pass

func run_event_001_id_001_p0() -> void:
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(5, 6)
	GameRegistry.add_item(137, -1)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +50!", 0)
	GameRegistry.give_party_exp(50)

func run_event_001_id_001_p1() -> void:
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 111, "obj_6F_p1.png", 1)
	await EventDirector.call_map_event(0, 3)

func run_event_001_id_001_p2() -> void:
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 111, "obj_6F_p1.png", 1)
	await EventDirector.call_map_event(9, 1)

func run_event_001_id_001_p3() -> void:
	pass

func run_event_002_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)

func run_event_002_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)

func run_event_003_id_007_p0() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Help!", 2)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("James:\n   It sounded like that cry\nfor help came from the\nCRAM-A-LOT.\n   Maybe we should check it\nout.", 0)

func run_event_004_id_008_p0() -> void:
	pass

func run_event_004_id_008_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(54, 22), 0)
	GameRegistry.set_switch(387, true)

func run_event_005_id_009_p0() -> void:
	GameRegistry.add_hero_by_id(4)

func run_event_005_id_009_p1() -> void:
	AudioDirector.play_sfx(36, 11)
	GameRegistry.revive_and_restore_party()
	await EventDirector.move_active_event_to(Vector2i(48, 57), 16)
	AudioDirector.play_sfx(70, 10)
	await PartyCaterpillar.move_party_to(Vector2i(45, 57))
	await PartyCaterpillar.move_party_to(Vector2i(47, 57))
	await MenuStack.show_message("Craig:\n   Hey Tim.  Hey James.\nHey Colby.  What's up?", 0)
	await MenuStack.show_message("GASP!", 1)
	await MenuStack.show_message("James:\n  You're just a half-a-body\nguy!\nCraig:\n   Well I was partially\ncrushed.\nColby:\n   That'll do it.\n\nTim:\n   Wanna join our party?\n\nhalf-a-Craig:\n   Sure.\nHey, I'm so small I could\nfit in your inventory.\n\n\nTim, James, Colby:\n   HA HA HA HA HA HA HA-\n\nTim:\n   Let's go.", 0)
	GameRegistry.add_item(72, 1)
	AudioDirector.play_bgm(22)
	await MenuStack.show_message("\nCraig has joined the party!", 0)
	GameRegistry.set_switch(155, true)
	await EventDirector.call_map_event(9, 3)

func run_event_005_id_009_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(48, 54), 16)
	GameRegistry.set_switch(154, true)
	await EventDirector.call_map_event(9, 2)

func run_event_006_id_010_p0() -> void:
	await MenuStack.show_message("Crush Cardboard?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(1, 3)
			return
		_:
			pass

func run_event_006_id_010_p1() -> void:
	pass

func run_event_006_id_010_p2() -> void:
	await MenuStack.show_message("Tim:\n   Hello?\n\nCraig:\n   It's me... Craig!\n\nTim:\n   What are you doing in\nthere?\nCraig:\n   Well, I'm not 'scooping\nthe loop!\"\nHelp me get out of here!\n\n\nTim:\n   Hey, you can't be in\nthere...\n... you're not corrugated!\n\n\nCraig:\n   OK, enough with the lame\njokes, Tim, I can't feel my\nlower extremities!\n\n\nTim:\n   How do you suggest we go\nabout this?\nCraig:\n   You'll have to eject me\nlike a bale!  HURRY!!\nJames:\n  Wait Tim, you can't eject\na bale standing THERE!", 0)
	await MenuStack.show_message("Tim:\n   RIGHT!\nYou should never 'eject a\nbale onto a person!\"", 0)
	GameRegistry.set_switch(153, true)

func run_event_006_id_010_p3() -> void:
	pass

func run_event_007_id_011_p0() -> void:
	await GameMain.change_map(15, Vector2i(37, 41), 0)

func run_event_007_id_011_p1() -> void:
	pass

func run_event_008_id_014_p0() -> void:
	GameRegistry.set_switch(192, true)
	await EventDirector.call_map_event(50, 2)

func run_event_008_id_014_p1() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(10)
	match _branch_0:
		0:
			AudioDirector.play_sfx(71, 8)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(71, 7)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(62, 11)
			await MenuStack.show_message("It's still locked.", 0)
			return
		_:
			AudioDirector.play_sfx(71, 8)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(71, 7)
			await ScreenFX.wait_psx_frames(5)
			await EventDirector.call_map_event(14, 2)

func run_event_009_id_015_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(13, Vector2i(56, 57), 0)

func run_event_010_id_016_p0() -> void:
	pass

func run_event_010_id_016_p1() -> void:
	pass

func run_event_011_id_017_p0() -> void:
	await MenuStack.show_message("\n   SHIPPING & RECEIVING", 4)
	await EventDirector.call_map_event(7, 1)

func run_event_011_id_017_p1() -> void:
	await MenuStack.show_message("\n   SHIPPING & RECEIVING", 4)
	GameRegistry.set_switch(162, false)

func run_event_012_id_022_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(61, 39), 0)
	GameRegistry.set_switch(61, false)

func run_event_013_id_023_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(60, 38), 0)

func run_event_014_id_024_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(55, 32), 0)

func run_event_015_id_025_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(56, 33), 0)

func run_event_016_id_026_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(59, 34), 0)

func run_event_017_id_027_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(46, 29), 0)

func run_event_018_id_029_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(49, 34), 0)

func run_event_018_id_029_p1() -> void:
	pass

func run_event_019_id_030_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(55, 38), 0)

func run_event_020_id_031_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(52, 41), 0)

func run_event_021_id_032_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(54, 35), 0)

func run_event_022_id_033_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(52, 36), 0)
	GameRegistry.set_switch(61, false)

func run_event_022_id_033_p1() -> void:
	pass

func run_event_023_id_034_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(47, 38), 0)

func run_event_024_id_035_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(50, 38), 0)

func run_event_025_id_036_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(52, 35), 0)
	GameRegistry.set_switch(61, true)

func run_event_026_id_037_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(48, 31), 0)

func run_event_027_id_038_p0() -> void:
	pass

func run_event_027_id_038_p1() -> void:
	AudioDirector.play_sfx(58, 10)
	EventDirector.set_active_event_gfx("map_object", 3, "obj_03_p1.png", 1)
	AudioDirector.play_sfx(8, 6)
	await EventDirector.call_map_event(0, 2)

func run_event_027_id_038_p2() -> void:
	pass

func run_event_028_id_039_p0() -> void:
	pass

func run_event_028_id_039_p1() -> void:
	pass

func run_event_028_id_039_p2() -> void:
	await MenuStack.show_message("Tim:\n   These buckets could be\nmoved if they weren't so\nheavy. If only I could\nremove some grease...", 0)

func run_event_029_id_040_p0() -> void:
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(47, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(47, 11)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("Look!\n You found 'Crib Key #4\"!\n\n\n      (snarfed it.)", 0)
	GameRegistry.add_item(68, 1)

func run_event_029_id_040_p1() -> void:
	await MenuStack.show_message("The barrel says:\n    'HIGH-COST GREASE\"\n\nIt appears to be special...", 0)
	GameRegistry.set_switch(208, true)

func run_event_030_id_041_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(1, 34), 0)

func run_event_031_id_043_p0() -> void:
	await MenuStack.show_message("Rummage for Red Mitts?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_3(25, 5)
			match _branch_1:
				0:
					AudioDirector.play_sfx(67, 10)
					await MenuStack.show_message("You found nothing but\nshredded rags,\nand broken dreams.\nAll this rummaging has made\nyou tired. (HP -2)", 0)
					GameRegistry.change_party_hp(-2)
					return
				1:
					AudioDirector.play_sfx(76, 10)
					await MenuStack.show_message("Red Mitts found!", 0)
					GameRegistry.add_item(15, 1)
					return
				_:
					AudioDirector.play_sfx(76, 10)
					await MenuStack.show_message("Red Mitts +5 found!", 0)
					GameRegistry.add_item(16, 1)
		_:
			pass

func run_event_032_id_045_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.open_save_menu()
			return
		_:
			pass

func run_event_033_id_046_p0() -> void:
	GameRegistry.set_switch(61, false)
	await GameMain.change_map(15, Vector2i(28, 41), 0)

func run_event_034_id_049_p0() -> void:
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(47, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(47, 11)

func run_event_035_id_050_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(13, Vector2i(58, 57), 0)

func run_event_035_id_050_p1() -> void:
	AudioDirector.play_sfx(63, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(63, 11)
	await MenuStack.show_message("This door is locked.\nIt says: 'Shipping &\n       Receiving Office\"", 0)

func run_event_036_id_002_p0() -> void:
	pass

func run_event_036_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(193, true)

func run_event_037_id_014_p0() -> void:
	pass

func run_event_037_id_014_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("In the drawer you found the\n'Palletizer Control Room\nAccess Code\"!!", 0)
	GameRegistry.add_item(47, 1)

func run_event_038_id_034_p0() -> void:
	pass

func run_event_038_id_034_p1() -> void:
	await EventDirector.call_map_event(49, 1)

func run_event_039_id_034_p0() -> void:
	pass

func run_event_039_id_034_p1() -> void:
	await EventDirector.call_map_event(49, 1)

func run_event_040_id_034_p0() -> void:
	pass

func run_event_040_id_034_p1() -> void:
	await EventDirector.call_map_event(49, 1)

func run_event_041_id_034_p0() -> void:
	pass

func run_event_041_id_034_p1() -> void:
	await MenuStack.run_battle([20, 20], 2, false)

func run_event_042_id_039_p0() -> void:
	pass

func run_event_042_id_039_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.revive_and_restore_party()
	await MenuStack.show_message("You found 'Crib Key #3\"!", 0)
	GameRegistry.add_item(67, 1)

func run_event_043_id_006_p0() -> void:
	pass

func run_event_043_id_006_p1() -> void:
	await MenuStack.show_message("You found a decroded pair\nof red gloves.", 0)
	AudioDirector.play_sfx(76, 7)
	GameRegistry.add_item(45, 1)

func run_event_044_id_020_p0() -> void:
	pass

func run_event_044_id_020_p1() -> void:
	await MenuStack.show_message("(HIGH-COST GREASE LOG BOOK)\n   This book inventories\nhigh-cost grease because\nhigh-cost grease is very\nspecial.", 0)
	GameRegistry.give_party_exp(20)
	AudioDirector.play_sfx(9, 11)
	await MenuStack.show_message("Whimsy gained: 20", 0)

func run_event_045_id_040_p0() -> void:
	pass

func run_event_045_id_040_p1() -> void:
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found the:\n  'Giganimous Blue Grease\n          Scoop\"!", 0)
	GameRegistry.add_item(29, 1)

func run_event_046_id_072_p0() -> void:
	pass

func run_event_046_id_072_p1() -> void:
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("You found:\n  A new Broom Handle Grip!", 0)
	GameRegistry.add_item(122, 1)

func run_event_047_id_010_p0() -> void:
	await MenuStack.show_message("Crush Cardboard?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(1, 3)
			return
		_:
			pass

func run_event_047_id_010_p1() -> void:
	pass

func run_event_047_id_010_p2() -> void:
	await MenuStack.show_message("Tim:\n   Hello?\n\nCraig:\n   It's me... Craig!\n\nTim:\n   What are you doing in\nthere?\nCraig:\n   Well, I'm not 'scooping\nthe loop!\"\nHelp me get out of here!\n\n\nTim:\n   Hey, you can't be in\nthere...\n... you're not corrugated!\n\n\nCraig:\n   OK, enough with the lame\njokes, Tim, I can't feel my\nlower extremities!\n\n\nTim:\n   How do you suggest we go\nabout this?\nCraig:\n   You'll have to eject me\nlike a bale!  HURRY!!\nJames:\n  Wait Tim, you can't eject\na bale standing THERE!", 0)
	await MenuStack.show_message("Tim:\n   RIGHT!\nYou should never 'eject a\nbale onto a person!\"", 0)
	GameRegistry.set_switch(153, true)

func run_event_047_id_010_p3() -> void:
	pass

func run_event_048_id_044_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(1, 34), 0)

func run_event_049_id_044_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(1, 34), 0)

func run_event_050_id_044_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(1, 34), 0)

func run_event_051_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)

func run_event_051_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)

func run_event_052_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)

func run_event_052_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)

func run_event_053_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)

func run_event_053_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)

func run_event_054_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)

func run_event_054_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	await GameMain.change_map(12, Vector2i(1, 50), 0)
