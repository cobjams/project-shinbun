extends Node2D
## Generated PS1 RPG Maker map script for Map 07: Screw Mach.1

@export var map_id: int = 7
@export var map_name: String = "Screw Mach.1"
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 7
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 7, "map_name": "Screw Mach.1", "rate": 12, "battle_bg_id": 0, "monster_ids": [3, 13, 6, 5, 21], "monster_names": ["Cut-Box", "Shelob", "ChevronGreen", "I'm VINEMAN!", "Orange Bat"], "raw": [0, 0, 0, 0, 0, 3, 13, 50, 6, 5, 6, 0, 0, 0, 0, 0, 0, 0, 3, 21, 60, 3, 4, 10, 0, 0, 0, 0, 0, 0, 0, 3, 29, 62, 28, 1, 7, 0, 0, 0, 0, 0, 0, 0, 3, 60, 57, 4, 4, 6, 11, 10, 25, 0, 0, 0, 0, 3]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 125}, {"type": "switch_off", "switch_id": 174}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 113}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "switch_on", "switch_id": 86}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [], "func_name": "run_intro_p3"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 57, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 271}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_000_id_000_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p2"}]}, {"event_index": 1, "event_id": 1, "x": 51, "y": 63, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 270}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_001_id_001_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p2"}]}, {"event_index": 2, "event_id": 2, "x": 19, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 272}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_002_id_002_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p2"}]}, {"event_index": 3, "event_id": 3, "x": 17, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}, {"event_index": 4, "event_id": 4, "x": 16, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 379}], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p1"}]}, {"event_index": 5, "event_id": 5, "x": 15, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p0"}]}, {"event_index": 6, "event_id": 6, "x": 16, "y": 64, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 85}], "func_name": "run_event_006_id_006_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p1"}]}, {"event_index": 7, "event_id": 7, "x": 39, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 81}], "func_name": "run_event_007_id_007_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "has_item", "item_id": 27}], "func_name": "run_event_007_id_007_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 44, "trigger_dir_mask": 40, "is_ghost": false, "required_item_id": 28, "conditions": [], "func_name": "run_event_007_id_007_p2"}]}, {"event_index": 8, "event_id": 8, "x": 38, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p0"}]}, {"event_index": 9, "event_id": 9, "x": 56, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 92}], "func_name": "run_event_009_id_009_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_009_p1"}]}, {"event_index": 10, "event_id": 10, "x": 61, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 91}], "func_name": "run_event_010_id_010_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p1"}]}, {"event_index": 11, "event_id": 11, "x": 15, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 295}], "func_name": "run_event_011_id_011_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p1"}]}, {"event_index": 12, "event_id": 12, "x": 14, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}, {"type": "switch_on", "switch_id": 331}, {"type": "switch_on", "switch_id": 88}, {"type": "switch_off", "switch_id": 86}], "func_name": "run_event_012_id_012_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}, {"type": "switch_on", "switch_id": 331}, {"type": "switch_on", "switch_id": 88}, {"type": "switch_off", "switch_id": 86}], "func_name": "run_event_012_id_012_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 88}, {"type": "switch_off", "switch_id": 86}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_012_id_012_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 88}, {"type": "switch_off", "switch_id": 86}], "func_name": "run_event_012_id_012_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "switch_on", "switch_id": 331}, {"type": "has_item", "item_id": 1}, {"type": "switch_off", "switch_id": 86}], "func_name": "run_event_012_id_012_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "switch_on", "switch_id": 331}, {"type": "has_item", "item_id": 2}, {"type": "switch_off", "switch_id": 86}], "func_name": "run_event_012_id_012_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 129, "conditions": [{"type": "switch_on", "switch_id": 331}, {"type": "has_item", "item_id": 129}, {"type": "switch_off", "switch_id": 86}], "func_name": "run_event_012_id_012_p6"}, {"page_index": 7, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_off", "switch_id": 86}], "func_name": "run_event_012_id_012_p7"}, {"page_index": 8, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_off", "switch_id": 86}], "func_name": "run_event_012_id_012_p8"}, {"page_index": 9, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_012_p9"}]}, {"event_index": 13, "event_id": 13, "x": 60, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_013_p0"}]}, {"event_index": 14, "event_id": 14, "x": 61, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p0"}]}, {"event_index": 15, "event_id": 15, "x": 61, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 93}], "func_name": "run_event_015_id_015_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_015_p1"}]}, {"event_index": 16, "event_id": 16, "x": 62, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 94}], "func_name": "run_event_016_id_016_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_016_p1"}]}, {"event_index": 17, "event_id": 17, "x": 47, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 95}], "func_name": "run_event_017_id_017_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_017_p1"}]}, {"event_index": 18, "event_id": 18, "x": 6, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 214}], "func_name": "run_event_018_id_018_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 23}, {"type": "switch_on", "switch_id": 127}], "func_name": "run_event_018_id_018_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 127}], "func_name": "run_event_018_id_018_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_018_p3"}]}, {"event_index": 19, "event_id": 19, "x": 16, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_019_p0"}]}, {"event_index": 20, "event_id": 20, "x": 40, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_020_p0"}]}, {"event_index": 21, "event_id": 21, "x": 16, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_021_p0"}]}, {"event_index": 22, "event_id": 22, "x": 0, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_022_p0"}]}, {"event_index": 23, "event_id": 23, "x": 61, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 74, "trigger_dir_mask": 72, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_023_p0"}]}, {"event_index": 24, "event_id": 24, "x": 16, "y": 63, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 85}], "func_name": "run_event_024_id_024_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 12, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_024_id_024_p1"}]}, {"event_index": 25, "event_id": 25, "x": 3, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_025_p0"}]}, {"event_index": 26, "event_id": 28, "x": 13, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_026_id_028_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_028_p1"}]}, {"event_index": 27, "event_id": 29, "x": 45, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_027_id_029_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_027_id_029_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_029_p2"}]}, {"event_index": 28, "event_id": 33, "x": 8, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_033_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_033_p1"}]}, {"event_index": 29, "event_id": 34, "x": 57, "y": 63, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_034_p0"}]}, {"event_index": 30, "event_id": 35, "x": 60, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 174}], "func_name": "run_event_030_id_035_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 125}], "func_name": "run_event_030_id_035_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_035_p2"}]}, {"event_index": 31, "event_id": 36, "x": 8, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 214}], "func_name": "run_event_031_id_036_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 23}], "func_name": "run_event_031_id_036_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_036_p2"}]}, {"event_index": 32, "event_id": 37, "x": 14, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}, {"type": "switch_on", "switch_id": 86}, {"type": "switch_on", "switch_id": 274}], "func_name": "run_event_032_id_037_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}, {"type": "switch_on", "switch_id": 86}, {"type": "switch_on", "switch_id": 274}], "func_name": "run_event_032_id_037_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 274}, {"type": "switch_on", "switch_id": 86}], "func_name": "run_event_032_id_037_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 274}, {"type": "switch_on", "switch_id": 86}], "func_name": "run_event_032_id_037_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "switch_on", "switch_id": 86}, {"type": "has_item", "item_id": 1}], "func_name": "run_event_032_id_037_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "switch_on", "switch_id": 86}, {"type": "has_item", "item_id": 2}], "func_name": "run_event_032_id_037_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 129, "conditions": [{"type": "switch_on", "switch_id": 86}, {"type": "has_item", "item_id": 129}], "func_name": "run_event_032_id_037_p6"}, {"page_index": 7, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 86}], "func_name": "run_event_032_id_037_p7"}, {"page_index": 8, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_037_p8"}]}, {"event_index": 33, "event_id": 38, "x": 15, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 295}, {"type": "switch_on", "switch_id": 274}], "func_name": "run_event_033_id_038_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 295}, {"type": "switch_on", "switch_id": 88}], "func_name": "run_event_033_id_038_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 295}], "func_name": "run_event_033_id_038_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_038_p3"}]}, {"event_index": 34, "event_id": 40, "x": 6, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 127}], "func_name": "run_event_034_id_040_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_040_p1"}]}, {"event_index": 35, "event_id": 41, "x": 6, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_041_p0"}]}, {"event_index": 36, "event_id": 42, "x": 9, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 105}], "func_name": "run_event_036_id_042_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_042_p1"}]}, {"event_index": 37, "event_id": 43, "x": 9, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_043_p0"}]}, {"event_index": 38, "event_id": 45, "x": 8, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 83}], "func_name": "run_event_038_id_045_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 214}], "func_name": "run_event_038_id_045_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 364}], "func_name": "run_event_038_id_045_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 301}, {"type": "switch_on", "switch_id": 302}, {"type": "switch_on", "switch_id": 303}, {"type": "switch_on", "switch_id": 304}, {"type": "switch_on", "switch_id": 305}, {"type": "switch_on", "switch_id": 306}], "func_name": "run_event_038_id_045_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 300}], "func_name": "run_event_038_id_045_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 180}], "func_name": "run_event_038_id_045_p5"}, {"page_index": 6, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 292}], "func_name": "run_event_038_id_045_p6"}, {"page_index": 7, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_045_p7"}]}, {"event_index": 39, "event_id": 47, "x": 9, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 11, "sprite_file": "obj_0B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_047_p0"}]}, {"event_index": 40, "event_id": 48, "x": 15, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 293}], "func_name": "run_event_040_id_048_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_048_p1"}]}, {"event_index": 41, "event_id": 49, "x": 61, "y": 64, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 12}], "func_name": "run_event_041_id_049_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_049_p1"}]}, {"event_index": 42, "event_id": 50, "x": 14, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 384}], "func_name": "run_event_042_id_050_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_050_p1"}]}, {"event_index": 43, "event_id": 51, "x": 11, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 292}], "func_name": "run_event_043_id_051_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 77}], "func_name": "run_event_043_id_051_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_051_p2"}]}, {"event_index": 44, "event_id": 53, "x": 20, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_053_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_053_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_053_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_053_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_053_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_053_p5"}, {"page_index": 6, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_053_p6"}, {"page_index": 7, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_053_p7"}, {"page_index": 8, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_053_p8"}]}, {"event_index": 45, "event_id": 55, "x": 29, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_055_p0"}]}, {"event_index": 46, "event_id": 56, "x": 31, "y": 7, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_056_p0"}]}, {"event_index": 47, "event_id": 57, "x": 9, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 76, "conditions": [{"type": "has_item", "item_id": 76}], "func_name": "run_event_047_id_057_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 1, "conditions": [], "func_name": "run_event_047_id_057_p1"}]}, {"event_index": 48, "event_id": 58, "x": 28, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_058_p0"}]}, {"event_index": 49, "event_id": 59, "x": 8, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 98, "trigger_dir_mask": 96, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 27}], "func_name": "run_event_049_id_059_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 59, "conditions": [], "func_name": "run_event_049_id_059_p1"}]}, {"event_index": 50, "event_id": 60, "x": 39, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 81}], "func_name": "run_event_050_id_060_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_060_p1"}]}, {"event_index": 51, "event_id": 61, "x": 38, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 46}], "func_name": "run_event_051_id_061_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "switch_on", "switch_id": 81}], "func_name": "run_event_051_id_061_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_061_p2"}]}, {"event_index": 52, "event_id": 9, "x": 57, "y": 62, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 119}], "func_name": "run_event_052_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_009_p1"}]}, {"event_index": 53, "event_id": 72, "x": 14, "y": 33, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 114}], "func_name": "run_event_053_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_072_p1"}]}, {"event_index": 54, "event_id": 72, "x": 63, "y": 45, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 117}], "func_name": "run_event_054_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_072_p1"}]}, {"event_index": 55, "event_id": 72, "x": 3, "y": 61, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 118}], "func_name": "run_event_055_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_072_p1"}]}, {"event_index": 56, "event_id": 72, "x": 20, "y": 22, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 110}], "func_name": "run_event_056_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_072_p1"}]}, {"event_index": 57, "event_id": 9, "x": 63, "y": 33, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 15}], "func_name": "run_event_057_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_057_id_009_p1"}]}, {"event_index": 58, "event_id": 9, "x": 18, "y": 38, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 19}], "func_name": "run_event_058_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_009_p1"}]}, {"event_index": 59, "event_id": 6, "x": 63, "y": 40, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 27}], "func_name": "run_event_059_id_006_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_059_id_006_p1"}]}, {"event_index": 60, "event_id": 35, "x": 61, "y": 26, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 230}], "func_name": "run_event_060_id_035_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_035_p1"}]}, {"event_index": 61, "event_id": 35, "x": 15, "y": 43, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 231}], "func_name": "run_event_061_id_035_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_061_id_035_p1"}]}, {"event_index": 62, "event_id": 18, "x": 3, "y": 6, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 113}], "func_name": "run_event_062_id_018_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 54, "sprite_file": "char_builtin_36_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_018_p1"}]}, {"event_index": 63, "event_id": 62, "x": 46, "y": 58, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 37}], "func_name": "run_event_063_id_062_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_062_p1"}]}, {"event_index": 64, "event_id": 2, "x": 16, "y": 47, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 22}], "func_name": "run_event_064_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_064_id_002_p1"}]}, {"event_index": 65, "event_id": 50, "x": 62, "y": 35, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 176}], "func_name": "run_event_065_id_050_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 68, "sprite_file": "char_builtin_44.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 250, "trigger_dir_mask": 120, "is_ghost": true, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_050_p1"}]}, {"event_index": 66, "event_id": 39, "x": 16, "y": 52, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 24}], "func_name": "run_event_066_id_039_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 68, "sprite_file": "char_builtin_44.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 250, "trigger_dir_mask": 120, "is_ghost": true, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_039_p1"}]}, {"event_index": 67, "event_id": 54, "x": 3, "y": 13, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 110, "sprite_file": "obj_6E_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 33}], "func_name": "run_event_067_id_054_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 108, "sprite_file": "obj_6C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 84, "conditions": [], "func_name": "run_event_067_id_054_p1"}]}, {"event_index": 68, "event_id": 6, "x": 14, "y": 48, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 168}], "func_name": "run_event_068_id_006_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_006_p1"}]}, {"event_index": 69, "event_id": 32, "x": 13, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_069_id_032_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_032_p1"}]}, {"event_index": 70, "event_id": 32, "x": 13, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_070_id_032_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_032_p1"}]}, {"event_index": 71, "event_id": 32, "x": 13, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_071_id_032_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_032_p1"}]}, {"event_index": 72, "event_id": 32, "x": 13, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_072_id_032_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_032_p1"}]}, {"event_index": 73, "event_id": 29, "x": 44, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_073_id_029_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_073_id_029_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_029_p2"}]}, {"event_index": 74, "event_id": 27, "x": 0, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_027_p0"}]}, {"event_index": 75, "event_id": 27, "x": 0, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_027_p0"}]}, {"event_index": 76, "event_id": 27, "x": 0, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_027_p0"}]}, {"event_index": 77, "event_id": 27, "x": 0, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_027_p0"}]}, {"event_index": 78, "event_id": 27, "x": 0, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_027_p0"}]}]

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
	GameRegistry.remove_party_member(7)
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	await PartyCaterpillar.move_party_to(Vector2i(61, 44))
	await EventDirector.call_map_event(35, 2)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	GameRegistry.set_switch(88, false)
	GameRegistry.set_switch(274, false)
	GameRegistry.set_switch(331, false)
	await EventDirector.call_map_event(33, 1)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	GameRegistry.set_switch(331, false)

func run_intro_p3() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	GameRegistry.set_switch(88, false)
	GameRegistry.set_switch(274, false)
	GameRegistry.set_switch(331, false)

func run_event_000_id_000_p0() -> void:
	pass

func run_event_000_id_000_p1() -> void:
	await EventDirector.call_map_event(53, 7)

func run_event_000_id_000_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(271, true)
			await EventDirector.call_map_event(53, 6)
			return
		_:
			pass

func run_event_001_id_001_p0() -> void:
	pass

func run_event_001_id_001_p1() -> void:
	await EventDirector.call_map_event(53, 7)

func run_event_001_id_001_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(270, true)
			await EventDirector.call_map_event(53, 6)
			return
		_:
			pass

func run_event_002_id_002_p0() -> void:
	pass

func run_event_002_id_002_p1() -> void:
	await EventDirector.call_map_event(53, 7)

func run_event_002_id_002_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(272, true)
			await EventDirector.call_map_event(53, 6)
			return
		_:
			pass

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(17, 50), 0)

func run_event_004_id_004_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(16, 46), 0)

func run_event_004_id_004_p1() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(15, 50), 0)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(5, Vector2i(2, 3), 0)

func run_event_006_id_006_p1() -> void:
	await MenuStack.show_message("This barrel is blocking the\ndoor to the breakroom. The\nright tool could smash it.", 0)

func run_event_007_id_007_p0() -> void:
	pass

func run_event_007_id_007_p1() -> void:
	GameRegistry.set_switch(46, true)
	GameRegistry.set_switch(81, true)
	await EventDirector.call_map_event(61, 3)

func run_event_007_id_007_p2() -> void:
	AudioDirector.play_sfx(23, 18)
	await EventDirector.move_active_event_to(Vector2i(38, 29), 16)
	GameRegistry.set_switch(81, true)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	await GameMain.change_map(20, Vector2i(39, 41), 0)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	await GameMain.change_map(20, Vector2i(57, 62), 0)

func run_event_009_id_009_p1() -> void:
	GameRegistry.set_switch(92, true)
	await EventDirector.call_map_event(9, 2)

func run_event_010_id_010_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	await GameMain.change_map(20, Vector2i(61, 62), 0)

func run_event_010_id_010_p1() -> void:
	GameRegistry.set_switch(91, true)
	await EventDirector.call_map_event(10, 2)

func run_event_011_id_011_p0() -> void:
	pass

func run_event_011_id_011_p1() -> void:
	pass

func run_event_012_id_012_p0() -> void:
	await EventDirector.call_map_event(53, 9)

func run_event_012_id_012_p1() -> void:
	await EventDirector.call_map_event(53, 4)

func run_event_012_id_012_p2() -> void:
	await EventDirector.call_map_event(53, 8)

func run_event_012_id_012_p3() -> void:
	await EventDirector.call_map_event(53, 5)

func run_event_012_id_012_p4() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.set_switch(88, true)
			await EventDirector.call_map_event(12, 7)
			return
		_:
			await EventDirector.call_map_event(12, 2)

func run_event_012_id_012_p5() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.set_switch(88, true)
			await EventDirector.call_map_event(12, 7)
			return
		_:
			await EventDirector.call_map_event(12, 2)

func run_event_012_id_012_p6() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.set_switch(88, true)
			await EventDirector.call_map_event(12, 7)
			return
		_:
			await EventDirector.call_map_event(12, 2)

func run_event_012_id_012_p7() -> void:
	GameRegistry.set_switch(331, true)
	await MenuStack.show_message("A wild TRASH CAN!\nCatch it with a HOOK to\ndeposit trash.", 0)

func run_event_012_id_012_p8() -> void:
	await EventDirector.call_map_event(53, 2)

func run_event_012_id_012_p9() -> void:
	pass

func run_event_013_id_013_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	PartyCaterpillar.set_leader_facing(2)
	await GameMain.change_map(20, Vector2i(59, 41), 0)

func run_event_014_id_014_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	PartyCaterpillar.set_leader_facing(2)
	await GameMain.change_map(20, Vector2i(61, 39), 0)

func run_event_015_id_015_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	await GameMain.change_map(20, Vector2i(61, 28), 0)

func run_event_015_id_015_p1() -> void:
	GameRegistry.set_switch(93, true)
	await EventDirector.call_map_event(15, 2)

func run_event_016_id_016_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	await GameMain.change_map(20, Vector2i(61, 28), 0)

func run_event_016_id_016_p1() -> void:
	GameRegistry.set_switch(94, true)
	await EventDirector.call_map_event(16, 2)

func run_event_017_id_017_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	await GameMain.change_map(20, Vector2i(56, 30), 0)

func run_event_017_id_017_p1() -> void:
	GameRegistry.set_switch(95, true)
	await EventDirector.call_map_event(17, 2)

func run_event_018_id_018_p0() -> void:
	pass

func run_event_018_id_018_p1() -> void:
	await MenuStack.show_message("Scurvy:\n  Did you find something?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Scurvy:\n  Let's see...\nHuh...      infine preciso?\nSounds like Italian.\n  Can you take this to\nMolder? I'm going to dig\naround here some more.", 0)
			return
		_:
			pass

func run_event_018_id_018_p2() -> void:
	await MenuStack.show_message("Scurvy:\n  That Japanese scientist\nwas kind enough to give me\na key to this room.\n  Help me search for clues.", 0)

func run_event_018_id_018_p3() -> void:
	pass

func run_event_019_id_019_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	await GameMain.change_map(20, Vector2i(9, 49), 0)

func run_event_020_id_020_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	PartyCaterpillar.set_leader_facing(2)
	await GameMain.change_map(20, Vector2i(42, 30), 0)

func run_event_021_id_021_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	PartyCaterpillar.set_leader_facing(2)
	await GameMain.change_map(20, Vector2i(9, 28), 0)

func run_event_022_id_022_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(63, 50), 0)

func run_event_023_id_023_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(61, 41), 0)

func run_event_024_id_024_p0() -> void:
	pass

func run_event_024_id_024_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(85, true)

func run_event_025_id_025_p0() -> void:
	await MenuStack.show_message("This door needs a Piano Key\nto open.", 0)

func run_event_026_id_028_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_026_id_028_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_027_id_029_p0() -> void:
	await EventDirector.call_map_event(53, 4)

func run_event_027_id_029_p1() -> void:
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

func run_event_027_id_029_p2() -> void:
	await MenuStack.show_message("\n  Screw-Machine Dumpster", 0)

func run_event_028_id_033_p0() -> void:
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
							AudioDirector.play_sfx(30, 13)
							await MenuStack.show_message("Trash", 0)
							GameRegistry.add_item(134, 1)
							return
						1:
							AudioDirector.play_sfx(30, 13)
							await MenuStack.show_message("Cheetos", 0)
							GameRegistry.add_item(37, 1)
							return
						_:
							AudioDirector.play_sfx(30, 13)
							await MenuStack.show_message("Rubber Bands!", 0)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							return
				1:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Nutrients!", 0)
					GameRegistry.add_item(8, 1)
					return
				_:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Skittles +2", 0)
					GameRegistry.add_item(36, 1)
					return
		1:
			AudioDirector.play_sfx(76, 7)
			await MenuStack.show_message("a Greasy Rag", 0)
			GameRegistry.add_item(140, 1)
			return
		_:
			AudioDirector.play_sfx(30, 13)
			await MenuStack.show_message("Doritos!", 0)
			GameRegistry.add_item(38, 1)

func run_event_028_id_033_p1() -> void:
	await MenuStack.show_message("\n      SCREW - MACHINE", 4)
	GameRegistry.set_switch(113, false)

func run_event_029_id_034_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(54, 63), 16)

func run_event_030_id_035_p0() -> void:
	pass

func run_event_030_id_035_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(60, 44), 16)
	EventDirector.set_active_event_dir(1)
	PartyCaterpillar.set_leader_facing(3)
	await MenuStack.show_message("Scurvy:\n  Thank you very much.", 0)
	GameRegistry.revive_and_restore_party()
	PartyCaterpillar.set_leader_facing(2)
	await EventDirector.move_active_event_to(Vector2i(60, 52), 16)
	GameRegistry.set_switch(174, true)
	await EventDirector.call_map_event(35, 3)

func run_event_030_id_035_p2() -> void:
	pass

func run_event_031_id_036_p0() -> void:
	pass

func run_event_031_id_036_p1() -> void:
	pass

func run_event_031_id_036_p2() -> void:
	await MenuStack.show_message("There's a folder in this\nfile cabinet.\n  It says: 'K.F.B.B.U.P.\"", 0)
	var _branch_0: int = await MenuStack.show_choices(["Open it.", "Don't open it."])
	match _branch_0:
		0:
			AudioDirector.play_bgm(4)
			await MenuStack.show_message("Inside you found a detailed\ndrawing of what appears to\nbe a ball-bearing. In addi-\ntion to an inner and outer\nring, it has a third MIDDLE\nring.\nThe words: 'INFINE PRECISO\"\nare written at the bottom\nof the page.", 0)
			AudioDirector.play_bgm(7)
			GameRegistry.add_item(23, 1)
			AudioDirector.play_bgm(7)
			return
		_:
			pass

func run_event_032_id_037_p0() -> void:
	await EventDirector.call_map_event(53, 9)

func run_event_032_id_037_p1() -> void:
	await EventDirector.call_map_event(53, 4)

func run_event_032_id_037_p2() -> void:
	await EventDirector.call_map_event(53, 8)

func run_event_032_id_037_p3() -> void:
	await EventDirector.call_map_event(53, 5)

func run_event_032_id_037_p4() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.set_switch(274, true)
			await EventDirector.call_map_event(37, 6)
			return
		_:
			await EventDirector.call_map_event(37, 2)

func run_event_032_id_037_p5() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.set_switch(274, true)
			await EventDirector.call_map_event(37, 6)
			return
		_:
			await EventDirector.call_map_event(37, 2)

func run_event_032_id_037_p6() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.set_switch(274, true)
			await EventDirector.call_map_event(37, 6)
			return
		_:
			await EventDirector.call_map_event(37, 2)

func run_event_032_id_037_p7() -> void:
	await EventDirector.call_map_event(53, 2)

func run_event_032_id_037_p8() -> void:
	pass

func run_event_033_id_038_p0() -> void:
	GameRegistry.set_switch(86, true)
	GameRegistry.set_switch(88, true)
	await GameMain.change_map(8, Vector2i(15, 58), 0)

func run_event_033_id_038_p1() -> void:
	GameRegistry.set_switch(86, true)
	await GameMain.change_map(8, Vector2i(15, 58), 0)

func run_event_033_id_038_p2() -> void:
	await GameMain.change_map(8, Vector2i(15, 58), 0)

func run_event_033_id_038_p3() -> void:
	pass

func run_event_034_id_040_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(7, Vector2i(6, 58), 0)

func run_event_034_id_040_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("This door is locked.\nIt says:  'Spindle Lab\".", 0)

func run_event_035_id_041_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(7, Vector2i(6, 54), 0)

func run_event_036_id_042_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(7, Vector2i(9, 45), 0)

func run_event_036_id_042_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("This door is locked.\n   It says:\n  'Grease Research Lab\".", 0)

func run_event_037_id_043_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(7, Vector2i(9, 49), 0)

func run_event_038_id_045_p0() -> void:
	await EventDirector.call_map_event(45, 2)

func run_event_038_id_045_p1() -> void:
	await MenuStack.show_message("Scientist:\n  Pardon me, I forgot you\nwould need this -", 0)
	GameRegistry.add_item(83, 1)
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You got a KEY!!", 0)
	await MenuStack.show_message("Scientist:\n   But, if anyone asks, you\ndidn't get it from me, OK?", 0)

func run_event_038_id_045_p2() -> void:
	await EventDirector.call_map_event(45, 2)

func run_event_038_id_045_p3() -> void:
	await MenuStack.show_message("Scientist:\n  I hope this works. By\nneutralizing the poison of\nthe D4M grease in the\nFilter Room, the contamina-\ntion should have stopped.\nTHANK YOU!!!\n\n\nTim:\n  Aren't you forgetting\nsomething?\nScientist:\n Hmmm?         - Oh, right.\nThe explanation.\n  All I can say is-\ncheck the Q.C. lab...", 0)
	GameRegistry.set_switch(364, true)

func run_event_038_id_045_p4() -> void:
	await MenuStack.show_message("Scientist:\n Need some antidote to take\nto the Filter Room?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_bgm(32)
			await MenuStack.open_shop([77], false)
			AudioDirector.play_bgm(7)
			return
		_:
			pass

func run_event_038_id_045_p5() -> void:
	await MenuStack.show_message("Scientist:\n  Well, was the Filter Room\ncontaminated?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Scientist:\n  No... That means...  that\nthe whole factory must be\ncontaminated!\n  Our only hope is to dump\nsome of this antidote into\nthe Filter Room pools.\n That should neutralize the\npoison.\nTim:\n  Why would NSK condone the\nuse of such a hazardous\nsubstance?\n\n\nScientist:\n I'm sorry, I can't discuss\nthat. It's TOP SECRET.\nTim:\n  C'mon, I think we deserve\nto know.\nScientist:\n  I'll tell you what, if\nyou take the antidote to\nthe Filter Room and dump\nsome into each of the 6\npools, then maybe I'll ex-\nplain it.", 0)
			GameRegistry.set_switch(300, true)
			return
		_:
			await MenuStack.show_message("Scientist:\n  That's a relief - HEY!\nwhat's that on your shoes?", 0)

func run_event_038_id_045_p6() -> void:
	await MenuStack.show_message("Scientist:\n  Need some antidote?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_bgm(32)
			await MenuStack.open_shop([77], false)
			AudioDirector.play_bgm(7)
			await MenuStack.show_message("Scientist:\n  Please use this Antidote\nif you are poisoned, or if\nsomeone else you find has\nbeen exposed to contamina-\ntion.", 0)
			return
		_:
			pass

func run_event_038_id_045_p7() -> void:
	pass

func run_event_039_id_047_p0() -> void:
	await MenuStack.show_message(" The cover of this notebook\nsays:\n  'New Grease Experiments\"\n     Will you read it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			EventDirector.set_active_event_gfx("map_object", 12, "obj_0C_p1.png", 1)
			await ScreenFX.fade_screen_tint(7, 48, 48, 48)
			AudioDirector.play_bgm(29)
			AudioDirector.set_bgm_tempo_index(5)
			await MenuStack.show_message("8/1 -\n  'New grease arrived to\nClarinda plant for tests.\nCode: D4M\"\n\n8/7 -\n  'Initial testing success-\nful, however, some employ-\nees have complained about\nside-effects. Further study\nrequired.\"\n\n\n8/15 -\n   'There appears to be a\nconnection between D4M and\noutbreaks of skin rashes,\nlesions, mutations and even\npsychotic behavior.\nRequesting termination of\ntesting.\"\n\n8/16 -\n  'Request for termination\nof D4M testing denied. Will\nproceed with final stage.\nHowever, I will continue to\nwork on antidote.\"\n\n8/18 -\n  'Employee #686 has\nvolunteered to handle final\ninsertion of D4M, and per-\nform Spin Test.\"", 3)
			AudioDirector.play_bgm(7)
			ScreenFX.set_screen_tint(6, 128, 128, 128)
			await ScreenFX.fade_screen_tint(1, 72, 152, 80)
			return
		_:
			pass

func run_event_040_id_048_p0() -> void:
	pass

func run_event_040_id_048_p1() -> void:
	pass

func run_event_041_id_049_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(5, Vector2i(15, 9), 0)

func run_event_041_id_049_p1() -> void:
	await MenuStack.show_message("Unlock shortcut to the\nScrew-Machine break room?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(63, 10)
			GameRegistry.set_switch(12, true)
			await GameMain.change_map(5, Vector2i(15, 9), 0)
			return
		_:
			pass

func run_event_042_id_050_p0() -> void:
	pass

func run_event_042_id_050_p1() -> void:
	pass

func run_event_043_id_051_p0() -> void:
	pass

func run_event_043_id_051_p1() -> void:
	pass

func run_event_043_id_051_p2() -> void:
	await MenuStack.show_message("  On the desk you found a\nsmall vial containing a\nstrange fluid.\nWill you take it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(46, 10)
			await MenuStack.show_message("You got:  The Antidote!", 0)
			GameRegistry.add_item(77, 1)
			return
		_:
			pass

func run_event_044_id_053_p0() -> void:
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

func run_event_044_id_053_p1() -> void:
	await MenuStack.show_message("Set free?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(274, false)
			GameRegistry.set_switch(88, false)
			return
		_:
			pass

func run_event_044_id_053_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(3, 10)
			await MenuStack.show_message("Deposit Bag of Trash first.", 0)
			return
		_:
			pass

func run_event_044_id_053_p3() -> void:
	AudioDirector.play_sfx(55, 9)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(45, 10)
	GameRegistry.add_item(130, 1)
	AudioDirector.adjust_bgm_speed(5)
	await MenuStack.show_message("Party Encumbered.", 0)

func run_event_044_id_053_p4() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(49, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You Hooked it!", 0)

func run_event_044_id_053_p5() -> void:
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

func run_event_044_id_053_p6() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found: Pure Energy!", 0)
	GameRegistry.add_item(63, 1)

func run_event_044_id_053_p7() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(21, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 8)
	GameRegistry.change_party_hp(-5)
	await MenuStack.show_message("You were not victorious.\nHP -5", 0)

func run_event_044_id_053_p8() -> void:
	await ScreenFX.play_screen_effect(5, 76, 0, 0)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	GameRegistry.cure_party_status()
	GameRegistry.change_party_hp(1000)
	GameRegistry.change_party_mp(1000)

func run_event_045_id_055_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.set_switch(451, true)
	await GameMain.change_map(20, Vector2i(26, 37), 2)

func run_event_046_id_056_p0() -> void:
	AudioDirector.play_sfx(7, 8)
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(32, 35), 2)

func run_event_047_id_057_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(105, true)
	await GameMain.change_map(7, Vector2i(9, 45), 0)

func run_event_047_id_057_p1() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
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
			await EventDirector.call_map_event(57, 2)

func run_event_048_id_058_p0() -> void:
	AudioDirector.play_sfx(7, 8)
	await GameMain.change_map(2, Vector2i(17, 13), 2)

func run_event_049_id_059_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	await EventDirector.move_active_event_to(Vector2i(9, 62), 0)

func run_event_049_id_059_p1() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(27, true)

func run_event_050_id_060_p0() -> void:
	pass

func run_event_050_id_060_p1() -> void:
	await MenuStack.show_message("This pile of dirt needs\nSWEPT up.", 0)

func run_event_051_id_061_p0() -> void:
	AudioDirector.play_sfx(55, 10)

func run_event_051_id_061_p1() -> void:
	GameRegistry.set_switch(46, true)
	await EventDirector.call_map_event(61, 3)

func run_event_051_id_061_p2() -> void:
	pass

func run_event_052_id_009_p0() -> void:
	pass

func run_event_052_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found:  Mountain Dew!", 0)
	GameRegistry.add_item(62, 1)

func run_event_053_id_072_p0() -> void:
	pass

func run_event_053_id_072_p1() -> void:
	await EventDirector.call_map_event(33, 2)

func run_event_054_id_072_p0() -> void:
	pass

func run_event_054_id_072_p1() -> void:
	await EventDirector.call_map_event(33, 2)

func run_event_055_id_072_p0() -> void:
	pass

func run_event_055_id_072_p1() -> void:
	await EventDirector.call_map_event(33, 2)

func run_event_056_id_072_p0() -> void:
	pass

func run_event_056_id_072_p1() -> void:
	await EventDirector.call_map_event(33, 2)

func run_event_057_id_009_p0() -> void:
	pass

func run_event_057_id_009_p1() -> void:
	await EventDirector.call_map_event(53, 3)

func run_event_058_id_009_p0() -> void:
	pass

func run_event_058_id_009_p1() -> void:
	await EventDirector.call_map_event(53, 3)

func run_event_059_id_006_p0() -> void:
	pass

func run_event_059_id_006_p1() -> void:
	await MenuStack.show_message("You found a cheap, flimsy,\naluminum Dust Pan!", 0)
	AudioDirector.play_sfx(76, 7)
	GameRegistry.add_item(113, 1)

func run_event_060_id_035_p0() -> void:
	pass

func run_event_060_id_035_p1() -> void:
	await EventDirector.call_map_event(53, 1)

func run_event_061_id_035_p0() -> void:
	pass

func run_event_061_id_035_p1() -> void:
	await EventDirector.call_map_event(53, 1)

func run_event_062_id_018_p0() -> void:
	pass

func run_event_062_id_018_p1() -> void:
	await MenuStack.run_battle([38], 19, false)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await ScreenFX.play_screen_effect(1, 52, 1, 0)
	AudioDirector.play_sfx(75, 10)
	GameRegistry.add_item(81, 1)
	await MenuStack.show_message("  Hooray!!\nCheck your inventory for a\nsuprise!", 0)

func run_event_063_id_062_p0() -> void:
	pass

func run_event_063_id_062_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n    A new Wet Mop Head!", 0)
	GameRegistry.add_item(117, 1)

func run_event_064_id_002_p0() -> void:
	pass

func run_event_064_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(379, true)

func run_event_065_id_050_p0() -> void:
	pass

func run_event_065_id_050_p1() -> void:
	await MenuStack.show_message("Imaginary monkey:\n When you see a grease spot\nnext to a box, that usually\nmeans the box can be moved\nin that direction.", 0)
	AudioDirector.play_sfx(77, 10)

func run_event_066_id_039_p0() -> void:
	pass

func run_event_066_id_039_p1() -> void:
	await MenuStack.show_message("Imaginary monkey:\nYou cannot USE an item when\nit is EQUIPPED.", 0)
	AudioDirector.play_sfx(77, 10)

func run_event_067_id_054_p0() -> void:
	pass

func run_event_067_id_054_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	EventDirector.set_active_event_gfx("map_object", 110, "obj_6E_p1.png", 1)
	GameRegistry.add_item(84, -1)

func run_event_068_id_006_p0() -> void:
	pass

func run_event_068_id_006_p1() -> void:
	await EventDirector.call_map_event(33, 2)

func run_event_069_id_032_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_069_id_032_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_070_id_032_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_070_id_032_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_071_id_032_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_071_id_032_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_072_id_032_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_072_id_032_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	await GameMain.change_map(9, Vector2i(17, 59), 0)

func run_event_073_id_029_p0() -> void:
	await EventDirector.call_map_event(53, 4)

func run_event_073_id_029_p1() -> void:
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

func run_event_073_id_029_p2() -> void:
	await MenuStack.show_message("\n  Screw-Machine Dumpster", 0)

func run_event_074_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(63, 50), 0)

func run_event_075_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(63, 50), 0)

func run_event_076_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(63, 50), 0)

func run_event_077_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(63, 50), 0)

func run_event_078_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(63, 50), 0)
