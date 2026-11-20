extends Node2D
## Generated PS1 RPG Maker map script for Map 08: Screw Mach.2

@export var map_id: int = 8
@export var map_name: String = "Screw Mach.2"
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 7
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 8, "map_name": "Screw Mach.2", "rate": 60, "battle_bg_id": 0, "monster_ids": [24, 7, 3, 2, 5], "monster_names": ["The 'SMELL\"", "Blue Polyrex", "Cut-Box", "Zombie Plant", "I'm VINEMAN!"], "raw": [60, 47, 2, 5, 24, 7, 0, 0, 0, 0, 0, 0, 3, 61, 52, 2, 5, 24, 7, 0, 0, 0, 0, 0, 0, 3, 60, 28, 2, 8, 24, 7, 0, 0, 0, 0, 0, 0, 3, 16, 18, 2, 11, 0, 6, 7, 24, 0, 0, 0, 0, 3, 15, 31, 3, 11, 6, 11]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 110}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [], "func_name": "run_intro_p2"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 54, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_000_id_000_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 215}], "func_name": "run_event_000_id_000_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 113, "sprite_file": "obj_71_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_000_id_000_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p4"}]}, {"event_index": 1, "event_id": 1, "x": 63, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 57, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 273}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_002_id_002_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p2"}]}, {"event_index": 3, "event_id": 3, "x": 14, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 89}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_003_id_003_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p2"}]}, {"event_index": 4, "event_id": 4, "x": 49, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 87}], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_004_id_004_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p2"}]}, {"event_index": 5, "event_id": 5, "x": 15, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 295}], "func_name": "run_event_005_id_005_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p1"}]}, {"event_index": 6, "event_id": 6, "x": 37, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 74, "trigger_dir_mask": 72, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p0"}]}, {"event_index": 7, "event_id": 7, "x": 35, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p0"}]}, {"event_index": 8, "event_id": 8, "x": 35, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p0"}]}, {"event_index": 9, "event_id": 9, "x": 34, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 98, "trigger_dir_mask": 96, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_009_p0"}]}, {"event_index": 10, "event_id": 10, "x": 27, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 26, "trigger_dir_mask": 24, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p0"}]}, {"event_index": 11, "event_id": 11, "x": 26, "y": 27, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 58, "trigger_dir_mask": 56, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p0"}]}, {"event_index": 12, "event_id": 12, "x": 25, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 58, "trigger_dir_mask": 56, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_012_p0"}]}, {"event_index": 13, "event_id": 13, "x": 24, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 475}], "func_name": "run_event_013_id_013_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 50, "trigger_dir_mask": 48, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_013_p1"}]}, {"event_index": 14, "event_id": 14, "x": 26, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p0"}]}, {"event_index": 15, "event_id": 15, "x": 19, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 475}], "func_name": "run_event_015_id_015_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_015_p1"}]}, {"event_index": 16, "event_id": 16, "x": 15, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 86}], "func_name": "run_event_016_id_016_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_016_p1"}]}, {"event_index": 17, "event_id": 17, "x": 30, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_017_id_017_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_017_p1"}]}, {"event_index": 18, "event_id": 18, "x": 31, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_018_id_018_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_018_p1"}]}, {"event_index": 19, "event_id": 19, "x": 32, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_019_id_019_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_019_p1"}]}, {"event_index": 20, "event_id": 20, "x": 16, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_020_p0"}]}, {"event_index": 21, "event_id": 21, "x": 33, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_021_id_021_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_021_p1"}]}, {"event_index": 22, "event_id": 22, "x": 36, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_022_p0"}]}, {"event_index": 23, "event_id": 23, "x": 61, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_023_p0"}]}, {"event_index": 24, "event_id": 24, "x": 20, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_024_p0"}]}, {"event_index": 25, "event_id": 25, "x": 30, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 50, "trigger_dir_mask": 48, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_025_p0"}]}, {"event_index": 26, "event_id": 26, "x": 30, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 74, "trigger_dir_mask": 72, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_026_p0"}]}, {"event_index": 27, "event_id": 27, "x": 29, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 172}], "func_name": "run_event_027_id_027_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_027_id_027_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_027_id_027_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_027_p3"}]}, {"event_index": 28, "event_id": 28, "x": 34, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_028_id_028_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_028_p1"}]}, {"event_index": 29, "event_id": 29, "x": 35, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_029_id_029_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_029_p1"}]}, {"event_index": 30, "event_id": 30, "x": 36, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_030_id_030_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_030_p1"}]}, {"event_index": 31, "event_id": 31, "x": 37, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_031_id_031_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_031_p1"}]}, {"event_index": 32, "event_id": 32, "x": 38, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_032_id_032_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_032_p1"}]}, {"event_index": 33, "event_id": 33, "x": 39, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_033_id_033_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_033_p1"}]}, {"event_index": 34, "event_id": 34, "x": 40, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_034_id_034_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_034_p1"}]}, {"event_index": 35, "event_id": 35, "x": 41, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_035_id_035_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_035_p1"}]}, {"event_index": 36, "event_id": 36, "x": 42, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_036_id_036_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_036_p1"}]}, {"event_index": 37, "event_id": 37, "x": 43, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_037_id_037_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_037_p1"}]}, {"event_index": 38, "event_id": 38, "x": 44, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_038_id_038_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_038_p1"}]}, {"event_index": 39, "event_id": 39, "x": 45, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_039_id_039_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_039_p1"}]}, {"event_index": 40, "event_id": 40, "x": 46, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 18, "sprite_file": "obj_12_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_040_id_040_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_040_p1"}]}, {"event_index": 41, "event_id": 41, "x": 15, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 295}], "func_name": "run_event_041_id_041_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_041_p1"}]}, {"event_index": 42, "event_id": 42, "x": 57, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_042_p0"}]}, {"event_index": 43, "event_id": 43, "x": 53, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 173}], "func_name": "run_event_043_id_043_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_043_p1"}]}, {"event_index": 44, "event_id": 45, "x": 20, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_045_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_045_p1"}]}, {"event_index": 45, "event_id": 50, "x": 13, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_050_p0"}]}, {"event_index": 46, "event_id": 51, "x": 54, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 48, "trigger_dir_mask": 48, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 173}], "func_name": "run_event_046_id_051_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 52, "trigger_dir_mask": 48, "is_ghost": false, "required_item_id": 28, "conditions": [], "func_name": "run_event_046_id_051_p1"}]}, {"event_index": 47, "event_id": 52, "x": 61, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 93}], "func_name": "run_event_047_id_052_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_052_p1"}]}, {"event_index": 48, "event_id": 53, "x": 62, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 94}], "func_name": "run_event_048_id_053_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_053_p1"}]}, {"event_index": 49, "event_id": 55, "x": 16, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}, {"type": "switch_on", "switch_id": 88}, {"type": "switch_on", "switch_id": 86}], "func_name": "run_event_049_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}, {"type": "switch_on", "switch_id": 88}, {"type": "switch_on", "switch_id": 86}], "func_name": "run_event_049_id_055_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 88}, {"type": "switch_on", "switch_id": 86}], "func_name": "run_event_049_id_055_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 88}, {"type": "switch_on", "switch_id": 86}], "func_name": "run_event_049_id_055_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "has_item", "item_id": 1}, {"type": "switch_on", "switch_id": 88}], "func_name": "run_event_049_id_055_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "has_item", "item_id": 2}, {"type": "switch_on", "switch_id": 88}], "func_name": "run_event_049_id_055_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 129, "conditions": [{"type": "has_item", "item_id": 129}, {"type": "switch_on", "switch_id": 88}], "func_name": "run_event_049_id_055_p6"}, {"page_index": 7, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 88}], "func_name": "run_event_049_id_055_p7"}, {"page_index": 8, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_055_p8"}]}, {"event_index": 50, "event_id": 57, "x": 25, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 144}], "func_name": "run_event_050_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_057_p1"}]}, {"event_index": 51, "event_id": 77, "x": 25, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_077_p0"}]}, {"event_index": 52, "event_id": 97, "x": 26, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 26, "trigger_dir_mask": 24, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_097_p0"}]}, {"event_index": 53, "event_id": 16, "x": 14, "y": 58, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 169}], "func_name": "run_event_053_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_016_p1"}]}, {"event_index": 54, "event_id": 16, "x": 36, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 106}], "func_name": "run_event_054_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_016_p1"}]}, {"event_index": 55, "event_id": 72, "x": 60, "y": 59, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 116}], "func_name": "run_event_055_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_072_p1"}]}, {"event_index": 56, "event_id": 72, "x": 33, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 120}], "func_name": "run_event_056_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_072_p1"}]}, {"event_index": 57, "event_id": 72, "x": 14, "y": 47, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 122}], "func_name": "run_event_057_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_057_id_072_p1"}]}, {"event_index": 58, "event_id": 72, "x": 18, "y": 55, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 123}], "func_name": "run_event_058_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_072_p1"}]}, {"event_index": 59, "event_id": 72, "x": 28, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 127}], "func_name": "run_event_059_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_059_id_072_p1"}]}, {"event_index": 60, "event_id": 72, "x": 14, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 129}], "func_name": "run_event_060_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_072_p1"}]}, {"event_index": 61, "event_id": 2, "x": 52, "y": 7, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 174}], "func_name": "run_event_061_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_061_id_002_p1"}]}, {"event_index": 62, "event_id": 9, "x": 63, "y": 41, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 25}], "func_name": "run_event_062_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_009_p1"}]}, {"event_index": 63, "event_id": 72, "x": 59, "y": 33, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 41}], "func_name": "run_event_063_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_072_p1"}]}, {"event_index": 64, "event_id": 2, "x": 15, "y": 58, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 55}], "func_name": "run_event_064_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_064_id_002_p1"}]}, {"event_index": 65, "event_id": 35, "x": 16, "y": 55, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 232}], "func_name": "run_event_065_id_035_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_035_p1"}]}, {"event_index": 66, "event_id": 94, "x": 14, "y": 29, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 152}], "func_name": "run_event_066_id_094_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_094_p1"}]}, {"event_index": 67, "event_id": 3, "x": 56, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 141}], "func_name": "run_event_067_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_067_id_003_p1"}]}, {"event_index": 68, "event_id": 75, "x": 47, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 101}], "func_name": "run_event_068_id_075_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 87, "sprite_file": "obj_57_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_075_p1"}]}, {"event_index": 69, "event_id": 75, "x": 51, "y": 7, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 121}], "func_name": "run_event_069_id_075_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 87, "sprite_file": "obj_57_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_075_p1"}]}, {"event_index": 70, "event_id": 3, "x": 52, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 201}], "func_name": "run_event_070_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_003_p1"}]}, {"event_index": 71, "event_id": 3, "x": 50, "y": 7, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}], "func_name": "run_event_071_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_003_p1"}]}, {"event_index": 72, "event_id": 32, "x": 55, "y": 5, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 95}], "func_name": "run_event_072_id_032_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_032_p1"}]}, {"event_index": 73, "event_id": 32, "x": 28, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 178}], "func_name": "run_event_073_id_032_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_032_p1"}]}, {"event_index": 74, "event_id": 50, "x": 13, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_050_p0"}]}, {"event_index": 75, "event_id": 50, "x": 13, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_050_p0"}]}, {"event_index": 76, "event_id": 50, "x": 13, "y": 27, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_050_p0"}]}, {"event_index": 77, "event_id": 50, "x": 13, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_050_p0"}]}]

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
	await EventDirector.call_map_event(0, 4)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 88, 64, 48)
	GameRegistry.set_switch(110, false)

func run_intro_p2() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 72, 152, 80)

func run_event_000_id_000_p0() -> void:
	pass

func run_event_000_id_000_p1() -> void:
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 1)
	AudioDirector.play_sfx(56, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, false)

func run_event_000_id_000_p2() -> void:
	AudioDirector.play_sfx(56, 8)
	await ScreenFX.wait_psx_frames(10)
	GameRegistry.set_switch(215, false)
	await GameMain.change_map(4, Vector2i(42, 52), 0)

func run_event_000_id_000_p3() -> void:
	AudioDirector.play_sfx(55, 8)
	await PartyCaterpillar.step_sequence(0, 1)
	EventDirector.reset_camera()
	PartyCaterpillar.set_hero_visible(false)
	GameRegistry.set_switch(215, true)
	await EventDirector.call_map_event(0, 3)

func run_event_000_id_000_p4() -> void:
	await MenuStack.show_message("Will you step through this\nmysterious door?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(45, true)
			GameRegistry.set_switch(126, true)
			await EventDirector.call_map_event(0, 2)
			return
		_:
			pass

func run_event_001_id_001_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.open_save_menu()
			return
		_:
			pass

func run_event_002_id_002_p0() -> void:
	pass

func run_event_002_id_002_p1() -> void:
	await EventDirector.call_map_event(45, 2)

func run_event_002_id_002_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(273, true)
			await EventDirector.call_map_event(45, 1)
			return
		_:
			pass

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	await EventDirector.call_map_event(45, 2)

func run_event_003_id_003_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(89, true)
			await EventDirector.call_map_event(45, 1)
			return
		_:
			pass

func run_event_004_id_004_p0() -> void:
	pass

func run_event_004_id_004_p1() -> void:
	await EventDirector.call_map_event(45, 2)

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(87, true)
			await EventDirector.call_map_event(45, 1)
			return
		_:
			pass

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(15, 61), 0)
	GameRegistry.set_switch(295, true)
	await EventDirector.call_map_event(41, 2)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(37, 27), 0)

func run_event_007_id_007_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(34, 26), 0)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(35, 24), 0)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(34, 24), 0)

func run_event_010_id_010_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(26, 28), 0)

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(25, 27), 0)

func run_event_012_id_012_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(24, 26), 0)

func run_event_013_id_013_p0() -> void:
	pass

func run_event_013_id_013_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(20, 25), 16)
	GameRegistry.revive_and_restore_party()
	GameRegistry.set_switch(475, true)
	AudioDirector.play_sfx(11, 10)
	await EventDirector.move_active_event_to(Vector2i(19, 25), 16)

func run_event_014_id_014_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(27, 25), 0)

func run_event_015_id_015_p0() -> void:
	pass

func run_event_015_id_015_p1() -> void:
	pass

func run_event_016_id_016_p0() -> void:
	GameRegistry.set_switch(274, true)
	await GameMain.change_map(7, Vector2i(15, 21), 0)

func run_event_016_id_016_p1() -> void:
	await GameMain.change_map(7, Vector2i(15, 21), 0)

func run_event_017_id_017_p0() -> void:
	AudioDirector.play_sfx(11, 1)
	await ScreenFX.wait_psx_frames(5)
	await EventDirector.call_map_event(18, 2)

func run_event_017_id_017_p1() -> void:
	pass

func run_event_018_id_018_p0() -> void:
	AudioDirector.play_sfx(11, 2)
	await ScreenFX.wait_psx_frames(5)
	await EventDirector.call_map_event(19, 2)

func run_event_018_id_018_p1() -> void:
	pass

func run_event_019_id_019_p0() -> void:
	AudioDirector.play_sfx(11, 3)
	await ScreenFX.wait_psx_frames(5)
	await EventDirector.call_map_event(21, 2)

func run_event_019_id_019_p1() -> void:
	pass

func run_event_020_id_020_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	GameRegistry.set_switch(86, false)
	PartyCaterpillar.set_leader_facing(2)
	await GameMain.change_map(20, Vector2i(9, 22), 0)

func run_event_021_id_021_p0() -> void:
	AudioDirector.play_sfx(11, 4)
	await ScreenFX.wait_psx_frames(6)
	await EventDirector.call_map_event(28, 2)

func run_event_021_id_021_p1() -> void:
	pass

func run_event_022_id_022_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(37, 25), 0)

func run_event_023_id_023_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	GameRegistry.set_switch(86, false)
	PartyCaterpillar.set_leader_facing(2)
	await GameMain.change_map(20, Vector2i(61, 5), 0)

func run_event_024_id_024_p0() -> void:
	await GameMain.change_map(20, Vector2i(9, 2), 0)

func run_event_025_id_025_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(29, 25), 0)

func run_event_026_id_026_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(30, 27), 0)

func run_event_027_id_027_p0() -> void:
	pass

func run_event_027_id_027_p1() -> void:
	AudioDirector.play_bgm(3)
	AudioDirector.set_bgm_tempo_index(3)

func run_event_027_id_027_p2() -> void:
	AudioDirector.play_sfx(11, 0)
	await ScreenFX.wait_psx_frames(5)
	await EventDirector.call_map_event(17, 2)

func run_event_027_id_027_p3() -> void:
	pass

func run_event_028_id_028_p0() -> void:
	AudioDirector.play_sfx(11, 5)
	await ScreenFX.wait_psx_frames(5)
	await EventDirector.call_map_event(29, 2)

func run_event_028_id_028_p1() -> void:
	pass

func run_event_029_id_029_p0() -> void:
	AudioDirector.play_sfx(11, 6)
	await ScreenFX.wait_psx_frames(4)
	await EventDirector.call_map_event(30, 2)

func run_event_029_id_029_p1() -> void:
	pass

func run_event_030_id_030_p0() -> void:
	AudioDirector.play_sfx(11, 6)
	await ScreenFX.wait_psx_frames(3)
	await EventDirector.call_map_event(31, 2)

func run_event_030_id_030_p1() -> void:
	pass

func run_event_031_id_031_p0() -> void:
	await ScreenFX.wait_psx_frames(3)
	await EventDirector.call_map_event(32, 2)

func run_event_031_id_031_p1() -> void:
	pass

func run_event_032_id_032_p0() -> void:
	AudioDirector.play_sfx(11, 8)
	await ScreenFX.wait_psx_frames(2)
	await EventDirector.call_map_event(33, 2)

func run_event_032_id_032_p1() -> void:
	pass

func run_event_033_id_033_p0() -> void:
	AudioDirector.play_sfx(11, 9)
	await ScreenFX.wait_psx_frames(1)
	await EventDirector.call_map_event(34, 2)

func run_event_033_id_033_p1() -> void:
	pass

func run_event_034_id_034_p0() -> void:
	AudioDirector.play_sfx(11, 10)
	await EventDirector.call_map_event(35, 2)

func run_event_034_id_034_p1() -> void:
	pass

func run_event_035_id_035_p0() -> void:
	AudioDirector.play_sfx(11, 11)
	await EventDirector.call_map_event(36, 2)

func run_event_035_id_035_p1() -> void:
	pass

func run_event_036_id_036_p0() -> void:
	AudioDirector.play_sfx(11, 12)
	await EventDirector.call_map_event(37, 2)

func run_event_036_id_036_p1() -> void:
	pass

func run_event_037_id_037_p0() -> void:
	AudioDirector.play_sfx(11, 13)
	await EventDirector.call_map_event(38, 2)

func run_event_037_id_037_p1() -> void:
	pass

func run_event_038_id_038_p0() -> void:
	AudioDirector.play_sfx(11, 14)
	await EventDirector.call_map_event(39, 2)

func run_event_038_id_038_p1() -> void:
	pass

func run_event_039_id_039_p0() -> void:
	AudioDirector.play_sfx(11, 15)
	await EventDirector.call_map_event(40, 2)

func run_event_039_id_039_p1() -> void:
	pass

func run_event_040_id_040_p0() -> void:
	AudioDirector.play_sfx(11, 16)
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(3)
	AudioDirector.set_bgm_tempo_index(3)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.flash_screen()

func run_event_040_id_040_p1() -> void:
	pass

func run_event_041_id_041_p0() -> void:
	pass

func run_event_041_id_041_p1() -> void:
	pass

func run_event_042_id_042_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_3(33, 33)
			match _branch_1:
				0:
					var _branch_2: int = EventDirector.eval_rand_branch_3(33, 33)
					match _branch_2:
						0:
							var _branch_3: int = EventDirector.eval_rand_branch_3(33, 33)
							match _branch_3:
								0:
									AudioDirector.play_sfx(30, 13)
									await MenuStack.show_message("Mentos!", 0)
									GameRegistry.add_item(88, 1)
									return
								1:
									AudioDirector.play_sfx(30, 13)
									await MenuStack.show_message("Keen Funyuns", 0)
									GameRegistry.add_item(7, 1)
									return
								_:
									AudioDirector.play_sfx(30, 13)
									await MenuStack.show_message("Rubber Bands!", 0)
									GameRegistry.add_item(86, 1)
									GameRegistry.add_item(86, 1)
									GameRegistry.add_item(86, 1)
									GameRegistry.add_item(86, 1)
									return
						1:
							AudioDirector.play_sfx(30, 13)
							await MenuStack.show_message("Trash", 0)
							GameRegistry.add_item(134, 1)
							return
						_:
							AudioDirector.play_sfx(67, 8)
							await MenuStack.show_message("Nothing", 0)
							return
				1:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Nutrients", 0)
					GameRegistry.add_item(8, 1)
					return
				_:
					AudioDirector.play_sfx(76, 10)
					await MenuStack.show_message("a Keen Hook!", 0)
					GameRegistry.add_item(2, 1)
					return
		1:
			AudioDirector.play_sfx(30, 13)
			await MenuStack.show_message("Grape Soda!", 0)
			GameRegistry.add_item(48, 1)
			return
		_:
			AudioDirector.play_sfx(30, 13)
			await MenuStack.show_message("Tato-skins", 0)
			GameRegistry.add_item(73, 1)

func run_event_043_id_043_p0() -> void:
	pass

func run_event_043_id_043_p1() -> void:
	pass

func run_event_044_id_045_p0() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(3, 10)
			await MenuStack.show_message("Deposit Bag of Trash first.", 0)
			return
		_:
			pass

func run_event_044_id_045_p1() -> void:
	AudioDirector.play_sfx(55, 9)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(45, 10)
	GameRegistry.add_item(130, 1)
	AudioDirector.adjust_bgm_speed(5)
	await MenuStack.show_message("Party Encumbered.", 0)

func run_event_045_id_050_p0() -> void:
	await GameMain.change_map(9, Vector2i(17, 18), 0)

func run_event_046_id_051_p0() -> void:
	pass

func run_event_046_id_051_p1() -> void:
	AudioDirector.play_sfx(23, 18)
	await EventDirector.move_active_event_to(Vector2i(53, 4), 16)
	GameRegistry.set_switch(173, true)

func run_event_047_id_052_p0() -> void:
	pass

func run_event_047_id_052_p1() -> void:
	pass

func run_event_048_id_053_p0() -> void:
	pass

func run_event_048_id_053_p1() -> void:
	pass

func run_event_049_id_055_p0() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(42, 13)
			await ScreenFX.wait_psx_frames(2)
			GameRegistry.add_item(134, -1)
			GameRegistry.give_party_exp(25)
			AudioDirector.play_sfx(77, 10)
			await MenuStack.show_message("Whimsy +25!", 0)
			return
		_:
			pass

func run_event_049_id_055_p1() -> void:
	await MenuStack.show_message("Deposit Bag of Trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(42, 11)
			await ScreenFX.wait_psx_frames(2)
			GameRegistry.add_item(130, -1)
			GameRegistry.give_party_exp(50)
			AudioDirector.adjust_bgm_speed(-5)
			AudioDirector.play_sfx(77, 10)
			await MenuStack.show_message("Whimsy +50!\n\n\nParty Unencumbered.", 0)
			return
		_:
			pass

func run_event_049_id_055_p2() -> void:
	await MenuStack.show_message("Set free?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(86, false)
			return
		_:
			pass

func run_event_049_id_055_p3() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(49, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You Hooked it!", 0)
	GameRegistry.set_switch(86, true)

func run_event_049_id_055_p4() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			await EventDirector.call_map_event(55, 6)
			return
		_:
			await EventDirector.call_map_event(55, 2)

func run_event_049_id_055_p5() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			await EventDirector.call_map_event(55, 6)
			return
		_:
			await EventDirector.call_map_event(55, 2)

func run_event_049_id_055_p6() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			await EventDirector.call_map_event(55, 6)
			return
		_:
			await EventDirector.call_map_event(55, 2)

func run_event_049_id_055_p7() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(21, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 8)
	GameRegistry.change_party_hp(-5)
	await MenuStack.show_message("You were not victorious.\nHP -5", 0)

func run_event_049_id_055_p8() -> void:
	pass

func run_event_050_id_057_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(25, 3), 0)

func run_event_050_id_057_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(25, 3), 0)
	GameRegistry.set_switch(144, true)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(27, 2)

func run_event_051_id_077_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(24, 5), 0)

func run_event_052_id_097_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(26, 6), 0)

func run_event_053_id_016_p0() -> void:
	pass

func run_event_053_id_016_p1() -> void:
	GameRegistry.set_switch(384, true)
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found:  Mountain Dew!", 0)
	GameRegistry.add_item(62, 1)

func run_event_054_id_016_p0() -> void:
	pass

func run_event_054_id_016_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   A new Dust Pan Hilt!", 0)
	GameRegistry.add_item(126, 1)

func run_event_055_id_072_p0() -> void:
	pass

func run_event_055_id_072_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_056_id_072_p0() -> void:
	pass

func run_event_056_id_072_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_057_id_072_p0() -> void:
	pass

func run_event_057_id_072_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_058_id_072_p0() -> void:
	pass

func run_event_058_id_072_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_059_id_072_p0() -> void:
	pass

func run_event_059_id_072_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_060_id_072_p0() -> void:
	pass

func run_event_060_id_072_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_061_id_002_p0() -> void:
	pass

func run_event_061_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(88, true)

func run_event_062_id_009_p0() -> void:
	pass

func run_event_062_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found: Pure Energy!", 0)
	GameRegistry.add_item(63, 1)

func run_event_063_id_072_p0() -> void:
	pass

func run_event_063_id_072_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_064_id_002_p0() -> void:
	pass

func run_event_064_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(293, true)

func run_event_065_id_035_p0() -> void:
	pass

func run_event_065_id_035_p1() -> void:
	await ScreenFX.play_screen_effect(5, 76, 0, 0)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	GameRegistry.cure_party_status()
	GameRegistry.change_party_hp(1000)
	GameRegistry.change_party_mp(1000)

func run_event_066_id_094_p0() -> void:
	pass

func run_event_066_id_094_p1() -> void:
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found a Metal Rod!", 0)
	GameRegistry.add_item(40, 1)

func run_event_067_id_003_p0() -> void:
	pass

func run_event_067_id_003_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_068_id_075_p0() -> void:
	pass

func run_event_068_id_075_p1() -> void:
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([45], 2, false)

func run_event_069_id_075_p0() -> void:
	pass

func run_event_069_id_075_p1() -> void:
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([45], 2, false)

func run_event_070_id_003_p0() -> void:
	pass

func run_event_070_id_003_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_071_id_003_p0() -> void:
	pass

func run_event_071_id_003_p1() -> void:
	await EventDirector.call_map_event(42, 1)

func run_event_072_id_032_p0() -> void:
	pass

func run_event_072_id_032_p1() -> void:
	PartyCaterpillar.set_leader_facing(1)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Sp-", 1)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("Sp-", 1)
	await ScreenFX.wait_psx_frames(7)
	await MenuStack.show_message("Spid-", 1)
	await ScreenFX.wait_psx_frames(10)
	PartyCaterpillar.set_leader_facing(3)
	await MenuStack.show_message("AHHHHH!", 1)
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(0)
	await ScreenFX.flash_screen()
	await MenuStack.run_battle([13], 3, false)
	AudioDirector.play_bgm(20)
	await ScreenFX.play_screen_effect(1, 10, 1, 0)
	PartyCaterpillar.set_leader_facing(2)
	await ScreenFX.play_screen_effect(5, 76, 1, 0)
	await MenuStack.show_message("Next to the dead spider you\nfound:\n\n\n      Jim's Broom!!!\n\n  You can sense the power\nof this weapon.  You are\nsuddenly filled with the\ndesire to make the world a\ncleaner place...", 0)
	GameRegistry.add_item(28, 1)
	GameRegistry.set_switch(172, true)
	await MenuStack.show_message("\n    New SKILL unlocked!", 0)

func run_event_073_id_032_p0() -> void:
	pass

func run_event_073_id_032_p1() -> void:
	await MenuStack.show_message("You found:\n   a new Dust Pan Scoop!", 0)
	AudioDirector.play_sfx(76, 7)
	GameRegistry.add_item(128, 1)

func run_event_074_id_050_p0() -> void:
	await GameMain.change_map(9, Vector2i(17, 18), 0)

func run_event_075_id_050_p0() -> void:
	await GameMain.change_map(9, Vector2i(17, 18), 0)

func run_event_076_id_050_p0() -> void:
	await GameMain.change_map(9, Vector2i(17, 18), 0)

func run_event_077_id_050_p0() -> void:
	await GameMain.change_map(9, Vector2i(17, 18), 0)
