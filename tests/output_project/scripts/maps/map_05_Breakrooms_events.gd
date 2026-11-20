extends Node2D
## Generated PS1 RPG Maker map script for Map 05: Breakrooms

@export var map_id: int = 5
@export var map_name: String = "Breakrooms"
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 4
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 5, "map_name": "Breakrooms", "rate": 12, "battle_bg_id": 0, "monster_ids": [22, 10, 4, 25, 11, 5, 28, 6, 7], "monster_names": ["Golden Bat", "Green Bat", "P-3 Box", "The 'NOISE\"", "Mutant NSKer", "I'm VINEMAN!", "Smurf", "ChevronGreen", "Blue Polyrex"], "raw": [0, 0, 7, 51, 22, 10, 4, 25, 11, 0, 0, 0, 0, 0, 0, 5, 52, 28, 6, 7, 6, 7, 11, 0, 0, 0, 0, 0, 3, 58, 47, 3, 4, 6, 7, 11, 0, 0, 0, 0, 0, 3, 62, 48, 2, 5, 24, 6, 0, 0, 0, 0, 0, 0, 7, 54, 45, 2]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 180}, {"type": "switch_on", "switch_id": 126}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 180}, {"type": "switch_on", "switch_id": 382}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "switch_on", "switch_id": 354}, {"type": "switch_on", "switch_id": 382}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [{"type": "has_item", "item_id": 55}, {"type": "hero_in_party", "hero_id": 2}, {"type": "hero_in_party", "hero_id": 3}, {"type": "switch_on", "switch_id": 382}], "func_name": "run_intro_p3"}, {"page_index": 4, "conditions": [{"type": "switch_on", "switch_id": 382}], "func_name": "run_intro_p4"}, {"page_index": 5, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_intro_p5"}, {"page_index": 6, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_intro_p6"}, {"page_index": 7, "conditions": [{"type": "switch_on", "switch_id": 376}], "func_name": "run_intro_p7"}, {"page_index": 8, "conditions": [{"type": "switch_on", "switch_id": 62}, {"type": "switch_on", "switch_id": 377}, {"type": "switch_off", "switch_id": 63}], "func_name": "run_intro_p8"}, {"page_index": 9, "conditions": [], "func_name": "run_intro_p9"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 8, "y": 6, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 75, "sprite_file": "obj_4B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 1, "y": 7, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 7, "y": 3, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 12, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 269}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}, {"type": "switch_on", "switch_id": 19}, {"type": "has_item", "item_id": 120}], "func_name": "run_event_003_id_003_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}, {"type": "switch_on", "switch_id": 19}], "func_name": "run_event_003_id_003_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p3"}]}, {"event_index": 4, "event_id": 4, "x": 54, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 15, "sprite_file": "obj_0F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p0"}]}, {"event_index": 5, "event_id": 5, "x": 13, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 16, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 54}], "func_name": "run_event_005_id_005_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p1"}]}, {"event_index": 6, "event_id": 6, "x": 5, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 79}], "func_name": "run_event_006_id_006_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 70, "sprite_file": "char_custom_46_James.png", "initial_facing": 0, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p1"}]}, {"event_index": 7, "event_id": 7, "x": 0, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 375}], "func_name": "run_event_007_id_007_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 79}, {"type": "switch_on", "switch_id": 63}], "func_name": "run_event_007_id_007_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p2"}]}, {"event_index": 8, "event_id": 8, "x": 2, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 85}], "func_name": "run_event_008_id_008_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p1"}]}, {"event_index": 9, "event_id": 9, "x": 24, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_009_p0"}]}, {"event_index": 10, "event_id": 10, "x": 25, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p0"}]}, {"event_index": 11, "event_id": 11, "x": 29, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 21, "sprite_file": "char_builtin_15_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p0"}]}, {"event_index": 12, "event_id": 12, "x": 4, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 450}], "func_name": "run_event_012_id_012_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 328}, {"type": "switch_on", "switch_id": 341}, {"type": "switch_on", "switch_id": 342}], "func_name": "run_event_012_id_012_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 328}], "func_name": "run_event_012_id_012_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 89}, {"type": "switch_on", "switch_id": 87}, {"type": "switch_on", "switch_id": 270}, {"type": "switch_on", "switch_id": 271}, {"type": "switch_on", "switch_id": 272}, {"type": "switch_on", "switch_id": 273}], "func_name": "run_event_012_id_012_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_012_id_012_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_012_p5"}]}, {"event_index": 13, "event_id": 13, "x": 34, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 13}], "func_name": "run_event_013_id_013_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "has_item", "item_id": 27}], "func_name": "run_event_013_id_013_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 28, "conditions": [], "func_name": "run_event_013_id_013_p2"}]}, {"event_index": 14, "event_id": 14, "x": 36, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 14}], "func_name": "run_event_014_id_014_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "has_item", "item_id": 27}], "func_name": "run_event_014_id_014_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 28, "conditions": [], "func_name": "run_event_014_id_014_p2"}]}, {"event_index": 15, "event_id": 15, "x": 16, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 12}], "func_name": "run_event_015_id_015_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_015_p1"}]}, {"event_index": 16, "event_id": 16, "x": 38, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 177}], "func_name": "run_event_016_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "has_item", "item_id": 27}, {"type": "switch_on", "switch_id": 15}], "func_name": "run_event_016_id_016_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 15}], "func_name": "run_event_016_id_016_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_016_p3"}]}, {"event_index": 17, "event_id": 17, "x": 34, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 8}], "func_name": "run_event_017_id_017_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "has_item", "item_id": 27}, {"type": "switch_on", "switch_id": 13}], "func_name": "run_event_017_id_017_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 13}], "func_name": "run_event_017_id_017_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_017_p3"}]}, {"event_index": 18, "event_id": 18, "x": 36, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 7}], "func_name": "run_event_018_id_018_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "has_item", "item_id": 27}, {"type": "switch_on", "switch_id": 14}], "func_name": "run_event_018_id_018_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 14}], "func_name": "run_event_018_id_018_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_018_p3"}]}, {"event_index": 19, "event_id": 19, "x": 41, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_019_p0"}]}, {"event_index": 20, "event_id": 20, "x": 58, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 68, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "switch_on", "switch_id": 281}, {"type": "switch_on", "switch_id": 381}], "func_name": "run_event_020_id_020_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 68, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "switch_on", "switch_id": 381}, {"type": "switch_off", "switch_id": 281}], "func_name": "run_event_020_id_020_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_020_p2"}]}, {"event_index": 21, "event_id": 21, "x": 51, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_021_p0"}]}, {"event_index": 22, "event_id": 22, "x": 2, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 305}], "func_name": "run_event_022_id_022_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_022_p1"}]}, {"event_index": 23, "event_id": 23, "x": 8, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_023_p0"}]}, {"event_index": 24, "event_id": 24, "x": 15, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_024_p0"}]}, {"event_index": 25, "event_id": 25, "x": 33, "y": 3, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_025_p0"}]}, {"event_index": 26, "event_id": 26, "x": 7, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 180}], "func_name": "run_event_026_id_026_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 2}, {"type": "hero_in_party", "hero_id": 3}, {"type": "has_item", "item_id": 55}], "func_name": "run_event_026_id_026_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_026_p2"}]}, {"event_index": 27, "event_id": 27, "x": 47, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_027_p0"}]}, {"event_index": 28, "event_id": 28, "x": 4, "y": 1, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_028_p0"}]}, {"event_index": 29, "event_id": 29, "x": 6, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 306}], "func_name": "run_event_029_id_029_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_029_p1"}]}, {"event_index": 30, "event_id": 30, "x": 38, "y": 7, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_030_p0"}]}, {"event_index": 31, "event_id": 31, "x": 38, "y": 6, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_031_p0"}]}, {"event_index": 32, "event_id": 33, "x": 24, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_033_p0"}]}, {"event_index": 33, "event_id": 34, "x": 29, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 120}], "func_name": "run_event_033_id_034_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 74, "sprite_file": "char_custom_4A_Colby.png", "initial_facing": 3, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 2}], "func_name": "run_event_033_id_034_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_034_p2"}]}, {"event_index": 34, "event_id": 35, "x": 34, "y": 3, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_035_p0"}]}, {"event_index": 35, "event_id": 36, "x": 37, "y": 3, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 256}], "func_name": "run_event_035_id_036_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 119}], "func_name": "run_event_035_id_036_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 172}, {"type": "switch_on", "switch_id": 63}], "func_name": "run_event_035_id_036_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 269}], "func_name": "run_event_035_id_036_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_036_p4"}]}, {"event_index": 36, "event_id": 38, "x": 44, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_038_p0"}]}, {"event_index": 37, "event_id": 39, "x": 48, "y": 27, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 185}], "func_name": "run_event_037_id_039_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_039_p1"}]}, {"event_index": 38, "event_id": 40, "x": 33, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_040_p0"}]}, {"event_index": 39, "event_id": 41, "x": 14, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_039_id_041_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_039_id_041_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 215}], "func_name": "run_event_039_id_041_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 113, "sprite_file": "obj_71_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_039_id_041_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_039_id_041_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_041_p5"}]}, {"event_index": 40, "event_id": 42, "x": 0, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_042_p0"}]}, {"event_index": 41, "event_id": 43, "x": 38, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 15}], "func_name": "run_event_041_id_043_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "has_item", "item_id": 27}], "func_name": "run_event_041_id_043_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 28, "conditions": [], "func_name": "run_event_041_id_043_p2"}]}, {"event_index": 42, "event_id": 44, "x": 40, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_044_p0"}]}, {"event_index": 43, "event_id": 45, "x": 38, "y": 44, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 22, "sprite_file": "char_builtin_16_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 187}], "func_name": "run_event_043_id_045_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 22, "sprite_file": "char_builtin_16_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_045_p1"}]}, {"event_index": 44, "event_id": 46, "x": 42, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 25, "sprite_file": "char_builtin_19_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 190}], "func_name": "run_event_044_id_046_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 25, "sprite_file": "char_builtin_19_p3.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_046_p1"}]}, {"event_index": 45, "event_id": 47, "x": 45, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 59, "sprite_file": "char_builtin_3B_p2.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 188}], "func_name": "run_event_045_id_047_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 59, "sprite_file": "char_builtin_3B_p2.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_047_p1"}]}, {"event_index": 46, "event_id": 48, "x": 25, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 450}], "func_name": "run_event_046_id_048_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 328}, {"type": "switch_on", "switch_id": 341}, {"type": "switch_on", "switch_id": 342}], "func_name": "run_event_046_id_048_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 341}], "func_name": "run_event_046_id_048_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 275}, {"type": "switch_on", "switch_id": 276}, {"type": "switch_on", "switch_id": 277}, {"type": "switch_on", "switch_id": 16}, {"type": "switch_on", "switch_id": 17}], "func_name": "run_event_046_id_048_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_048_p4"}]}, {"event_index": 47, "event_id": 49, "x": 45, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 56, "sprite_file": "char_builtin_38_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 189}], "func_name": "run_event_047_id_049_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 56, "sprite_file": "char_builtin_38_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 186}], "func_name": "run_event_047_id_049_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 56, "sprite_file": "char_builtin_38_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_049_p2"}]}, {"event_index": 48, "event_id": 50, "x": 4, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 180}], "func_name": "run_event_048_id_050_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 2}, {"type": "hero_in_party", "hero_id": 3}, {"type": "has_item", "item_id": 55}], "func_name": "run_event_048_id_050_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_050_p2"}]}, {"event_index": 49, "event_id": 52, "x": 44, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 450}], "func_name": "run_event_049_id_052_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 342}, {"type": "switch_on", "switch_id": 328}, {"type": "switch_on", "switch_id": 341}], "func_name": "run_event_049_id_052_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 342}], "func_name": "run_event_049_id_052_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 254}, {"type": "switch_on", "switch_id": 255}, {"type": "switch_on", "switch_id": 258}, {"type": "not_has_item", "item_id": 137}], "func_name": "run_event_049_id_052_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 254}, {"type": "switch_on", "switch_id": 255}, {"type": "switch_on", "switch_id": 258}], "func_name": "run_event_049_id_052_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 64, "sprite_file": "char_builtin_40_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_052_p5"}]}, {"event_index": 50, "event_id": 53, "x": 35, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 18, "sprite_file": "char_builtin_12_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 178}, {"type": "switch_on", "switch_id": 172}, {"type": "switch_on", "switch_id": 63}, {"type": "switch_on", "switch_id": 180}], "func_name": "run_event_050_id_053_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_053_p1"}]}, {"event_index": 51, "event_id": 55, "x": 55, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_055_p0"}]}, {"event_index": 52, "event_id": 56, "x": 59, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 381}, {"type": "switch_off", "switch_id": 281}], "func_name": "run_event_052_id_056_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 381}, {"type": "switch_on", "switch_id": 281}], "func_name": "run_event_052_id_056_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 381}], "func_name": "run_event_052_id_056_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [{"type": "switch_on", "switch_id": 381}], "func_name": "run_event_052_id_056_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 1, "conditions": [{"type": "switch_on", "switch_id": 281}], "func_name": "run_event_052_id_056_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 381}], "func_name": "run_event_052_id_056_p5"}, {"page_index": 6, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 381}], "func_name": "run_event_052_id_056_p6"}, {"page_index": 7, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 381}], "func_name": "run_event_052_id_056_p7"}, {"page_index": 8, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 381}], "func_name": "run_event_052_id_056_p8"}, {"page_index": 9, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 44}, {"type": "has_item", "item_id": 40}, {"type": "has_item", "item_id": 39}], "func_name": "run_event_052_id_056_p9"}, {"page_index": 10, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 1}, {"type": "gold_gte", "amount": 50}, {"type": "has_item", "item_id": 2}, {"type": "has_item", "item_id": 138}], "func_name": "run_event_052_id_056_p10"}, {"page_index": 11, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 1}, {"type": "has_item", "item_id": 2}, {"type": "gold_gte", "amount": 50}, {"type": "has_item", "item_id": 138}], "func_name": "run_event_052_id_056_p11"}, {"page_index": 12, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 1}, {"type": "gold_gte", "amount": 50}, {"type": "has_item", "item_id": 138}, {"type": "not_has_item", "item_id": 2}], "func_name": "run_event_052_id_056_p12"}, {"page_index": 13, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 44}, {"type": "has_item", "item_id": 39}, {"type": "has_item", "item_id": 40}], "func_name": "run_event_052_id_056_p13"}, {"page_index": 14, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 44}, {"type": "not_has_item", "item_id": 39}, {"type": "has_item", "item_id": 40}], "func_name": "run_event_052_id_056_p14"}, {"page_index": 15, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 44}, {"type": "has_item", "item_id": 39}, {"type": "not_has_item", "item_id": 40}], "func_name": "run_event_052_id_056_p15"}, {"page_index": 16, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 44}, {"type": "not_has_item", "item_id": 39}, {"type": "has_item", "item_id": 40}], "func_name": "run_event_052_id_056_p16"}, {"page_index": 17, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 44}, {"type": "has_item", "item_id": 39}, {"type": "not_has_item", "item_id": 40}], "func_name": "run_event_052_id_056_p17"}, {"page_index": 18, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 44}, {"type": "not_has_item", "item_id": 39}, {"type": "not_has_item", "item_id": 40}], "func_name": "run_event_052_id_056_p18"}, {"page_index": 19, "sprite_type": "builtin_char", "sprite_id": 41, "sprite_file": "char_builtin_29_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_056_p19"}]}, {"event_index": 53, "event_id": 58, "x": 39, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p1.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 222}], "func_name": "run_event_053_id_058_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_058_p1"}]}, {"event_index": 54, "event_id": 59, "x": 10, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 137}], "func_name": "run_event_054_id_059_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 19, "sprite_file": "char_builtin_13_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_059_p1"}]}, {"event_index": 55, "event_id": 61, "x": 2, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_061_p0"}]}, {"event_index": 56, "event_id": 62, "x": 4, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_062_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_062_p1"}]}, {"event_index": 57, "event_id": 65, "x": 1, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_057_id_065_p0"}]}, {"event_index": 58, "event_id": 66, "x": 15, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_058_id_066_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 87, "sprite_file": "obj_57_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 175}], "func_name": "run_event_058_id_066_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 87, "sprite_file": "obj_57_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_066_p2"}]}, {"event_index": 59, "event_id": 67, "x": 11, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 201}], "func_name": "run_event_059_id_067_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 56}], "func_name": "run_event_059_id_067_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_059_id_067_p2"}]}, {"event_index": 60, "event_id": 68, "x": 14, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 376}], "func_name": "run_event_060_id_068_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 27, "sprite_file": "char_builtin_1B_p2.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_068_p1"}]}, {"event_index": 61, "event_id": 69, "x": 3, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_061_id_069_p0"}]}, {"event_index": 62, "event_id": 70, "x": 12, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_070_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_070_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_070_p2"}]}, {"event_index": 63, "event_id": 71, "x": 51, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 115, "conditions": [{"type": "has_item", "item_id": 115}, {"type": "has_item", "item_id": 128}], "func_name": "run_event_063_id_071_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 115, "conditions": [{"type": "has_item", "item_id": 115}, {"type": "has_item", "item_id": 127}], "func_name": "run_event_063_id_071_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 115, "conditions": [{"type": "has_item", "item_id": 115}, {"type": "has_item", "item_id": 126}], "func_name": "run_event_063_id_071_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 114, "conditions": [{"type": "has_item", "item_id": 114}, {"type": "has_item", "item_id": 126}], "func_name": "run_event_063_id_071_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 114, "conditions": [{"type": "has_item", "item_id": 114}, {"type": "has_item", "item_id": 127}], "func_name": "run_event_063_id_071_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 114, "conditions": [{"type": "has_item", "item_id": 114}, {"type": "has_item", "item_id": 128}], "func_name": "run_event_063_id_071_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 113, "conditions": [{"type": "has_item", "item_id": 113}, {"type": "has_item", "item_id": 128}], "func_name": "run_event_063_id_071_p6"}, {"page_index": 7, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 113, "conditions": [{"type": "has_item", "item_id": 113}, {"type": "has_item", "item_id": 126}], "func_name": "run_event_063_id_071_p7"}, {"page_index": 8, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 113, "conditions": [{"type": "has_item", "item_id": 113}, {"type": "has_item", "item_id": 127}], "func_name": "run_event_063_id_071_p8"}, {"page_index": 9, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 111, "conditions": [{"type": "has_item", "item_id": 111}, {"type": "has_item", "item_id": 125}], "func_name": "run_event_063_id_071_p9"}, {"page_index": 10, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 111, "conditions": [{"type": "has_item", "item_id": 111}, {"type": "has_item", "item_id": 124}], "func_name": "run_event_063_id_071_p10"}, {"page_index": 11, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 111, "conditions": [{"type": "has_item", "item_id": 111}, {"type": "has_item", "item_id": 123}], "func_name": "run_event_063_id_071_p11"}, {"page_index": 12, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 110, "conditions": [{"type": "has_item", "item_id": 110}, {"type": "has_item", "item_id": 123}], "func_name": "run_event_063_id_071_p12"}, {"page_index": 13, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 110, "conditions": [{"type": "has_item", "item_id": 110}, {"type": "has_item", "item_id": 124}], "func_name": "run_event_063_id_071_p13"}, {"page_index": 14, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 110, "conditions": [{"type": "has_item", "item_id": 110}, {"type": "has_item", "item_id": 125}], "func_name": "run_event_063_id_071_p14"}, {"page_index": 15, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 109, "conditions": [{"type": "has_item", "item_id": 109}, {"type": "has_item", "item_id": 125}], "func_name": "run_event_063_id_071_p15"}, {"page_index": 16, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 109, "conditions": [{"type": "has_item", "item_id": 109}, {"type": "has_item", "item_id": 124}], "func_name": "run_event_063_id_071_p16"}, {"page_index": 17, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 109, "conditions": [{"type": "has_item", "item_id": 109}, {"type": "has_item", "item_id": 123}], "func_name": "run_event_063_id_071_p17"}, {"page_index": 18, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 107, "conditions": [{"type": "has_item", "item_id": 107}, {"type": "has_item", "item_id": 122}], "func_name": "run_event_063_id_071_p18"}, {"page_index": 19, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 107, "conditions": [{"type": "has_item", "item_id": 107}, {"type": "has_item", "item_id": 121}], "func_name": "run_event_063_id_071_p19"}, {"page_index": 20, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 107, "conditions": [{"type": "has_item", "item_id": 107}, {"type": "has_item", "item_id": 120}], "func_name": "run_event_063_id_071_p20"}, {"page_index": 21, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 106, "conditions": [{"type": "has_item", "item_id": 106}, {"type": "has_item", "item_id": 120}], "func_name": "run_event_063_id_071_p21"}, {"page_index": 22, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 106, "conditions": [{"type": "has_item", "item_id": 106}, {"type": "has_item", "item_id": 121}], "func_name": "run_event_063_id_071_p22"}, {"page_index": 23, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 106, "conditions": [{"type": "has_item", "item_id": 106}, {"type": "has_item", "item_id": 122}], "func_name": "run_event_063_id_071_p23"}, {"page_index": 24, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 105, "conditions": [{"type": "has_item", "item_id": 105}, {"type": "has_item", "item_id": 122}], "func_name": "run_event_063_id_071_p24"}, {"page_index": 25, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 105, "conditions": [{"type": "has_item", "item_id": 105}, {"type": "has_item", "item_id": 121}], "func_name": "run_event_063_id_071_p25"}, {"page_index": 26, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 105, "conditions": [{"type": "has_item", "item_id": 105}, {"type": "has_item", "item_id": 120}], "func_name": "run_event_063_id_071_p26"}, {"page_index": 27, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 103, "conditions": [{"type": "has_item", "item_id": 103}, {"type": "has_item", "item_id": 119}], "func_name": "run_event_063_id_071_p27"}, {"page_index": 28, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 103, "conditions": [{"type": "has_item", "item_id": 103}, {"type": "has_item", "item_id": 118}], "func_name": "run_event_063_id_071_p28"}, {"page_index": 29, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 103, "conditions": [{"type": "has_item", "item_id": 103}, {"type": "has_item", "item_id": 117}], "func_name": "run_event_063_id_071_p29"}, {"page_index": 30, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 102, "conditions": [{"type": "has_item", "item_id": 102}, {"type": "has_item", "item_id": 119}], "func_name": "run_event_063_id_071_p30"}, {"page_index": 31, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 102, "conditions": [{"type": "has_item", "item_id": 102}, {"type": "has_item", "item_id": 118}], "func_name": "run_event_063_id_071_p31"}, {"page_index": 32, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 102, "conditions": [{"type": "has_item", "item_id": 102}, {"type": "has_item", "item_id": 117}], "func_name": "run_event_063_id_071_p32"}, {"page_index": 33, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 101, "conditions": [{"type": "has_item", "item_id": 101}, {"type": "has_item", "item_id": 119}], "func_name": "run_event_063_id_071_p33"}, {"page_index": 34, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 101, "conditions": [{"type": "has_item", "item_id": 101}, {"type": "has_item", "item_id": 118}], "func_name": "run_event_063_id_071_p34"}, {"page_index": 35, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 101, "conditions": [{"type": "has_item", "item_id": 101}, {"type": "has_item", "item_id": 117}], "func_name": "run_event_063_id_071_p35"}, {"page_index": 36, "sprite_type": "map_object", "sprite_id": 68, "sprite_file": "obj_44_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_071_p36"}]}, {"event_index": 64, "event_id": 72, "x": 14, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 175}], "func_name": "run_event_064_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_064_id_072_p1"}]}, {"event_index": 65, "event_id": 73, "x": 51, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_073_p0"}]}, {"event_index": 66, "event_id": 74, "x": 51, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_074_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_074_p1"}]}, {"event_index": 67, "event_id": 6, "x": 15, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 98}], "func_name": "run_event_067_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_067_id_006_p1"}]}, {"event_index": 68, "event_id": 17, "x": 6, "y": 22, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 51}], "func_name": "run_event_068_id_017_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_017_p1"}]}, {"event_index": 69, "event_id": 17, "x": 15, "y": 22, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 108}], "func_name": "run_event_069_id_017_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_017_p1"}]}, {"event_index": 70, "event_id": 5, "x": 4, "y": 2, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 131}], "func_name": "run_event_070_id_005_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_005_p1"}]}, {"event_index": 71, "event_id": 29, "x": 44, "y": 25, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 173}], "func_name": "run_event_071_id_029_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_029_p1"}]}, {"event_index": 72, "event_id": 3, "x": 2, "y": 32, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 194}], "func_name": "run_event_072_id_003_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_003_p1"}]}, {"event_index": 73, "event_id": 6, "x": 34, "y": 46, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 210}], "func_name": "run_event_073_id_006_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_006_p1"}]}, {"event_index": 74, "event_id": 6, "x": 25, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 31}], "func_name": "run_event_074_id_006_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_006_p1"}]}, {"event_index": 75, "event_id": 69, "x": 1, "y": 37, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 105}], "func_name": "run_event_075_id_069_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_069_p1"}]}, {"event_index": 76, "event_id": 3, "x": 8, "y": 38, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 90}], "func_name": "run_event_076_id_003_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_003_p1"}]}, {"event_index": 77, "event_id": 10, "x": 12, "y": 39, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 198}], "func_name": "run_event_077_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_010_p1"}]}, {"event_index": 78, "event_id": 10, "x": 7, "y": 32, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 237}], "func_name": "run_event_078_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_010_p1"}]}, {"event_index": 79, "event_id": 3, "x": 3, "y": 38, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 157}], "func_name": "run_event_079_id_003_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_079_id_003_p1"}]}, {"event_index": 80, "event_id": 3, "x": 12, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 155}], "func_name": "run_event_080_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 65, "sprite_file": "obj_41.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_080_id_003_p1"}]}, {"event_index": 81, "event_id": 21, "x": 30, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 163}], "func_name": "run_event_081_id_021_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_081_id_021_p1"}]}, {"event_index": 82, "event_id": 21, "x": 3, "y": 3, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 187}], "func_name": "run_event_082_id_021_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_021_p1"}]}, {"event_index": 83, "event_id": 21, "x": 5, "y": 14, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 188}], "func_name": "run_event_083_id_021_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_083_id_021_p1"}]}, {"event_index": 84, "event_id": 6, "x": 60, "y": 61, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 220}], "func_name": "run_event_084_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_084_id_006_p1"}]}, {"event_index": 85, "event_id": 17, "x": 38, "y": 10, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 5}], "func_name": "run_event_085_id_017_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_085_id_017_p1"}]}, {"event_index": 86, "event_id": 10, "x": 1, "y": 53, "is_treasure": true, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 229}], "func_name": "run_event_086_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74_p1.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 77, "conditions": [], "func_name": "run_event_086_id_010_p1"}]}, {"event_index": 87, "event_id": 10, "x": 6, "y": 53, "is_treasure": true, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 204}], "func_name": "run_event_087_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74_p1.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 77, "conditions": [], "func_name": "run_event_087_id_010_p1"}]}, {"event_index": 88, "event_id": 23, "x": 26, "y": 16, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_088_id_023_p0"}]}, {"event_index": 89, "event_id": 57, "x": 34, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_089_id_057_p0"}]}, {"event_index": 90, "event_id": 57, "x": 39, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_090_id_057_p0"}]}]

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
	ScreenFX.set_screen_tint(1, 80, 128, 128)
	await EventDirector.call_map_event(41, 5)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 64, 144, 72)
	GameRegistry.set_switch(382, false)

func run_intro_p2() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 64, 144, 72)
	AudioDirector.play_bgm(3)
	AudioDirector.set_bgm_tempo_index(3)
	GameRegistry.set_switch(382, false)

func run_intro_p3() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 64, 144, 72)
	AudioDirector.play_bgm(3)
	AudioDirector.set_bgm_tempo_index(3)
	GameRegistry.set_switch(382, false)
	await EventDirector.call_map_event(62, 1)

func run_intro_p4() -> void:
	AudioDirector.play_bgm(6)
	ScreenFX.set_screen_tint(1, 64, 144, 72)
	GameRegistry.set_switch(382, false)

func run_intro_p5() -> void:
	ScreenFX.set_screen_tint(1, 80, 128, 128)
	await EventDirector.call_map_event(41, 5)

func run_intro_p6() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 80, 128, 128)

func run_intro_p7() -> void:
	ScreenFX.set_screen_tint(1, 80, 128, 128)

func run_intro_p8() -> void:
	ScreenFX.set_screen_tint(1, 80, 128, 128)
	AudioDirector.play_bgm(3)
	AudioDirector.set_bgm_tempo_index(3)

func run_intro_p9() -> void:
	PartyCaterpillar.set_hero_visible(true)
	ScreenFX.set_screen_tint(1, 80, 128, 128)

func run_event_000_id_000_p0() -> void:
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
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([7, 37, 36, 9, 62, 63, 73, 74], false)
	AudioDirector.play_bgm(4)

func run_event_003_id_003_p0() -> void:
	await EventDirector.call_map_event(3, 3)

func run_event_003_id_003_p1() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n   Need some stuff?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Learn about 'The Hook\"", "Learn Skills"])
	match _branch_0:
		0:
			await MenuStack.open_shop([139, 2, 11, 12, 15, 21, 18, 57], false)
			AudioDirector.play_bgm(4)
			return
		1:
			await EventDirector.call_map_event(70, 2)
			AudioDirector.play_bgm(4)
			return
		_:
			await EventDirector.call_map_event(70, 1)

func run_event_003_id_003_p2() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n   Need some stuff?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Learn about 'The Hook\"", "Learn Skills"])
	match _branch_0:
		0:
			await MenuStack.open_shop([120, 2, 11, 12, 15, 21, 18, 57], false)
			AudioDirector.play_bgm(4)
			await EventDirector.call_map_event(70, 3)
			return
		1:
			await EventDirector.call_map_event(70, 2)
			AudioDirector.play_bgm(4)
			return
		_:
			await EventDirector.call_map_event(70, 1)

func run_event_003_id_003_p3() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	await MenuStack.show_message("      TOOL UPGRADES >\n     Cost: 50 Change\n      + Scrap Metal", 4)

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	EventDirector.flash_active_event(10)
	await ScreenFX.play_screen_effect(0, 39, 0, 0)
	GameRegistry.change_party_hp(-4)
	await MenuStack.show_message("Doh!", 1)
	GameRegistry.set_switch(54, true)

func run_event_006_id_006_p0() -> void:
	pass

func run_event_006_id_006_p1() -> void:
	await MenuStack.show_message("James:\n   Hi Tim!", 0)
	await MenuStack.show_message("Tim:\n   Hi James!\nWhy are you here so early?", 0)
	await MenuStack.show_message("James:\n   I want to be a Janitor\nlike my father.", 0)
	await MenuStack.show_message("Tim:\n   I too am on a quest to\nbecome a true janitor.\nMaybe we should team up!\n\n\n   There have been some\nwierd things going on here,\nand I'd like to get to the\nbottom of it all.\n   But, I could use some\nhelp.", 0)
	await MenuStack.show_message("James:\n   I don't think I can help\nyou.", 0)
	await MenuStack.show_message("Tim:\n   Please.... I implore you\nto reconsider!!", 0)
	await MenuStack.show_message("hmmmmm", 2)
	await MenuStack.show_message("OKAY!!", 2)
	GameRegistry.revive_and_restore_party()
	AudioDirector.play_bgm(22)
	await MenuStack.show_message("\nJames has joined the party!", 0)
	GameRegistry.learn_magic(2, 13)
	GameRegistry.add_hero_by_id(2)
	GameRegistry.set_switch(79, true)

func run_event_007_id_007_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(59, 18), 0)

func run_event_007_id_007_p1() -> void:
	await MenuStack.show_message("James:\n   Oh, wait.  I almost\nforgot.  Dad asked me to\nsweep up the dirt in the\nGrind break room, but I\ncouldn't find a broom.", 0)
	await MenuStack.show_message("Tim:\n   That's right!\nWe need to find Jim's Broom\nand the rest of his stolen\njanitor weapons.  Then\nmaybe everything will make\nsense.", 0)
	GameRegistry.set_switch(375, true)
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(59, 18), 0)

func run_event_007_id_007_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(59, 18), 0)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(113, true)
	await GameMain.change_map(7, Vector2i(16, 63), 0)

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_009_id_009_p0() -> void:
	await EventDirector.call_map_event(1, 1)

func run_event_010_id_010_p0() -> void:
	await MenuStack.show_message("NSKer:\n   I'm staying in here\nwhere it's safe.", 0)

func run_event_011_id_011_p0() -> void:
	await MenuStack.show_message("NSKer:\n   This place sucks.", 0)

func run_event_012_id_012_p0() -> void:
	await MenuStack.show_message("Good job!", 2)

func run_event_012_id_012_p1() -> void:
	await EventDirector.call_map_event(52, 5)

func run_event_012_id_012_p2() -> void:
	await MenuStack.show_message("Supervisor:\n  There's more work to be\ndone, boys.", 0)

func run_event_012_id_012_p3() -> void:
	await MenuStack.show_message("Supervisor:\n  Thank you, janitors. The\nmanagement is pleased.\nHere's a bonus -", 0)
	AudioDirector.play_sfx(28, 10)
	GameRegistry.change_currency(1000)
	await MenuStack.show_message("You got paid 1000 in loose\nchange!", 0)
	GameRegistry.set_switch(328, true)

func run_event_012_id_012_p4() -> void:
	await MenuStack.show_message("Supervisor:\n The trash out in the plant\nis overflowing!\nPlease do something about\nthe 6 full trash cans in\nSCREW-MACHINE.", 0)

func run_event_012_id_012_p5() -> void:
	pass

func run_event_013_id_013_p0() -> void:
	pass

func run_event_013_id_013_p1() -> void:
	GameRegistry.set_switch(13, true)
	await EventDirector.call_map_event(17, 3)

func run_event_013_id_013_p2() -> void:
	AudioDirector.play_sfx(54, 8)
	await EventDirector.move_active_event_to(Vector2i(34, 9), 16)
	GameRegistry.set_switch(13, true)

func run_event_014_id_014_p0() -> void:
	AudioDirector.play_sfx(55, 10)

func run_event_014_id_014_p1() -> void:
	GameRegistry.set_switch(14, true)
	await EventDirector.call_map_event(18, 3)

func run_event_014_id_014_p2() -> void:
	AudioDirector.play_sfx(54, 8)
	await EventDirector.move_active_event_to(Vector2i(36, 9), 16)
	GameRegistry.set_switch(14, true)

func run_event_015_id_015_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(7, Vector2i(61, 63), 0)

func run_event_015_id_015_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("Door is locked.", 0)

func run_event_016_id_016_p0() -> void:
	pass

func run_event_016_id_016_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(177, true)
	await EventDirector.call_map_event(16, 4)

func run_event_016_id_016_p2() -> void:
	pass

func run_event_016_id_016_p3() -> void:
	pass

func run_event_017_id_017_p0() -> void:
	pass

func run_event_017_id_017_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(8, true)
	await EventDirector.call_map_event(17, 4)

func run_event_017_id_017_p2() -> void:
	pass

func run_event_017_id_017_p3() -> void:
	pass

func run_event_018_id_018_p0() -> void:
	pass

func run_event_018_id_018_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(7, true)
	await EventDirector.call_map_event(18, 4)

func run_event_018_id_018_p2() -> void:
	pass

func run_event_018_id_018_p3() -> void:
	pass

func run_event_019_id_019_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([8, 38, 10, 73, 36, 63, 48, 74], false)
	AudioDirector.play_bgm(4)

func run_event_020_id_020_p0() -> void:
	await EventDirector.call_map_event(56, 16)

func run_event_020_id_020_p1() -> void:
	await EventDirector.call_map_event(56, 17)

func run_event_020_id_020_p2() -> void:
	PartyCaterpillar.set_leader_facing(1)
	await EventDirector.call_map_event(56, 18)

func run_event_021_id_021_p0() -> void:
	await MenuStack.show_message("\nJanitorial Upgrade Station", 0)
	await MenuStack.show_message("To activate:\nInsert an old implement you\nwish to upgrade once you\nhave a new part.", 0)

func run_event_022_id_022_p0() -> void:
	pass

func run_event_022_id_022_p1() -> void:
	AudioDirector.play_sfx(43, 14)
	PartyCaterpillar.apply_hero_effect(7)
	GameRegistry.revive_and_restore_party()

func run_event_023_id_023_p0() -> void:
	pass

func run_event_024_id_024_p0() -> void:
	pass

func run_event_025_id_025_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([7, 38, 8, 36, 75, 63, 62, 9], false)
	AudioDirector.play_bgm(4)

func run_event_026_id_026_p0() -> void:
	pass

func run_event_026_id_026_p1() -> void:
	pass

func run_event_026_id_026_p2() -> void:
	AudioDirector.play_sfx(43, 14)
	await PartyCaterpillar.step_sequence(3, 1)
	PartyCaterpillar.apply_hero_effect(10)
	GameRegistry.revive_and_restore_party()

func run_event_027_id_027_p0() -> void:
	await EventDirector.call_map_event(1, 1)

func run_event_028_id_028_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(11, Vector2i(64, 63), 0)

func run_event_029_id_029_p0() -> void:
	pass

func run_event_029_id_029_p1() -> void:
	AudioDirector.play_sfx(43, 14)
	PartyCaterpillar.apply_hero_effect(7)
	GameRegistry.revive_and_restore_party()

func run_event_030_id_030_p0() -> void:
	pass

func run_event_031_id_031_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(11, Vector2i(39, 0), 0)

func run_event_032_id_033_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(10, Vector2i(42, 3), 0)

func run_event_033_id_034_p0() -> void:
	pass

func run_event_033_id_034_p1() -> void:
	await MenuStack.show_message("Tim:\n   Hey! ...\n                ...Colby?!\nWhat are YOU doing here?", 0)
	await MenuStack.show_message("Colby:\n   Unlike some people...\n\n...I work.", 0)
	await MenuStack.show_message("Tim and James:\n        Oh yeah.", 0)
	await MenuStack.show_message("Colby:\n   Actually, I was working\nwith Olsen at HY-VEE when a\nfat drunk guy ran off with\nmy buffer.  So I came here.", 0)
	await MenuStack.show_message("Tim:\n  Well, a grim darkness has\nstrangely descended upon\nthe realm of NSK.  Will you\ndrop what you're doing and\nblindly follow us in our\nhopeless quest to fight off\nthe forces of evil, risking\nlife and limb?", 0)
	await MenuStack.show_message("Colby:\n   Sounds mysterious.", 0)
	await ScreenFX.wait_psx_frames(6)
	await MenuStack.show_message("Tim:\n   So ...?", 0)
	await MenuStack.show_message("Colby:\n   Well, I DO have this\nhook I made because SOMEONE\nlost the original one.", 0)
	await MenuStack.show_message("James:\n   How ... unfortunate.", 0)
	await MenuStack.show_message("Colby:\n   Here it is.  I call it:", 0)
	AudioDirector.play_sfx(57, 8)
	GameRegistry.revive_and_restore_party()
	await MenuStack.show_message("\n        'Mr. Hook\"!\n\n   ... But here's the deal.\nThe smell in this place is\nmaking me sick.", 0)
	await MenuStack.show_message("?", 1)
	await MenuStack.show_message("Colby:\n   ... I mean, it's like\nbreathing metal shards ...", 0)
	AudioDirector.play_bgm(22)
	await MenuStack.show_message("\nColby has joined the party!", 0)
	GameRegistry.set_switch(120, true)
	GameRegistry.add_hero_by_id(3)

func run_event_033_id_034_p2() -> void:
	pass

func run_event_034_id_035_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([37, 73, 6, 10, 75, 63, 62, 9], false)
	AudioDirector.play_bgm(4)

func run_event_035_id_036_p0() -> void:
	await EventDirector.call_map_event(36, 4)

func run_event_035_id_036_p1() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n   Need some stuff?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Learn Skills", "Equipment Upgrades"])
	match _branch_0:
		0:
			await MenuStack.open_shop([87, 129, 250, 13, 16, 139, 20, 30], false)
			AudioDirector.play_bgm(4)
			await EventDirector.call_map_event(70, 3)
			return
		1:
			await EventDirector.call_map_event(70, 1)
			return
		_:
			await EventDirector.call_map_event(74, 2)

func run_event_035_id_036_p2() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n   Need some stuff?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Learn Skills", "Equipment Upgrades"])
	match _branch_0:
		0:
			await MenuStack.open_shop([87, 129, 250, 13, 16, 119, 20, 30], false)
			AudioDirector.play_bgm(4)
			await EventDirector.call_map_event(70, 3)
			return
		1:
			await EventDirector.call_map_event(70, 1)
			return
		_:
			await EventDirector.call_map_event(74, 2)

func run_event_035_id_036_p3() -> void:
	await EventDirector.call_map_event(3, 3)

func run_event_035_id_036_p4() -> void:
	pass

func run_event_036_id_038_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(11, Vector2i(6, 1), 0)

func run_event_037_id_039_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(14, Vector2i(1, 12), 0)

func run_event_037_id_039_p1() -> void:
	await EventDirector.call_map_event(8, 1)

func run_event_038_id_040_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(15, Vector2i(22, 15), 0)

func run_event_039_id_041_p0() -> void:
	pass

func run_event_039_id_041_p1() -> void:
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 2)
	AudioDirector.play_sfx(56, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, false)

func run_event_039_id_041_p2() -> void:
	AudioDirector.play_sfx(56, 8)
	await ScreenFX.wait_psx_frames(10)
	GameRegistry.set_switch(215, false)
	GameRegistry.set_switch(126, false)
	await GameMain.change_map(4, Vector2i(59, 52), 0)

func run_event_039_id_041_p3() -> void:
	AudioDirector.play_sfx(55, 8)
	await ScreenFX.wait_psx_frames(10)
	await PartyCaterpillar.step_sequence(0, 1)
	EventDirector.reset_camera()
	PartyCaterpillar.set_hero_visible(false)
	GameRegistry.set_switch(215, true)
	await EventDirector.call_map_event(41, 4)

func run_event_039_id_041_p4() -> void:
	await MenuStack.show_message("There is a mysterious door-\nway in the wall here.\n\nWill you step through it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(46, true)
			GameRegistry.set_switch(126, true)
			await EventDirector.call_map_event(41, 3)
			return
		_:
			pass

func run_event_039_id_041_p5() -> void:
	await MenuStack.show_message("There's a mysterious door\nhere.\n\nIt won't open.", 0)

func run_event_040_id_042_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(63, 38), 0)

func run_event_041_id_043_p0() -> void:
	pass

func run_event_041_id_043_p1() -> void:
	GameRegistry.set_switch(15, true)
	await EventDirector.call_map_event(16, 3)

func run_event_041_id_043_p2() -> void:
	AudioDirector.play_sfx(54, 8)
	await EventDirector.move_active_event_to(Vector2i(38, 9), 16)
	GameRegistry.set_switch(15, true)

func run_event_042_id_044_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.open_shop([8, 38, 10, 88, 36, 63, 49, 74], false)
	AudioDirector.play_bgm(4)

func run_event_043_id_045_p0() -> void:
	await MenuStack.show_message("NSKer:\n   All I know about moving\nthat huge box is that\nyou'll need to use the\nconveyor system.", 0)
	GameRegistry.set_switch(188, true)

func run_event_043_id_045_p1() -> void:
	await MenuStack.show_message("NSKer:\n   I've tried getting into\nthe 'Assembly\", but every\nway is blocked somehow.", 0)
	GameRegistry.set_switch(186, true)

func run_event_044_id_046_p0() -> void:
	await MenuStack.show_message("NSKer:\n   The access code to the\n'Palletizer Control Room\"\nis in the 'Shipping &\nReceiving Office\" as if\nthat'll do you any good.\nThe office is locked.", 0)

func run_event_044_id_046_p1() -> void:
	await MenuStack.show_message("NSKer:\n   There's some pretty\nterrible things going on\nin 'Assembly\" today, but I\nlack the enthusiasm to do\nanything about it.", 0)

func run_event_045_id_047_p0() -> void:
	await MenuStack.show_message("NSKer:\n   Conveyor system? Yeah, I\nused to operate that, but I\ndon't have access anymore.", 0)
	GameRegistry.set_switch(189, true)

func run_event_045_id_047_p1() -> void:
	await MenuStack.show_message("NSKer:\n   Well, looks like the\nfactory's gone to pot. I'm\njust gonna waste my time in\nhere until it's my turn to\ndie.", 0)

func run_event_046_id_048_p0() -> void:
	await MenuStack.show_message("Good job!", 2)

func run_event_046_id_048_p1() -> void:
	await EventDirector.call_map_event(52, 5)

func run_event_046_id_048_p2() -> void:
	await EventDirector.call_map_event(12, 4)

func run_event_046_id_048_p3() -> void:
	await MenuStack.show_message("Supervisor:\n  Good work janitors.\nHere-", 0)
	AudioDirector.play_sfx(28, 10)
	GameRegistry.change_currency(1000)
	await MenuStack.show_message("You got paid 1000 in loose\nchange!", 0)
	GameRegistry.set_switch(341, true)

func run_event_046_id_048_p4() -> void:
	await MenuStack.show_message("Supervisor:\nThere are 5 wild trash cans\nin HEAT TREAT and GRIND.\nPlease corral them into\ntheir respective dumpsters.\n\nFYI - They'll likely escape\nif you move too quickly or\nleave the area.", 0)

func run_event_047_id_049_p0() -> void:
	await MenuStack.show_message("NSKer:\n   In order to use the\nconveyor system you'll need\nto gain access to the\n'Palletizer Control Room\".", 0)
	GameRegistry.set_switch(190, true)

func run_event_047_id_049_p1() -> void:
	await MenuStack.show_message("NSKer:\n The only way you might be\nable to get in is through\nthe entrace by 'Shipping &\nReceiving\", but you'd have\nto move that large box\nfirst.", 0)
	GameRegistry.set_switch(187, true)

func run_event_047_id_049_p2() -> void:
	await MenuStack.show_message("NSKer:\n  Are you the NSK Warriors\nthat I've been hearing\nabout?\n\n\nTim:\n Well, technically, umm...\n\nOK - Yes we are.\n\n\nNSKer:\n  Word of your janitorial\nprowess has spread through\nthe factory.\n  Can you help our friends\nin ASSEMBLY?", 0)

func run_event_048_id_050_p0() -> void:
	pass

func run_event_048_id_050_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(0)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([12], 3, false)
	AudioDirector.play_bgm(20)
	await ScreenFX.play_screen_effect(1, 10, 1, 0)
	PartyCaterpillar.set_leader_facing(2)
	await ScreenFX.play_screen_effect(5, 76, 1, 0)
	await MenuStack.show_message("In Steve Huddle's hand you\nfound:\n\n\n     Jim's Dust Mop!!!", 0)
	GameRegistry.add_item(26, 1)
	GameRegistry.set_switch(180, true)
	GameRegistry.add_item(55, -1)
	await MenuStack.show_message("Colby:\n   Hmmm...\nI wonder if what happened\nto Steve Huddle will happen\nto us.\n\nJames:\n  I don't want to stick\naround down here long\nenough to find out.\n\n\nTim:\n  I agree. Let's get outta\nhere. We need to report\nback to that scientist.\n\n\nJames:\n  And Dad will appreciate\nknowing that we found his\nDust Mop.", 0)
	await EventDirector.call_map_event(66, 3)

func run_event_048_id_050_p2() -> void:
	AudioDirector.play_sfx(31, 0)
	EventDirector.set_active_event_gfx("builtin_char", 35, "char_builtin_23.png", 3)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(354, true)

func run_event_049_id_052_p0() -> void:
	await MenuStack.show_message("Good job!", 2)

func run_event_049_id_052_p1() -> void:
	await MenuStack.show_message("Supervisor:\n  Well done, janitors!\nYou've got SKILLS!", 0)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.set_switch(450, true)

func run_event_049_id_052_p2() -> void:
	await EventDirector.call_map_event(12, 4)

func run_event_049_id_052_p3() -> void:
	await MenuStack.show_message("Supervisor:\n  Good job! Take this -", 0)
	GameRegistry.add_item(80, 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You got a -\n    Toilet Bowl Brush!", 0)
	await MenuStack.show_message("?", 1)
	GameRegistry.set_switch(342, true)

func run_event_049_id_052_p4() -> void:
	await MenuStack.show_message("Supervisor:\nNicely done, but that card-\nboard still needs crushed.", 0)

func run_event_049_id_052_p5() -> void:
	await MenuStack.show_message("Supervisor:\n Please do something about\nthe cardboard in ASSEMBLY.\nThere are 3 full BLUE bins.", 0)

func run_event_050_id_053_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n  Greetings customer!\nI have new wares!", 0)
	var _branch_0: int = await MenuStack.show_choices(["Shop", "Learn Skills"])
	match _branch_0:
		0:
			await MenuStack.open_shop([78, 4, 87, 13, 16, 21, 20, 64], false)
			AudioDirector.play_bgm(4)
			return
		_:
			await EventDirector.call_map_event(70, 1)

func run_event_050_id_053_p1() -> void:
	pass

func run_event_051_id_055_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(281, false)
	GameRegistry.set_switch(381, false)
	await GameMain.change_map(6, Vector2i(63, 47), 0)

func run_event_052_id_056_p0() -> void:
	await EventDirector.call_map_event(56, 19)

func run_event_052_id_056_p1() -> void:
	await MenuStack.show_message("Hooksmithe:\n  Giveth thy hook!", 0)

func run_event_052_id_056_p2() -> void:
	await MenuStack.show_message("Hooksmithe:\n  How may I help thee?", 0)

func run_event_052_id_056_p3() -> void:
	await EventDirector.move_active_event_to(Vector2i(60, 58), 0)
	EventDirector.set_active_event_dir(0)
	await ScreenFX.wait_psx_frames(4)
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
	await EventDirector.move_active_event_to(Vector2i(59, 58), 0)
	await ScreenFX.play_screen_effect(5, 77, 0, 0)
	GameRegistry.add_item(2, -1)
	GameRegistry.add_item(138, -1)
	GameRegistry.change_currency(-50)
	GameRegistry.add_item(129, 1)
	GameRegistry.set_switch(381, false)
	await MenuStack.show_message("Your Keen Hook is now a -\n     KEEN FINE Hook!", 0)

func run_event_052_id_056_p4() -> void:
	await EventDirector.move_active_event_to(Vector2i(60, 58), 0)
	EventDirector.set_active_event_dir(0)
	await ScreenFX.wait_psx_frames(4)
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
	await EventDirector.move_active_event_to(Vector2i(59, 58), 0)
	await ScreenFX.play_screen_effect(5, 77, 0, 0)
	GameRegistry.add_item(1, -1)
	GameRegistry.add_item(138, -1)
	GameRegistry.change_currency(-50)
	GameRegistry.add_item(2, 1)
	GameRegistry.set_switch(281, false)
	GameRegistry.set_switch(381, false)
	GameRegistry.set_switch(371, true)
	await MenuStack.show_message("Your Rusty Hook is now a -\n       KEEN Hook!", 0)

func run_event_052_id_056_p5() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Upgrade RUSTY Hook", "Upgrade KEEN Hook", "Leave"])
	match _branch_0:
		0:
			GameRegistry.set_switch(281, true)
			GameRegistry.set_switch(381, true)
			await EventDirector.call_map_event(56, 19)
			return
		1:
			GameRegistry.set_switch(381, true)
			await EventDirector.call_map_event(56, 19)
			return
		_:
			pass

func run_event_052_id_056_p6() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Upgrade KEEN Hook", "Leave"])
	match _branch_0:
		0:
			GameRegistry.set_switch(381, true)
			await EventDirector.call_map_event(56, 19)
			return
		_:
			pass

func run_event_052_id_056_p7() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Upgrade RUSTY Hook", "Leave"])
	match _branch_0:
		0:
			GameRegistry.set_switch(281, true)
			GameRegistry.set_switch(381, true)
			await EventDirector.call_map_event(56, 19)
			return
		_:
			pass

func run_event_052_id_056_p8() -> void:
	var _branch_0: int = await MenuStack.show_choices(["I found this metal shard", "Leave"])
	match _branch_0:
		0:
			await MenuStack.show_message("Hooksmithe:\nTo reforge a HOOK, 3 pieces\nare needed.", 0)
			return
		_:
			pass

func run_event_052_id_056_p9() -> void:
	await MenuStack.show_message("Hooksmithe:\n   A wonderful thing can be\ndoneth with that which is\nthine! -", 0)
	await EventDirector.move_active_event_to(Vector2i(60, 58), 0)
	EventDirector.set_active_event_dir(0)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(13, 10)
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(13, 11)
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(13, 12)
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(5)
	await EventDirector.move_active_event_to(Vector2i(59, 58), 16)
	EventDirector.set_active_event_dir(2)
	AudioDirector.play_bgm(5)
	await ScreenFX.play_screen_effect(5, 77, 0, 0)
	await MenuStack.show_message("BEHOLD!!!", 2)
	GameRegistry.revive_and_restore_party()
	AudioDirector.play_sfx(57, 10)
	GameRegistry.add_item(39, -1)
	GameRegistry.add_item(40, -1)
	GameRegistry.add_item(44, -1)
	await MenuStack.show_message("  Duane's Hook has been-\n        REFORGED!!", 0)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(75, 10)
	GameRegistry.add_item(5, 1)

func run_event_052_id_056_p10() -> void:
	await EventDirector.call_map_event(56, 15)

func run_event_052_id_056_p11() -> void:
	await EventDirector.call_map_event(56, 14)

func run_event_052_id_056_p12() -> void:
	await EventDirector.call_map_event(56, 13)

func run_event_052_id_056_p13() -> void:
	await EventDirector.call_map_event(56, 12)

func run_event_052_id_056_p14() -> void:
	await EventDirector.call_map_event(56, 12)

func run_event_052_id_056_p15() -> void:
	await EventDirector.call_map_event(56, 12)

func run_event_052_id_056_p16() -> void:
	await EventDirector.call_map_event(56, 12)

func run_event_052_id_056_p17() -> void:
	await EventDirector.call_map_event(56, 12)

func run_event_052_id_056_p18() -> void:
	await EventDirector.call_map_event(56, 12)

func run_event_052_id_056_p19() -> void:
	await MenuStack.show_message("Hooksmithe:\n  Hast thou readeth yonder\nsign?", 0)

func run_event_053_id_058_p0() -> void:
	await MenuStack.show_message("NSKer:\n   Decided to take a break\ntoo huh?", 0)

func run_event_053_id_058_p1() -> void:
	pass

func run_event_054_id_059_p0() -> void:
	pass

func run_event_054_id_059_p1() -> void:
	await MenuStack.show_message("Contractor:\nHello. Are you the janitor?\n\nTim:\n   Yes.\n\nContractor:\n   Boy, do I feel sorry for\nyou!\nThis place is a disaster.\nEspecially with all the\nconstruction going on.\nDespite the mess, it's pos-\nsible to get to the GRIND\nbreak room once you've\nentered the HALLWAYS.", 0)

func run_event_055_id_061_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(126, true)
	await GameMain.change_map(4, Vector2i(23, 53), 0)

func run_event_056_id_062_p0() -> void:
	AudioDirector.play_sfx(60, 10)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(65, 8)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(43, 10)
	AudioDirector.play_sfx(46, 10)
	GameRegistry.cure_party_status()

func run_event_056_id_062_p1() -> void:
	AudioDirector.play_bgm(15)
	AudioDirector.play_sfx(74, 0)
	AudioDirector.play_sfx(31, 0)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("James:\n  Ewww...What's that?\n\nTim:\n  It looks like a zombie!\n\nColby:\n  Did it hatch from that\negg?!\nJames:\n  Hey! Look what it's\nholding!\nTim:\n  That's Jim's Dust Mop!", 0)
	await EventDirector.call_map_event(50, 1)

func run_event_057_id_065_p0() -> void:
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
							return
						1:
							AudioDirector.play_sfx(28, 14)
							await MenuStack.show_message("10 loose change", 0)
							GameRegistry.change_currency(10)
							return
						_:
							AudioDirector.play_sfx(76, 7)
							await MenuStack.show_message("a Greasy Rag", 0)
							GameRegistry.add_item(140, 1)
							return
				1:
					AudioDirector.play_sfx(30, 12)
					await MenuStack.show_message("Skittles!", 0)
					GameRegistry.add_item(35, 1)
					return
				_:
					AudioDirector.play_sfx(30, 12)
					await MenuStack.show_message("Keen Funyuns!", 0)
					GameRegistry.add_item(7, 1)
					return
		1:
			AudioDirector.play_sfx(30, 13)
			await MenuStack.show_message("Trash", 0)
			GameRegistry.add_item(134, 1)
			return
		_:
			await MenuStack.show_message("Funyuns!  Oh yeah!", 0)
			AudioDirector.play_sfx(30, 13)
			GameRegistry.add_item(6, 1)

func run_event_058_id_066_p0() -> void:
	await MenuStack.show_message("\n    New SKILL unlocked!", 0)

func run_event_058_id_066_p1() -> void:
	AudioDirector.play_bgm(0)
	AudioDirector.play_sfx(17, 10)
	GameRegistry.revive_and_restore_party()
	await ScreenFX.flash_screen()
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([5], 3, false)
	AudioDirector.play_bgm(20)
	await ScreenFX.play_screen_effect(1, 10, 1, 0)
	PartyCaterpillar.set_leader_facing(2)
	await ScreenFX.play_screen_effect(5, 76, 1, 0)
	await MenuStack.show_message("From the Monster you took:\n\n\n\n     Jim's Wet Mop!!!\n\n  You feel a sudden rush of\nenergy and the urge to\nclean things...", 0)
	GameRegistry.add_item(25, 1)
	GameRegistry.set_switch(63, true)
	await EventDirector.call_map_event(66, 3)

func run_event_058_id_066_p2() -> void:
	AudioDirector.play_sfx(17, 7)
	await EventDirector.move_active_event_to(Vector2i(14, 34), 16)

func run_event_059_id_067_p0() -> void:
	pass

func run_event_059_id_067_p1() -> void:
	pass

func run_event_059_id_067_p2() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   The Emergency Med-kit!", 0)
	GameRegistry.add_item(56, 1)

func run_event_060_id_068_p0() -> void:
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(377, false)

func run_event_060_id_068_p1() -> void:
	AudioDirector.play_sfx(26, 13)
	await EventDirector.move_active_event_to(Vector2i(14, 32), 16)
	GameRegistry.set_switch(376, true)
	await EventDirector.call_map_event(68, 2)

func run_event_061_id_069_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(30, 20)
	match _branch_0:
		0:
			EventDirector.set_active_event_gfx("none", 0, "", 0)
			await MenuStack.run_battle([2, 2, 1], 2, false)
			return
		1:
			EventDirector.set_active_event_gfx("none", 0, "", 0)
			await MenuStack.run_battle([2, 1], 2, false)
			return
		_:
			EventDirector.set_active_event_gfx("none", 0, "", 0)
			await MenuStack.run_battle([2, 2, 1, 1], 2, false)

func run_event_062_id_070_p0() -> void:
	await MenuStack.show_message("Duane:\n   I'll see you in the next\nbreakroom...\nIf you survive.", 0)

func run_event_062_id_070_p1() -> void:
	await MenuStack.show_message("Duane:\nI invented this simple tool\nto ease the burden of haul-\ning trash cans.\n  It can also be used to\nclear away large obstacles.\n  A Hook always has 3 main\ncomponents:\n A Handle, a Metal Rod, and\n...ummm...\nOh - a Bent Metal Rod.", 0)

func run_event_062_id_070_p2() -> void:
	await MenuStack.open_shop([3, 5, 10], true)
	AudioDirector.play_bgm(4)
	await EventDirector.call_map_event(70, 3)

func run_event_063_id_071_p0() -> void:
	GameRegistry.add_item(115, -1)
	GameRegistry.add_item(128, -1)
	GameRegistry.add_item(116, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p1() -> void:
	GameRegistry.add_item(115, -1)
	GameRegistry.add_item(127, -1)
	GameRegistry.add_item(116, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p2() -> void:
	GameRegistry.add_item(115, -1)
	GameRegistry.add_item(126, -1)
	GameRegistry.add_item(116, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p3() -> void:
	GameRegistry.add_item(114, -1)
	GameRegistry.add_item(126, -1)
	GameRegistry.add_item(115, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p4() -> void:
	GameRegistry.add_item(114, -1)
	GameRegistry.add_item(127, -1)
	GameRegistry.add_item(115, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p5() -> void:
	GameRegistry.add_item(114, -1)
	GameRegistry.add_item(128, -1)
	GameRegistry.add_item(115, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p6() -> void:
	GameRegistry.add_item(113, -1)
	GameRegistry.add_item(128, -1)
	GameRegistry.add_item(114, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p7() -> void:
	GameRegistry.add_item(113, -1)
	GameRegistry.add_item(126, -1)
	GameRegistry.add_item(114, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p8() -> void:
	GameRegistry.add_item(113, -1)
	GameRegistry.add_item(127, -1)
	GameRegistry.add_item(114, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p9() -> void:
	GameRegistry.add_item(111, -1)
	GameRegistry.add_item(125, -1)
	GameRegistry.add_item(112, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p10() -> void:
	GameRegistry.add_item(111, -1)
	GameRegistry.add_item(124, -1)
	GameRegistry.add_item(112, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p11() -> void:
	GameRegistry.add_item(111, -1)
	GameRegistry.add_item(123, -1)
	GameRegistry.add_item(112, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p12() -> void:
	GameRegistry.add_item(110, -1)
	GameRegistry.add_item(123, -1)
	GameRegistry.add_item(111, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p13() -> void:
	GameRegistry.add_item(110, -1)
	GameRegistry.add_item(124, -1)
	GameRegistry.add_item(111, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p14() -> void:
	GameRegistry.add_item(110, -1)
	GameRegistry.add_item(125, -1)
	GameRegistry.add_item(111, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p15() -> void:
	GameRegistry.add_item(109, -1)
	GameRegistry.add_item(125, -1)
	GameRegistry.add_item(110, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p16() -> void:
	GameRegistry.add_item(109, -1)
	GameRegistry.add_item(124, -1)
	GameRegistry.add_item(110, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p17() -> void:
	GameRegistry.add_item(109, -1)
	GameRegistry.add_item(123, -1)
	GameRegistry.add_item(110, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p18() -> void:
	GameRegistry.add_item(107, -1)
	GameRegistry.add_item(122, -1)
	GameRegistry.add_item(108, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p19() -> void:
	GameRegistry.add_item(107, -1)
	GameRegistry.add_item(121, -1)
	GameRegistry.add_item(108, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p20() -> void:
	GameRegistry.add_item(107, -1)
	GameRegistry.add_item(120, -1)
	GameRegistry.add_item(108, 1)
	GameRegistry.set_switch(269, true)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p21() -> void:
	GameRegistry.add_item(106, -1)
	GameRegistry.add_item(120, -1)
	GameRegistry.add_item(107, 1)
	GameRegistry.set_switch(269, true)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p22() -> void:
	GameRegistry.add_item(106, -1)
	GameRegistry.add_item(121, -1)
	GameRegistry.add_item(107, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p23() -> void:
	GameRegistry.add_item(106, -1)
	GameRegistry.add_item(122, -1)
	GameRegistry.add_item(107, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p24() -> void:
	GameRegistry.add_item(105, -1)
	GameRegistry.add_item(122, -1)
	GameRegistry.add_item(106, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p25() -> void:
	GameRegistry.add_item(105, -1)
	GameRegistry.add_item(121, -1)
	GameRegistry.add_item(106, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p26() -> void:
	GameRegistry.add_item(105, -1)
	GameRegistry.add_item(120, -1)
	GameRegistry.add_item(106, 1)
	GameRegistry.set_switch(269, true)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p27() -> void:
	GameRegistry.add_item(103, -1)
	GameRegistry.add_item(119, -1)
	GameRegistry.add_item(104, 1)
	GameRegistry.set_switch(256, true)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p28() -> void:
	GameRegistry.add_item(103, -1)
	GameRegistry.add_item(118, -1)
	GameRegistry.add_item(104, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p29() -> void:
	GameRegistry.add_item(103, -1)
	GameRegistry.add_item(117, -1)
	GameRegistry.add_item(104, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p30() -> void:
	GameRegistry.add_item(102, -1)
	GameRegistry.add_item(119, -1)
	GameRegistry.add_item(103, 1)
	GameRegistry.set_switch(256, true)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p31() -> void:
	GameRegistry.add_item(102, -1)
	GameRegistry.add_item(118, -1)
	GameRegistry.add_item(103, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p32() -> void:
	GameRegistry.add_item(102, -1)
	GameRegistry.add_item(117, -1)
	GameRegistry.add_item(103, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p33() -> void:
	GameRegistry.add_item(101, -1)
	GameRegistry.add_item(119, -1)
	GameRegistry.add_item(102, 1)
	GameRegistry.set_switch(256, true)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p34() -> void:
	GameRegistry.add_item(101, -1)
	GameRegistry.add_item(118, -1)
	GameRegistry.add_item(102, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p35() -> void:
	GameRegistry.add_item(101, -1)
	GameRegistry.add_item(117, -1)
	GameRegistry.add_item(102, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_063_id_071_p36() -> void:
	pass

func run_event_064_id_072_p0() -> void:
	pass

func run_event_064_id_072_p1() -> void:
	GameRegistry.set_switch(175, true)
	await EventDirector.call_map_event(66, 1)

func run_event_065_id_073_p0() -> void:
	await MenuStack.show_message("Rummage for tools?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_3(25, 5)
			match _branch_1:
				0:
					AudioDirector.play_sfx(67, 10)
					await MenuStack.show_message("You found nothing but metal\nfilings.\n\nAll this rummaging has made\nyou tired. (HP -2)", 0)
					GameRegistry.change_party_hp(-2)
					return
				1:
					AudioDirector.play_sfx(76, 10)
					await MenuStack.show_message("Rusty Hook found!", 0)
					GameRegistry.add_item(1, 1)
					return
				_:
					AudioDirector.play_sfx(76, 10)
					await MenuStack.show_message("Keen Hook found!", 0)
					GameRegistry.add_item(2, 1)
					return
		_:
			pass

func run_event_066_id_074_p0() -> void:
	await MenuStack.show_message("Duane:\n  I only sell parts. If you\nwant to upgrade your equip-\nment with new parts, go to\nthe Tool Room.", 0)
	AudioDirector.play_bgm(4)

func run_event_066_id_074_p1() -> void:
	AudioDirector.play_sfx(17, 9)
	await MenuStack.show_message("\n   Upgrading Implement...", 4)
	AudioDirector.play_sfx(58, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(12, 11)
	await MenuStack.show_message("Your cleaning implement is\nnow more effective!", 0)

func run_event_067_id_006_p0() -> void:
	pass

func run_event_067_id_006_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_068_id_017_p0() -> void:
	pass

func run_event_068_id_017_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_069_id_017_p0() -> void:
	pass

func run_event_069_id_017_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_070_id_005_p0() -> void:
	pass

func run_event_070_id_005_p1() -> void:
	AudioDirector.play_sfx(51, 6)

func run_event_071_id_029_p0() -> void:
	pass

func run_event_071_id_029_p1() -> void:
	AudioDirector.play_sfx(51, 6)

func run_event_072_id_003_p0() -> void:
	pass

func run_event_072_id_003_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	await EventDirector.call_map_event(65, 1)

func run_event_073_id_006_p0() -> void:
	pass

func run_event_073_id_006_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_074_id_006_p0() -> void:
	pass

func run_event_074_id_006_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_075_id_069_p0() -> void:
	pass

func run_event_075_id_069_p1() -> void:
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(68, 1)

func run_event_076_id_003_p0() -> void:
	pass

func run_event_076_id_003_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	await EventDirector.call_map_event(65, 1)

func run_event_077_id_010_p0() -> void:
	pass

func run_event_077_id_010_p1() -> void:
	await EventDirector.call_map_event(69, 1)

func run_event_078_id_010_p0() -> void:
	pass

func run_event_078_id_010_p1() -> void:
	await EventDirector.call_map_event(69, 1)

func run_event_079_id_003_p0() -> void:
	pass

func run_event_079_id_003_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	await EventDirector.call_map_event(65, 1)

func run_event_080_id_003_p0() -> void:
	pass

func run_event_080_id_003_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_081_id_021_p0() -> void:
	pass

func run_event_081_id_021_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_082_id_021_p0() -> void:
	pass

func run_event_082_id_021_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_083_id_021_p0() -> void:
	pass

func run_event_083_id_021_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_084_id_006_p0() -> void:
	pass

func run_event_084_id_006_p1() -> void:
	await EventDirector.call_map_event(65, 1)

func run_event_085_id_017_p0() -> void:
	pass

func run_event_085_id_017_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n    A new Wet Mop Hilt!", 0)
	GameRegistry.add_item(118, 1)

func run_event_086_id_010_p0() -> void:
	pass

func run_event_086_id_010_p1() -> void:
	GameRegistry.set_switch(305, true)
	await EventDirector.call_map_event(62, 2)

func run_event_087_id_010_p0() -> void:
	pass

func run_event_087_id_010_p1() -> void:
	GameRegistry.set_switch(306, true)
	await EventDirector.call_map_event(62, 2)

func run_event_088_id_023_p0() -> void:
	pass

func run_event_089_id_057_p0() -> void:
	pass

func run_event_090_id_057_p0() -> void:
	pass
