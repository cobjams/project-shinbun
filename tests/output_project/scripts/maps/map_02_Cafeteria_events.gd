extends Node2D
## Generated PS1 RPG Maker map script for Map 02: Cafeteria

@export var map_id: int = 2
@export var map_name: String = "Cafeteria"
@export var map_width: int = 65
@export var map_height: int = 53
@export var bgm_id: int = 4
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 2, "map_name": "Cafeteria", "rate": 12, "battle_bg_id": 0, "monster_ids": [2, 7, 4, 39, 11, 3, 25, 5], "monster_names": ["Zombie Plant", "Blue Polyrex", "P-3 Box", "D4M-ed Fish", "Mutant NSKer", "Cut-Box", "The 'NOISE\"", "I'm VINEMAN!"], "raw": [0, 0, 0, 11, 2, 49, 7, 4, 39, 0, 0, 0, 0, 0, 0, 0, 11, 3, 25, 5, 6, 39, 0, 0, 0, 0, 0, 0, 0, 11, 15, 28, 5, 5, 39, 0, 0, 0, 0, 0, 0, 0, 11, 10, 33, 6, 1, 18, 0, 0, 0, 0, 0, 0, 0, 11, 21, 16]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 285}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "switch_on", "switch_id": 287}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_intro_p3"}, {"page_index": 4, "conditions": [{"type": "switch_on", "switch_id": 170}], "func_name": "run_intro_p4"}, {"page_index": 5, "conditions": [{"type": "switch_on", "switch_id": 99}], "func_name": "run_intro_p5"}, {"page_index": 6, "conditions": [{"type": "switch_on", "switch_id": 169}], "func_name": "run_intro_p6"}, {"page_index": 7, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_intro_p7"}, {"page_index": 8, "conditions": [{"type": "switch_on", "switch_id": 110}], "func_name": "run_intro_p8"}, {"page_index": 9, "conditions": [], "func_name": "run_intro_p9"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 61, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 64, "y": 44, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 60}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p1"}]}, {"event_index": 2, "event_id": 2, "x": 64, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 3}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p1"}]}, {"event_index": 3, "event_id": 3, "x": 20, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 370}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}, {"type": "switch_off", "switch_id": 368}], "func_name": "run_event_003_id_003_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p2"}]}, {"event_index": 4, "event_id": 4, "x": 59, "y": 29, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 126, "sprite_file": "obj_7E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 32, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 150}, {"type": "switch_on", "switch_id": 76}, {"type": "switch_on", "switch_id": 299}], "func_name": "run_event_004_id_004_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 75}, {"type": "not_has_item", "item_id": 11}, {"type": "not_has_item", "item_id": 12}, {"type": "not_has_item", "item_id": 13}], "func_name": "run_event_004_id_004_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 25}, {"type": "switch_off", "switch_id": 75}], "func_name": "run_event_004_id_004_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 11}, {"type": "not_has_item", "item_id": 12}, {"type": "not_has_item", "item_id": 13}], "func_name": "run_event_004_id_004_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p5"}]}, {"event_index": 5, "event_id": 5, "x": 53, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p0"}]}, {"event_index": 6, "event_id": 6, "x": 36, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 54}], "func_name": "run_event_006_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}, {"type": "gold_gte", "amount": 10}], "func_name": "run_event_006_id_006_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "gold_gte", "amount": 10}], "func_name": "run_event_006_id_006_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p3"}]}, {"event_index": 7, "event_id": 7, "x": 56, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 355}], "func_name": "run_event_007_id_007_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p1"}]}, {"event_index": 8, "event_id": 8, "x": 0, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 246}], "func_name": "run_event_008_id_008_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p1"}]}, {"event_index": 9, "event_id": 9, "x": 22, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 368}], "func_name": "run_event_009_id_009_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_009_p1"}]}, {"event_index": 10, "event_id": 10, "x": 59, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 80}], "func_name": "run_event_010_id_010_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p1"}]}, {"event_index": 11, "event_id": 11, "x": 48, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p0"}]}, {"event_index": 12, "event_id": 12, "x": 59, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 73}], "func_name": "run_event_012_id_012_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_012_id_012_p1"}]}, {"event_index": 13, "event_id": 13, "x": 7, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}, {"type": "not_has_item", "item_id": 1}, {"type": "switch_off", "switch_id": 371}], "func_name": "run_event_013_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}], "func_name": "run_event_013_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}, {"type": "switch_on", "switch_id": 56}], "func_name": "run_event_013_id_013_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}], "func_name": "run_event_013_id_013_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_013_p4"}]}, {"event_index": 14, "event_id": 14, "x": 7, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p5"}, {"page_index": 6, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p6"}]}, {"event_index": 15, "event_id": 15, "x": 59, "y": 53, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_015_p0"}]}, {"event_index": 16, "event_id": 16, "x": 17, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_016_p0"}]}, {"event_index": 17, "event_id": 17, "x": 31, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 3, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 285}], "func_name": "run_event_017_id_017_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_017_id_017_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 99}], "func_name": "run_event_017_id_017_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 266}], "func_name": "run_event_017_id_017_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 326}], "func_name": "run_event_017_id_017_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_017_id_017_p5"}, {"page_index": 6, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 176}], "func_name": "run_event_017_id_017_p6"}, {"page_index": 7, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 9}, {"type": "has_item", "item_id": 25}, {"type": "has_item", "item_id": 26}, {"type": "has_item", "item_id": 28}], "func_name": "run_event_017_id_017_p7"}, {"page_index": 8, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 244}, {"type": "switch_on", "switch_id": 7}, {"type": "switch_on", "switch_id": 8}, {"type": "switch_on", "switch_id": 177}], "func_name": "run_event_017_id_017_p8"}, {"page_index": 9, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 244}], "func_name": "run_event_017_id_017_p9"}, {"page_index": 10, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 27}, {"type": "switch_off", "switch_id": 244}], "func_name": "run_event_017_id_017_p10"}, {"page_index": 11, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 243}, {"type": "switch_on", "switch_id": 75}, {"type": "switch_on", "switch_id": 150}], "func_name": "run_event_017_id_017_p11"}, {"page_index": 12, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 26}, {"type": "switch_off", "switch_id": 243}], "func_name": "run_event_017_id_017_p12"}, {"page_index": 13, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 150}, {"type": "not_has_item", "item_id": 26}, {"type": "switch_on", "switch_id": 76}], "func_name": "run_event_017_id_017_p13"}, {"page_index": 14, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 28}, {"type": "switch_off", "switch_id": 150}], "func_name": "run_event_017_id_017_p14"}, {"page_index": 15, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 76}, {"type": "not_has_item", "item_id": 28}, {"type": "has_item", "item_id": 25}], "func_name": "run_event_017_id_017_p15"}, {"page_index": 16, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 70}, {"type": "switch_on", "switch_id": 71}, {"type": "switch_on", "switch_id": 72}, {"type": "switch_on", "switch_id": 73}, {"type": "switch_on", "switch_id": 74}], "func_name": "run_event_017_id_017_p16"}, {"page_index": 17, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 75}], "func_name": "run_event_017_id_017_p17"}, {"page_index": 18, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 2}, {"type": "has_item", "item_id": 25}, {"type": "switch_off", "switch_id": 75}, {"type": "switch_on", "switch_id": 1}], "func_name": "run_event_017_id_017_p18"}, {"page_index": 19, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 25}, {"type": "switch_off", "switch_id": 75}, {"type": "switch_on", "switch_id": 1}], "func_name": "run_event_017_id_017_p19"}, {"page_index": 20, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 1}], "func_name": "run_event_017_id_017_p20"}, {"page_index": 21, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_017_p21"}]}, {"event_index": 18, "event_id": 18, "x": 58, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 294}], "func_name": "run_event_018_id_018_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 293}], "func_name": "run_event_018_id_018_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_off", "switch_id": 1}], "func_name": "run_event_018_id_018_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 80}], "func_name": "run_event_018_id_018_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 32, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_018_p4"}]}, {"event_index": 19, "event_id": 19, "x": 19, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_019_p0"}]}, {"event_index": 20, "event_id": 20, "x": 19, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_020_p0"}]}, {"event_index": 21, "event_id": 21, "x": 48, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_021_p0"}]}, {"event_index": 22, "event_id": 22, "x": 33, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_022_id_022_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 298}], "func_name": "run_event_022_id_022_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_022_p2"}]}, {"event_index": 23, "event_id": 23, "x": 40, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_023_p0"}]}, {"event_index": 24, "event_id": 24, "x": 29, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 140}], "func_name": "run_event_024_id_024_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_024_p1"}]}, {"event_index": 25, "event_id": 25, "x": 30, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 88}], "func_name": "run_event_025_id_025_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_025_p1"}]}, {"event_index": 26, "event_id": 26, "x": 0, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 298}], "func_name": "run_event_026_id_026_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 101}], "func_name": "run_event_026_id_026_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 5, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 181}], "func_name": "run_event_026_id_026_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 5, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 181}], "func_name": "run_event_026_id_026_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_026_p4"}]}, {"event_index": 27, "event_id": 27, "x": 35, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}], "func_name": "run_event_027_id_027_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 58}], "func_name": "run_event_027_id_027_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_027_p2"}]}, {"event_index": 28, "event_id": 28, "x": 41, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 168}], "func_name": "run_event_028_id_028_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_028_id_028_p1"}]}, {"event_index": 29, "event_id": 29, "x": 25, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_029_p0"}]}, {"event_index": 30, "event_id": 32, "x": 32, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 19}], "func_name": "run_event_030_id_032_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 21, "sprite_file": "char_builtin_15_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_030_id_032_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 21, "sprite_file": "char_builtin_15_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_032_p2"}]}, {"event_index": 31, "event_id": 33, "x": 27, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_031_id_033_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 11, "sprite_file": "char_builtin_0B_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_033_p1"}]}, {"event_index": 32, "event_id": 34, "x": 15, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 370}], "func_name": "run_event_032_id_034_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 369}, {"type": "switch_off", "switch_id": 368}], "func_name": "run_event_032_id_034_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 367}], "func_name": "run_event_032_id_034_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 78}], "func_name": "run_event_032_id_034_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 56}], "func_name": "run_event_032_id_034_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 58}, {"type": "switch_on", "switch_id": 5}], "func_name": "run_event_032_id_034_p5"}, {"page_index": 6, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_034_p6"}]}, {"event_index": 33, "event_id": 35, "x": 11, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_033_id_035_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02_p3.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_035_p1"}]}, {"event_index": 34, "event_id": 36, "x": 43, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_034_id_036_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 55}], "func_name": "run_event_034_id_036_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_036_p2"}]}, {"event_index": 35, "event_id": 37, "x": 7, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p1.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_037_p0"}]}, {"event_index": 36, "event_id": 38, "x": 25, "y": 44, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_036_id_038_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 76}], "func_name": "run_event_036_id_038_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_038_p2"}]}, {"event_index": 37, "event_id": 42, "x": 62, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_042_p0"}]}, {"event_index": 38, "event_id": 43, "x": 0, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_043_p0"}]}, {"event_index": 39, "event_id": 44, "x": 11, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_044_p0"}]}, {"event_index": 40, "event_id": 45, "x": 61, "y": 3, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 111, "sprite_file": "obj_6F_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 264}], "func_name": "run_event_040_id_045_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 109, "sprite_file": "obj_6D_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_045_p1"}]}, {"event_index": 41, "event_id": 46, "x": 50, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 74, "trigger_dir_mask": 72, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 42}], "func_name": "run_event_041_id_046_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 59, "conditions": [], "func_name": "run_event_041_id_046_p1"}]}, {"event_index": 42, "event_id": 47, "x": 10, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 101}], "func_name": "run_event_042_id_047_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_047_p1"}]}, {"event_index": 43, "event_id": 48, "x": 57, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_048_p0"}]}, {"event_index": 44, "event_id": 49, "x": 64, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_049_p0"}]}, {"event_index": 45, "event_id": 50, "x": 32, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 176}], "func_name": "run_event_045_id_050_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 169}], "func_name": "run_event_045_id_050_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 27, "sprite_file": "char_builtin_1B_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 169}], "func_name": "run_event_045_id_050_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_050_p3"}]}, {"event_index": 46, "event_id": 51, "x": 30, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_046_id_051_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 99}, {"type": "hero_not_in_party", "hero_id": 5}, {"type": "switch_off", "switch_id": 287}], "func_name": "run_event_046_id_051_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 76}], "func_name": "run_event_046_id_051_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 1}], "func_name": "run_event_046_id_051_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_051_p4"}]}, {"event_index": 47, "event_id": 52, "x": 30, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 176}], "func_name": "run_event_047_id_052_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 383}], "func_name": "run_event_047_id_052_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 150}, {"type": "hero_in_party", "hero_id": 2}], "func_name": "run_event_047_id_052_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_052_p3"}]}, {"event_index": 48, "event_id": 53, "x": 32, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 266}], "func_name": "run_event_048_id_053_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 169}], "func_name": "run_event_048_id_053_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_053_p2"}]}, {"event_index": 49, "event_id": 54, "x": 31, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_049_id_054_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 34}], "func_name": "run_event_049_id_054_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 34}], "func_name": "run_event_049_id_054_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 32}], "func_name": "run_event_049_id_054_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_054_p4"}]}, {"event_index": 50, "event_id": 55, "x": 0, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 181}], "func_name": "run_event_050_id_055_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_055_p1"}]}, {"event_index": 51, "event_id": 56, "x": 0, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 181}], "func_name": "run_event_051_id_056_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 27, "sprite_file": "char_builtin_1B_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_056_p1"}]}, {"event_index": 52, "event_id": 57, "x": 58, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_052_id_057_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 27, "sprite_file": "char_builtin_1B_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_057_p1"}]}, {"event_index": 53, "event_id": 58, "x": 62, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_053_id_058_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_053_id_058_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_058_p2"}]}, {"event_index": 54, "event_id": 59, "x": 58, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 109, "sprite_file": "obj_6D_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_054_id_059_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 109, "sprite_file": "obj_6D_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 32, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 34}], "func_name": "run_event_054_id_059_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 109, "sprite_file": "obj_6D_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_059_p2"}]}, {"event_index": 55, "event_id": 60, "x": 58, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_055_id_060_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_055_id_060_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_060_p2"}]}, {"event_index": 56, "event_id": 61, "x": 31, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 266}], "func_name": "run_event_056_id_061_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_061_p1"}]}, {"event_index": 57, "event_id": 62, "x": 30, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 285}], "func_name": "run_event_057_id_062_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 264}], "func_name": "run_event_057_id_062_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 333}], "func_name": "run_event_057_id_062_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_057_id_062_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 165}], "func_name": "run_event_057_id_062_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 326}], "func_name": "run_event_057_id_062_p5"}, {"page_index": 6, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 266}], "func_name": "run_event_057_id_062_p6"}, {"page_index": 7, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_057_id_062_p7"}]}, {"event_index": 58, "event_id": 63, "x": 31, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 285}], "func_name": "run_event_058_id_063_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 3, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 176}, {"type": "switch_on", "switch_id": 287}], "func_name": "run_event_058_id_063_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 3, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 54}], "func_name": "run_event_058_id_063_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 3, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 287}], "func_name": "run_event_058_id_063_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 287}], "func_name": "run_event_058_id_063_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_063_p5"}]}, {"event_index": 59, "event_id": 64, "x": 31, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 32}], "func_name": "run_event_059_id_064_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_059_id_064_p1"}]}, {"event_index": 60, "event_id": 65, "x": 59, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 72}], "func_name": "run_event_060_id_065_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_060_id_065_p1"}]}, {"event_index": 61, "event_id": 66, "x": 37, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 3, "sprite_file": "char_builtin_03_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_061_id_066_p0"}]}, {"event_index": 62, "event_id": 69, "x": 42, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_069_p0"}]}, {"event_index": 63, "event_id": 70, "x": 41, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_070_p0"}]}, {"event_index": 64, "event_id": 71, "x": 51, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_064_id_071_p0"}]}, {"event_index": 65, "event_id": 72, "x": 55, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_072_p0"}]}, {"event_index": 66, "event_id": 73, "x": 54, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_073_p0"}]}, {"event_index": 67, "event_id": 74, "x": 59, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_067_id_074_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_067_id_074_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 32, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_067_id_074_p2"}]}, {"event_index": 68, "event_id": 75, "x": 48, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 71}], "func_name": "run_event_068_id_075_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_068_id_075_p1"}]}, {"event_index": 69, "event_id": 76, "x": 31, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_076_p0"}]}, {"event_index": 70, "event_id": 23, "x": 4, "y": 42, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 6}], "func_name": "run_event_070_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_070_id_023_p1"}]}, {"event_index": 71, "event_id": 23, "x": 17, "y": 41, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 8}], "func_name": "run_event_071_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_071_id_023_p1"}]}, {"event_index": 72, "event_id": 23, "x": 19, "y": 40, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 9}], "func_name": "run_event_072_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_072_id_023_p1"}]}, {"event_index": 73, "event_id": 23, "x": 22, "y": 30, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 10}], "func_name": "run_event_073_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_073_id_023_p1"}]}, {"event_index": 74, "event_id": 23, "x": 48, "y": 40, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 12}], "func_name": "run_event_074_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_074_id_023_p1"}]}, {"event_index": 75, "event_id": 23, "x": 46, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 26}], "func_name": "run_event_075_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_075_id_023_p1"}]}, {"event_index": 76, "event_id": 23, "x": 58, "y": 44, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 38}], "func_name": "run_event_076_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_076_id_023_p1"}]}, {"event_index": 77, "event_id": 23, "x": 60, "y": 46, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 43}], "func_name": "run_event_077_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_077_id_023_p1"}]}, {"event_index": 78, "event_id": 23, "x": 59, "y": 48, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 44}], "func_name": "run_event_078_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_078_id_023_p1"}]}, {"event_index": 79, "event_id": 23, "x": 60, "y": 49, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 45}], "func_name": "run_event_079_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_079_id_023_p1"}]}, {"event_index": 80, "event_id": 23, "x": 60, "y": 33, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 58}], "func_name": "run_event_080_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_080_id_023_p1"}]}, {"event_index": 81, "event_id": 23, "x": 2, "y": 42, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 4}], "func_name": "run_event_081_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_081_id_023_p1"}]}, {"event_index": 82, "event_id": 6, "x": 26, "y": 36, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 2}], "func_name": "run_event_082_id_006_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_006_p1"}]}, {"event_index": 83, "event_id": 6, "x": 46, "y": 30, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 14}], "func_name": "run_event_083_id_006_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_083_id_006_p1"}]}, {"event_index": 84, "event_id": 23, "x": 38, "y": 33, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 28}], "func_name": "run_event_084_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_084_id_023_p1"}]}, {"event_index": 85, "event_id": 23, "x": 45, "y": 33, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 21}], "func_name": "run_event_085_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_085_id_023_p1"}]}, {"event_index": 86, "event_id": 23, "x": 56, "y": 30, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 20}], "func_name": "run_event_086_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_086_id_023_p1"}]}, {"event_index": 87, "event_id": 46, "x": 17, "y": 43, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 161}], "func_name": "run_event_087_id_046_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_087_id_046_p1"}]}, {"event_index": 88, "event_id": 26, "x": 50, "y": 50, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 3}], "func_name": "run_event_088_id_026_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_088_id_026_p1"}]}, {"event_index": 89, "event_id": 6, "x": 46, "y": 40, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 196}], "func_name": "run_event_089_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_089_id_006_p1"}]}, {"event_index": 90, "event_id": 26, "x": 53, "y": 35, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 13}], "func_name": "run_event_090_id_026_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_090_id_026_p1"}]}, {"event_index": 91, "event_id": 46, "x": 33, "y": 43, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 183}], "func_name": "run_event_091_id_046_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_091_id_046_p1"}]}, {"event_index": 92, "event_id": 46, "x": 45, "y": 46, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 17}], "func_name": "run_event_092_id_046_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_092_id_046_p1"}]}, {"event_index": 93, "event_id": 46, "x": 18, "y": 31, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 82}], "func_name": "run_event_093_id_046_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_093_id_046_p1"}]}, {"event_index": 94, "event_id": 23, "x": 19, "y": 36, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 57}], "func_name": "run_event_094_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_094_id_023_p1"}]}, {"event_index": 95, "event_id": 39, "x": 37, "y": 50, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 36}], "func_name": "run_event_095_id_039_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 68, "sprite_file": "char_builtin_44.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 250, "trigger_dir_mask": 120, "is_ghost": true, "required_item_id": 0, "conditions": [], "func_name": "run_event_095_id_039_p1"}]}, {"event_index": 96, "event_id": 29, "x": 25, "y": 39, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 133}], "func_name": "run_event_096_id_029_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_096_id_029_p1"}]}, {"event_index": 97, "event_id": 12, "x": 60, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 73}], "func_name": "run_event_097_id_012_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_097_id_012_p1"}]}, {"event_index": 98, "event_id": 12, "x": 59, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 73}], "func_name": "run_event_098_id_012_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_098_id_012_p1"}]}, {"event_index": 99, "event_id": 23, "x": 60, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 72}], "func_name": "run_event_099_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_099_id_023_p1"}]}, {"event_index": 100, "event_id": 23, "x": 59, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 72}], "func_name": "run_event_100_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_100_id_023_p1"}]}, {"event_index": 101, "event_id": 75, "x": 48, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 71}], "func_name": "run_event_101_id_075_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_101_id_075_p1"}]}, {"event_index": 102, "event_id": 68, "x": 44, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_102_id_068_p0"}]}, {"event_index": 103, "event_id": 68, "x": 43, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_103_id_068_p0"}]}, {"event_index": 104, "event_id": 13, "x": 8, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}, {"type": "not_has_item", "item_id": 1}, {"type": "switch_off", "switch_id": 371}], "func_name": "run_event_104_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}], "func_name": "run_event_104_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}, {"type": "switch_on", "switch_id": 56}], "func_name": "run_event_104_id_013_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}], "func_name": "run_event_104_id_013_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_104_id_013_p4"}]}, {"event_index": 105, "event_id": 13, "x": 9, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}, {"type": "not_has_item", "item_id": 1}, {"type": "switch_off", "switch_id": 371}], "func_name": "run_event_105_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}], "func_name": "run_event_105_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}, {"type": "switch_on", "switch_id": 56}], "func_name": "run_event_105_id_013_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}], "func_name": "run_event_105_id_013_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_105_id_013_p4"}]}, {"event_index": 106, "event_id": 13, "x": 10, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}, {"type": "not_has_item", "item_id": 1}, {"type": "switch_off", "switch_id": 371}], "func_name": "run_event_106_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}], "func_name": "run_event_106_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}, {"type": "switch_on", "switch_id": 56}], "func_name": "run_event_106_id_013_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}], "func_name": "run_event_106_id_013_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_106_id_013_p4"}]}, {"event_index": 107, "event_id": 13, "x": 6, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}, {"type": "not_has_item", "item_id": 1}, {"type": "switch_off", "switch_id": 371}], "func_name": "run_event_107_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}], "func_name": "run_event_107_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}, {"type": "switch_on", "switch_id": 56}], "func_name": "run_event_107_id_013_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}], "func_name": "run_event_107_id_013_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_107_id_013_p4"}]}, {"event_index": 108, "event_id": 13, "x": 5, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}, {"type": "not_has_item", "item_id": 1}, {"type": "switch_off", "switch_id": 371}], "func_name": "run_event_108_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}], "func_name": "run_event_108_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}, {"type": "switch_on", "switch_id": 56}], "func_name": "run_event_108_id_013_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}], "func_name": "run_event_108_id_013_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_108_id_013_p4"}]}, {"event_index": 109, "event_id": 13, "x": 4, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}, {"type": "not_has_item", "item_id": 1}, {"type": "switch_off", "switch_id": 371}], "func_name": "run_event_109_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 205}], "func_name": "run_event_109_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}, {"type": "switch_on", "switch_id": 56}], "func_name": "run_event_109_id_013_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 200}], "func_name": "run_event_109_id_013_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_109_id_013_p4"}]}, {"event_index": 110, "event_id": 10, "x": 38, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 54}], "func_name": "run_event_110_id_010_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}, {"type": "gold_gte", "amount": 10}], "func_name": "run_event_110_id_010_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "gold_gte", "amount": 10}], "func_name": "run_event_110_id_010_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_110_id_010_p3"}]}, {"event_index": 111, "event_id": 10, "x": 60, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 80}], "func_name": "run_event_111_id_010_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_111_id_010_p1"}]}, {"event_index": 112, "event_id": 28, "x": 42, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 168}], "func_name": "run_event_112_id_028_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_112_id_028_p1"}]}, {"event_index": 113, "event_id": 28, "x": 43, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 168}], "func_name": "run_event_113_id_028_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_113_id_028_p1"}]}, {"event_index": 114, "event_id": 28, "x": 44, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 168}], "func_name": "run_event_114_id_028_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 25, "conditions": [], "func_name": "run_event_114_id_028_p1"}]}]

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
	AudioDirector.play_bgm(18)
	AudioDirector.set_bgm_tempo_index(3)
	GameRegistry.set_party_by_ids([1, 2, 3, 4])
	await PartyCaterpillar.step_sequence(0, 3)
	PartyCaterpillar.set_leader_facing(1)
	await EventDirector.call_map_event(17, 22)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	await EventDirector.call_map_event(74, 3)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	PartyCaterpillar.set_hero_visible(true)

func run_intro_p3() -> void:
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	await EventDirector.call_map_event(17, 21)

func run_intro_p4() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	AudioDirector.play_bgm(24)

func run_intro_p5() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	AudioDirector.play_bgm(4)

func run_intro_p6() -> void:
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	AudioDirector.play_bgm(17)
	await EventDirector.call_map_event(17, 17)

func run_intro_p7() -> void:
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	AudioDirector.play_bgm(17)
	await EventDirector.call_map_event(48, 1)

func run_intro_p8() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	await EventDirector.call_map_event(42, 1)

func run_intro_p9() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(7, 128, 128, 128)

func run_event_000_id_000_p0() -> void:
	await MenuStack.show_message("       W E L C O M E\n            to\n            NSK", 0)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(111, true)
	await GameMain.change_map(3, Vector2i(1, 38), 0)
	return

func run_event_001_id_001_p1() -> void:
	await EventDirector.call_map_event(2, 1)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(111, true)
	await GameMain.change_map(3, Vector2i(1, 18), 0)

func run_event_002_id_002_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("Door is locked.\n\nIt says: 'OFFICE\"", 0)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	await MenuStack.show_message("Scurvy:\n  I need to investigate\nQuality Control but the\nonly safe route is through\nthis blocked door...", 0)

func run_event_003_id_003_p2() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	AudioDirector.play_sfx(11, 8)
	await ScreenFX.wait_psx_frames(5)
	await PartyCaterpillar.step_sequence(0, 1)
	GameRegistry.set_switch(112, true)
	await GameMain.change_map(6, Vector2i(32, 62), 0)

func run_event_004_id_004_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(138, true)
	await EventDirector.call_map_event(4, 6)

func run_event_004_id_004_p2() -> void:
	GameRegistry.set_switch(293, true)
	await EventDirector.call_map_event(18, 4)

func run_event_004_id_004_p3() -> void:
	GameRegistry.set_switch(294, true)
	await EventDirector.call_map_event(18, 5)

func run_event_004_id_004_p4() -> void:
	GameRegistry.set_switch(293, true)
	await EventDirector.call_map_event(18, 4)

func run_event_004_id_004_p5() -> void:
	AudioDirector.play_sfx(63, 10)
	await EventDirector.call_map_event(4, 6)

func run_event_005_id_005_p0() -> void:
	await MenuStack.show_message("I hope this isn't ...\nJames'blood.", 0)

func run_event_006_id_006_p0() -> void:
	pass

func run_event_006_id_006_p1() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.change_currency(-10)
			AudioDirector.play_bgm(21)
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			await ScreenFX.wait_psx_frames(40)
			PartyCaterpillar.set_leader_facing(2)
			AudioDirector.play_sfx(77, 10)
			GameRegistry.add_hero_by_id(1)
			GameRegistry.set_leader(1)
			GameRegistry.remove_party_member(5)
			GameRegistry.add_hero_by_id(2)
			GameRegistry.add_hero_by_id(3)
			GameRegistry.add_hero_by_id(4)
			GameRegistry.cure_party_status()
			GameRegistry.change_party_hp(1000)
			GameRegistry.change_party_mp(1000)
			GameRegistry.remove_party_member(1)
			GameRegistry.add_hero_by_id(5)
			GameRegistry.set_leader(5)
			GameRegistry.remove_party_member(2)
			GameRegistry.remove_party_member(3)
			GameRegistry.remove_party_member(4)
			await ScreenFX.fade_screen_tint(7, 128, 128, 128)
			PartyCaterpillar.set_hero_visible(true)
			await ScreenFX.flash_screen()
			return
		_:
			await ScreenFX.flash_screen()

func run_event_006_id_006_p2() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.change_currency(-10)
			AudioDirector.play_bgm(21)
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			await ScreenFX.wait_psx_frames(40)
			PartyCaterpillar.set_leader_facing(2)
			AudioDirector.play_sfx(77, 10)
			GameRegistry.cure_party_status()
			GameRegistry.change_party_hp(1000)
			GameRegistry.change_party_mp(1000)
			PartyCaterpillar.set_hero_gfx(1, 69, 0)
			await ScreenFX.fade_screen_tint(7, 128, 128, 128)
			await ScreenFX.flash_screen()
			AudioDirector.play_bgm(4)
			return
		_:
			await ScreenFX.flash_screen()

func run_event_006_id_006_p3() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("NSKer:\n  Sorry, come back when you\nhave more Change.", 0)
			await ScreenFX.flash_screen()
			return
		_:
			await ScreenFX.flash_screen()

func run_event_007_id_007_p0() -> void:
	pass

func run_event_007_id_007_p1() -> void:
	AudioDirector.play_sfx(18, 7)
	await MenuStack.run_battle([14], 3, true)
	AudioDirector.play_sfx(8, 7)
	await GameMain.change_map(7, Vector2i(29, 7), 3)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(28, 61), 0)

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("Door is locked.", 0)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(62, 61), 0)

func run_event_009_id_009_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_010_id_010_p0() -> void:
	pass

func run_event_010_id_010_p1() -> void:
	AudioDirector.play_bgm(15)
	GameRegistry.set_switch(80, true)
	await EventDirector.call_map_event(18, 1)

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(48, 40), 0)

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(73, true)
	await EventDirector.call_map_event(12, 2)

func run_event_013_id_013_p0() -> void:
	await EventDirector.call_map_event(14, 5)

func run_event_013_id_013_p1() -> void:
	await EventDirector.call_map_event(14, 4)

func run_event_013_id_013_p2() -> void:
	await EventDirector.call_map_event(14, 3)

func run_event_013_id_013_p3() -> void:
	await EventDirector.call_map_event(14, 2)

func run_event_013_id_013_p4() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_014_id_014_p0() -> void:
	await MenuStack.show_message("Duane:\n   I'll see you in the next\nbreakroom!", 0)
	AudioDirector.play_bgm(4)

func run_event_014_id_014_p1() -> void:
	await MenuStack.open_shop([1, 2, 57, 86, 14, 15, 19, 22], false)
	AudioDirector.play_bgm(4)

func run_event_014_id_014_p2() -> void:
	EventDirector.set_active_event_dir(2)
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n  Hi Tim! How can I\nhelp ya?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "My Hook broke", "Exit"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(14, 6)
			return
		1:
			await MenuStack.show_message("Duane:\n  Ah yes, those Hooks have\nbeen known to break about\n30% of the time.\nYou haven't been using it\nto pry open locked doors or\nanything like that, have\nyou?", 0)
			await MenuStack.show_message("umm...", 1)
			await MenuStack.show_message("Duane:\n Well I don't do refunds...\n\n...but I suppose I could\nexchange that broken hook\nfor another Rusty Hook...\n\n...Just this once.\n\nWhaddaya say?", 0)
			var _branch_1: int = await MenuStack.show_choices(["Yes", "No"])
			match _branch_1:
				0:
					AudioDirector.play_sfx(76, 10)
					await MenuStack.show_message("Duane:\n  There ya be.", 0)
					GameRegistry.add_item(1, -1)
					GameRegistry.add_item(1, 1)
					AudioDirector.play_bgm(4)
					return
				_:
					AudioDirector.play_bgm(4)
					return
		_:
			await EventDirector.call_map_event(14, 7)

func run_event_014_id_014_p3() -> void:
	EventDirector.set_active_event_dir(2)
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n  Hi Tim! How can I\nhelp ya?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Exit"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(14, 6)
			return
		_:
			await EventDirector.call_map_event(14, 7)

func run_event_014_id_014_p4() -> void:
	EventDirector.set_active_event_dir(2)
	AudioDirector.play_bgm(25)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Talk to Duane", "Exit"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(14, 6)
			return
		1:
			await MenuStack.show_message("Duane:\n   Got anything for me yet?", 0)
			var _branch_1: int = await MenuStack.show_choices(["Yes", "No"])
			match _branch_1:
				0:
					await MenuStack.show_message("Duane:\n   That's all he wanted?!\nIt is a strange article,\nbut I was hoping for more.\n\n\nWell, here's your payment-", 0)
					GameRegistry.add_item(58, -1)
					AudioDirector.play_sfx(76, 10)
					await MenuStack.show_message("You got a -", 0)
					AudioDirector.play_sfx(74, 7)
					await MenuStack.show_message("\n        RUSTY Hook?\n\nTim:\n   Hey! You said I'd get a\nKEEN Hook!\nDuane:\n   No. I said 'how does a\nKeen Hook sound\".\nThey sound pretty good, but\nthey ain't cheap, son.\n   Enjoy!", 0)
					GameRegistry.add_item(1, 1)
					AudioDirector.play_bgm(4)
					GameRegistry.set_switch(205, true)
				_:
					return
		_:
			AudioDirector.play_bgm(4)

func run_event_014_id_014_p5() -> void:
	EventDirector.set_active_event_dir(2)
	AudioDirector.play_bgm(25)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Talk to Duane", "Exit"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(14, 6)
			return
		1:
			await MenuStack.show_message("Duane:\n   Got anything for me yet?", 0)
			var _branch_1: int = await MenuStack.show_choices(["Yes", "No"])
			match _branch_1:
				0:
					await MenuStack.show_message("Duane:\n  That's old news!", 0)
					AudioDirector.play_bgm(4)
				_:
					return
		_:
			AudioDirector.play_bgm(4)

func run_event_014_id_014_p6() -> void:
	EventDirector.set_active_event_dir(2)
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n  Hi Tim! How can I\nhelp ya?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Learn about 'Saving Steps\"", "Exit"])
	match _branch_0:
		0:
			await MenuStack.open_shop([1, 2, 57, 86, 14, 15, 19, 22], false)
			await MenuStack.show_message("Duane:\n   Kinda pricey huh?\nWell that's cuz I'm greedy.\n   I'll tell ya what. I'd\nbe willin'to work somethin'\nout with ya though.\n   What I need is money.\nThat's how I run this\nbusiness, see? But it also\nruns on something else\nequally important.", 0)
			await ScreenFX.wait_psx_frames(5)
			await MenuStack.show_message("\n      'Information.\"", 0)
			await ScreenFX.wait_psx_frames(5)
			await MenuStack.show_message("Duane:\n   Right?\n\nTim:\n   Yeah, so?\n\nDuane:\n   If you could gather some\n'info\" for me, maybe I\ncould return the favor.\n   How does a Keen Hook\nsound?", 0)
			var _branch_1: int = await MenuStack.show_choices(["I'm interested.", "I'm not interested."])
			match _branch_1:
				0:
					await MenuStack.show_message("Duane:\n   OK, listen up.\n\nThere's a guy in the cafe-\nteria who's been snooping\naround, asking questions.\nI want you to find out what\nhe's lookin' for, and bring\nthat info back to me.\n   Your 'payment\" will be\nwaiting.", 0)
					AudioDirector.play_bgm(4)
					GameRegistry.set_switch(200, true)
					return
				_:
					await MenuStack.show_message("Duane:\n   Then I'll see you in the\nnext breakroom...\nIf you survive.", 0)
					AudioDirector.play_bgm(4)
					return
		1:
			await MenuStack.show_message("Duane:\n  It's frustrating when you\nhave to retrace your steps.\nTo avoid wasting time and\nbecoming aggravated, Save\nyour Steps!  It's easy -\n  Just pick up a phone and\n  push the 'x\" button.", 0)
			AudioDirector.play_bgm(4)
			return
		_:
			AudioDirector.play_bgm(4)

func run_event_015_id_015_p0() -> void:
	await MenuStack.show_message("Escape for a while?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(11, 8)
			EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
			await ScreenFX.wait_psx_frames(5)
			await PartyCaterpillar.step_sequence(2, 1)
			await GameMain.change_map(1, Vector2i(18, 11), 0)
			return
		_:
			pass

func run_event_016_id_016_p0() -> void:
	AudioDirector.play_sfx(36, 9)
	GameRegistry.set_switch(170, false)
	await GameMain.change_map(7, Vector2i(30, 4), 0)

func run_event_017_id_017_p0() -> void:
	await EventDirector.call_map_event(62, 8)

func run_event_017_id_017_p1() -> void:
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(3, 46, 0, 0)
	PartyCaterpillar.set_hero_visible(true)
	await EventDirector.call_map_event(63, 2)

func run_event_017_id_017_p2() -> void:
	pass

func run_event_017_id_017_p3() -> void:
	await EventDirector.move_active_event_to(Vector2i(32, 31), 16)
	AudioDirector.play_sfx(53, 10)
	GameRegistry.set_switch(99, true)
	await EventDirector.call_map_event(17, 20)

func run_event_017_id_017_p4() -> void:
	await EventDirector.call_map_event(53, 2)

func run_event_017_id_017_p5() -> void:
	EventDirector.set_active_event_dir(2)
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Hey!!\nMy cart has returned!!", 0)
	await PartyCaterpillar.move_party_to(Vector2i(30, 33))
	await EventDirector.move_active_event_to(Vector2i(31, 33), 16)
	EventDirector.set_active_event_dir(3)
	GameRegistry.remove_party_member(5)
	GameRegistry.set_switch(266, true)
	await EventDirector.call_map_event(62, 2)

func run_event_017_id_017_p6() -> void:
	await EventDirector.call_map_event(50, 4)

func run_event_017_id_017_p7() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n  You've done well Tim,\nhowever, my Cart is still\nat large.", 0)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p8() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Good job! As payment, I\nwill give you some advice -\n  Don't eat yellow snow!", 0)
	await MenuStack.show_message("Ummm", 1)
	await ScreenFX.wait_psx_frames(6)
	await MenuStack.show_message("Thanks?", 1)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("Jim:\n  Also too, take this -", 0)
	AudioDirector.play_sfx(9, 11)
	await MenuStack.show_message("You got -\n    Jim's Snickers Bar!", 0)
	await MenuStack.show_message("Jim:\n  Use it in battle for a\npower boost!", 0)
	GameRegistry.add_item(90, 1)
	GameRegistry.set_switch(9, true)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p9() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n  If you clean up that dirt\nin the GRIND break room,\nI will teach you something.", 0)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p10() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   You found my DUST PAN!\n\n\n      Good boy, Roy!!\n\nNow you can finish cleaning\nup that dirt in the Grind\nbreak room.", 0)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(244, true)

func run_event_017_id_017_p11() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n To enter HEAT-TREAT you'll\nneed to don the armor of a\nwarrior...\n\n\n  ...Try checking in the\nCrib.", 0)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p12() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Wowwy-zowwy!\nYou found my DUST-MOP!\nTim:\n   We took it from Steve\nHuddle in one of the Filter\nRooms.\n   It appeared that he was\nusing it to guard a portal\nthat led to the main Filter\nRoom.\n\nJim:\n   Those supervisors think\nthey own everything. How do\nthey expect us to fight the\nwar against dirt without\nour weapons?\n   Thinking in terms of\nfighting the war against\ndirt -\n Here, this will help -", 0)
	await ScreenFX.play_screen_effect(3, 9, 0, 0)
	GameRegistry.learn_magic(1, 3)
	GameRegistry.learn_magic(2, 3)
	GameRegistry.learn_magic(3, 3)
	await MenuStack.show_message("You learned:\n       'LIME-AWAY\"!", 0)
	await MenuStack.show_message("Jim:\n   Be careful, this product\ncan be 'harmful or fatal if\nswallowed -\"\n\n\nTim:\n  '- By our foes!\"\n\nEveryone:\n HA-HA-HA-HA-HA-HA-HA-HA...\n                  ...ahhhh.", 0)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(243, true)

func run_event_017_id_017_p13() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found any more\nof my weapons yet?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(50, 1)
			return
		_:
			await MenuStack.show_message("Jim:\n  Have you searched GRIND?", 0)
			AudioDirector.play_bgm(4)

func run_event_017_id_017_p14() -> void:
	AudioDirector.play_bgm(16)
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("Jim:\n  MY BROOM!!! You found it!\nMucho appeciato, Tim.\nYou have done well, but\nthere is still much work to\nbe done.\nMy DUST PAN, DUST-MOP and\nCART are still at large.\nTo help you complete the\ntask of finding these, I\ngive you -", 0)
	await ScreenFX.play_screen_effect(3, 9, 0, 0)
	GameRegistry.learn_magic(1, 5)
	GameRegistry.learn_magic(2, 5)
	await MenuStack.show_message("You learned:\n       'LAVA SOAP\"!", 0)
	await MenuStack.show_message("Jim:\n   Use this when you are\nfeeling ill.", 0)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(150, true)

func run_event_017_id_017_p15() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found any more\nof my weapons yet?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(50, 1)
			return
		_:
			await MenuStack.show_message("Jim:\n  The SCREW-MACHINE would\nbe a good place to look.", 0)
			AudioDirector.play_bgm(4)

func run_event_017_id_017_p16() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Thanks-a-rot Timothy!\n\nAs a reward I will teach\nyou a new Move -", 0)
	await ScreenFX.play_screen_effect(3, 9, 0, 0)
	await MenuStack.show_message("You learned:\n      'SIMPLE GREEN\"!", 0)
	await MenuStack.show_message("Tim:\n   Thanks, Jim!", 0)
	GameRegistry.learn_magic(1, 1)
	GameRegistry.learn_magic(2, 1)
	await MenuStack.show_message("Jim:\n  You're welcome, but there\nis much more to learn.\n  I will be here to help\ntrain you the Janitorial\nSkills needed.", 0)
	await MenuStack.show_message("  Return when you need\ntraining.\n\n  You may keep my mop for\nnow. It is a trusty mop and\nit will serve you well. In\ntime, you'll learn the full\npotential of this weapon.\n\n\n           Ta-ta!", 0)
	GameRegistry.set_switch(76, true)
	GameRegistry.set_switch(176, true)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p17() -> void:
	await MenuStack.show_message("Jim:\n   You missed a spot.", 0)

func run_event_017_id_017_p18() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found my wet\nmop yet?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(46, 10)
			await MenuStack.show_message("Jim:\n   And there it is!\n\nAnd you found James too!\nMucho appreciato, Tim.\n\nNow just go use the mop to\nclean up those grease spots\nin the cafeteria, and when\nyou're finished I'll teach\nyou something.", 0)
			GameRegistry.set_switch(75, true)
			AudioDirector.play_bgm(4)
			return
		_:
			await EventDirector.call_map_event(61, 1)

func run_event_017_id_017_p19() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found my wet\nmop yet?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(46, 10)
			await MenuStack.show_message("Jim:\n   And there it is!\nMucho appreciato, Tim.\nNow just go use the mop to\nclean up those grease spots\nin the cafeteria, and when\nyou're finished I'll teach\nyou something.", 0)
			GameRegistry.set_switch(75, true)
			AudioDirector.play_bgm(4)
			return
		_:
			await EventDirector.call_map_event(61, 1)

func run_event_017_id_017_p20() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found my wet\nmop yet?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(50, 1)
			return
		_:
			await MenuStack.show_message("Jim:\n   If you really want to be\nan NSK Warrior, then you\nmust find my stolen janitor\nweapons.\n\n   Have you checked in the\nOFFICE?", 0)
			AudioDirector.play_bgm(4)

func run_event_017_id_017_p21() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Oh--Hello young Timothy!", 0)
	GameRegistry.revive_and_restore_party()
	await MenuStack.show_message("Tim:\n   Hi Jim.\n\n   I couldn't help over-\nhearing what you were\nsaying.\nI think I can help since I\nam an NSK WARRIOR.", 0)
	await MenuStack.show_message("Jim:\n   An NSK Warrior huh?\nHeh Heh.\n   No. You aren't an\nNSK Warrior yet. You still\nhave much to learn, young\npadawan. You're still a\nlevel 1 Janitor.", 0)
	await MenuStack.show_message("Tim:\n   How can I become an\nNSK Warrior like you?", 0)
	await MenuStack.show_message("Jim:\n   You must prove yourself\nworthy of that title, Tim.\n   If you take it as your\nquest to become a True\nJanitor, and earn the title\nof 'NSK WARRIOR\"...\n\n...You must go retrieve my\nstolen janitor weapons and\nuse them to fight our war\nagainst dirt, to finish\ncleaning NSK.\nOnly then can you be a True\nJanitor.\nAnd don't forget, Tim, that\nyou have your Wit to help\nyou out. It's one of your\nMoves.\n  Also too, I've lost touch\nwith James and Craig.\nPlease find them as soon as\npossible.", 0)
	await MenuStack.show_message("   Now, go find my WET MOP\nplease. And while you're at\nit, could you mop up those\ngrease spots in the\ncafeteria?\n\n\n      Thanks-a-rot!", 0)
	GameRegistry.set_switch(1, true)
	AudioDirector.play_bgm(4)

func run_event_018_id_018_p0() -> void:
	await EventDirector.move_active_event_to(Vector2i(58, 30), 16)
	EventDirector.set_active_event_dir(1)
	await MenuStack.show_message("Supervisor:\n   I see you found Jim's\nWet mop. Don't you think\nyou should return it to\nhim?", 0)
	GameRegistry.set_switch(294, false)

func run_event_018_id_018_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(58, 30), 16)
	EventDirector.set_active_event_dir(1)
	PartyCaterpillar.set_leader_facing(3)
	await MenuStack.show_message("Supervisor:\n  You must be equipped with\nprotective eyewear to enter\nthe Hallways.\n      'SAFETY FIRST!\"", 0)
	GameRegistry.set_switch(293, false)

func run_event_018_id_018_p2() -> void:
	await MenuStack.show_message("Supervisor:\n  Have you found Jim yet?\nSomeone needs to clean this\nplace up!", 0)

func run_event_018_id_018_p3() -> void:
	await MenuStack.show_message("Supervisor:\n   If to the HALLWAYS you\nseek to go, one thousand\nnightmares you're sure to\nknow.", 0)

func run_event_018_id_018_p4() -> void:
	await PartyCaterpillar.move_party_to(Vector2i(59, 45))
	PartyCaterpillar.set_leader_facing(0)
	await ScreenFX.flash_screen()
	await EventDirector.move_active_event_to(Vector2i(59, 44), 16)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Supervisor:\n  TIM! Boy am I glad to see\nyou. We are in dire need of\nan NSK WARRIOR.\nThe factory is a mess, and\nour Janitor-in-Chief Jim\nis nowhere to be seen.\n\n\nTim:\n  That's strange.\n\nI mean, it's strange that\nJim isn't here. Not that\nthe factory is a mess.\nThat's not strange at all.\nThat's normal...", 0)
	AudioDirector.play_bgm(4)

func run_event_019_id_019_p0() -> void:
	AudioDirector.play_sfx(26, 10)
	await MenuStack.show_message("Tim:\n   Anyone in here?", 0)
	await MenuStack.show_message("Enter Women's locker-room?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(63, 10)
			await GameMain.change_map(2, Vector2i(19, 36), 0)
			return
		_:
			pass

func run_event_020_id_020_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(19, 40), 0)

func run_event_021_id_021_p0() -> void:
	await MenuStack.show_message("Enter Men's locker-room?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(63, 10)
			await GameMain.change_map(2, Vector2i(48, 36), 0)
			return
		_:
			pass

func run_event_022_id_022_p0() -> void:
	AudioDirector.play_sfx(27, 10)
	PartyCaterpillar.set_leader_facing(2)

func run_event_022_id_022_p1() -> void:
	AudioDirector.play_sfx(17, 8)
	await GameMain.change_map(2, Vector2i(0, 21), 0)

func run_event_022_id_022_p2() -> void:
	await MenuStack.show_message("There is a hole in the wall\nhere.\nWill you step into it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(170, true)
			GameRegistry.set_switch(101, false)
			AudioDirector.play_sfx(17, 8)
			await GameMain.change_map(2, Vector2i(0, 21), 0)
			return
		_:
			pass

func run_event_023_id_023_p0() -> void:
	AudioDirector.play_bgm(4)
	await MenuStack.show_message("You found 25 loose change.", 0)
	AudioDirector.play_sfx(28, 13)
	GameRegistry.change_currency(25)

func run_event_024_id_024_p0() -> void:
	await MenuStack.show_message("Wash 1 Greasy Rag?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(43, 10)
			await ScreenFX.wait_psx_frames(10)
			AudioDirector.play_sfx(46, 10)
			await MenuStack.show_message("Whimsy +10", 0)
			GameRegistry.give_party_exp(10)
			GameRegistry.add_item(140, -1)
			GameRegistry.add_item(139, 1)
			return
		_:
			pass

func run_event_024_id_024_p1() -> void:
	await MenuStack.show_message("\n      Washing Machine", 0)

func run_event_025_id_025_p0() -> void:
	pass

func run_event_025_id_025_p1() -> void:
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found Greasy Rags.\n\n\n Put them in the washing\n machine to the left and\n restore their usefulness!", 0)
	GameRegistry.add_item(140, 1)
	GameRegistry.add_item(140, 1)
	GameRegistry.add_item(140, 1)
	GameRegistry.set_switch(88, true)

func run_event_026_id_026_p0() -> void:
	pass

func run_event_026_id_026_p1() -> void:
	await MenuStack.show_message("Jim:\n  Doggonit! Where'd she go?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Lead the way, Jim", "Follow us, Jim"])
	match _branch_0:
		0:
			GameRegistry.set_switch(101, false)
			return
		_:
			GameRegistry.set_switch(101, true)

func run_event_026_id_026_p2() -> void:
	await MenuStack.show_message("You received a stern look\nfrom Jim. It's best not to\ndistract him.", 0)

func run_event_026_id_026_p3() -> void:
	await MenuStack.show_message("!", 2)

func run_event_026_id_026_p4() -> void:
	pass

func run_event_027_id_027_p0() -> void:
	pass

func run_event_027_id_027_p1() -> void:
	pass

func run_event_027_id_027_p2() -> void:
	await MenuStack.show_message("There's nothing of interest\nin here except for a\ncrumpled up piece of paper.\nIt says:  'SHINBUN\".\nWill you take it and read\nit?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_bgm(27)
			await ScreenFX.fade_screen_tint(7, 48, 48, 48)
			await MenuStack.show_message("\n          SHINBUN\n\n   An Invitation From the\n       Plant Manager:\n\n 'Here at NSK our goal is\nto manufacture the finest\nproducts available to meet\nthe needs of our most dis-\ntinguished customers who\nrightly demand the best in\nquality and precision.  We\nhave consistently met that\nlofty goal and have im-\nproved our product greatly.\n  I am inviting all to at-\ntend a special meeting to-\nmorrow as I have an impor-\ntant announcement to make\nthat will profoundly affect\nus all here at NSK: The\nplace where your dreams\ncome true.\"\n            - Plant Manager", 3)
			await ScreenFX.fade_screen_tint(7, 128, 128, 128)
			AudioDirector.play_bgm(4)
			GameRegistry.set_switch(55, false)
			GameRegistry.add_item(58, 1)
			return
		_:
			pass

func run_event_028_id_028_p0() -> void:
	pass

func run_event_028_id_028_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(168, true)
	await EventDirector.call_map_event(12, 2)

func run_event_029_id_029_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(11, Vector2i(33, 63), 0)

func run_event_030_id_032_p0() -> void:
	pass

func run_event_030_id_032_p1() -> void:
	await MenuStack.show_message("NSKer:\n You will need safety glas-\nses to enter the Hallways.\n The Nurse might have some\nyou could use.", 0)

func run_event_030_id_032_p2() -> void:
	await MenuStack.show_message("NSKer:\n  Have you read 'SHINBUN\"?", 0)

func run_event_031_id_033_p0() -> void:
	pass

func run_event_031_id_033_p1() -> void:
	await MenuStack.show_message("NSKer:\n   There's an interesting\narticle in 'SHINBUN\" that\nI read today.", 0)

func run_event_032_id_034_p0() -> void:
	pass

func run_event_032_id_034_p1() -> void:
	await MenuStack.show_message("Molder:\n  Scurvy is in the women's\nlocker-room looking for a\nsafe route to Quality\nControl. I'm just gonna\nwait out here...", 0)

func run_event_032_id_034_p2() -> void:
	pass

func run_event_032_id_034_p3() -> void:
	await MenuStack.show_message("Man:\n  His office is locked?\nThere must be a way in...", 0)

func run_event_032_id_034_p4() -> void:
	await MenuStack.show_message("Man:\n  We need to find the Plant\nManager's Office...", 0)
	AudioDirector.play_bgm(4)

func run_event_032_id_034_p5() -> void:
	await MenuStack.show_message("Man:\n   So you found one.  May I\nread it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Man:\n Thanks! Now I can find out\nwhat's so interesting about\nthis  article.", 0)
			AudioDirector.play_bgm(12)
			AudioDirector.set_bgm_tempo_index(14)
			await ScreenFX.wait_psx_frames(20)
			await MenuStack.show_message("Man:\n Hmmm...   What is he plan-\nning? I need more details.", 0)
			GameRegistry.set_switch(56, true)
			await EventDirector.call_map_event(34, 3)
			return
		_:
			pass

func run_event_032_id_034_p6() -> void:
	await MenuStack.show_message("Man:\n   I could use your help.\nI'm looking for the latest\nissue of 'SHINBUN\". I heard\nthere was a good article in\nit. If you see one lying\naround let me know, OK?", 0)
	GameRegistry.set_switch(5, true)

func run_event_033_id_035_p0() -> void:
	pass

func run_event_033_id_035_p1() -> void:
	await MenuStack.show_message("NSKer:\n   If you're looking for an\nissue of 'SHINBUN\", go ask\nthe man standing alone over\nthere.", 0)
	GameRegistry.set_switch(55, true)

func run_event_034_id_036_p0() -> void:
	pass

func run_event_034_id_036_p1() -> void:
	await MenuStack.show_message("Stan Doffish:\n  What?\n\n  You say you want to read\n'SHINBUN\"?\n\n   I was just reading my\ncopy a few minutes ago.\n\n  When I finished it I\nthrew it away though.\nSorry.", 0)

func run_event_034_id_036_p2() -> void:
	await MenuStack.show_message("Man standing alone:\n  Hi. My name is Stan\nDoffish.", 0)

func run_event_035_id_037_p0() -> void:
	await MenuStack.show_message("zzz", 2)

func run_event_036_id_038_p0() -> void:
	pass

func run_event_036_id_038_p1() -> void:
	await MenuStack.show_message("NSKer:\n  You missed a spot.", 0)

func run_event_036_id_038_p2() -> void:
	await MenuStack.show_message("NSKer:\n  Hey Janitor, can you mop\nup these spots?", 0)

func run_event_037_id_042_p0() -> void:
	await MenuStack.show_message("\n        CAFETERIA", 4)
	GameRegistry.set_switch(110, false)

func run_event_038_id_043_p0() -> void:
	GameRegistry.set_switch(170, false)
	await GameMain.change_map(2, Vector2i(32, 32), 0)

func run_event_039_id_044_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(4, Vector2i(4, 51), 0)

func run_event_040_id_045_p0() -> void:
	await GameMain.change_map(4, Vector2i(62, 18), 0)

func run_event_040_id_045_p1() -> void:
	await GameMain.change_map(4, Vector2i(62, 18), 0)

func run_event_041_id_046_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	await EventDirector.move_active_event_to(Vector2i(51, 49), 0)

func run_event_041_id_046_p1() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(42, true)

func run_event_042_id_047_p0() -> void:
	pass

func run_event_042_id_047_p1() -> void:
	GameRegistry.set_switch(101, true)

func run_event_043_id_048_p0() -> void:
	await PartyCaterpillar.move_party_to(Vector2i(59, 43))
	await PartyCaterpillar.move_party_to(Vector2i(50, 43))
	await PartyCaterpillar.move_party_to(Vector2i(50, 48))
	await PartyCaterpillar.move_party_to(Vector2i(52, 48))
	await PartyCaterpillar.move_party_to(Vector2i(52, 41))
	await PartyCaterpillar.move_party_to(Vector2i(27, 41))
	await PartyCaterpillar.move_party_to(Vector2i(27, 50))
	await PartyCaterpillar.move_party_to(Vector2i(31, 50))
	await PartyCaterpillar.move_party_to(Vector2i(31, 40))
	AudioDirector.play_sfx(16, 10)
	PartyCaterpillar.set_leader_facing(3)
	await ScreenFX.wait_psx_frames(15)
	await PartyCaterpillar.move_party_to(Vector2i(30, 40))
	PartyCaterpillar.set_leader_facing(0)
	await ScreenFX.wait_psx_frames(10)
	GameRegistry.set_switch(169, true)
	await EventDirector.call_map_event(51, 2)

func run_event_044_id_049_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(111, true)
	await GameMain.change_map(3, Vector2i(1, 23), 0)

func run_event_045_id_050_p0() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n  What would you like to\nlearn?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Skills", "More details...", "Nevermind"])
	match _branch_0:
		0:
			await MenuStack.open_shop([7, 4, 2, 8, 9, 1], true)
			AudioDirector.play_bgm(4)
			return
		1:
			await MenuStack.show_message("   SKILL         ABILITY\nDegreaser     2 x Moves Dmg\nFloorSweeper  Counter Atk\nBox Crusher   1/2 MP Cost\nFloor Duster  First Attack\nCustodian     Battle Heal\nNSK Warrior   Random", 0)
			await MenuStack.show_message("Jim:\n Each Skill requires a cor-\nresponding Janitor Weapon,\nand will grant a Special\nAttack once mastered.", 0)
			AudioDirector.play_bgm(4)
			return
		_:
			AudioDirector.play_bgm(4)
			GameRegistry.set_switch(176, false)

func run_event_045_id_050_p1() -> void:
	AudioDirector.play_bgm(4)
	await MenuStack.show_message("Colby:\n   Where did she go?\n\nJim:\n  So that's how she did it!\n\nCraig:\n   What?\n\nJim:\n  Marty Crabs used that\nhole in the wall to sneak\nin here when I wasn't\nlooking.\n\nTim:\n   What hole?\n\nJames:\n  There's a hole back there\nin the corner. I've always\nwondered where it led to.\n\n\nTim:\n   Then what are we waiting\naround here for?\nJim:\n Let's put an end to this!", 0)
	await EventDirector.call_map_event(17, 19)

func run_event_045_id_050_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(32, 31), 16)
	AudioDirector.play_sfx(53, 10)
	await MenuStack.show_message("Tim:\n   Uhhuhhuhhhh... It's that\ncreepy little girl.\nCreepy little girl:\n   I'm not a creepy little\ngirl. My name is MARTY\nCRABS.\n\n  And I'll be taking those-", 0)
	await MenuStack.show_message("   I've toiled for too long\nto have you stupid janitors\nruin my plans!\n   Without your weapons you\nwill be powerless to stop\nmy conquest of NSK!!", 0)
	AudioDirector.play_sfx(32, 8)
	await MenuStack.show_message("\n     HA HA HA HA HA!!!", 0)
	AudioDirector.play_sfx(17, 10)
	await MenuStack.run_battle([43], 1, true)
	await MenuStack.show_message("Marty:\n  On second thought...", 0)
	await EventDirector.call_map_event(50, 3)

func run_event_045_id_050_p3() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(50)
	match _branch_0:
		0:
			await MenuStack.show_message("Jim:\n  Any other janitorial\nweapons you may find sadly\nwon't do the trick.", 0)
			AudioDirector.play_bgm(4)
			return
		_:
			await MenuStack.show_message("Jim:\n   You know what happens to\nliars don't you, Tim?", 0)
			AudioDirector.play_bgm(4)

func run_event_046_id_051_p0() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Talk to Jim", "Learn Skills", "Leave"])
	match _branch_0:
		0:
			GameRegistry.set_switch(333, true)
			GameRegistry.set_switch(264, false)
			AudioDirector.play_sfx(63, 10)
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			await PartyCaterpillar.move_party_to(Vector2i(30, 33))
			GameRegistry.remove_party_member(5)
			GameRegistry.add_hero_by_id(1)
			GameRegistry.set_leader(1)
			GameRegistry.add_hero_by_id(2)
			GameRegistry.add_hero_by_id(3)
			GameRegistry.add_hero_by_id(4)
			GameRegistry.set_party_by_ids([1, 2, 3, 4])
			GameRegistry.add_item(33, -1)
			GameRegistry.add_item(24, -1)
			ScreenFX.set_screen_tint(7, 128, 128, 128)
			return
		1:
			GameRegistry.set_switch(333, true)
			GameRegistry.set_switch(264, false)
			GameRegistry.set_switch(176, true)
			AudioDirector.play_sfx(63, 10)
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			await PartyCaterpillar.move_party_to(Vector2i(30, 33))
			GameRegistry.remove_party_member(5)
			GameRegistry.add_hero_by_id(1)
			GameRegistry.set_leader(1)
			GameRegistry.add_hero_by_id(2)
			GameRegistry.add_hero_by_id(3)
			GameRegistry.add_hero_by_id(4)
			GameRegistry.set_party_by_ids([1, 2, 3, 4])
			GameRegistry.add_item(33, -1)
			GameRegistry.add_item(24, -1)
			ScreenFX.set_screen_tint(7, 128, 128, 128)
			return
		_:
			pass

func run_event_046_id_051_p1() -> void:
	await EventDirector.call_map_event(51, 2)

func run_event_046_id_051_p2() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Talk to Jim", "Learn Skills", "Leave"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(63, 10)
			await GameMain.change_map(2, Vector2i(30, 36), 0)
			return
		1:
			GameRegistry.set_switch(176, true)
			AudioDirector.play_sfx(63, 10)
			await GameMain.change_map(2, Vector2i(30, 36), 0)
			return
		_:
			pass

func run_event_046_id_051_p3() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(30, 36), 0)

func run_event_046_id_051_p4() -> void:
	AudioDirector.play_bgm(16)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("?", 1)
	await MenuStack.show_message("Jim:\n   Those Turkeys!\n   They took it all!\n   My wet mop.  My broom\nand dust pan.  My dust mop.\nAnd my cart...\n   How can I fight the war\nagainst dirt today if I\ndon't have my weapons?", 0)
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(30, 36), 0)

func run_event_047_id_052_p0() -> void:
	GameRegistry.set_switch(176, false)
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(30, 40), 0)

func run_event_047_id_052_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(30, 40), 0)

func run_event_047_id_052_p2() -> void:
	await MenuStack.show_message("Jim:\n  My broom will serve you\nwell, James.\n  To unlock its full poten-\ntial, return to learn its\nrelated Skill.", 0)
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(383, true)
	await GameMain.change_map(2, Vector2i(30, 40), 0)

func run_event_047_id_052_p3() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(30, 40), 0)

func run_event_048_id_053_p0() -> void:
	pass

func run_event_048_id_053_p1() -> void:
	AudioDirector.play_sfx(10, 9)
	await EventDirector.move_active_event_to(Vector2i(31, 30), 0)
	await MenuStack.show_message("Jim:\n   Huh?", 0)
	await EventDirector.call_map_event(50, 2)

func run_event_048_id_053_p2() -> void:
	pass

func run_event_049_id_054_p0() -> void:
	pass

func run_event_049_id_054_p1() -> void:
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	EventDirector.set_active_event_dir(2)
	await MenuStack.show_message("DANG!", 1)
	AudioDirector.play_sfx(43, 10)
	PartyCaterpillar.set_leader_facing(1)
	await ScreenFX.wait_psx_frames(1)
	PartyCaterpillar.set_leader_facing(0)
	await ScreenFX.wait_psx_frames(1)
	PartyCaterpillar.set_leader_facing(3)
	await ScreenFX.wait_psx_frames(1)
	PartyCaterpillar.set_leader_facing(2)
	await ScreenFX.wait_psx_frames(1)
	PartyCaterpillar.set_leader_facing(1)
	await ScreenFX.wait_psx_frames(1)
	PartyCaterpillar.set_leader_facing(0)
	await ScreenFX.wait_psx_frames(1)
	PartyCaterpillar.set_leader_facing(3)
	await ScreenFX.wait_psx_frames(1)
	PartyCaterpillar.set_leader_facing(2)
	AudioDirector.play_sfx(7, 10)
	PartyCaterpillar.set_hero_visible(false)
	await MenuStack.show_message("You have been sucked into\nthe VORTEX of DESPAIR.", 0)
	await GameMain.change_map(25, Vector2i(18, 3), 2)

func run_event_049_id_054_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(58, 19), 16)
	await EventDirector.move_active_event_to(Vector2i(58, 15), 16)
	await EventDirector.call_map_event(59, 2)

func run_event_049_id_054_p3() -> void:
	pass

func run_event_049_id_054_p4() -> void:
	AudioDirector.play_sfx(26, 7)
	await EventDirector.call_map_event(54, 2)

func run_event_050_id_055_p0() -> void:
	pass

func run_event_050_id_055_p1() -> void:
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(181, true)
	await EventDirector.call_map_event(56, 1)

func run_event_051_id_056_p0() -> void:
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(26, 2)

func run_event_051_id_056_p1() -> void:
	AudioDirector.play_sfx(26, 14)
	await EventDirector.move_active_event_to(Vector2i(0, 9), 16)
	await EventDirector.call_map_event(56, 2)

func run_event_052_id_057_p0() -> void:
	await EventDirector.call_map_event(60, 2)

func run_event_052_id_057_p1() -> void:
	await MenuStack.show_message("Marty Crabs:\n Thanks! You've fallen into\nmy clever trap. Now I can\nreclaim NSK, but this time\nthere will be no one to\nstop me! HA HA HA!!\n   You may have escaped my\nnest of Steve Huddle clones\nbut there is NO escape from\nthe:\n    VORTEX OF DESPAIR!!", 0)
	AudioDirector.play_sfx(32, 8)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("\n      HA HA HA HA HA!!", 0)
	EventDirector.set_active_event_dir(0)
	await EventDirector.call_map_event(60, 1)

func run_event_053_id_058_p0() -> void:
	pass

func run_event_053_id_058_p1() -> void:
	EventDirector.set_active_event_gfx("map_object", 116, "obj_74_p2.png", 2)
	EventDirector.reset_camera()
	await EventDirector.call_map_event(54, 4)

func run_event_053_id_058_p2() -> void:
	pass

func run_event_054_id_059_p0() -> void:
	EventDirector.set_active_event_gfx("map_object", 111, "obj_6F.png", 0)
	AudioDirector.play_sfx(11, 10)

func run_event_054_id_059_p1() -> void:
	AudioDirector.play_sfx(11, 10)
	EventDirector.set_active_event_gfx("map_object", 109, "obj_6D_p2.png", 2)
	await ScreenFX.flash_screen()
	PartyCaterpillar.set_leader_facing(0)
	await EventDirector.call_map_event(57, 1)

func run_event_054_id_059_p2() -> void:
	AudioDirector.set_bgm_volume_level(4)
	AudioDirector.play_bgm(1)
	AudioDirector.set_bgm_tempo_index(3)
	EventDirector.set_active_event_gfx("map_object", 111, "obj_6F.png", 0)
	AudioDirector.play_sfx(11, 10)
	await PartyCaterpillar.move_party_to(Vector2i(58, 11))
	PartyCaterpillar.set_leader_facing(2)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(34, true)
	GameRegistry.set_switch(170, false)
	await EventDirector.call_map_event(54, 3)

func run_event_055_id_060_p0() -> void:
	await EventDirector.call_map_event(74, 1)

func run_event_055_id_060_p1() -> void:
	AudioDirector.play_sfx(12, 7)
	await EventDirector.move_active_event_to(Vector2i(59, 5), 0)
	await ScreenFX.wait_psx_frames(20)
	await EventDirector.call_map_event(60, 3)

func run_event_055_id_060_p2() -> void:
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p2.png", 2)
	AudioDirector.play_sfx(17, 10)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.set_switch(263, true)
	await EventDirector.call_map_event(57, 2)

func run_event_056_id_061_p0() -> void:
	pass

func run_event_056_id_061_p1() -> void:
	await MenuStack.show_message("Jim:\n   If you really want to be\nan NSK Warrior, then you\nmust find my stolen janitor\nweapons.", 0)
	AudioDirector.play_bgm(4)

func run_event_057_id_062_p0() -> void:
	await EventDirector.move_active_event_to(Vector2i(30, 32), 16)
	EventDirector.set_active_event_dir(1)
	await ScreenFX.fade_screen_tint(7, 88, 88, 88)
	await MenuStack.show_message("   After seeing the Nurse,\nTim and his fellow NSK War-\nriors returned to Jim and\nrelated the news of the\nRing's fate.\n  Now that things were back\nto 'normal\" Jim could\nresume fighting the war on\ndirt with his reclaimed\njanitor weapons...", 3)
	AudioDirector.set_bgm_tempo_index(5)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(7)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(10)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await MenuStack.show_message("...Then, 'Tim of the Nine\nFingers\" said he was tired\nand went home, James stayed\nto help his dad clean some\nbathrooms, and Colby was\nextremely hungry so he went\nback to HY-VEE and feasted\non deli goods. Craig bobbed\nback to his car, drove to\nthe nearest bionics lab and\nhad new legs attatched.\n\n     He is now called:\n      'Cybo-Craig\"...", 3)
	await MenuStack.show_message("...And, thanks to the ef-\nforts of these janitors,\nwhen OSHA came the next day\nthey found that  most of\nthe saftey violations were\ncorrected. So they decided\nnot to shut down the Plant\nafter all...", 3)
	AudioDirector.set_bgm_volume_level(4)
	PartyCaterpillar.set_hero_visible(false)
	PartyCaterpillar.set_leader_facing(0)
	GameRegistry.remove_party_member(2)
	GameRegistry.remove_party_member(3)
	GameRegistry.remove_party_member(4)
	await GameMain.change_map(18, Vector2i(35, 1), 0)

func run_event_057_id_062_p1() -> void:
	pass

func run_event_057_id_062_p2() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Hop in.", "Don't hop."])
	match _branch_0:
		0:
			GameRegistry.add_item(33, 1)
			GameRegistry.add_item(24, 1)
			GameRegistry.set_switch(333, false)
			GameRegistry.set_switch(264, true)
			await EventDirector.call_map_event(62, 5)
			return
		_:
			pass

func run_event_057_id_062_p3() -> void:
	GameRegistry.remove_party_member(1)
	AudioDirector.play_sfx(17, 10)
	GameRegistry.add_hero_by_id(5)
	GameRegistry.set_leader(5)
	GameRegistry.remove_party_member(2)
	AudioDirector.play_sfx(17, 10)
	GameRegistry.remove_party_member(3)
	AudioDirector.play_sfx(17, 10)
	GameRegistry.remove_party_member(4)
	AudioDirector.play_sfx(17, 10)
	AudioDirector.adjust_bgm_speed(10)

func run_event_057_id_062_p4() -> void:
	await MenuStack.show_message("Cart:\n  I might be able to bust\nthrough the FILTER ROOM\ndoors for ya.", 0)
	var _branch_0: int = await MenuStack.show_choices(["Hop in.", "Don't hop."])
	match _branch_0:
		0:
			GameRegistry.add_item(33, 1)
			GameRegistry.add_item(24, 1)
			GameRegistry.set_switch(266, true)
			await EventDirector.call_map_event(62, 5)
			return
		_:
			pass

func run_event_057_id_062_p5() -> void:
	await MenuStack.show_message("Cart:\n  I wish I could come with\nyou guys, but I'm too big\nfor that opening.", 0)

func run_event_057_id_062_p6() -> void:
	await EventDirector.move_active_event_to(Vector2i(30, 32), 16)
	AudioDirector.play_sfx(65, 8)
	GameRegistry.add_item(33, -1)
	GameRegistry.add_item(24, -1)
	EventDirector.set_active_event_dir(1)
	GameRegistry.set_party_by_ids([1, 2, 3, 4])
	GameRegistry.add_hero_by_id(1)
	PartyCaterpillar.set_hero_gfx(1, 69, 0)
	GameRegistry.set_leader(1)
	PartyCaterpillar.set_leader_facing(1)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(65, 9)
	PartyCaterpillar.set_hero_gfx(2, 70, 0)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(65, 10)
	PartyCaterpillar.set_hero_gfx(3, 74, 0)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(65, 11)
	PartyCaterpillar.set_hero_gfx(4, 75, 0)
	await MenuStack.show_message("Tim:\n   We did it!\nWe found all your janitor\nweapons!\n\n\nJames:\n   Your Wet Mop!\n\n Colby:\n    Broom!\n\nCraig:\n   Dust Mop!\n\nTim:\n   Dust Pan!\n\nCart:\n   And ME!!", 0)
	await MenuStack.show_message("Jim:\n   Yes, you have done well,\nyoung Timothy. You have ALL\ndone well.\n   I can now return to my\njanitorial duties. The war\nagaist dirt is not yet\ncomplete.\n\nNow, I will have to ask you\nto relinquish my weapons.\n\nI trust they have served\nyou well?\n\nTim:\n Yes, of course, but aren't\nyou forgetting something?\nJim:\n   Ummmm...\n\nTim:\n   You know, about 'proving\nworthy\" of a certain title?\nJim:\n   Oh, you mean an NSK\nWARRIOR?\nTim:\n   Yeah, isn't that what\nthis has all been about?\nJim:\n   Well, you have returned\nall of my weapons, so, I\nsuppose that would make\nyou-", 0)
	AudioDirector.play_bgm(9)
	GameRegistry.forget_magic(1, 1)
	await MenuStack.show_message("\n    an NSK WARRIOR!!!\n\n\n   Congatulations, Tim!\n\nJames:\n   What about us?\n\nCraig:\n   Yeah! Aren't we NSK\nWARRIORS too?\nJim:\n   I reckon so. I hereby-", 0)
	AudioDirector.play_bgm(1)
	AudioDirector.set_bgm_tempo_index(3)
	EventDirector.set_active_event_dir(0)
	PartyCaterpillar.set_leader_facing(0)
	GameRegistry.set_switch(326, true)
	AudioDirector.adjust_bgm_speed(-10)
	await EventDirector.call_map_event(17, 18)

func run_event_057_id_062_p7() -> void:
	pass

func run_event_058_id_063_p0() -> void:
	pass

func run_event_058_id_063_p1() -> void:
	await EventDirector.call_map_event(50, 4)

func run_event_058_id_063_p2() -> void:
	await MenuStack.show_message("Jim:\n  Where's Tim?\n\nJames:\n  You haven't seen him?\n\nJim:\n  No. Have you defeated\nMarty Crabs yet?\nJames:\n Yes, but when Tim took the\nKeen-Fine Ball-Bearing of\nUltimate Precision, he\nstopped it from spinning\nand disappeared.\nJim:\n  Maybe he's already gone\nto the HEAT-TREAT to de-\nstroy it.", 0)
	AudioDirector.play_sfx(33, 8)
	await ScreenFX.fade_to_black()
	await MenuStack.show_message("HURRY!", 2)

func run_event_058_id_063_p3() -> void:
	await MenuStack.show_message("Jim:\n  You'll need to get back\ninto the FILTER ROOM\nsomehow in order to find\nthe portal that leads to\nthe NETHER NSK. Perhaps my\nCart would be of some as-\nsistance to you.", 0)

func run_event_058_id_063_p4() -> void:
	await PartyCaterpillar.step_sequence(0, 3)
	PartyCaterpillar.set_leader_facing(2)
	await EventDirector.move_active_event_to(Vector2i(32, 36), 16)
	await EventDirector.move_active_event_to(Vector2i(32, 32), 16)
	EventDirector.set_active_event_dir(3)
	PartyCaterpillar.set_leader_facing(1)
	await MenuStack.show_message("Jim:\n   Well boys, I think I've\nhad enough excitement for\none day.\n   I'll let you carry on\nwithout me.", 0)
	GameRegistry.set_switch(287, true)
	await EventDirector.call_map_event(63, 3)

func run_event_058_id_063_p5() -> void:
	pass

func run_event_059_id_064_p0() -> void:
	pass

func run_event_059_id_064_p1() -> void:
	GameRegistry.set_switch(32, true)
	await EventDirector.call_map_event(54, 1)

func run_event_060_id_065_p0() -> void:
	pass

func run_event_060_id_065_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(72, true)
	await EventDirector.call_map_event(12, 2)

func run_event_061_id_066_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	var _branch_0: int = EventDirector.eval_rand_branch_3(30, 30)
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_3(33, 33)
			match _branch_1:
				0:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Skittles!", 0)
					GameRegistry.add_item(35, 1)
					return
				1:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Trash", 0)
					GameRegistry.add_item(134, 1)
					return
				_:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Funyuns!\n\n\nThey look stale, but no big\ndeal.", 0)
					GameRegistry.add_item(6, 1)
					return
		1:
			AudioDirector.play_sfx(76, 7)
			await MenuStack.show_message("something that resembles a\ndecroded pair of red gloves", 0)
			GameRegistry.add_item(45, 1)
			return
		_:
			AudioDirector.play_sfx(28, 13)
			await MenuStack.show_message("5 loose change", 0)
			GameRegistry.change_currency(5)

func run_event_062_id_069_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([37, 38, 36, 62, 63, 74, 75, 9], false)
	var _branch_0: int = EventDirector.eval_rand_branch_2(10)
	match _branch_0:
		0:
			AudioDirector.play_bgm(4)
			return
		_:
			await EventDirector.call_map_event(23, 1)

func run_event_063_id_070_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([6, 7, 35, 10, 73, 74, 75, 9], false)
	var _branch_0: int = EventDirector.eval_rand_branch_2(10)
	match _branch_0:
		0:
			AudioDirector.play_bgm(4)
			return
		_:
			await EventDirector.call_map_event(23, 1)

func run_event_064_id_071_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.open_save_menu()
			return
		_:
			pass

func run_event_065_id_072_p0() -> void:
	await MenuStack.show_message("Enter Men's locker-room?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(63, 10)
			await GameMain.change_map(2, Vector2i(54, 30), 0)
			return
		_:
			pass

func run_event_066_id_073_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(56, 30), 0)
	return

func run_event_067_id_074_p0() -> void:
	AudioDirector.play_sfx(54, 10)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p2.png", 2)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 1)
	AudioDirector.play_sfx(55, 10)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p2.png", 2)
	GameRegistry.set_switch(126, false)

func run_event_067_id_074_p1() -> void:
	await MenuStack.show_message("Enter the NETHER NSK?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(55, 8)
			EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p2.png", 2)
			await PartyCaterpillar.step_sequence(0, 1)
			PartyCaterpillar.set_hero_visible(false)
			AudioDirector.play_sfx(55, 8)
			EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p2.png", 2)
			GameRegistry.set_switch(126, true)
			GameRegistry.set_switch(165, true)
			AudioDirector.play_sfx(12, 7)
			await GameMain.change_map(1, Vector2i(22, 51), 2)
			return
		_:
			pass

func run_event_067_id_074_p2() -> void:
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p2.png", 2)
	await PartyCaterpillar.move_party_to(Vector2i(59, 9))
	await ScreenFX.flash_screen()
	PartyCaterpillar.set_leader_facing(2)
	await MenuStack.show_message("Tim:\n That door must be the gate\nto the NETHER NSK. But,\nwhere exactly are we?\n\n\nJim:\n  I think we're below the\nFILTER ROOM.", 0)
	await ScreenFX.flash_screen()

func run_event_068_id_075_p0() -> void:
	pass

func run_event_068_id_075_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(71, true)
	await EventDirector.call_map_event(75, 2)

func run_event_069_id_076_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(170, false)
	await GameMain.change_map(4, Vector2i(21, 15), 0)

func run_event_070_id_023_p0() -> void:
	pass

func run_event_070_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_071_id_023_p0() -> void:
	pass

func run_event_071_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_072_id_023_p0() -> void:
	pass

func run_event_072_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_073_id_023_p0() -> void:
	pass

func run_event_073_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_074_id_023_p0() -> void:
	pass

func run_event_074_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_075_id_023_p0() -> void:
	pass

func run_event_075_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_076_id_023_p0() -> void:
	pass

func run_event_076_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_077_id_023_p0() -> void:
	pass

func run_event_077_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_078_id_023_p0() -> void:
	pass

func run_event_078_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_079_id_023_p0() -> void:
	pass

func run_event_079_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_080_id_023_p0() -> void:
	pass

func run_event_080_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_081_id_023_p0() -> void:
	pass

func run_event_081_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(74, true)

func run_event_082_id_006_p0() -> void:
	pass

func run_event_082_id_006_p1() -> void:
	await EventDirector.call_map_event(66, 1)

func run_event_083_id_006_p0() -> void:
	pass

func run_event_083_id_006_p1() -> void:
	await EventDirector.call_map_event(66, 1)

func run_event_084_id_023_p0() -> void:
	pass

func run_event_084_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(70, true)

func run_event_085_id_023_p0() -> void:
	pass

func run_event_085_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_086_id_023_p0() -> void:
	pass

func run_event_086_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_087_id_046_p0() -> void:
	pass

func run_event_087_id_046_p1() -> void:
	await EventDirector.call_map_event(66, 1)

func run_event_088_id_026_p0() -> void:
	pass

func run_event_088_id_026_p1() -> void:
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found:\n     a Skeleton Key", 0)
	GameRegistry.add_item(142, 1)

func run_event_089_id_006_p0() -> void:
	pass

func run_event_089_id_006_p1() -> void:
	await EventDirector.call_map_event(66, 1)

func run_event_090_id_026_p0() -> void:
	pass

func run_event_090_id_026_p1() -> void:
	await EventDirector.call_map_event(66, 1)

func run_event_091_id_046_p0() -> void:
	pass

func run_event_091_id_046_p1() -> void:
	await EventDirector.call_map_event(66, 1)

func run_event_092_id_046_p0() -> void:
	pass

func run_event_092_id_046_p1() -> void:
	await EventDirector.call_map_event(66, 1)

func run_event_093_id_046_p0() -> void:
	pass

func run_event_093_id_046_p1() -> void:
	await EventDirector.call_map_event(66, 1)

func run_event_094_id_023_p0() -> void:
	pass

func run_event_094_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_095_id_039_p0() -> void:
	pass

func run_event_095_id_039_p1() -> void:
	await MenuStack.show_message("Imaginary monkey:\n   Let me give you a hint:\nTo check the contents of\ntrash cans in the cafe-\nteria, approach them from\nthe side.", 0)
	AudioDirector.play_sfx(77, 10)

func run_event_096_id_029_p0() -> void:
	pass

func run_event_096_id_029_p1() -> void:
	AudioDirector.play_sfx(51, 6)

func run_event_097_id_012_p0() -> void:
	pass

func run_event_097_id_012_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(73, true)
	await EventDirector.call_map_event(12, 2)

func run_event_098_id_012_p0() -> void:
	pass

func run_event_098_id_012_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(73, true)
	await EventDirector.call_map_event(12, 2)

func run_event_099_id_023_p0() -> void:
	pass

func run_event_099_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(72, true)
	await EventDirector.call_map_event(12, 2)

func run_event_100_id_023_p0() -> void:
	pass

func run_event_100_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(72, true)
	await EventDirector.call_map_event(12, 2)

func run_event_101_id_075_p0() -> void:
	pass

func run_event_101_id_075_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(71, true)
	await EventDirector.call_map_event(75, 2)

func run_event_102_id_068_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([37, 38, 36, 62, 63, 74, 75, 9], false)
	var _branch_0: int = EventDirector.eval_rand_branch_2(10)
	match _branch_0:
		0:
			AudioDirector.play_bgm(4)
			return
		_:
			await EventDirector.call_map_event(23, 1)

func run_event_103_id_068_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([6, 7, 35, 10, 73, 74, 75, 9], false)
	var _branch_0: int = EventDirector.eval_rand_branch_2(10)
	match _branch_0:
		0:
			AudioDirector.play_bgm(4)
			return
		_:
			await EventDirector.call_map_event(23, 1)

func run_event_104_id_013_p0() -> void:
	await EventDirector.call_map_event(14, 5)

func run_event_104_id_013_p1() -> void:
	await EventDirector.call_map_event(14, 4)

func run_event_104_id_013_p2() -> void:
	await EventDirector.call_map_event(14, 3)

func run_event_104_id_013_p3() -> void:
	await EventDirector.call_map_event(14, 2)

func run_event_104_id_013_p4() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_105_id_013_p0() -> void:
	await EventDirector.call_map_event(14, 5)

func run_event_105_id_013_p1() -> void:
	await EventDirector.call_map_event(14, 4)

func run_event_105_id_013_p2() -> void:
	await EventDirector.call_map_event(14, 3)

func run_event_105_id_013_p3() -> void:
	await EventDirector.call_map_event(14, 2)

func run_event_105_id_013_p4() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_106_id_013_p0() -> void:
	await EventDirector.call_map_event(14, 5)

func run_event_106_id_013_p1() -> void:
	await EventDirector.call_map_event(14, 4)

func run_event_106_id_013_p2() -> void:
	await EventDirector.call_map_event(14, 3)

func run_event_106_id_013_p3() -> void:
	await EventDirector.call_map_event(14, 2)

func run_event_106_id_013_p4() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_107_id_013_p0() -> void:
	await EventDirector.call_map_event(14, 5)

func run_event_107_id_013_p1() -> void:
	await EventDirector.call_map_event(14, 4)

func run_event_107_id_013_p2() -> void:
	await EventDirector.call_map_event(14, 3)

func run_event_107_id_013_p3() -> void:
	await EventDirector.call_map_event(14, 2)

func run_event_107_id_013_p4() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_108_id_013_p0() -> void:
	await EventDirector.call_map_event(14, 5)

func run_event_108_id_013_p1() -> void:
	await EventDirector.call_map_event(14, 4)

func run_event_108_id_013_p2() -> void:
	await EventDirector.call_map_event(14, 3)

func run_event_108_id_013_p3() -> void:
	await EventDirector.call_map_event(14, 2)

func run_event_108_id_013_p4() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_109_id_013_p0() -> void:
	await EventDirector.call_map_event(14, 5)

func run_event_109_id_013_p1() -> void:
	await EventDirector.call_map_event(14, 4)

func run_event_109_id_013_p2() -> void:
	await EventDirector.call_map_event(14, 3)

func run_event_109_id_013_p3() -> void:
	await EventDirector.call_map_event(14, 2)

func run_event_109_id_013_p4() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_110_id_010_p0() -> void:
	pass

func run_event_110_id_010_p1() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.change_currency(-10)
			AudioDirector.play_bgm(21)
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			await ScreenFX.wait_psx_frames(40)
			PartyCaterpillar.set_leader_facing(2)
			AudioDirector.play_sfx(77, 10)
			GameRegistry.add_hero_by_id(1)
			GameRegistry.set_leader(1)
			GameRegistry.remove_party_member(5)
			GameRegistry.add_hero_by_id(2)
			GameRegistry.add_hero_by_id(3)
			GameRegistry.add_hero_by_id(4)
			GameRegistry.cure_party_status()
			GameRegistry.change_party_hp(1000)
			GameRegistry.change_party_mp(1000)
			GameRegistry.remove_party_member(1)
			GameRegistry.add_hero_by_id(5)
			GameRegistry.set_leader(5)
			GameRegistry.remove_party_member(2)
			GameRegistry.remove_party_member(3)
			GameRegistry.remove_party_member(4)
			await ScreenFX.fade_screen_tint(7, 128, 128, 128)
			PartyCaterpillar.set_hero_visible(true)
			await ScreenFX.flash_screen()
			return
		_:
			await ScreenFX.flash_screen()

func run_event_110_id_010_p2() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.change_currency(-10)
			AudioDirector.play_bgm(21)
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			await ScreenFX.wait_psx_frames(40)
			PartyCaterpillar.set_leader_facing(2)
			AudioDirector.play_sfx(77, 10)
			GameRegistry.cure_party_status()
			GameRegistry.change_party_hp(1000)
			GameRegistry.change_party_mp(1000)
			PartyCaterpillar.set_hero_gfx(1, 69, 0)
			await ScreenFX.fade_screen_tint(7, 128, 128, 128)
			await ScreenFX.flash_screen()
			AudioDirector.play_bgm(4)
			return
		_:
			await ScreenFX.flash_screen()

func run_event_110_id_010_p3() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("NSKer:\n  Sorry, come back when you\nhave more Change.", 0)
			await ScreenFX.flash_screen()
			return
		_:
			await ScreenFX.flash_screen()

func run_event_111_id_010_p0() -> void:
	pass

func run_event_111_id_010_p1() -> void:
	AudioDirector.play_bgm(15)
	GameRegistry.set_switch(80, true)
	await EventDirector.call_map_event(18, 1)

func run_event_112_id_028_p0() -> void:
	pass

func run_event_112_id_028_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(168, true)
	await EventDirector.call_map_event(12, 2)

func run_event_113_id_028_p0() -> void:
	pass

func run_event_113_id_028_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(168, true)
	await EventDirector.call_map_event(12, 2)

func run_event_114_id_028_p0() -> void:
	pass

func run_event_114_id_028_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(168, true)
	await EventDirector.call_map_event(12, 2)
