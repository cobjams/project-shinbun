extends Node2D
## Generated PS1 RPG Maker map script for Map 23: Nether NSK 4

@export var map_id: int = 23
@export var map_name: String = "Nether NSK 4"
@export var map_width: int = 40
@export var map_height: int = 65
@export var bgm_id: int = 24
@export var tileset_atlas: String = "tileset_rec_005.png"
@export var encounter_zone: Dictionary = {"sys_index": 21, "map_name": "Nether NSK 4", "rate": 12, "battle_bg_id": 0, "monster_ids": [3, 33, 4, 6, 2, 9, 11], "monster_names": ["Cut-Box", "Land Shark", "P-3 Box", "ChevronGreen", "Zombie Plant", "Griffin", "Mutant NSKer"], "raw": [0, 0, 0, 0, 0, 3, 33, 4, 6, 2, 0, 9, 11, 0, 0, 0, 0, 0, 3, 51, 13, 7, 5, 6, 11, 0, 0, 0, 0, 0, 0, 3, 0, 0, 5, 2, 33, 50, 13, 3, 19, 7, 24, 0, 0, 0, 0, 0, 3, 3, 48, 17, 2, 19, 7, 29, 0, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 335}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 336}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [], "func_name": "run_intro_p3"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 22, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 14, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 50, "conditions": [{"type": "has_item", "item_id": 50}], "func_name": "run_event_001_id_001_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p2"}]}, {"event_index": 2, "event_id": 2, "x": 25, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 24, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p1"}]}, {"event_index": 4, "event_id": 8, "x": 30, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_008_p0"}]}, {"event_index": 5, "event_id": 9, "x": 25, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_009_p0"}]}, {"event_index": 6, "event_id": 10, "x": 25, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 279}], "func_name": "run_event_006_id_010_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_010_p1"}]}, {"event_index": 7, "event_id": 11, "x": 25, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 279}], "func_name": "run_event_007_id_011_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_011_p1"}]}, {"event_index": 8, "event_id": 12, "x": 25, "y": 16, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 279}], "func_name": "run_event_008_id_012_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_012_p1"}]}, {"event_index": 9, "event_id": 13, "x": 25, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 279}], "func_name": "run_event_009_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_013_p1"}]}, {"event_index": 10, "event_id": 14, "x": 25, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 279}], "func_name": "run_event_010_id_014_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_014_p1"}]}, {"event_index": 11, "event_id": 15, "x": 25, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 279}], "func_name": "run_event_011_id_015_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_015_p1"}]}, {"event_index": 12, "event_id": 16, "x": 30, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_016_p0"}]}, {"event_index": 13, "event_id": 21, "x": 25, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_021_p0"}]}, {"event_index": 14, "event_id": 22, "x": 9, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_022_p0"}]}, {"event_index": 15, "event_id": 23, "x": 20, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_023_p0"}]}, {"event_index": 16, "event_id": 24, "x": 13, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_024_p0"}]}, {"event_index": 17, "event_id": 25, "x": 23, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 7, "sprite_file": "obj_07.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_025_p0"}]}, {"event_index": 18, "event_id": 26, "x": 21, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_026_p0"}]}, {"event_index": 19, "event_id": 27, "x": 14, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_027_p0"}]}, {"event_index": 20, "event_id": 28, "x": 15, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_028_p0"}]}, {"event_index": 21, "event_id": 29, "x": 12, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_029_p0"}]}, {"event_index": 22, "event_id": 30, "x": 12, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 280}], "func_name": "run_event_022_id_030_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_030_p1"}]}, {"event_index": 23, "event_id": 31, "x": 12, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 280}], "func_name": "run_event_023_id_031_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_031_p1"}]}, {"event_index": 24, "event_id": 32, "x": 12, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 280}], "func_name": "run_event_024_id_032_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_032_p1"}]}, {"event_index": 25, "event_id": 33, "x": 13, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_033_p0"}]}, {"event_index": 26, "event_id": 34, "x": 13, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_034_p0"}]}, {"event_index": 27, "event_id": 35, "x": 13, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 10, "sprite_file": "obj_0A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_035_p0"}]}, {"event_index": 28, "event_id": 39, "x": 31, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_039_p0"}]}, {"event_index": 29, "event_id": 45, "x": 15, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 87, "sprite_file": "obj_57.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 288}], "func_name": "run_event_029_id_045_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 86, "sprite_file": "obj_56.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_045_p1"}]}, {"event_index": 30, "event_id": 48, "x": 25, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_048_p0"}]}, {"event_index": 31, "event_id": 50, "x": 11, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 282}], "func_name": "run_event_031_id_050_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 52, "conditions": [], "func_name": "run_event_031_id_050_p1"}]}, {"event_index": 32, "event_id": 51, "x": 10, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 282}], "func_name": "run_event_032_id_051_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_051_p1"}]}, {"event_index": 33, "event_id": 56, "x": 14, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_056_p0"}]}, {"event_index": 34, "event_id": 59, "x": 18, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 283}], "func_name": "run_event_034_id_059_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_059_p1"}]}, {"event_index": 35, "event_id": 60, "x": 18, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 283}], "func_name": "run_event_035_id_060_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 52, "conditions": [], "func_name": "run_event_035_id_060_p1"}]}, {"event_index": 36, "event_id": 64, "x": 19, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 289}], "func_name": "run_event_036_id_064_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_064_p1"}]}, {"event_index": 37, "event_id": 65, "x": 24, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 94, "sprite_file": "obj_5E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 53}], "func_name": "run_event_037_id_065_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 94, "sprite_file": "obj_5E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_065_p1"}]}, {"event_index": 38, "event_id": 69, "x": 28, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_069_p0"}]}, {"event_index": 39, "event_id": 70, "x": 9, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_070_p0"}]}, {"event_index": 40, "event_id": 71, "x": 27, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_071_p0"}]}, {"event_index": 41, "event_id": 72, "x": 30, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_072_p0"}]}, {"event_index": 42, "event_id": 73, "x": 25, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_042_id_073_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_042_id_073_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 213}], "func_name": "run_event_042_id_073_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_073_p3"}]}, {"event_index": 43, "event_id": 74, "x": 24, "y": 44, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_074_p0"}]}, {"event_index": 44, "event_id": 75, "x": 22, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_075_p0"}]}, {"event_index": 45, "event_id": 76, "x": 13, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_076_p0"}]}, {"event_index": 46, "event_id": 77, "x": 24, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_077_p0"}]}, {"event_index": 47, "event_id": 78, "x": 28, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_078_p0"}]}, {"event_index": 48, "event_id": 79, "x": 18, "y": 16, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_079_p0"}]}, {"event_index": 49, "event_id": 16, "x": 29, "y": 17, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 42, "sprite_file": "obj_2A_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 167}], "func_name": "run_event_049_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_016_p1"}]}, {"event_index": 50, "event_id": 16, "x": 31, "y": 48, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 42, "sprite_file": "obj_2A_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 211}], "func_name": "run_event_050_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_016_p1"}]}, {"event_index": 51, "event_id": 57, "x": 31, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 212}], "func_name": "run_event_051_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_057_p1"}]}, {"event_index": 52, "event_id": 9, "x": 11, "y": 27, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 214}], "func_name": "run_event_052_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_009_p1"}]}, {"event_index": 53, "event_id": 9, "x": 9, "y": 17, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 215}], "func_name": "run_event_053_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_009_p1"}]}, {"event_index": 54, "event_id": 9, "x": 10, "y": 17, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 216}], "func_name": "run_event_054_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_009_p1"}]}, {"event_index": 55, "event_id": 9, "x": 8, "y": 27, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 217}], "func_name": "run_event_055_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_009_p1"}]}, {"event_index": 56, "event_id": 9, "x": 22, "y": 19, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 218}], "func_name": "run_event_056_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_009_p1"}]}, {"event_index": 57, "event_id": 57, "x": 30, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 66}], "func_name": "run_event_057_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_057_id_057_p1"}]}, {"event_index": 58, "event_id": 9, "x": 8, "y": 30, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 135}], "func_name": "run_event_058_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_009_p1"}]}, {"event_index": 59, "event_id": 50, "x": 10, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 282}], "func_name": "run_event_059_id_050_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 52, "conditions": [], "func_name": "run_event_059_id_050_p1"}]}, {"event_index": 60, "event_id": 50, "x": 11, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 282}], "func_name": "run_event_060_id_050_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 52, "conditions": [], "func_name": "run_event_060_id_050_p1"}]}, {"event_index": 61, "event_id": 50, "x": 11, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 282}], "func_name": "run_event_061_id_050_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 52, "conditions": [], "func_name": "run_event_061_id_050_p1"}]}, {"event_index": 62, "event_id": 50, "x": 10, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 282}], "func_name": "run_event_062_id_050_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_050_p1"}]}, {"event_index": 63, "event_id": 61, "x": 19, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 283}], "func_name": "run_event_063_id_061_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_061_p1"}]}, {"event_index": 64, "event_id": 61, "x": 20, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 283}], "func_name": "run_event_064_id_061_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_064_id_061_p1"}]}, {"event_index": 65, "event_id": 61, "x": 21, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 283}], "func_name": "run_event_065_id_061_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_061_p1"}]}, {"event_index": 66, "event_id": 61, "x": 19, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 283}], "func_name": "run_event_066_id_061_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 52, "conditions": [], "func_name": "run_event_066_id_061_p1"}]}, {"event_index": 67, "event_id": 61, "x": 20, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 283}], "func_name": "run_event_067_id_061_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 52, "conditions": [], "func_name": "run_event_067_id_061_p1"}]}, {"event_index": 68, "event_id": 61, "x": 21, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 283}], "func_name": "run_event_068_id_061_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 52, "conditions": [], "func_name": "run_event_068_id_061_p1"}]}, {"event_index": 69, "event_id": 5, "x": 30, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_005_p0"}]}, {"event_index": 70, "event_id": 5, "x": 30, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_005_p0"}]}, {"event_index": 71, "event_id": 5, "x": 30, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_005_p0"}]}, {"event_index": 72, "event_id": 40, "x": 30, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_040_p0"}]}, {"event_index": 73, "event_id": 40, "x": 30, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_040_p0"}]}, {"event_index": 74, "event_id": 40, "x": 30, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_040_p0"}]}, {"event_index": 75, "event_id": 40, "x": 30, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_040_p0"}]}, {"event_index": 76, "event_id": 40, "x": 30, "y": 44, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_040_p0"}]}, {"event_index": 77, "event_id": 40, "x": 30, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_040_p0"}]}, {"event_index": 78, "event_id": 4, "x": 24, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_078_id_004_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_004_p1"}]}, {"event_index": 79, "event_id": 55, "x": 12, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_079_id_055_p0"}]}, {"event_index": 80, "event_id": 55, "x": 12, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_080_id_055_p0"}]}, {"event_index": 81, "event_id": 55, "x": 12, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_081_id_055_p0"}]}, {"event_index": 82, "event_id": 55, "x": 12, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_055_p0"}]}, {"event_index": 83, "event_id": 58, "x": 15, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_083_id_058_p0"}]}, {"event_index": 84, "event_id": 58, "x": 16, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_084_id_058_p0"}]}, {"event_index": 85, "event_id": 46, "x": 21, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_085_id_046_p0"}]}, {"event_index": 86, "event_id": 46, "x": 20, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_086_id_046_p0"}]}, {"event_index": 87, "event_id": 20, "x": 26, "y": 27, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_087_id_020_p0"}]}, {"event_index": 88, "event_id": 20, "x": 26, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_088_id_020_p0"}]}, {"event_index": 89, "event_id": 20, "x": 26, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_089_id_020_p0"}]}, {"event_index": 90, "event_id": 20, "x": 26, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 19, "sprite_file": "obj_13_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_090_id_020_p0"}]}, {"event_index": 91, "event_id": 0, "x": 30, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_091_id_000_p0"}]}, {"event_index": 92, "event_id": 0, "x": 30, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 43, "sprite_file": "obj_2B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_092_id_000_p0"}]}]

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
	ScreenFX.set_screen_tint(1, 112, 88, 72)
	await EventDirector.call_map_event(1, 3)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 112, 88, 72)
	GameRegistry.set_switch(336, false)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(1, 112, 88, 72)
	await EventDirector.call_map_event(73, 4)

func run_intro_p3() -> void:
	ScreenFX.set_screen_tint(1, 112, 88, 72)
	await EventDirector.call_map_event(0, 1)

func run_event_000_id_000_p0() -> void:
	await PartyCaterpillar.step_sequence(2, 35)
	await PartyCaterpillar.step_sequence(1, 5)
	EventDirector.reset_camera()
	await ScreenFX.wait_psx_frames(20)
	await EventDirector.call_map_event(73, 1)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(54, 10)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 1)
	AudioDirector.play_sfx(55, 10)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(335, false)

func run_event_001_id_001_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	await PartyCaterpillar.step_sequence(0, 1)
	EventDirector.reset_camera()
	PartyCaterpillar.set_hero_visible(false)
	AudioDirector.play_sfx(55, 10)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, true)
	await GameMain.change_map(21, Vector2i(17, 14), 0)

func run_event_001_id_001_p2() -> void:
	await MenuStack.show_message("Only a key of special\n'netherness\" can open this\npassage...", 0)

func run_event_002_id_002_p0() -> void:
	GameRegistry.set_switch(336, true)
	await GameMain.change_map(26, Vector2i(13, 17), 0)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	pass

func run_event_004_id_008_p0() -> void:
	pass

func run_event_005_id_009_p0() -> void:
	pass

func run_event_006_id_010_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	await EventDirector.call_map_event(11, 2)

func run_event_006_id_010_p1() -> void:
	pass

func run_event_007_id_011_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	await EventDirector.call_map_event(12, 2)

func run_event_007_id_011_p1() -> void:
	pass

func run_event_008_id_012_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	await EventDirector.call_map_event(13, 2)

func run_event_008_id_012_p1() -> void:
	pass

func run_event_009_id_013_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	await EventDirector.call_map_event(14, 2)

func run_event_009_id_013_p1() -> void:
	pass

func run_event_010_id_014_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	await EventDirector.call_map_event(15, 2)

func run_event_010_id_014_p1() -> void:
	pass

func run_event_011_id_015_p0() -> void:
	pass

func run_event_011_id_015_p1() -> void:
	pass

func run_event_012_id_016_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_013_id_021_p0() -> void:
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(7)
	await ScreenFX.flash_screen()

func run_event_014_id_022_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(26, 41))
	EventDirector.reset_camera()
	AudioDirector.play_sfx(45, 10)
	PartyCaterpillar.set_hero_visible(true)

func run_event_015_id_023_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(14, 12))
	EventDirector.reset_camera()
	AudioDirector.play_sfx(45, 10)
	PartyCaterpillar.set_hero_visible(true)

func run_event_016_id_024_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(20, 18))
	EventDirector.reset_camera()
	AudioDirector.play_sfx(45, 10)
	PartyCaterpillar.set_hero_visible(true)

func run_event_017_id_025_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_018_id_026_p0() -> void:
	pass

func run_event_019_id_027_p0() -> void:
	GameRegistry.set_switch(288, true)
	await EventDirector.call_map_event(45, 2)

func run_event_020_id_028_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(28, 21))
	EventDirector.reset_camera()
	AudioDirector.play_sfx(45, 10)
	PartyCaterpillar.set_hero_visible(true)

func run_event_021_id_029_p0() -> void:
	pass

func run_event_022_id_030_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	await EventDirector.call_map_event(31, 2)

func run_event_022_id_030_p1() -> void:
	pass

func run_event_023_id_031_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	await EventDirector.call_map_event(32, 2)

func run_event_023_id_031_p1() -> void:
	pass

func run_event_024_id_032_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()

func run_event_024_id_032_p1() -> void:
	pass

func run_event_025_id_033_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_026_id_034_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_027_id_035_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_028_id_039_p0() -> void:
	pass

func run_event_029_id_045_p0() -> void:
	pass

func run_event_029_id_045_p1() -> void:
	pass

func run_event_030_id_048_p0() -> void:
	GameRegistry.set_switch(336, false)

func run_event_031_id_050_p0() -> void:
	pass

func run_event_031_id_050_p1() -> void:
	await EventDirector.call_map_event(51, 2)

func run_event_032_id_051_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(282, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_032_id_051_p1() -> void:
	EventDirector.set_active_event_gfx("map_object", 97, "obj_61.png", 0)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.move_party_to(Vector2i(11, 41))
	PartyCaterpillar.apply_hero_effect(5)
	GameRegistry.change_party_hp(-5)
	await ScreenFX.wait_psx_frames(5)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await EventDirector.call_map_event(79, 1)

func run_event_033_id_056_p0() -> void:
	pass

func run_event_034_id_059_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(283, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_034_id_059_p1() -> void:
	EventDirector.set_active_event_gfx("map_object", 97, "obj_61.png", 0)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	PartyCaterpillar.apply_hero_effect(5)
	GameRegistry.change_party_hp(-5)
	await ScreenFX.wait_psx_frames(5)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await EventDirector.call_map_event(79, 1)

func run_event_035_id_060_p0() -> void:
	pass

func run_event_035_id_060_p1() -> void:
	await EventDirector.call_map_event(59, 2)

func run_event_036_id_064_p0() -> void:
	pass

func run_event_036_id_064_p1() -> void:
	await MenuStack.show_message("You found an empty pail.\nWill you take it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.add_item(53, 1)
			GameRegistry.set_switch(289, true)
			return
		_:
			pass

func run_event_037_id_065_p0() -> void:
	await MenuStack.show_message("Fill empty pail with water?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.add_item(53, -1)
			GameRegistry.add_item(52, 1)
			return
		_:
			pass

func run_event_037_id_065_p1() -> void:
	await MenuStack.show_message("A WELL?\n   That only raises MORE\nquestions.", 0)

func run_event_038_id_069_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(9, 29))
	EventDirector.reset_camera()
	AudioDirector.play_sfx(45, 10)
	PartyCaterpillar.set_hero_visible(true)

func run_event_039_id_070_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(31, 26))
	EventDirector.reset_camera()
	AudioDirector.play_sfx(45, 10)
	PartyCaterpillar.set_hero_visible(true)

func run_event_040_id_071_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(11, 19))
	EventDirector.reset_camera()
	AudioDirector.play_sfx(45, 10)
	PartyCaterpillar.set_hero_visible(true)

func run_event_041_id_072_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(23, 49))
	EventDirector.reset_camera()
	AudioDirector.play_sfx(45, 10)
	PartyCaterpillar.set_hero_visible(true)

func run_event_042_id_073_p0() -> void:
	await PartyCaterpillar.step_sequence(2, 35)
	await PartyCaterpillar.step_sequence(1, 5)
	EventDirector.reset_camera()
	AudioDirector.play_sfx(54, 10)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p2.png", 2)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 1)
	await PartyCaterpillar.step_sequence(3, 3)
	AudioDirector.play_sfx(55, 10)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p2.png", 2)
	GameRegistry.set_switch(126, false)
	await MenuStack.show_message("\n ANTI-REALM of ANTIFRICTION", 4)

func run_event_042_id_073_p1() -> void:
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p2.png", 2)
	await PartyCaterpillar.step_sequence(0, 1)
	EventDirector.reset_camera()
	PartyCaterpillar.set_hero_visible(false)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p2.png", 2)
	GameRegistry.set_switch(126, true)
	await GameMain.change_map(2, Vector2i(59, 5), 0)

func run_event_042_id_073_p2() -> void:
	AudioDirector.play_sfx(6, 10)
	EventDirector.reset_camera()
	await GameMain.change_map(12, Vector2i(38, 60), 1)

func run_event_042_id_073_p3() -> void:
	EventDirector.set_active_event_gfx("map_object", 35, "obj_23_p1.png", 1)
	AudioDirector.play_sfx(12, 8)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(3, 4)
	GameRegistry.revive_and_restore_party()
	await MenuStack.show_message("Colby:\n   Um...What just happened?\n\nJames:\n   We got sucked through a\nwormhole to -       uhhh...\nTim:\n   I don't think we're in\nNSK anymore.\nCraig:\n   I don't think we're in\nIOWA anymore.", 0)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(32, 7)
	PartyCaterpillar.set_leader_facing(1)
	await MenuStack.show_message("Tim:\n   Shhh! I hear something.", 0)
	PartyCaterpillar.set_leader_facing(3)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Voice:\n   Is everything going ac-\ncording to plan?\nOther voice:\n   Yes, your army is nearly\ncompleted.\nVoice:\n Good. Soon nothing will be\nable to stop my conquest.\nWait! Who's that?!", 0)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Other voice:\n   They must have slipped\nthrough an unstable worm-\nhole - or something!\n\n\nVoice:\n   How many times do I have\nto tell you:\nGuard those tele-portals!\nUse the weapons I stole\nfrom the janitor!\nOther voice:\n   Um, about that, I was\nmeaning to tell you, we've\nlost some...", 0)
	AudioDirector.play_sfx(31, 7)
	await MenuStack.show_message("Voice:\n   WHAT?!!!!", 0)
	AudioDirector.play_sfx(33, 10)
	await ScreenFX.fade_to_black()
	GameRegistry.set_switch(213, true)

func run_event_043_id_074_p0() -> void:
	await EventDirector.call_map_event(77, 1)

func run_event_044_id_075_p0() -> void:
	await EventDirector.call_map_event(77, 1)

func run_event_045_id_076_p0() -> void:
	await EventDirector.call_map_event(77, 1)

func run_event_046_id_077_p0() -> void:
	AudioDirector.play_sfx(18, 7)
	await MenuStack.run_battle([14], 3, true)
	AudioDirector.play_sfx(8, 7)
	GameRegistry.set_switch(336, true)
	await GameMain.change_map(23, Vector2i(23, 49), 3)

func run_event_047_id_078_p0() -> void:
	await EventDirector.call_map_event(77, 1)

func run_event_048_id_079_p0() -> void:
	await MenuStack.show_message("Tim:\nIf only there was something\nwe could use to extinguish\nthese flame spurts...", 0)

func run_event_049_id_016_p0() -> void:
	pass

func run_event_049_id_016_p1() -> void:
	AudioDirector.play_sfx(54, 7)
	GameRegistry.set_switch(279, true)
	await EventDirector.call_map_event(10, 2)

func run_event_050_id_016_p0() -> void:
	pass

func run_event_050_id_016_p1() -> void:
	AudioDirector.play_sfx(54, 7)
	GameRegistry.set_switch(280, true)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(30, 2)

func run_event_051_id_057_p0() -> void:
	pass

func run_event_051_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found Skittles!\nAnd Doritos!", 0)
	GameRegistry.add_item(36, 1)
	GameRegistry.add_item(38, 1)

func run_event_052_id_009_p0() -> void:
	pass

func run_event_052_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(62, 1)

func run_event_053_id_009_p0() -> void:
	pass

func run_event_053_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(62, 1)

func run_event_054_id_009_p0() -> void:
	pass

func run_event_054_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(63, 1)

func run_event_055_id_009_p0() -> void:
	pass

func run_event_055_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(63, 1)

func run_event_056_id_009_p0() -> void:
	pass

func run_event_056_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(63, 1)

func run_event_057_id_057_p0() -> void:
	pass

func run_event_057_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found Mini-Muffins!\nAnd Nutrients!", 0)
	GameRegistry.add_item(9, 1)
	GameRegistry.add_item(8, 1)

func run_event_058_id_009_p0() -> void:
	pass

func run_event_058_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(48, 1)

func run_event_059_id_050_p0() -> void:
	pass

func run_event_059_id_050_p1() -> void:
	await EventDirector.call_map_event(51, 2)

func run_event_060_id_050_p0() -> void:
	pass

func run_event_060_id_050_p1() -> void:
	await EventDirector.call_map_event(51, 2)

func run_event_061_id_050_p0() -> void:
	pass

func run_event_061_id_050_p1() -> void:
	await EventDirector.call_map_event(51, 2)

func run_event_062_id_050_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(282, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_062_id_050_p1() -> void:
	EventDirector.set_active_event_gfx("map_object", 97, "obj_61.png", 0)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.move_party_to(Vector2i(11, 41))
	PartyCaterpillar.apply_hero_effect(5)
	GameRegistry.change_party_hp(-5)
	await ScreenFX.wait_psx_frames(5)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await EventDirector.call_map_event(79, 1)

func run_event_063_id_061_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(283, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_063_id_061_p1() -> void:
	EventDirector.set_active_event_gfx("map_object", 97, "obj_61.png", 0)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	PartyCaterpillar.apply_hero_effect(5)
	GameRegistry.change_party_hp(-5)
	await ScreenFX.wait_psx_frames(5)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await EventDirector.call_map_event(79, 1)

func run_event_064_id_061_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(283, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_064_id_061_p1() -> void:
	EventDirector.set_active_event_gfx("map_object", 97, "obj_61.png", 0)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	PartyCaterpillar.apply_hero_effect(5)
	GameRegistry.change_party_hp(-5)
	await ScreenFX.wait_psx_frames(5)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await EventDirector.call_map_event(79, 1)

func run_event_065_id_061_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(283, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_065_id_061_p1() -> void:
	EventDirector.set_active_event_gfx("map_object", 97, "obj_61.png", 0)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	PartyCaterpillar.apply_hero_effect(5)
	GameRegistry.change_party_hp(-5)
	await ScreenFX.wait_psx_frames(5)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await EventDirector.call_map_event(79, 1)

func run_event_066_id_061_p0() -> void:
	pass

func run_event_066_id_061_p1() -> void:
	await EventDirector.call_map_event(59, 2)

func run_event_067_id_061_p0() -> void:
	pass

func run_event_067_id_061_p1() -> void:
	await EventDirector.call_map_event(59, 2)

func run_event_068_id_061_p0() -> void:
	pass

func run_event_068_id_061_p1() -> void:
	await EventDirector.call_map_event(59, 2)

func run_event_069_id_005_p0() -> void:
	pass

func run_event_070_id_005_p0() -> void:
	pass

func run_event_071_id_005_p0() -> void:
	pass

func run_event_072_id_040_p0() -> void:
	pass

func run_event_073_id_040_p0() -> void:
	pass

func run_event_074_id_040_p0() -> void:
	pass

func run_event_075_id_040_p0() -> void:
	pass

func run_event_076_id_040_p0() -> void:
	pass

func run_event_077_id_040_p0() -> void:
	pass

func run_event_078_id_004_p0() -> void:
	pass

func run_event_078_id_004_p1() -> void:
	pass

func run_event_079_id_055_p0() -> void:
	pass

func run_event_080_id_055_p0() -> void:
	pass

func run_event_081_id_055_p0() -> void:
	pass

func run_event_082_id_055_p0() -> void:
	pass

func run_event_083_id_058_p0() -> void:
	pass

func run_event_084_id_058_p0() -> void:
	pass

func run_event_085_id_046_p0() -> void:
	pass

func run_event_086_id_046_p0() -> void:
	pass

func run_event_087_id_020_p0() -> void:
	pass

func run_event_088_id_020_p0() -> void:
	pass

func run_event_089_id_020_p0() -> void:
	pass

func run_event_090_id_020_p0() -> void:
	pass

func run_event_091_id_000_p0() -> void:
	pass

func run_event_092_id_000_p0() -> void:
	pass
