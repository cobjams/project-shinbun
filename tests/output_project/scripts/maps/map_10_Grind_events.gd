extends Node2D
## Generated PS1 RPG Maker map script for Map 10: Grind

@export var map_id: int = 10
@export var map_name: String = "Grind"
@export var map_width: int = 58
@export var map_height: int = 65
@export var bgm_id: int = 6
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 10, "map_name": "Grind", "rate": 3, "battle_bg_id": 0, "monster_ids": [9, 6, 7, 3, 5, 2], "monster_names": ["Griffin", "ChevronGreen", "Blue Polyrex", "Cut-Box", "I'm VINEMAN!", "Zombie Plant"], "raw": [3, 36, 45, 10, 9, 0, 6, 7, 0, 0, 0, 0, 0, 3, 5, 2, 60, 48, 2, 9, 0, 7, 10, 0, 0, 0, 0, 0, 7, 60, 26, 3, 11, 34, 7, 10, 0, 0, 0, 0, 0, 3, 15, 26, 3, 10, 34, 7, 10, 0, 0, 0, 0, 0, 3, 49, 25, 7]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 119}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [], "func_name": "run_intro_p2"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 10, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 54, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 4, "y": 3, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 55, "conditions": [{"type": "has_item", "item_id": 55}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 1, "conditions": [], "func_name": "run_event_002_id_002_p1"}]}, {"event_index": 3, "event_id": 3, "x": 29, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 275}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 131}, {"type": "switch_on", "switch_id": 268}], "func_name": "run_event_003_id_003_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 131}, {"type": "has_item", "item_id": 134}], "func_name": "run_event_003_id_003_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 131}], "func_name": "run_event_003_id_003_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "has_item", "item_id": 1}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_003_id_003_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "has_item", "item_id": 2}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_003_id_003_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 129, "conditions": [{"type": "has_item", "item_id": 129}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_003_id_003_p6"}, {"page_index": 7, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p7"}]}, {"event_index": 4, "event_id": 4, "x": 57, "y": 7, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p1"}]}, {"event_index": 5, "event_id": 5, "x": 17, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p0"}]}, {"event_index": 6, "event_id": 12, "x": 39, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_012_p0"}]}, {"event_index": 7, "event_id": 13, "x": 33, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_013_p0"}]}, {"event_index": 8, "event_id": 14, "x": 30, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_014_p0"}]}, {"event_index": 9, "event_id": 17, "x": 11, "y": 63, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 180}], "func_name": "run_event_009_id_017_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 55}], "func_name": "run_event_009_id_017_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 137}], "func_name": "run_event_009_id_017_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_017_p3"}]}, {"event_index": 10, "event_id": 18, "x": 4, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 180}], "func_name": "run_event_010_id_018_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_018_p1"}]}, {"event_index": 11, "event_id": 19, "x": 35, "y": 2, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 126, "sprite_file": "obj_7E_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 324}], "func_name": "run_event_011_id_019_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_011_id_019_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_019_p2"}]}, {"event_index": 12, "event_id": 20, "x": 17, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_020_p0"}]}, {"event_index": 13, "event_id": 21, "x": 9, "y": 2, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 126, "sprite_file": "obj_7E_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 325}], "func_name": "run_event_013_id_021_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_013_id_021_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_021_p2"}]}, {"event_index": 14, "event_id": 22, "x": 2, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 296}], "func_name": "run_event_014_id_022_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "has_item", "item_id": 27}], "func_name": "run_event_014_id_022_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 60, "trigger_dir_mask": 56, "is_ghost": false, "required_item_id": 28, "conditions": [], "func_name": "run_event_014_id_022_p2"}]}, {"event_index": 15, "event_id": 24, "x": 17, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 26, "conditions": [{"type": "has_item", "item_id": 26}], "func_name": "run_event_015_id_024_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 32, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_024_p1"}]}, {"event_index": 16, "event_id": 25, "x": 6, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_025_p0"}]}, {"event_index": 17, "event_id": 28, "x": 45, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_028_p0"}]}, {"event_index": 18, "event_id": 31, "x": 42, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 28}], "func_name": "run_event_018_id_031_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_031_p1"}]}, {"event_index": 19, "event_id": 32, "x": 5, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 277}], "func_name": "run_event_019_id_032_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 133}, {"type": "switch_on", "switch_id": 268}], "func_name": "run_event_019_id_032_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 133}, {"type": "has_item", "item_id": 134}], "func_name": "run_event_019_id_032_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 133}], "func_name": "run_event_019_id_032_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "has_item", "item_id": 1}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_019_id_032_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "has_item", "item_id": 2}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_019_id_032_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 129, "conditions": [{"type": "has_item", "item_id": 129}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_019_id_032_p6"}, {"page_index": 7, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_032_p7"}]}, {"event_index": 20, "event_id": 33, "x": 35, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 20, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 28, "conditions": [], "func_name": "run_event_020_id_033_p0"}]}, {"event_index": 21, "event_id": 34, "x": 43, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_034_p0"}]}, {"event_index": 22, "event_id": 35, "x": 21, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 276}], "func_name": "run_event_022_id_035_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 132}, {"type": "switch_on", "switch_id": 268}], "func_name": "run_event_022_id_035_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 132}, {"type": "has_item", "item_id": 134}], "func_name": "run_event_022_id_035_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 132}], "func_name": "run_event_022_id_035_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "has_item", "item_id": 1}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_022_id_035_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "has_item", "item_id": 2}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_022_id_035_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 129, "conditions": [{"type": "has_item", "item_id": 129}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_022_id_035_p6"}, {"page_index": 7, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_035_p7"}]}, {"event_index": 23, "event_id": 36, "x": 45, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_036_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_036_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_036_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_036_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_036_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_036_p5"}, {"page_index": 6, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_036_p6"}]}, {"event_index": 24, "event_id": 37, "x": 2, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_037_p0"}]}, {"event_index": 25, "event_id": 38, "x": 16, "y": 7, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_038_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_038_p1"}]}, {"event_index": 26, "event_id": 45, "x": 40, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 277}], "func_name": "run_event_026_id_045_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_045_p1"}]}, {"event_index": 27, "event_id": 46, "x": 39, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 275}], "func_name": "run_event_027_id_046_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_046_p1"}]}, {"event_index": 28, "event_id": 47, "x": 39, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 276}], "func_name": "run_event_028_id_047_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_047_p1"}]}, {"event_index": 29, "event_id": 48, "x": 40, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 133}], "func_name": "run_event_029_id_048_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 132}], "func_name": "run_event_029_id_048_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 131}], "func_name": "run_event_029_id_048_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_029_id_048_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_029_id_048_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_048_p5"}]}, {"event_index": 30, "event_id": 52, "x": 43, "y": 51, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 132}], "func_name": "run_event_030_id_052_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 139}], "func_name": "run_event_030_id_052_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_052_p2"}]}, {"event_index": 31, "event_id": 53, "x": 31, "y": 10, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 133}], "func_name": "run_event_031_id_053_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 132}], "func_name": "run_event_031_id_053_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 139}], "func_name": "run_event_031_id_053_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_053_p3"}]}, {"event_index": 32, "event_id": 55, "x": 23, "y": 55, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 135}], "func_name": "run_event_032_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 132}, {"type": "switch_on", "switch_id": 133}, {"type": "switch_on", "switch_id": 134}], "func_name": "run_event_032_id_055_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 139}], "func_name": "run_event_032_id_055_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_055_p3"}]}, {"event_index": 33, "event_id": 56, "x": 15, "y": 14, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 134}], "func_name": "run_event_033_id_056_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 132}, {"type": "switch_on", "switch_id": 133}], "func_name": "run_event_033_id_056_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 139}], "func_name": "run_event_033_id_056_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_056_p3"}]}, {"event_index": 34, "event_id": 57, "x": 15, "y": 42, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 136}], "func_name": "run_event_034_id_057_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 132}, {"type": "switch_on", "switch_id": 133}, {"type": "switch_on", "switch_id": 134}, {"type": "switch_on", "switch_id": 135}], "func_name": "run_event_034_id_057_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 139}], "func_name": "run_event_034_id_057_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_057_p3"}]}, {"event_index": 35, "event_id": 58, "x": 2, "y": 39, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 137}], "func_name": "run_event_035_id_058_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 132}, {"type": "switch_on", "switch_id": 133}, {"type": "switch_on", "switch_id": 134}, {"type": "switch_on", "switch_id": 135}, {"type": "switch_on", "switch_id": 136}], "func_name": "run_event_035_id_058_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 139}], "func_name": "run_event_035_id_058_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_058_p3"}]}, {"event_index": 36, "event_id": 65, "x": 0, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_065_p0"}]}, {"event_index": 37, "event_id": 68, "x": 0, "y": 3, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_068_p0"}]}, {"event_index": 38, "event_id": 69, "x": 33, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 452}], "func_name": "run_event_038_id_069_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_069_p1"}]}, {"event_index": 39, "event_id": 70, "x": 28, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_070_p0"}]}, {"event_index": 40, "event_id": 71, "x": 29, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_071_p0"}]}, {"event_index": 41, "event_id": 72, "x": 30, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_072_p0"}]}, {"event_index": 42, "event_id": 73, "x": 28, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 26, "trigger_dir_mask": 24, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_073_p0"}]}, {"event_index": 43, "event_id": 74, "x": 22, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 74, "trigger_dir_mask": 72, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_074_p0"}]}, {"event_index": 44, "event_id": 75, "x": 27, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_075_p0"}]}, {"event_index": 45, "event_id": 76, "x": 26, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_076_p0"}]}, {"event_index": 46, "event_id": 77, "x": 25, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_077_p0"}]}, {"event_index": 47, "event_id": 78, "x": 24, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_078_p0"}]}, {"event_index": 48, "event_id": 79, "x": 23, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_079_p0"}]}, {"event_index": 49, "event_id": 80, "x": 12, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_080_p0"}]}, {"event_index": 50, "event_id": 81, "x": 16, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_081_p0"}]}, {"event_index": 51, "event_id": 82, "x": 10, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_082_p0"}]}, {"event_index": 52, "event_id": 83, "x": 1, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 198}], "func_name": "run_event_052_id_083_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_083_p1"}]}, {"event_index": 53, "event_id": 86, "x": 2, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_053_id_086_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_086_p1"}]}, {"event_index": 54, "event_id": 87, "x": 1, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_054_id_087_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_087_p1"}]}, {"event_index": 55, "event_id": 90, "x": 1, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 70}], "func_name": "run_event_055_id_090_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_090_p1"}]}, {"event_index": 56, "event_id": 92, "x": 18, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_092_p0"}]}, {"event_index": 57, "event_id": 97, "x": 35, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 11, "sprite_file": "obj_0B_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_057_id_097_p0"}]}, {"event_index": 58, "event_id": 16, "x": 9, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 139}], "func_name": "run_event_058_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_016_p1"}]}, {"event_index": 59, "event_id": 16, "x": 29, "y": 27, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 177}], "func_name": "run_event_059_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_059_id_016_p1"}]}, {"event_index": 60, "event_id": 16, "x": 28, "y": 27, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 180}], "func_name": "run_event_060_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_016_p1"}]}, {"event_index": 61, "event_id": 16, "x": 30, "y": 27, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 190}], "func_name": "run_event_061_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_061_id_016_p1"}]}, {"event_index": 62, "event_id": 6, "x": 15, "y": 35, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 189}], "func_name": "run_event_062_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_006_p1"}]}, {"event_index": 63, "event_id": 35, "x": 25, "y": 14, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 224}], "func_name": "run_event_063_id_035_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_035_p1"}]}, {"event_index": 64, "event_id": 35, "x": 9, "y": 54, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 225}], "func_name": "run_event_064_id_035_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_064_id_035_p1"}]}, {"event_index": 65, "event_id": 33, "x": 17, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 76}], "func_name": "run_event_065_id_033_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_033_p1"}]}, {"event_index": 66, "event_id": 32, "x": 13, "y": 58, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 52}], "func_name": "run_event_066_id_032_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_032_p1"}]}, {"event_index": 67, "event_id": 6, "x": 10, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 221}], "func_name": "run_event_067_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_067_id_006_p1"}]}, {"event_index": 68, "event_id": 6, "x": 11, "y": 54, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 56}], "func_name": "run_event_068_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_006_p1"}]}, {"event_index": 69, "event_id": 80, "x": 14, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_080_p0"}]}, {"event_index": 70, "event_id": 80, "x": 15, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_080_p0"}]}, {"event_index": 71, "event_id": 80, "x": 11, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_080_p0"}]}, {"event_index": 72, "event_id": 80, "x": 13, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_080_p0"}]}, {"event_index": 73, "event_id": 48, "x": 39, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 133}], "func_name": "run_event_073_id_048_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 132}], "func_name": "run_event_073_id_048_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 131}], "func_name": "run_event_073_id_048_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_073_id_048_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_073_id_048_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_048_p5"}]}, {"event_index": 74, "event_id": 48, "x": 39, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 133}], "func_name": "run_event_074_id_048_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 132}], "func_name": "run_event_074_id_048_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 131}], "func_name": "run_event_074_id_048_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_074_id_048_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_074_id_048_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_048_p5"}]}, {"event_index": 75, "event_id": 48, "x": 40, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 133}], "func_name": "run_event_075_id_048_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 132}], "func_name": "run_event_075_id_048_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 268}, {"type": "has_item", "item_id": 131}], "func_name": "run_event_075_id_048_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_075_id_048_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_075_id_048_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_048_p5"}]}, {"event_index": 76, "event_id": 85, "x": 2, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_076_id_085_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_085_p1"}]}, {"event_index": 77, "event_id": 85, "x": 2, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_077_id_085_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_085_p1"}]}, {"event_index": 78, "event_id": 5, "x": 57, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_078_id_005_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_005_p1"}]}, {"event_index": 79, "event_id": 5, "x": 57, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_079_id_005_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_079_id_005_p1"}]}, {"event_index": 80, "event_id": 5, "x": 57, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_080_id_005_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_080_id_005_p1"}]}, {"event_index": 81, "event_id": 5, "x": 57, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_081_id_005_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_081_id_005_p1"}]}, {"event_index": 82, "event_id": 40, "x": 2, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_040_p0"}]}, {"event_index": 83, "event_id": 40, "x": 1, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_083_id_040_p0"}]}, {"event_index": 84, "event_id": 40, "x": 1, "y": 63, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_084_id_040_p0"}]}, {"event_index": 85, "event_id": 40, "x": 1, "y": 64, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_085_id_040_p0"}]}, {"event_index": 86, "event_id": 40, "x": 0, "y": 64, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_086_id_040_p0"}]}, {"event_index": 87, "event_id": 40, "x": 0, "y": 63, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_087_id_040_p0"}]}, {"event_index": 88, "event_id": 25, "x": 5, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_088_id_025_p0"}]}, {"event_index": 89, "event_id": 25, "x": 4, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_089_id_025_p0"}]}, {"event_index": 90, "event_id": 14, "x": 29, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_090_id_014_p0"}]}, {"event_index": 91, "event_id": 14, "x": 28, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_091_id_014_p0"}]}, {"event_index": 92, "event_id": 12, "x": 40, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_092_id_012_p0"}]}, {"event_index": 93, "event_id": 12, "x": 42, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_093_id_012_p0"}]}, {"event_index": 94, "event_id": 12, "x": 41, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_094_id_012_p0"}]}, {"event_index": 95, "event_id": 28, "x": 45, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_095_id_028_p0"}]}, {"event_index": 96, "event_id": 28, "x": 45, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_096_id_028_p0"}]}, {"event_index": 97, "event_id": 65, "x": 0, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_097_id_065_p0"}]}, {"event_index": 98, "event_id": 65, "x": 0, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_098_id_065_p0"}]}]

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
	AudioDirector.adjust_bgm_speed(10)
	ScreenFX.set_screen_tint(1, 72, 152, 80)

func run_intro_p1() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(331, false)
	GameRegistry.add_item(131, -1)
	GameRegistry.add_item(132, -1)
	GameRegistry.add_item(133, -1)
	await EventDirector.call_map_event(36, 4)

func run_intro_p2() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(331, false)
	GameRegistry.add_item(131, -1)
	GameRegistry.add_item(132, -1)
	GameRegistry.add_item(133, -1)
	ScreenFX.set_screen_tint(1, 72, 152, 80)

func run_event_000_id_000_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			AudioDirector.play_sfx(30, 13)
			await MenuStack.show_message("Trash", 0)
			GameRegistry.add_item(134, 1)
			return
		1:
			AudioDirector.play_sfx(30, 13)
			await MenuStack.show_message("XLRubberBands!", 0)
			GameRegistry.add_item(87, 1)
			GameRegistry.add_item(87, 1)
			GameRegistry.add_item(87, 1)
			GameRegistry.add_item(87, 1)
			GameRegistry.add_item(87, 1)
			return
		_:
			AudioDirector.play_sfx(29, 10)
			await MenuStack.show_message("Mountain Dew!", 0)
			GameRegistry.add_item(62, 1)

func run_event_001_id_001_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(54, 6), 0)

func run_event_002_id_002_p0() -> void:
	await EventDirector.call_map_event(18, 2)

func run_event_002_id_002_p1() -> void:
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
			await EventDirector.call_map_event(18, 2)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	await EventDirector.call_map_event(36, 7)

func run_event_003_id_003_p2() -> void:
	await EventDirector.call_map_event(48, 2)

func run_event_003_id_003_p3() -> void:
	await EventDirector.call_map_event(36, 6)

func run_event_003_id_003_p4() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(131, 1)
			await EventDirector.call_map_event(36, 3)
			return
		_:
			await EventDirector.call_map_event(36, 2)

func run_event_003_id_003_p5() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(131, 1)
			await EventDirector.call_map_event(36, 3)
			return
		_:
			await EventDirector.call_map_event(36, 2)

func run_event_003_id_003_p6() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(131, 1)
			await EventDirector.call_map_event(36, 3)
			return
		_:
			await EventDirector.call_map_event(36, 2)

func run_event_003_id_003_p7() -> void:
	await EventDirector.call_map_event(36, 5)

func run_event_004_id_004_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_004_id_004_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_005_id_005_p0() -> void:
	await MenuStack.show_message("The way is blocked by this\npile of DUST.", 0)

func run_event_006_id_012_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(40, 47), 0)

func run_event_007_id_013_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(33, 47), 0)

func run_event_008_id_014_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(29, 47), 0)

func run_event_009_id_017_p0() -> void:
	pass

func run_event_009_id_017_p1() -> void:
	pass

func run_event_009_id_017_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(5, 63), 16)
	EventDirector.turn_active_event(-1)
	await EventDirector.move_active_event_to(Vector2i(5, 50), 16)
	await ScreenFX.flash_screen()
	EventDirector.turn_active_event(1)
	await EventDirector.move_active_event_to(Vector2i(1, 50), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.move_active_event_to(Vector2i(1, 40), 16)
	EventDirector.set_active_event_dir(1)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Scientist:\n  Oh, thank-you, THANK-YOU!\nThe spread of D4M has been\nhalted. However, I would\nlike to make sure that the\ncontamination has not\nreached the FILTER ROOMS.\n  Here, take this -", 0)
	AudioDirector.play_sfx(57, 10)
	await MenuStack.show_message("You recieved the -\n\nSFO & SFW FILTER ROOM key!", 0)
	GameRegistry.add_item(55, 1)
	await MenuStack.show_message("Scientist:\n This key will let you into\nthe SFO & SFW FILTER ROOM.\nIf you discover any signs\nof D4M contamination,\nplease come tell me. I'll\nbe in my lab.\n\n            Cone-itchy-one.", 0)
	await EventDirector.move_active_event_to(Vector2i(1, 46), 16)
	AudioDirector.play_bgm(8)
	await EventDirector.call_map_event(17, 3)

func run_event_009_id_017_p3() -> void:
	pass

func run_event_010_id_018_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(126, true)
	await GameMain.change_map(4, Vector2i(28, 61), 0)

func run_event_010_id_018_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("Door is locked.\n         It says:\n  'SFO & SFW FILTER ROOM\"", 0)

func run_event_011_id_019_p0() -> void:
	await GameMain.change_map(4, Vector2i(60, 61), 0)

func run_event_011_id_019_p1() -> void:
	AudioDirector.play_sfx(42, 10)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	AudioDirector.play_sfx(42, 11)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	await ScreenFX.wait_psx_frames(5)
	await ScreenFX.fade_to_black()
	AudioDirector.play_sfx(11, 8)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E_p1.png", 1)
	GameRegistry.set_switch(324, true)

func run_event_011_id_019_p2() -> void:
	await EventDirector.call_map_event(21, 1)

func run_event_012_id_020_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(17, 46), 0)

func run_event_013_id_021_p0() -> void:
	await GameMain.change_map(4, Vector2i(33, 61), 0)

func run_event_013_id_021_p1() -> void:
	AudioDirector.play_sfx(42, 10)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	AudioDirector.play_sfx(42, 11)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	await ScreenFX.wait_psx_frames(5)
	await ScreenFX.fade_to_black()
	AudioDirector.play_sfx(11, 8)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E_p1.png", 1)
	GameRegistry.set_switch(325, true)

func run_event_013_id_021_p2() -> void:
	await MenuStack.show_message("This door will not open.\nIt says:\n       'FILTER ROOM\"", 0)

func run_event_014_id_022_p0() -> void:
	AudioDirector.play_sfx(55, 10)

func run_event_014_id_022_p1() -> void:
	GameRegistry.set_switch(296, true)
	await EventDirector.call_map_event(22, 3)

func run_event_014_id_022_p2() -> void:
	AudioDirector.play_sfx(23, 18)
	await EventDirector.move_active_event_to(Vector2i(1, 4), 16)

func run_event_015_id_024_p0() -> void:
	await EventDirector.call_map_event(24, 1)

func run_event_015_id_024_p1() -> void:
	AudioDirector.play_sfx(34, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(34, 12)
	await EventDirector.move_active_event_to(Vector2i(18, 40), 16)

func run_event_016_id_025_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(5, 47), 0)

func run_event_017_id_028_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(45, 18), 0)

func run_event_018_id_031_p0() -> void:
	GameRegistry.set_switch(138, true)
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(5, Vector2i(24, 16), 0)

func run_event_018_id_031_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(5, Vector2i(24, 16), 0)

func run_event_019_id_032_p0() -> void:
	pass

func run_event_019_id_032_p1() -> void:
	await EventDirector.call_map_event(36, 7)

func run_event_019_id_032_p2() -> void:
	await EventDirector.call_map_event(48, 2)

func run_event_019_id_032_p3() -> void:
	await EventDirector.call_map_event(36, 6)

func run_event_019_id_032_p4() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(133, 1)
			await EventDirector.call_map_event(36, 3)
			return
		_:
			await EventDirector.call_map_event(36, 2)

func run_event_019_id_032_p5() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(133, 1)
			await EventDirector.call_map_event(36, 3)
			return
		_:
			await EventDirector.call_map_event(36, 2)

func run_event_019_id_032_p6() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(133, 1)
			await EventDirector.call_map_event(36, 3)
			return
		_:
			await EventDirector.call_map_event(36, 2)

func run_event_019_id_032_p7() -> void:
	await EventDirector.call_map_event(36, 5)

func run_event_020_id_033_p0() -> void:
	AudioDirector.play_sfx(54, 8)
	await EventDirector.move_active_event_to(Vector2i(35, 52), 16)

func run_event_021_id_034_p0() -> void:
	await EventDirector.call_map_event(92, 1)

func run_event_022_id_035_p0() -> void:
	pass

func run_event_022_id_035_p1() -> void:
	await EventDirector.call_map_event(36, 7)

func run_event_022_id_035_p2() -> void:
	GameRegistry.set_switch(268, false)
	await EventDirector.call_map_event(48, 2)

func run_event_022_id_035_p3() -> void:
	await EventDirector.call_map_event(36, 6)

func run_event_022_id_035_p4() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(132, 1)
			await EventDirector.call_map_event(36, 3)
			return
		_:
			await EventDirector.call_map_event(36, 2)

func run_event_022_id_035_p5() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(132, 1)
			await EventDirector.call_map_event(36, 3)
			return
		_:
			await EventDirector.call_map_event(36, 2)

func run_event_022_id_035_p6() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(132, 1)
			await EventDirector.call_map_event(36, 3)
			return
		_:
			await EventDirector.call_map_event(36, 2)

func run_event_022_id_035_p7() -> void:
	await EventDirector.call_map_event(36, 5)

func run_event_023_id_036_p0() -> void:
	await MenuStack.show_message("Towing a trash can already!", 0)

func run_event_023_id_036_p1() -> void:
	await MenuStack.show_message("Set free?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(268, false)
			GameRegistry.add_item(133, -1)
			GameRegistry.add_item(132, -1)
			GameRegistry.add_item(131, -1)
			return
		_:
			pass

func run_event_023_id_036_p2() -> void:
	GameRegistry.set_switch(331, true)
	await MenuStack.show_message("A wild TRASH CAN!\nWrangle and haul it in with\na HOOK.", 0)

func run_event_023_id_036_p3() -> void:
	await MenuStack.show_message("\n           GRIND", 4)
	GameRegistry.set_switch(119, false)

func run_event_023_id_036_p4() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(49, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You Hooked it!", 0)
	GameRegistry.set_switch(268, true)

func run_event_023_id_036_p5() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(21, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 8)
	GameRegistry.change_party_hp(-5)
	await MenuStack.show_message("You were not victorious.\nHP -5", 0)

func run_event_023_id_036_p6() -> void:
	await ScreenFX.play_screen_effect(5, 76, 0, 0)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	GameRegistry.cure_party_status()
	GameRegistry.change_party_hp(1000)
	GameRegistry.change_party_mp(1000)

func run_event_024_id_037_p0() -> void:
	pass

func run_event_025_id_038_p0() -> void:
	AudioDirector.play_sfx(15, 8)
	AudioDirector.play_sfx(15, 7)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(15, 6)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(15, 5)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(15, 4)
	await ScreenFX.wait_psx_frames(16)
	AudioDirector.play_sfx(15, 3)

func run_event_025_id_038_p1() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(24, 8)
			await MenuStack.show_message("The 6 PUMPS must be deacti-\nvated in the CORRECT ORDER!", 0)
			GameRegistry.set_switch_range(132, 137, false)
		_:
			pass

func run_event_026_id_045_p0() -> void:
	pass

func run_event_026_id_045_p1() -> void:
	pass

func run_event_027_id_046_p0() -> void:
	pass

func run_event_027_id_046_p1() -> void:
	pass

func run_event_028_id_047_p0() -> void:
	pass

func run_event_028_id_047_p1() -> void:
	pass

func run_event_029_id_048_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(277, true)
			GameRegistry.add_item(133, -1)
			return
		_:
			pass

func run_event_029_id_048_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(276, true)
			GameRegistry.add_item(132, -1)
			return
		_:
			pass

func run_event_029_id_048_p2() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(275, true)
			GameRegistry.add_item(131, -1)
			return
		_:
			pass

func run_event_029_id_048_p3() -> void:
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

func run_event_029_id_048_p4() -> void:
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

func run_event_029_id_048_p5() -> void:
	await MenuStack.show_message("\n      Grind Dumpster", 0)

func run_event_030_id_052_p0() -> void:
	pass

func run_event_030_id_052_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 1\n\nDeactivate?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(132, true)
			await EventDirector.call_map_event(38, 2)
			return
		_:
			pass

func run_event_030_id_052_p2() -> void:
	pass

func run_event_031_id_053_p0() -> void:
	pass

func run_event_031_id_053_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 2\n\nDeactivate?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(133, true)
			await EventDirector.call_map_event(38, 2)
			return
		_:
			pass

func run_event_031_id_053_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 2\n\nDeactivate?", 0)
	await EventDirector.call_map_event(38, 1)
	return

func run_event_031_id_053_p3() -> void:
	pass

func run_event_032_id_055_p0() -> void:
	pass

func run_event_032_id_055_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 4\n\nDeactivate?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(135, true)
			await EventDirector.call_map_event(38, 2)
			return
		_:
			pass

func run_event_032_id_055_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 4\n\nDeactivate?", 0)
	await EventDirector.call_map_event(38, 1)
	return

func run_event_032_id_055_p3() -> void:
	pass

func run_event_033_id_056_p0() -> void:
	pass

func run_event_033_id_056_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 3\n\nDeactivate?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(134, true)
			await EventDirector.call_map_event(38, 2)
			return
		_:
			pass

func run_event_033_id_056_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 3\n\nDeactivate?", 0)
	await EventDirector.call_map_event(38, 1)
	return

func run_event_033_id_056_p3() -> void:
	pass

func run_event_034_id_057_p0() -> void:
	pass

func run_event_034_id_057_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 5\n\nDeactivate?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(136, true)
			await EventDirector.call_map_event(38, 2)
			return
		_:
			pass

func run_event_034_id_057_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 5\n\nDeactivate?", 0)
	await EventDirector.call_map_event(38, 1)
	return

func run_event_034_id_057_p3() -> void:
	pass

func run_event_035_id_058_p0() -> void:
	pass

func run_event_035_id_058_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 6\n\nDeactivate?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(15, 8)
			AudioDirector.play_sfx(15, 7)
			await ScreenFX.wait_psx_frames(2)
			AudioDirector.play_sfx(15, 6)
			await ScreenFX.wait_psx_frames(4)
			AudioDirector.play_sfx(15, 5)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(15, 4)
			await ScreenFX.wait_psx_frames(16)
			AudioDirector.play_sfx(15, 3)
			GameRegistry.set_switch(137, true)
			EventDirector.set_active_event_gfx("map_object", 121, "obj_79_p1.png", 1)
			await PartyCaterpillar.move_party_to(Vector2i(2, 40))
			PartyCaterpillar.set_leader_facing(3)
			await MenuStack.show_message("Tim:\n   Well, looks like that\ndid it.\nColby:\n   Can I go home now?", 0)
			AudioDirector.play_bgm(32)
			AudioDirector.set_bgm_tempo_index(13)
			await ScreenFX.flash_screen()
			await EventDirector.call_map_event(17, 2)
			return
		_:
			pass

func run_event_035_id_058_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 5\n\nDeactivate?", 0)
	await EventDirector.call_map_event(38, 1)
	return

func run_event_035_id_058_p3() -> void:
	pass

func run_event_036_id_065_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(63, 35), 0)

func run_event_037_id_068_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(64, 5), 0)

func run_event_038_id_069_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.set_switch(453, true)
	await GameMain.change_map(3, Vector2i(28, 18), 2)

func run_event_038_id_069_p1() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.change_party_hp(-10)
	await MenuStack.show_message("You have been bitten by the\n'RED STINGING PLANT OF\nFRUSTRATION\".", 0)
	await GameMain.change_map(10, Vector2i(43, 52), 2)

func run_event_039_id_070_p0() -> void:
	await EventDirector.call_map_event(79, 1)

func run_event_040_id_071_p0() -> void:
	await EventDirector.call_map_event(79, 1)

func run_event_041_id_072_p0() -> void:
	await EventDirector.call_map_event(79, 1)

func run_event_042_id_073_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(28, 35), 0)

func run_event_043_id_074_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(22, 35), 0)

func run_event_044_id_075_p0() -> void:
	await EventDirector.call_map_event(79, 1)

func run_event_045_id_076_p0() -> void:
	await EventDirector.call_map_event(79, 1)

func run_event_046_id_077_p0() -> void:
	await EventDirector.call_map_event(79, 1)

func run_event_047_id_078_p0() -> void:
	await EventDirector.call_map_event(79, 1)

func run_event_048_id_079_p0() -> void:
	await EventDirector.call_map_event(69, 1)

func run_event_049_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event(2, 1, 0)

func run_event_050_id_081_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.change_party_hp(-10)
	await MenuStack.show_message("You have been bitten by the\n'RED STINGING PLANT OF\nFRUSTRATION\".", 0)
	await GameMain.change_map(10, Vector2i(15, 15), 2)

func run_event_051_id_082_p0() -> void:
	await EventDirector.call_map_event(81, 1)

func run_event_052_id_083_p0() -> void:
	pass

func run_event_052_id_083_p1() -> void:
	await MenuStack.show_message("In the barrel you found:\n\n\n\n        A SMURF!!!", 0)
	AudioDirector.play_sfx(77, 10)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(78, 16)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(73, 8)
	AudioDirector.play_sfx(73, 6)
	AudioDirector.play_sfx(73, 4)
	await MenuStack.run_battle([28], 31, false)
	await MenuStack.show_message("You aquired Smurf Urine!", 0)
	await ScreenFX.play_screen_effect(3, 46, 0, 0)
	GameRegistry.learn_magic(1, 2)
	GameRegistry.learn_magic(2, 2)
	GameRegistry.learn_magic(3, 2)
	GameRegistry.set_switch(198, true)

func run_event_053_id_086_p0() -> void:
	pass

func run_event_053_id_086_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_054_id_087_p0() -> void:
	pass

func run_event_054_id_087_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)

func run_event_055_id_090_p0() -> void:
	pass

func run_event_055_id_090_p1() -> void:
	pass

func run_event_056_id_092_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.open_save_menu()
			return
		_:
			pass

func run_event_057_id_097_p0() -> void:
	EventDirector.set_active_event_gfx("map_object", 12, "obj_0C_p3.png", 3)
	await MenuStack.show_message("  There's a folder here.\n\n\n It's a schematic drawing\n showing the locations of\n the 6 PUMPS.\nStudy it carefully.", 0)
	await MenuStack.show_message("The PUMPS must be deactiva-\nted in this sequence for\ntotal shutdown.", 4)
	await MenuStack.show_message("        3           2\n6       5\n               4         1", 4)
	await MenuStack.show_message("If this sequence is not\nfollowed, the system will\nreset.", 4)

func run_event_058_id_016_p0() -> void:
	pass

func run_event_058_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found: Cherry Soda!", 0)
	GameRegistry.add_item(49, 1)

func run_event_059_id_016_p0() -> void:
	pass

func run_event_059_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(63, 1)

func run_event_060_id_016_p0() -> void:
	pass

func run_event_060_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(62, 1)

func run_event_061_id_016_p0() -> void:
	pass

func run_event_061_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(48, 1)

func run_event_062_id_006_p0() -> void:
	pass

func run_event_062_id_006_p1() -> void:
	await EventDirector.call_map_event(0, 1)

func run_event_063_id_035_p0() -> void:
	pass

func run_event_063_id_035_p1() -> void:
	await EventDirector.call_map_event(36, 1)

func run_event_064_id_035_p0() -> void:
	pass

func run_event_064_id_035_p1() -> void:
	await EventDirector.call_map_event(36, 1)

func run_event_065_id_033_p0() -> void:
	pass

func run_event_065_id_033_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found 'Crib Key #2\"!", 0)
	GameRegistry.add_item(66, 1)

func run_event_066_id_032_p0() -> void:
	pass

func run_event_066_id_032_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   A new Dust Mop Hilt!", 0)
	GameRegistry.add_item(124, 1)

func run_event_067_id_006_p0() -> void:
	pass

func run_event_067_id_006_p1() -> void:
	await EventDirector.call_map_event(0, 1)

func run_event_068_id_006_p0() -> void:
	pass

func run_event_068_id_006_p1() -> void:
	await EventDirector.call_map_event(0, 1)

func run_event_069_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event(2, 1, 0)

func run_event_070_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event(2, 1, 0)

func run_event_071_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event(2, 1, 0)

func run_event_072_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event(2, 1, 0)

func run_event_073_id_048_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(277, true)
			GameRegistry.add_item(133, -1)
			return
		_:
			pass

func run_event_073_id_048_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(276, true)
			GameRegistry.add_item(132, -1)
			return
		_:
			pass

func run_event_073_id_048_p2() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(275, true)
			GameRegistry.add_item(131, -1)
			return
		_:
			pass

func run_event_073_id_048_p3() -> void:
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

func run_event_073_id_048_p4() -> void:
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

func run_event_073_id_048_p5() -> void:
	await MenuStack.show_message("\n      Grind Dumpster", 0)

func run_event_074_id_048_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(277, true)
			GameRegistry.add_item(133, -1)
			return
		_:
			pass

func run_event_074_id_048_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(276, true)
			GameRegistry.add_item(132, -1)
			return
		_:
			pass

func run_event_074_id_048_p2() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(275, true)
			GameRegistry.add_item(131, -1)
			return
		_:
			pass

func run_event_074_id_048_p3() -> void:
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

func run_event_074_id_048_p4() -> void:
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

func run_event_074_id_048_p5() -> void:
	await MenuStack.show_message("\n      Grind Dumpster", 0)

func run_event_075_id_048_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(277, true)
			GameRegistry.add_item(133, -1)
			return
		_:
			pass

func run_event_075_id_048_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(276, true)
			GameRegistry.add_item(132, -1)
			return
		_:
			pass

func run_event_075_id_048_p2() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(268, false)
			GameRegistry.set_switch(275, true)
			GameRegistry.add_item(131, -1)
			return
		_:
			pass

func run_event_075_id_048_p3() -> void:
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

func run_event_075_id_048_p4() -> void:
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

func run_event_075_id_048_p5() -> void:
	await MenuStack.show_message("\n      Grind Dumpster", 0)

func run_event_076_id_085_p0() -> void:
	pass

func run_event_076_id_085_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_077_id_085_p0() -> void:
	pass

func run_event_077_id_085_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_078_id_005_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_078_id_005_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_079_id_005_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_079_id_005_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_080_id_005_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_080_id_005_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_081_id_005_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_081_id_005_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	await GameMain.change_map(9, Vector2i(1, 18), 0)

func run_event_082_id_040_p0() -> void:
	pass

func run_event_083_id_040_p0() -> void:
	pass

func run_event_084_id_040_p0() -> void:
	pass

func run_event_085_id_040_p0() -> void:
	pass

func run_event_086_id_040_p0() -> void:
	pass

func run_event_087_id_040_p0() -> void:
	pass

func run_event_088_id_025_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(5, 47), 0)

func run_event_089_id_025_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(5, 47), 0)

func run_event_090_id_014_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(29, 47), 0)

func run_event_091_id_014_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(29, 47), 0)

func run_event_092_id_012_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(40, 47), 0)

func run_event_093_id_012_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(40, 47), 0)

func run_event_094_id_012_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(40, 47), 0)

func run_event_095_id_028_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(45, 18), 0)

func run_event_096_id_028_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	await GameMain.change_map(6, Vector2i(45, 18), 0)

func run_event_097_id_065_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(63, 35), 0)

func run_event_098_id_065_p0() -> void:
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(63, 35), 0)
