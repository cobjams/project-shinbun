extends Node2D
## Generated PS1 RPG Maker map script for Map 09: Heat-Treat

@export var map_id: int = 9
@export var map_name: String = "Heat-Treat"
@export var map_width: int = 24
@export var map_height: int = 65
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 9, "map_name": "Heat-Treat", "rate": 10, "battle_bg_id": 0, "monster_ids": [3, 34, 23, 9, 2, 6, 7], "monster_names": ["Cut-Box", "ACME-Gridley", "Mart-eeny", "Griffin", "Zombie Plant", "ChevronGreen", "Blue Polyrex"], "raw": [10, 25, 0, 0, 0, 0, 3, 34, 23, 9, 2, 0, 6, 7, 0, 0, 0, 0, 0, 3, 23, 23, 8, 4, 24, 7, 0, 0, 0, 0, 0, 0, 3, 47, 24, 15, 2, 0, 6, 7, 0, 0, 0, 0, 0, 3, 35, 31, 12, 8, 0, 6, 7, 0, 0, 0, 0, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 290}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [{"type": "switch_on", "switch_id": 366}], "func_name": "run_intro_p3"}, {"page_index": 4, "conditions": [{"type": "has_item", "item_id": 64}, {"type": "switch_off", "switch_id": 114}], "func_name": "run_intro_p4"}, {"page_index": 5, "conditions": [{"type": "has_item", "item_id": 64}, {"type": "switch_on", "switch_id": 114}], "func_name": "run_intro_p5"}, {"page_index": 6, "conditions": [{"type": "switch_on", "switch_id": 114}, {"type": "switch_on", "switch_id": 118}], "func_name": "run_intro_p6"}, {"page_index": 7, "conditions": [{"type": "switch_on", "switch_id": 114}, {"type": "switch_on", "switch_id": 117}], "func_name": "run_intro_p7"}, {"page_index": 8, "conditions": [{"type": "switch_on", "switch_id": 114}, {"type": "switch_on", "switch_id": 116}], "func_name": "run_intro_p8"}, {"page_index": 9, "conditions": [], "func_name": "run_intro_p9"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 11, "y": 55, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 109}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 120, "sprite_file": "obj_78.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p1"}]}, {"event_index": 1, "event_id": 1, "x": 13, "y": 51, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 126, "sprite_file": "obj_7E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 32, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 449}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 54}], "func_name": "run_event_001_id_001_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 116}], "func_name": "run_event_001_id_001_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p3"}]}, {"event_index": 2, "event_id": 2, "x": 13, "y": 42, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 97, "sprite_file": "obj_61.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_002_id_002_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p2"}]}, {"event_index": 3, "event_id": 3, "x": 0, "y": 16, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}, {"event_index": 4, "event_id": 4, "x": 13, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 54}], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 365}], "func_name": "run_event_004_id_004_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p2.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 365}], "func_name": "run_event_004_id_004_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p2.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 109}], "func_name": "run_event_004_id_004_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p2.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p4"}]}, {"event_index": 5, "event_id": 5, "x": 14, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_005_id_005_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 69, "sprite_file": "char_custom_45_Tim.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 290}], "func_name": "run_event_005_id_005_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 69, "sprite_file": "char_custom_45_Tim.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 54}], "func_name": "run_event_005_id_005_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 129, "conditions": [{"type": "switch_on", "switch_id": 365}, {"type": "gold_gte", "amount": 100}, {"type": "has_item", "item_id": 129}], "func_name": "run_event_005_id_005_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p2.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 365}, {"type": "not_has_item", "item_id": 129}], "func_name": "run_event_005_id_005_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p5"}]}, {"event_index": 6, "event_id": 6, "x": 13, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_006_id_006_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_006_id_006_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_006_id_006_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 290}], "func_name": "run_event_006_id_006_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 290}], "func_name": "run_event_006_id_006_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p5"}]}, {"event_index": 7, "event_id": 7, "x": 14, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_007_id_007_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_007_id_007_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_007_id_007_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 290}], "func_name": "run_event_007_id_007_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 290}], "func_name": "run_event_007_id_007_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p5"}]}, {"event_index": 8, "event_id": 8, "x": 5, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 115}], "func_name": "run_event_008_id_008_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 115}], "func_name": "run_event_008_id_008_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p2"}]}, {"event_index": 9, "event_id": 9, "x": 16, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 365}], "func_name": "run_event_009_id_009_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 109}], "func_name": "run_event_009_id_009_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_009_p2"}]}, {"event_index": 10, "event_id": 10, "x": 18, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p0"}]}, {"event_index": 11, "event_id": 11, "x": 14, "y": 44, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 54}], "func_name": "run_event_011_id_011_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 365}, {"type": "has_item", "item_id": 129}, {"type": "gold_gte", "amount": 100}], "func_name": "run_event_011_id_011_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p2"}]}, {"event_index": 12, "event_id": 12, "x": 5, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 17}], "func_name": "run_event_012_id_012_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_012_p1"}]}, {"event_index": 13, "event_id": 13, "x": 1, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 16}], "func_name": "run_event_013_id_013_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 135}, {"type": "switch_on", "switch_id": 18}], "func_name": "run_event_013_id_013_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 18}, {"type": "has_item", "item_id": 135}, {"type": "has_item", "item_id": 134}], "func_name": "run_event_013_id_013_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 18}, {"type": "has_item", "item_id": 135}], "func_name": "run_event_013_id_013_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "has_item", "item_id": 1}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_013_id_013_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "has_item", "item_id": 2}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_013_id_013_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 129, "conditions": [{"type": "has_item", "item_id": 129}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_013_id_013_p6"}, {"page_index": 7, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_013_p7"}]}, {"event_index": 14, "event_id": 14, "x": 11, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p5"}, {"page_index": 6, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p6"}]}, {"event_index": 15, "event_id": 15, "x": 0, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_015_p0"}]}, {"event_index": 16, "event_id": 17, "x": 4, "y": 63, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 17}], "func_name": "run_event_016_id_017_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 136}, {"type": "switch_on", "switch_id": 18}], "func_name": "run_event_016_id_017_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 18}, {"type": "has_item", "item_id": 135}, {"type": "has_item", "item_id": 134}], "func_name": "run_event_016_id_017_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 18}, {"type": "has_item", "item_id": 136}], "func_name": "run_event_016_id_017_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "has_item", "item_id": 1}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_016_id_017_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "has_item", "item_id": 2}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_016_id_017_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 129, "conditions": [{"type": "has_item", "item_id": 129}, {"type": "switch_on", "switch_id": 331}], "func_name": "run_event_016_id_017_p6"}, {"page_index": 7, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_017_p7"}]}, {"event_index": 17, "event_id": 18, "x": 4, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 18}, {"type": "has_item", "item_id": 136}], "func_name": "run_event_017_id_018_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 18}, {"type": "has_item", "item_id": 135}], "func_name": "run_event_017_id_018_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_017_id_018_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_017_id_018_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_018_p4"}]}, {"event_index": 18, "event_id": 41, "x": 17, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 98, "trigger_dir_mask": 96, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_041_p0"}]}, {"event_index": 19, "event_id": 47, "x": 4, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 115}], "func_name": "run_event_019_id_047_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 496}], "func_name": "run_event_019_id_047_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_047_p2"}]}, {"event_index": 20, "event_id": 54, "x": 3, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 178}], "func_name": "run_event_020_id_054_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_054_p1"}]}, {"event_index": 21, "event_id": 56, "x": 1, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_056_p0"}]}, {"event_index": 22, "event_id": 67, "x": 13, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_022_id_067_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 290}], "func_name": "run_event_022_id_067_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_067_p2"}]}, {"event_index": 23, "event_id": 70, "x": 14, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 69, "sprite_file": "char_custom_45_Tim.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_023_id_070_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_070_p1"}]}, {"event_index": 24, "event_id": 76, "x": 14, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_024_id_076_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_076_p1"}]}, {"event_index": 25, "event_id": 78, "x": 5, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 16}], "func_name": "run_event_025_id_078_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_078_p1"}]}, {"event_index": 26, "event_id": 90, "x": 3, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 41, "conditions": [{"type": "has_item", "item_id": 41}], "func_name": "run_event_026_id_090_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 1, "conditions": [], "func_name": "run_event_026_id_090_p1"}]}, {"event_index": 27, "event_id": 95, "x": 13, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 74, "sprite_file": "char_custom_4A_Colby.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 334}], "func_name": "run_event_027_id_095_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_095_p1"}]}, {"event_index": 28, "event_id": 97, "x": 11, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_028_id_097_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_028_id_097_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_097_p2"}]}, {"event_index": 29, "event_id": 98, "x": 13, "y": 23, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 120, "sprite_file": "obj_78.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_098_p0"}]}, {"event_index": 30, "event_id": 99, "x": 1, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_099_p0"}]}, {"event_index": 31, "event_id": 100, "x": 0, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 64}], "func_name": "run_event_031_id_100_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 116}], "func_name": "run_event_031_id_100_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 117}], "func_name": "run_event_031_id_100_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 118}], "func_name": "run_event_031_id_100_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_100_p4"}]}, {"event_index": 32, "event_id": 102, "x": 18, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_102_p0"}]}, {"event_index": 33, "event_id": 110, "x": 3, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_110_p0"}]}, {"event_index": 34, "event_id": 117, "x": 14, "y": 55, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 109}], "func_name": "run_event_034_id_117_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 120, "sprite_file": "obj_78.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_117_p1"}]}, {"event_index": 35, "event_id": 117, "x": 5, "y": 45, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 3, "sprite_file": "obj_03_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 68}], "func_name": "run_event_035_id_117_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 2, "sprite_file": "obj_02.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_117_p1"}]}, {"event_index": 36, "event_id": 72, "x": 1, "y": 45, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 138}], "func_name": "run_event_036_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_072_p1"}]}, {"event_index": 37, "event_id": 16, "x": 5, "y": 47, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 140}], "func_name": "run_event_037_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_016_p1"}]}, {"event_index": 38, "event_id": 72, "x": 3, "y": 40, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 145}], "func_name": "run_event_038_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_072_p1"}]}, {"event_index": 39, "event_id": 72, "x": 15, "y": 15, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 146}], "func_name": "run_event_039_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_072_p1"}]}, {"event_index": 40, "event_id": 72, "x": 7, "y": 57, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 147}], "func_name": "run_event_040_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_072_p1"}]}, {"event_index": 41, "event_id": 32, "x": 4, "y": 45, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_041_id_032_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_032_p1"}]}, {"event_index": 42, "event_id": 110, "x": 13, "y": 37, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 137}], "func_name": "run_event_042_id_110_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_110_p1"}]}, {"event_index": 43, "event_id": 72, "x": 17, "y": 54, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 162}], "func_name": "run_event_043_id_072_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_072_p1"}]}, {"event_index": 44, "event_id": 2, "x": 17, "y": 29, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 191}], "func_name": "run_event_044_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_044_id_002_p1"}]}, {"event_index": 45, "event_id": 2, "x": 5, "y": 57, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 30}], "func_name": "run_event_045_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_045_id_002_p1"}]}, {"event_index": 46, "event_id": 16, "x": 2, "y": 37, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 134}], "func_name": "run_event_046_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 56, "sprite_file": "obj_38.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_016_p1"}]}, {"event_index": 47, "event_id": 2, "x": 4, "y": 40, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 59}], "func_name": "run_event_047_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_047_id_002_p1"}]}, {"event_index": 48, "event_id": 72, "x": 11, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 60}], "func_name": "run_event_048_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_072_p1"}]}, {"event_index": 49, "event_id": 19, "x": 5, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 18}, {"type": "has_item", "item_id": 136}], "func_name": "run_event_049_id_019_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 18}, {"type": "has_item", "item_id": 135}], "func_name": "run_event_049_id_019_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 130}], "func_name": "run_event_049_id_019_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_049_id_019_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_019_p4"}]}, {"event_index": 50, "event_id": 56, "x": 2, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_056_p0"}]}, {"event_index": 51, "event_id": 56, "x": 4, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_056_p0"}]}, {"event_index": 52, "event_id": 56, "x": 6, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_056_p0"}]}, {"event_index": 53, "event_id": 56, "x": 7, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_056_p0"}]}, {"event_index": 54, "event_id": 56, "x": 8, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_056_p0"}]}, {"event_index": 55, "event_id": 56, "x": 8, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_056_p0"}]}, {"event_index": 56, "event_id": 56, "x": 8, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_056_p0"}]}, {"event_index": 57, "event_id": 56, "x": 8, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_057_id_056_p0"}]}, {"event_index": 58, "event_id": 56, "x": 8, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_056_p0"}]}, {"event_index": 59, "event_id": 56, "x": 8, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_059_id_056_p0"}]}, {"event_index": 60, "event_id": 56, "x": 8, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_056_p0"}]}, {"event_index": 61, "event_id": 56, "x": 8, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_061_id_056_p0"}]}, {"event_index": 62, "event_id": 56, "x": 8, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_056_p0"}]}, {"event_index": 63, "event_id": 56, "x": 8, "y": 44, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_056_p0"}]}, {"event_index": 64, "event_id": 56, "x": 8, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_064_id_056_p0"}]}, {"event_index": 65, "event_id": 56, "x": 8, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_056_p0"}]}, {"event_index": 66, "event_id": 56, "x": 8, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_056_p0"}]}, {"event_index": 67, "event_id": 56, "x": 8, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_067_id_056_p0"}]}, {"event_index": 68, "event_id": 56, "x": 8, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_056_p0"}]}, {"event_index": 69, "event_id": 56, "x": 7, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_056_p0"}]}, {"event_index": 70, "event_id": 56, "x": 6, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_056_p0"}]}, {"event_index": 71, "event_id": 56, "x": 5, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_056_p0"}]}, {"event_index": 72, "event_id": 56, "x": 4, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_056_p0"}]}, {"event_index": 73, "event_id": 56, "x": 3, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_056_p0"}]}, {"event_index": 74, "event_id": 56, "x": 2, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_056_p0"}]}, {"event_index": 75, "event_id": 56, "x": 1, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_056_p0"}]}, {"event_index": 76, "event_id": 62, "x": 16, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_062_p0"}]}, {"event_index": 77, "event_id": 62, "x": 15, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_062_p0"}]}, {"event_index": 78, "event_id": 62, "x": 14, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_062_p0"}]}, {"event_index": 79, "event_id": 62, "x": 13, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_079_id_062_p0"}]}, {"event_index": 80, "event_id": 62, "x": 12, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_080_id_062_p0"}]}, {"event_index": 81, "event_id": 62, "x": 11, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_081_id_062_p0"}]}, {"event_index": 82, "event_id": 62, "x": 10, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_062_p0"}]}, {"event_index": 83, "event_id": 62, "x": 10, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_083_id_062_p0"}]}, {"event_index": 84, "event_id": 62, "x": 10, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_084_id_062_p0"}]}, {"event_index": 85, "event_id": 62, "x": 13, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_085_id_062_p0"}]}, {"event_index": 86, "event_id": 62, "x": 13, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_086_id_062_p0"}]}, {"event_index": 87, "event_id": 62, "x": 13, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_087_id_062_p0"}]}, {"event_index": 88, "event_id": 62, "x": 14, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_088_id_062_p0"}]}, {"event_index": 89, "event_id": 62, "x": 13, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_089_id_062_p0"}]}, {"event_index": 90, "event_id": 62, "x": 12, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_090_id_062_p0"}]}, {"event_index": 91, "event_id": 62, "x": 14, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_091_id_062_p0"}]}, {"event_index": 92, "event_id": 62, "x": 14, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_092_id_062_p0"}]}, {"event_index": 93, "event_id": 62, "x": 14, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_093_id_062_p0"}]}, {"event_index": 94, "event_id": 62, "x": 14, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_094_id_062_p0"}]}, {"event_index": 95, "event_id": 62, "x": 13, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_095_id_062_p0"}]}, {"event_index": 96, "event_id": 62, "x": 13, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_096_id_062_p0"}]}, {"event_index": 97, "event_id": 62, "x": 13, "y": 27, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_097_id_062_p0"}]}, {"event_index": 98, "event_id": 62, "x": 13, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_098_id_062_p0"}]}, {"event_index": 99, "event_id": 10, "x": 18, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_099_id_010_p0"}]}, {"event_index": 100, "event_id": 10, "x": 18, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_100_id_010_p0"}]}, {"event_index": 101, "event_id": 10, "x": 18, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_101_id_010_p0"}]}, {"event_index": 102, "event_id": 30, "x": 0, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_102_id_030_p0"}]}, {"event_index": 103, "event_id": 30, "x": 0, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_103_id_030_p0"}]}, {"event_index": 104, "event_id": 30, "x": 0, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_104_id_030_p0"}]}, {"event_index": 105, "event_id": 30, "x": 0, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_105_id_030_p0"}]}, {"event_index": 106, "event_id": 103, "x": 18, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_106_id_103_p0"}]}, {"event_index": 107, "event_id": 103, "x": 18, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_107_id_103_p0"}]}, {"event_index": 108, "event_id": 103, "x": 18, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_108_id_103_p0"}]}, {"event_index": 109, "event_id": 103, "x": 18, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_109_id_103_p0"}]}, {"event_index": 110, "event_id": 21, "x": 0, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_110_id_021_p0"}]}, {"event_index": 111, "event_id": 21, "x": 0, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_111_id_021_p0"}]}, {"event_index": 112, "event_id": 21, "x": 0, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_112_id_021_p0"}]}, {"event_index": 113, "event_id": 21, "x": 0, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_113_id_021_p0"}]}, {"event_index": 114, "event_id": 5, "x": 13, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 54}], "func_name": "run_event_114_id_005_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 365}, {"type": "has_item", "item_id": 129}, {"type": "gold_gte", "amount": 100}], "func_name": "run_event_114_id_005_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_114_id_005_p2"}]}]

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
	ScreenFX.set_screen_tint(1, 128, 56, 40)
	GameRegistry.remove_party_member(3)
	GameRegistry.remove_party_member(4)
	GameRegistry.remove_party_member(5)
	PartyCaterpillar.set_leader_facing(1)
	await EventDirector.call_map_event(70, 2)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 128, 56, 40)
	AudioDirector.adjust_bgm_speed(10)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(1, 128, 56, 40)
	await EventDirector.call_map_event(97, 2)

func run_intro_p3() -> void:
	ScreenFX.set_screen_tint(1, 128, 56, 40)
	AudioDirector.play_bgm(2)
	AudioDirector.set_bgm_tempo_index(3)
	GameRegistry.set_switch(366, false)

func run_intro_p4() -> void:
	pass

func run_intro_p5() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 128, 56, 40)
	GameRegistry.set_switch(331, false)
	GameRegistry.set_switch(18, false)
	GameRegistry.add_item(135, -1)
	GameRegistry.add_item(136, -1)
	await EventDirector.call_map_event(100, 5)

func run_intro_p6() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 128, 56, 40)
	await EventDirector.call_map_event(100, 2)

func run_intro_p7() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 128, 56, 40)
	await EventDirector.call_map_event(100, 3)

func run_intro_p8() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 128, 56, 40)
	await EventDirector.call_map_event(100, 4)

func run_intro_p9() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 128, 72, 104)
	GameRegistry.set_switch(331, false)
	GameRegistry.set_switch(18, false)
	GameRegistry.add_item(135, -1)
	GameRegistry.add_item(136, -1)
	AudioDirector.adjust_bgm_speed(-10)

func run_event_000_id_000_p0() -> void:
	await EventDirector.call_map_event(117, 2)

func run_event_000_id_000_p1() -> void:
	await EventDirector.call_map_event(98, 1)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(11, 9)
	await EventDirector.call_map_event(4, 3)

func run_event_001_id_001_p1() -> void:
	AudioDirector.play_sfx(11, 9)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
	GameRegistry.set_switch(365, false)
	GameRegistry.set_switch(449, true)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	AudioDirector.play_bgm(15)
	AudioDirector.set_bgm_tempo_index(6)
	GameRegistry.set_party_by_ids([2, 3, 4, 5])
	await PartyCaterpillar.move_party_to(Vector2i(14, 46))
	GameRegistry.set_switch(290, true)
	await EventDirector.call_map_event(67, 2)

func run_event_001_id_001_p2() -> void:
	AudioDirector.play_sfx(11, 9)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
	await PartyCaterpillar.move_party_to(Vector2i(14, 52))
	await PartyCaterpillar.move_party_to(Vector2i(14, 55))
	AudioDirector.play_sfx(11, 9)
	EventDirector.set_active_event_gfx("map_object", 124, "obj_7C.png", 0)
	GameRegistry.set_switch(116, false)
	GameRegistry.set_switch(281, false)

func run_event_001_id_001_p3() -> void:
	await MenuStack.show_message("\nPRIMARY HEAT-TREAT FURNACE", 0)
	AudioDirector.play_sfx(11, 9)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
	await PartyCaterpillar.move_party_to(Vector2i(14, 46))
	AudioDirector.play_sfx(11, 9)
	EventDirector.set_active_event_gfx("map_object", 124, "obj_7C.png", 0)
	GameRegistry.set_switch(116, true)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_bgm(0)
	await GameMain.change_map(9, Vector2i(13, 47), 1)

func run_event_002_id_002_p1() -> void:
	AudioDirector.play_sfx(33, 13)
	AudioDirector.play_sfx(38, 15)
	await ScreenFX.wait_psx_frames(20)
	await EventDirector.call_map_event(2, 3)

func run_event_002_id_002_p2() -> void:
	AudioDirector.play_sfx(35, 9)
	await PartyCaterpillar.step_sequence(2, 1)
	PartyCaterpillar.apply_hero_effect(5)
	GameRegistry.change_party_hp(-10)

func run_event_003_id_003_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(56, 9), 0)

func run_event_004_id_004_p0() -> void:
	pass

func run_event_004_id_004_p1() -> void:
	pass

func run_event_004_id_004_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(14, 49), 0)
	GameRegistry.set_switch(449, false)
	AudioDirector.play_sfx(11, 9)
	GameRegistry.set_switch(365, true)

func run_event_004_id_004_p3() -> void:
	await EventDirector.move_active_event_to(Vector2i(15, 56), 16)
	await MenuStack.show_message("Thorin Sunderman:\n  You have shown true cour-\nage, Warriors.\nAs a token of my gratitude,\nallow me to upgradeth any\nKEEN FINE tool thou dost\nwield.\n\n\nFollow me!", 0)
	await EventDirector.move_active_event_to(Vector2i(14, 52), 0)
	GameRegistry.set_switch(449, true)
	await EventDirector.call_map_event(1, 4)

func run_event_004_id_004_p4() -> void:
	await MenuStack.show_message("Thorin Sunderman:\n Ahhhh! I see that you wear\nthe armor of a WARRIOR!\n  Will you listen to my\ntale?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await ScreenFX.fade_screen_tint(7, 40, 40, 40)
			AudioDirector.play_bgm(14)
			await MenuStack.show_message("  'Long ago, my brethren,\nalthough dwarvish and very\ngrizzled, lived peacefully,\nhappilly serving NSK by\nforging the finest inner\nand outer rings the world\nhad ever seen.\n  Then, the order was given\nto forge a bearing so keen\nand fine it would make all\nothers look...       umm...\n...less keen and less fine.\n  We toiled many nights and\nweekend shifts, and finally\nwe finished it.\n  But our technological ac-\ncomplishment came at a bit-\nter price.\n  Those who handled the De-\nvice began acting strangely\nor even deranged, driven by\na sudden lust for power.\n  They turned on me, then\non each other. Friends be-\ncame enemies. MY friend al-\nso became my enemy...\n   He no longer acts of his\nown will and has locked\nhimself in the H.T. Office,\nguarding the temperature\ncontrols with a great\nWeapon!\"", 3)
			await ScreenFX.fade_screen_tint(6, 128, 128, 128)
			await ScreenFX.fade_screen_tint(1, 128, 56, 40)
			await MenuStack.show_message("Thorin:\n  That is my tale.", 0)
			AudioDirector.play_bgm(15)
			return
		_:
			pass

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	await MenuStack.show_message("Tim:\n  I can't do it...\n\nJames:\n  Then let me do it! Here-", 0)
	EventDirector.set_active_event_dir(2)
	await MenuStack.show_message("NOOO!!!", 2)
	GameRegistry.revive_and_restore_party()
	await MenuStack.run_battle([37], 24, true)
	AudioDirector.play_bgm(24)
	await MenuStack.show_message("Colby:\n  James, reflect his\nPiercing Wit!", 0)
	AudioDirector.play_sfx(14, 10)
	AudioDirector.play_sfx(32, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(46, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(40, 10)
	await MenuStack.show_message("Craig:\nIt worked! Tim's paralized!\n\nJames:\n  Now we just need to get\nthat ring off his finger.\nColby, use your Hook. I\ndon't think it's safe to\ntouch it.\nColby:\n  OK. Here goes-", 0)
	GameRegistry.set_leader(3)
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(47, 10)
	await MenuStack.show_message("Colby:\n It's stuck!\n\nCraig:\n Hurry, before he cures\nhimself!\nColby:\n  I'm ... trying!\n\nJames:\n Sorry, Tim-\n\nColby:\n  No, James, not the\nFLAME HOOK!", 0)
	GameRegistry.set_leader(2)
	AudioDirector.play_sfx(57, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(38, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(17, 10)
	GameRegistry.set_switch(334, true)
	EventDirector.set_active_event_dir(0)
	await MenuStack.show_message("OWWWWW!!!!", 2)
	await EventDirector.call_map_event(2, 2)

func run_event_005_id_005_p2() -> void:
	EventDirector.set_active_event_dir(2)
	await MenuStack.show_message("Tim:\n   NO!!\nIt is MY burden to carry!!!", 0)
	EventDirector.set_active_event_dir(0)
	await ScreenFX.flash_screen()

func run_event_005_id_005_p3() -> void:
	EventDirector.set_active_event_dir(0)
	AudioDirector.play_sfx(11, 11)
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(11, 12)
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(11, 13)
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(57, 10)
	EventDirector.set_active_event_dir(2)
	await ScreenFX.play_screen_effect(5, 77, 0, 0)
	GameRegistry.add_item(129, -1)
	GameRegistry.change_currency(-100)
	await MenuStack.show_message("Your Keen Fine Hook was\nHeat-Treated and upgraded\nto a -\n\n       FLAME Hook!!\n\nThorin:\n With this weapon thou will\nsmite thy foes mightily!\nIt's also quite useful as a\nsteel drum smasher and\nloofah.", 0)
	GameRegistry.add_item(3, 1)

func run_event_005_id_005_p4() -> void:
	await MenuStack.show_message("Thorin:\n  Bringeth a KEEN FINE tool\nto upgrade.\n   ... And more Change.", 0)

func run_event_005_id_005_p5() -> void:
	pass

func run_event_006_id_006_p0() -> void:
	await EventDirector.call_map_event(67, 3)

func run_event_006_id_006_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(14, 52), 0)
	await EventDirector.move_active_event_to(Vector2i(14, 54), 0)
	await EventDirector.call_map_event(6, 6)

func run_event_006_id_006_p2() -> void:
	EventDirector.set_active_event_dir(1)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Scurvy:\n  Well, Molder, it looks\nlike our work here is done.", 0)
	await MenuStack.show_message("Molder:\n  Yeah...     let's go.", 0)
	await EventDirector.call_map_event(7, 5)

func run_event_006_id_006_p3() -> void:
	await MenuStack.show_message("Molder:\n  That thing has to be de-\nstroyed!", 0)

func run_event_006_id_006_p4() -> void:
	await MenuStack.show_message("There he is!", 2)
	await EventDirector.call_map_event(7, 2)

func run_event_006_id_006_p5() -> void:
	pass

func run_event_007_id_007_p0() -> void:
	await EventDirector.call_map_event(6, 5)

func run_event_007_id_007_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(14, 54), 0)
	await EventDirector.call_map_event(7, 6)

func run_event_007_id_007_p2() -> void:
	EventDirector.set_active_event_dir(3)
	await EventDirector.call_map_event(6, 4)

func run_event_007_id_007_p3() -> void:
	await MenuStack.show_message("Scurvy:\n  I would like to examine\nit.", 0)

func run_event_007_id_007_p4() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Molder:\n   You have it...\n   don't you?\n   Listen very carefully:\nThe longer that thing\nexists, the more it will\ndestablize reality around\nit.", 0)
	AudioDirector.play_sfx(33, 8)
	await ScreenFX.fade_to_black()
	await MenuStack.show_message("Molder:\n   It has to be destroyed.\n\nScurvy:\nMolder, stop harassing him.\n\n  Can I take a look at that\nball-bearing, janitor? If I\ncould just get it to a lab\nand run some tests-", 0)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(5, 4)

func run_event_007_id_007_p5() -> void:
	pass

func run_event_008_id_008_p0() -> void:
	pass

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_sfx(51, 8)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.flash_screen()

func run_event_008_id_008_p2() -> void:
	await EventDirector.call_map_event(56, 1)

func run_event_009_id_009_p0() -> void:
	pass

func run_event_009_id_009_p1() -> void:
	await EventDirector.call_map_event(4, 2)

func run_event_009_id_009_p2() -> void:
	pass

func run_event_010_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(8, Vector2i(14, 26), 0)

func run_event_011_id_011_p0() -> void:
	pass

func run_event_011_id_011_p1() -> void:
	await MenuStack.show_message("Thorin:\n  Shall I taketh thine Keen\nFine Hook and upgradeth it\nfor 100 Change?", 0)

func run_event_011_id_011_p2() -> void:
	pass

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	pass

func run_event_013_id_013_p0() -> void:
	pass

func run_event_013_id_013_p1() -> void:
	await EventDirector.call_map_event(14, 6)

func run_event_013_id_013_p2() -> void:
	GameRegistry.set_switch(18, false)
	await EventDirector.call_map_event(18, 2)

func run_event_013_id_013_p3() -> void:
	await EventDirector.call_map_event(14, 5)

func run_event_013_id_013_p4() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(135, 1)
			await EventDirector.call_map_event(14, 3)
			return
		_:
			await EventDirector.call_map_event(14, 2)

func run_event_013_id_013_p5() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(135, 1)
			await EventDirector.call_map_event(14, 3)
			return
		_:
			await EventDirector.call_map_event(14, 2)

func run_event_013_id_013_p6() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(135, 1)
			await EventDirector.call_map_event(14, 3)
			return
		_:
			await EventDirector.call_map_event(14, 2)

func run_event_013_id_013_p7() -> void:
	await EventDirector.call_map_event(14, 4)

func run_event_014_id_014_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	AudioDirector.play_sfx(30, 13)
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_3(33, 33)
			match _branch_1:
				0:
					var _branch_2: int = EventDirector.eval_rand_branch_3(33, 33)
					match _branch_2:
						0:
							await MenuStack.show_message("100 loose change", 0)
							AudioDirector.play_sfx(28, 13)
							GameRegistry.change_currency(100)
							return
						1:
							await MenuStack.show_message("Mentos", 0)
							GameRegistry.add_item(88, 1)
							return
						_:
							await MenuStack.show_message("Trash", 0)
							GameRegistry.add_item(134, 1)
							return
				1:
					await MenuStack.show_message("Over-Alls!", 0)
					GameRegistry.add_item(20, 1)
					return
				_:
					await MenuStack.show_message("Nutrients", 0)
					GameRegistry.add_item(8, 1)
					return
		1:
			await MenuStack.show_message("Pure-Energy!", 0)
			GameRegistry.add_item(63, 1)
			return
		_:
			await MenuStack.show_message("Ear Plugs!", 0)
			GameRegistry.add_item(57, 1)

func run_event_014_id_014_p1() -> void:
	await MenuStack.show_message("Towing a trash can already!", 0)

func run_event_014_id_014_p2() -> void:
	await MenuStack.show_message("Set free?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(18, false)
			return
		_:
			pass

func run_event_014_id_014_p3() -> void:
	GameRegistry.set_switch(331, true)
	await MenuStack.show_message("A wild TRASH CAN!\nWrangle and haul it in with\na HOOK.", 0)

func run_event_014_id_014_p4() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(49, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You Hooked it!", 0)
	GameRegistry.set_switch(18, true)

func run_event_014_id_014_p5() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(21, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 8)
	GameRegistry.change_party_hp(-5)
	await MenuStack.show_message("You were not victorious.\nHP -5", 0)

func run_event_014_id_014_p6() -> void:
	await ScreenFX.play_screen_effect(5, 76, 0, 0)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	GameRegistry.cure_party_status()
	GameRegistry.change_party_hp(1000)
	GameRegistry.change_party_mp(1000)

func run_event_015_id_015_p0() -> void:
	GameRegistry.set_switch(112, true)
	await GameMain.change_map(6, Vector2i(56, 33), 0)

func run_event_016_id_017_p0() -> void:
	pass

func run_event_016_id_017_p1() -> void:
	await EventDirector.call_map_event(14, 6)

func run_event_016_id_017_p2() -> void:
	GameRegistry.set_switch(18, false)
	await EventDirector.call_map_event(18, 2)

func run_event_016_id_017_p3() -> void:
	await EventDirector.call_map_event(14, 5)

func run_event_016_id_017_p4() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(136, 1)
			await EventDirector.call_map_event(14, 3)
			return
		_:
			await EventDirector.call_map_event(14, 2)

func run_event_016_id_017_p5() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(136, 1)
			await EventDirector.call_map_event(14, 3)
			return
		_:
			await EventDirector.call_map_event(14, 2)

func run_event_016_id_017_p6() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.add_item(136, 1)
			await EventDirector.call_map_event(14, 3)
			return
		_:
			await EventDirector.call_map_event(14, 2)

func run_event_016_id_017_p7() -> void:
	await EventDirector.call_map_event(14, 4)

func run_event_017_id_018_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(18, false)
			GameRegistry.set_switch(17, true)
			GameRegistry.add_item(136, -1)
			return
		_:
			pass

func run_event_017_id_018_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(18, false)
			GameRegistry.set_switch(16, true)
			GameRegistry.add_item(135, -1)
			return
		_:
			pass

func run_event_017_id_018_p2() -> void:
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

func run_event_017_id_018_p3() -> void:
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

func run_event_017_id_018_p4() -> void:
	await MenuStack.show_message("\n    Heat Treat Dumpster", 0)

func run_event_018_id_041_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(17, 55), 0)

func run_event_019_id_047_p0() -> void:
	pass

func run_event_019_id_047_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(5, 57), 0)
	AudioDirector.play_sfx(46, 10)
	GameRegistry.set_switch(115, true)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(8, 2)

func run_event_019_id_047_p2() -> void:
	pass

func run_event_020_id_054_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(9, Vector2i(3, 48), 0)

func run_event_020_id_054_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await MenuStack.show_message("This door is locked.\nIt says: 'H.T. Office.\"", 0)

func run_event_021_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_022_id_067_p0() -> void:
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.move_active_event_to(Vector2i(14, 49), 0)
	await EventDirector.move_active_event_to(Vector2i(14, 48), 0)
	AudioDirector.set_bgm_volume_level(4)
	AudioDirector.play_bgm(18)
	AudioDirector.set_bgm_tempo_index(3)
	await MenuStack.show_message("Cart:\n  Hop in!", 0)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	GameRegistry.set_switch(285, true)
	GameRegistry.remove_party_member(5)
	GameRegistry.add_hero_by_id(1)
	GameRegistry.add_hero_by_id(3)
	GameRegistry.add_hero_by_id(4)
	GameRegistry.add_hero_by_id(2)
	GameRegistry.set_leader(1)
	PartyCaterpillar.set_hero_gfx(1, 69, 0)
	await GameMain.change_map(2, Vector2i(30, 36), 0)

func run_event_022_id_067_p1() -> void:
	ScreenFX.set_screen_tint(6, 128, 128, 128)
	await ScreenFX.fade_screen_tint(7, 128, 56, 40)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("James:\n  Tim, did you do it?\n\nTim:\n  Huh?\n\nJames:\n Did you throw the RING in?\n\nTim:\n  Oh,...  umm...\n                    ...no.", 0)
	await EventDirector.call_map_event(6, 2)

func run_event_022_id_067_p2() -> void:
	pass

func run_event_023_id_070_p0() -> void:
	AudioDirector.play_bgm(15)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("---", 2)
	await MenuStack.show_message("Ahhhhhh-", 2)
	await MenuStack.show_message("---", 2)
	await MenuStack.show_message("Ahhhhhh-", 2)
	await MenuStack.show_message("---", 2)
	await MenuStack.show_message("Ahhhhhh-", 2)
	await MenuStack.show_message("---", 2)
	await MenuStack.show_message("Ahhhhhh-", 2)
	await MenuStack.show_message("James:\n  Sorry about your finger,\nman.\nTim:\n I hate to think about what\ncould have happened if you\nhadn't cut it off though...", 0)
	await ScreenFX.wait_psx_frames(20)
	await MenuStack.show_message("Tim:\n  I understand now...\n\n  The RING. It was alive.\nThat nasty D4M grease must\nhave somehow given it a\ndim consciousness...\n\n   ...But it needed a host.\nColby:\n  Why?\n\nTim:\n  Because... it couldn't\nspin itself-\nJames:\n  And go to where it truely\nbelonged.\nCraig:\n The Nether NSK.\n\nTim:\n  Eventually, it melded\ncompletely with its first\nvictim and they became one.\n  That was almost my fate\nas well...", 0)
	AudioDirector.set_bgm_volume_level(4)
	AudioDirector.play_bgm(13)
	await EventDirector.call_map_event(7, 4)

func run_event_023_id_070_p1() -> void:
	pass

func run_event_024_id_076_p0() -> void:
	pass

func run_event_024_id_076_p1() -> void:
	pass

func run_event_025_id_078_p0() -> void:
	pass

func run_event_025_id_078_p1() -> void:
	pass

func run_event_026_id_090_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(366, true)
	await GameMain.change_map(9, Vector2i(3, 48), 0)

func run_event_026_id_090_p1() -> void:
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
			AudioDirector.play_sfx(63, 10)
			GameRegistry.set_switch(366, true)
			await GameMain.change_map(9, Vector2i(3, 48), 0)

func run_event_027_id_095_p0() -> void:
	pass

func run_event_027_id_095_p1() -> void:
	pass

func run_event_028_id_097_p0() -> void:
	pass

func run_event_028_id_097_p1() -> void:
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 2)
	AudioDirector.play_sfx(56, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, false)

func run_event_028_id_097_p2() -> void:
	await MenuStack.show_message("Step through door?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(44, true)
			AudioDirector.play_sfx(55, 8)
			EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
			await PartyCaterpillar.step_sequence(0, 1)
			EventDirector.reset_camera()
			PartyCaterpillar.set_hero_visible(false)
			AudioDirector.play_sfx(56, 8)
			EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
			await GameMain.change_map(4, Vector2i(32, 55), 0)
			return
		_:
			pass

func run_event_029_id_098_p0() -> void:
	await EventDirector.call_map_event(56, 1)

func run_event_030_id_099_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.open_save_menu()
			return
		_:
			pass

func run_event_031_id_100_p0() -> void:
	await ScreenFX.play_screen_effect(10, 43, 0, 0)
	await MenuStack.show_message("\n       HEAT - TREAT", 4)
	GameRegistry.set_switch(114, false)

func run_event_031_id_100_p1() -> void:
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	await ScreenFX.play_screen_effect(10, 43, 0, 0)
	await MenuStack.show_message("\n       HEAT - TREAT", 4)
	GameRegistry.set_switch(114, false)
	GameRegistry.set_switch(116, false)
	await ScreenFX.shake_screen()
	await MenuStack.show_message("The heat is unbearable!!", 0)
	PartyCaterpillar.set_leader_facing(3)
	AudioDirector.play_sfx(38, 9)
	await GameMain.change_map(6, Vector2i(56, 33), 0)

func run_event_031_id_100_p2() -> void:
	await ScreenFX.play_screen_effect(10, 43, 0, 0)
	await MenuStack.show_message("\n       HEAT - TREAT", 4)
	GameRegistry.set_switch(114, false)
	GameRegistry.set_switch(117, false)
	await MenuStack.show_message("The heat is unbearable!!", 0)
	PartyCaterpillar.set_leader_facing(1)
	AudioDirector.play_sfx(38, 9)
	await GameMain.change_map(7, Vector2i(14, 24), 0)

func run_event_031_id_100_p3() -> void:
	await ScreenFX.play_screen_effect(10, 43, 0, 0)
	await MenuStack.show_message("\n       HEAT - TREAT", 4)
	GameRegistry.set_switch(114, false)
	GameRegistry.set_switch(118, false)
	await MenuStack.show_message("The heat is unbearable!!", 0)
	PartyCaterpillar.set_leader_facing(3)
	AudioDirector.play_sfx(38, 9)
	await GameMain.change_map(10, Vector2i(56, 9), 0)

func run_event_031_id_100_p4() -> void:
	pass

func run_event_032_id_102_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(14, 24), 0)

func run_event_033_id_110_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(366, false)
	await GameMain.change_map(9, Vector2i(3, 52), 0)

func run_event_034_id_117_p0() -> void:
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()

func run_event_034_id_117_p1() -> void:
	await EventDirector.call_map_event(98, 1)

func run_event_035_id_117_p0() -> void:
	pass

func run_event_035_id_117_p1() -> void:
	AudioDirector.play_sfx(58, 10)
	EventDirector.set_active_event_gfx("map_object", 3, "obj_03_p1.png", 1)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(43, 10)
	GameRegistry.set_switch(109, true)
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.call_map_event(0, 2)

func run_event_036_id_072_p0() -> void:
	pass

func run_event_036_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 7)

func run_event_037_id_016_p0() -> void:
	pass

func run_event_037_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(62, 1)

func run_event_038_id_072_p0() -> void:
	pass

func run_event_038_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 7)

func run_event_039_id_072_p0() -> void:
	pass

func run_event_039_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 7)

func run_event_040_id_072_p0() -> void:
	pass

func run_event_040_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 7)

func run_event_041_id_032_p0() -> void:
	pass

func run_event_041_id_032_p1() -> void:
	await ScreenFX.fade_screen_tint(1, 136, 40, 40)
	AudioDirector.play_sfx(6, 11)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(6, 9)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(6, 11)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(6, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(6, 9)
	PartyCaterpillar.set_leader_facing(2)
	GameRegistry.revive_and_restore_party()
	await MenuStack.show_message("Tim:\n  Whoa! What the heck is\nthat!\nColby:\n Oh no, the Bearded Wraith!", 0)
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(0)
	await MenuStack.run_battle([8], 3, false)
	AudioDirector.play_bgm(28)
	await ScreenFX.play_screen_effect(1, 10, 1, 0)
	PartyCaterpillar.set_leader_facing(2)
	await ScreenFX.play_screen_effect(5, 76, 1, 0)
	await ScreenFX.fade_screen_tint(1, 128, 56, 40)
	await MenuStack.show_message("Beside the Bearded Wraith\nyou found:\n\n\n     Jim's Dust Pan!!!", 0)
	GameRegistry.add_item(27, 1)
	GameRegistry.set_switch(178, true)
	GameRegistry.add_item(41, -1)
	await MenuStack.show_message("\n    New SKILL unlocked!", 0)

func run_event_042_id_110_p0() -> void:
	pass

func run_event_042_id_110_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You took the\n  H.T. OFFICE KEY.", 0)
	GameRegistry.add_item(41, 1)

func run_event_043_id_072_p0() -> void:
	pass

func run_event_043_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 7)

func run_event_044_id_002_p0() -> void:
	pass

func run_event_044_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_045_id_002_p0() -> void:
	pass

func run_event_045_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(496, true)

func run_event_046_id_016_p0() -> void:
	pass

func run_event_046_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(49, 1)

func run_event_047_id_002_p0() -> void:
	pass

func run_event_047_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_048_id_072_p0() -> void:
	pass

func run_event_048_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 7)

func run_event_049_id_019_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(18, false)
			GameRegistry.set_switch(17, true)
			GameRegistry.add_item(136, -1)
			return
		_:
			pass

func run_event_049_id_019_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(34, 10)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(21, 9)
			GameRegistry.set_switch(18, false)
			GameRegistry.set_switch(16, true)
			GameRegistry.add_item(135, -1)
			return
		_:
			pass

func run_event_049_id_019_p2() -> void:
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

func run_event_049_id_019_p3() -> void:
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

func run_event_049_id_019_p4() -> void:
	await MenuStack.show_message("\n    Heat Treat Dumpster", 0)

func run_event_050_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_051_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_052_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_053_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_054_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_055_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_056_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_057_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_058_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_059_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_060_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_061_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_062_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_063_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_064_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_065_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_066_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_067_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_068_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_069_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_070_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_071_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_072_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_073_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_074_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_075_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_076_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_077_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_078_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_079_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_080_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_081_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_082_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_083_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_084_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_085_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_086_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_087_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_088_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_089_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_090_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_091_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_092_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_093_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_094_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_095_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_096_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_097_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_098_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	GameRegistry.change_party_hp(-25)
	await GameMain.change_map(9, Vector2i(8, 60), 0)

func run_event_099_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(8, Vector2i(14, 26), 0)

func run_event_100_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(8, Vector2i(14, 26), 0)

func run_event_101_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	await GameMain.change_map(8, Vector2i(14, 26), 0)

func run_event_102_id_030_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(56, 9), 0)

func run_event_103_id_030_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(56, 9), 0)

func run_event_104_id_030_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(56, 9), 0)

func run_event_105_id_030_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(56, 9), 0)

func run_event_106_id_103_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(14, 24), 0)

func run_event_107_id_103_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(14, 24), 0)

func run_event_108_id_103_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(14, 24), 0)

func run_event_109_id_103_p0() -> void:
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(14, 24), 0)

func run_event_110_id_021_p0() -> void:
	GameRegistry.set_switch(112, true)
	await GameMain.change_map(6, Vector2i(56, 33), 0)

func run_event_111_id_021_p0() -> void:
	GameRegistry.set_switch(112, true)
	await GameMain.change_map(6, Vector2i(56, 33), 0)

func run_event_112_id_021_p0() -> void:
	GameRegistry.set_switch(112, true)
	await GameMain.change_map(6, Vector2i(56, 33), 0)

func run_event_113_id_021_p0() -> void:
	GameRegistry.set_switch(112, true)
	await GameMain.change_map(6, Vector2i(56, 33), 0)

func run_event_114_id_005_p0() -> void:
	pass

func run_event_114_id_005_p1() -> void:
	await MenuStack.show_message("Thorin:\n  Shall I taketh thine Keen\nFine Hook and upgradeth it\nfor 100 Change?", 0)

func run_event_114_id_005_p2() -> void:
	pass
