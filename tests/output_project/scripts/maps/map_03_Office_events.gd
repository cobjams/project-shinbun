extends Node2D
## Generated PS1 RPG Maker map script for Map 03: Office

@export var map_id: int = 3
@export var map_name: String = "Office"
@export var map_width: int = 65
@export var map_height: int = 47
@export var bgm_id: int = 6
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 3, "map_name": "Office", "rate": 1, "battle_bg_id": 9, "monster_ids": [11, 16, 2, 30, 6, 5, 24], "monster_names": ["Mutant NSKer", "Dinosaur", "Zombie Plant", "Jumbo-Roll", "ChevronGreen", "I'm VINEMAN!", "The 'SMELL\""], "raw": [1, 9, 39, 0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 16, 2, 30, 53, 6, 5, 24, 0, 0, 0, 0, 0, 0, 0, 3, 38, 47, 4, 6, 6, 24, 11, 0, 0, 0, 0, 0, 3, 44, 50, 12, 3, 24, 6, 0, 0, 0, 0, 0, 0, 3, 49, 46, 2, 2]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 380}, {"type": "switch_off", "switch_id": 58}, {"type": "switch_on", "switch_id": 56}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 380}, {"type": "switch_on", "switch_id": 58}, {"type": "switch_on", "switch_id": 56}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "switch_on", "switch_id": 111}, {"type": "switch_off", "switch_id": 58}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [{"type": "switch_on", "switch_id": 111}, {"type": "switch_on", "switch_id": 58}], "func_name": "run_intro_p3"}, {"page_index": 4, "conditions": [{"type": "switch_on", "switch_id": 58}], "func_name": "run_intro_p4"}, {"page_index": 5, "conditions": [{"type": "switch_on", "switch_id": 111}, {"type": "switch_off", "switch_id": 199}], "func_name": "run_intro_p5"}, {"page_index": 6, "conditions": [{"type": "switch_on", "switch_id": 111}], "func_name": "run_intro_p6"}, {"page_index": 7, "conditions": [], "func_name": "run_intro_p7"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 3, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 299}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 16, "sprite_file": "obj_10.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 292}], "func_name": "run_event_000_id_000_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p2"}]}, {"event_index": 1, "event_id": 1, "x": 0, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 3}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p1"}]}, {"event_index": 2, "event_id": 2, "x": 15, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 15, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}, {"event_index": 4, "event_id": 4, "x": 4, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 54}], "func_name": "run_event_004_id_004_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_event_004_id_004_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 297}], "func_name": "run_event_004_id_004_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 6}], "func_name": "run_event_004_id_004_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 77}, {"type": "switch_on", "switch_id": 19}], "func_name": "run_event_004_id_004_p5"}, {"page_index": 6, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 19}], "func_name": "run_event_004_id_004_p6"}, {"page_index": 7, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 76}], "func_name": "run_event_004_id_004_p7"}, {"page_index": 8, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 201}], "func_name": "run_event_004_id_004_p8"}, {"page_index": 9, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 56}], "func_name": "run_event_004_id_004_p9"}, {"page_index": 10, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 3, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 374}], "func_name": "run_event_004_id_004_p10"}, {"page_index": 11, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p3.png", "initial_facing": 3, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p11"}]}, {"event_index": 5, "event_id": 5, "x": 28, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 1, "conditions": [], "func_name": "run_event_005_id_005_p0"}]}, {"event_index": 6, "event_id": 6, "x": 4, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p0"}]}, {"event_index": 7, "event_id": 7, "x": 4, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 204}], "func_name": "run_event_007_id_007_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p1"}]}, {"event_index": 8, "event_id": 8, "x": 3, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 16, "sprite_file": "obj_10.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 299}], "func_name": "run_event_008_id_008_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 292}], "func_name": "run_event_008_id_008_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 6}], "func_name": "run_event_008_id_008_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 76}], "func_name": "run_event_008_id_008_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 201}], "func_name": "run_event_008_id_008_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 72, "sprite_file": "char_custom_48_740.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 201}], "func_name": "run_event_008_id_008_p5"}, {"page_index": 6, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p1.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 199}], "func_name": "run_event_008_id_008_p6"}, {"page_index": 7, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p1.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p7"}]}, {"event_index": 9, "event_id": 9, "x": 32, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 367}], "func_name": "run_event_009_id_009_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_009_p1"}]}, {"event_index": 10, "event_id": 10, "x": 1, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_event_010_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 82, "sprite_file": "obj_52.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p1"}]}, {"event_index": 11, "event_id": 11, "x": 8, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 62}], "func_name": "run_event_011_id_011_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p1"}]}, {"event_index": 12, "event_id": 12, "x": 27, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 329}], "func_name": "run_event_012_id_012_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 367}], "func_name": "run_event_012_id_012_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_012_p2"}]}, {"event_index": 13, "event_id": 13, "x": 28, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 453}], "func_name": "run_event_013_id_013_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_013_p1"}]}, {"event_index": 14, "event_id": 14, "x": 37, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_014_p1"}]}, {"event_index": 15, "event_id": 15, "x": 11, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 12, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 43, "conditions": [{"type": "has_item", "item_id": 43}], "func_name": "run_event_015_id_015_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 12, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 1, "conditions": [], "func_name": "run_event_015_id_015_p1"}]}, {"event_index": 16, "event_id": 16, "x": 50, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 12, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 42, "conditions": [{"type": "has_item", "item_id": 42}], "func_name": "run_event_016_id_016_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 12, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 1, "conditions": [], "func_name": "run_event_016_id_016_p1"}]}, {"event_index": 17, "event_id": 17, "x": 4, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 1, "conditions": [], "func_name": "run_event_017_id_017_p0"}]}, {"event_index": 18, "event_id": 18, "x": 39, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_018_p0"}]}, {"event_index": 19, "event_id": 19, "x": 43, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 20, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 59, "conditions": [], "func_name": "run_event_019_id_019_p0"}]}, {"event_index": 20, "event_id": 20, "x": 40, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 40}], "func_name": "run_event_020_id_020_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_020_p1"}]}, {"event_index": 21, "event_id": 21, "x": 35, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 329}], "func_name": "run_event_021_id_021_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 367}], "func_name": "run_event_021_id_021_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 380}], "func_name": "run_event_021_id_021_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_021_p3"}]}, {"event_index": 22, "event_id": 22, "x": 59, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 59, "conditions": [], "func_name": "run_event_022_id_022_p0"}]}, {"event_index": 23, "event_id": 23, "x": 59, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 12, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 59, "conditions": [], "func_name": "run_event_023_id_023_p0"}]}, {"event_index": 24, "event_id": 24, "x": 2, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 59}], "func_name": "run_event_024_id_024_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 82, "sprite_file": "obj_52_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_024_p1"}]}, {"event_index": 25, "event_id": 25, "x": 41, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 68, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 59, "conditions": [], "func_name": "run_event_025_id_025_p0"}]}, {"event_index": 26, "event_id": 26, "x": 39, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 68, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 59, "conditions": [], "func_name": "run_event_026_id_026_p0"}]}, {"event_index": 27, "event_id": 27, "x": 40, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 11}], "func_name": "run_event_027_id_027_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_027_p1"}]}, {"event_index": 28, "event_id": 29, "x": 39, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 68, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 59, "conditions": [], "func_name": "run_event_028_id_029_p0"}]}, {"event_index": 29, "event_id": 30, "x": 11, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_030_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_030_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_030_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_030_p3"}]}, {"event_index": 30, "event_id": 31, "x": 33, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 367}], "func_name": "run_event_030_id_031_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_031_p1"}]}, {"event_index": 31, "event_id": 32, "x": 34, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 20, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 1, "conditions": [], "func_name": "run_event_031_id_032_p0"}]}, {"event_index": 32, "event_id": 34, "x": 19, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_034_p0"}]}, {"event_index": 33, "event_id": 37, "x": 22, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 82}], "func_name": "run_event_033_id_037_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 27, "sprite_file": "char_builtin_1B_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 58}], "func_name": "run_event_033_id_037_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_037_p2"}]}, {"event_index": 34, "event_id": 59, "x": 19, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 103, "sprite_file": "obj_67.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_059_p0"}]}, {"event_index": 35, "event_id": 60, "x": 11, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 103, "sprite_file": "obj_67.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_060_p0"}]}, {"event_index": 36, "event_id": 61, "x": 11, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 4, "sprite_file": "obj_04_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 58}], "func_name": "run_event_036_id_061_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 5, "sprite_file": "obj_05_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_off", "switch_id": 58}, {"type": "switch_on", "switch_id": 82}], "func_name": "run_event_036_id_061_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 5, "sprite_file": "obj_05_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_061_p2"}]}, {"event_index": 37, "event_id": 62, "x": 3, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_062_p0"}]}, {"event_index": 38, "event_id": 63, "x": 7, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_063_p0"}]}, {"event_index": 39, "event_id": 64, "x": 7, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_064_p0"}]}, {"event_index": 40, "event_id": 65, "x": 3, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_065_p0"}]}, {"event_index": 41, "event_id": 66, "x": 4, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_066_p0"}]}, {"event_index": 42, "event_id": 68, "x": 4, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_068_p0"}]}, {"event_index": 43, "event_id": 69, "x": 5, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_off", "switch_id": 199}], "func_name": "run_event_043_id_069_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_069_p1"}]}, {"event_index": 44, "event_id": 70, "x": 50, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 386}], "func_name": "run_event_044_id_070_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_070_p1"}]}, {"event_index": 45, "event_id": 72, "x": 24, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_072_p0"}]}, {"event_index": 46, "event_id": 73, "x": 24, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_073_p0"}]}, {"event_index": 47, "event_id": 75, "x": 59, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 42, "trigger_dir_mask": 40, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 98}], "func_name": "run_event_047_id_075_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 42, "trigger_dir_mask": 40, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_075_p1"}]}, {"event_index": 48, "event_id": 76, "x": 41, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 113, "sprite_file": "obj_71.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 8, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 51}], "func_name": "run_event_048_id_076_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_076_p1"}]}, {"event_index": 49, "event_id": 77, "x": 26, "y": 44, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 11, "sprite_file": "obj_0B_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_077_p0"}]}, {"event_index": 50, "event_id": 78, "x": 42, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 64}], "func_name": "run_event_050_id_078_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 82, "trigger_dir_mask": 80, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_078_p1"}]}, {"event_index": 51, "event_id": 81, "x": 8, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_081_p0"}]}, {"event_index": 52, "event_id": 83, "x": 11, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 385}], "func_name": "run_event_052_id_083_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_083_p1"}]}, {"event_index": 53, "event_id": 85, "x": 61, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_085_p0"}]}, {"event_index": 54, "event_id": 87, "x": 64, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_event_054_id_087_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 376}], "func_name": "run_event_054_id_087_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 62}], "func_name": "run_event_054_id_087_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_087_p3"}]}, {"event_index": 55, "event_id": 88, "x": 28, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 337}], "func_name": "run_event_055_id_088_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_088_p1"}]}, {"event_index": 56, "event_id": 89, "x": 60, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_089_p0"}]}, {"event_index": 57, "event_id": 90, "x": 3, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 26, "trigger_dir_mask": 24, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 100}], "func_name": "run_event_057_id_090_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 28, "trigger_dir_mask": 24, "is_ghost": false, "required_item_id": 59, "conditions": [{"type": "has_item", "item_id": 59}], "func_name": "run_event_057_id_090_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_057_id_090_p2"}]}, {"event_index": 58, "event_id": 91, "x": 0, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_091_p0"}]}, {"event_index": 59, "event_id": 92, "x": 0, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 60}], "func_name": "run_event_059_id_092_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_059_id_092_p1"}]}, {"event_index": 60, "event_id": 97, "x": 46, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 60}], "func_name": "run_event_060_id_097_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_097_p1"}]}, {"event_index": 61, "event_id": 98, "x": 50, "y": 41, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 103, "sprite_file": "obj_67.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_061_id_098_p0"}]}, {"event_index": 62, "event_id": 100, "x": 1, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_100_p0"}]}, {"event_index": 63, "event_id": 101, "x": 15, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_101_p0"}]}, {"event_index": 64, "event_id": 73, "x": 23, "y": 11, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 79}], "func_name": "run_event_064_id_073_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_064_id_073_p1"}]}, {"event_index": 65, "event_id": 72, "x": 20, "y": 23, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 85}], "func_name": "run_event_065_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_072_p1"}]}, {"event_index": 66, "event_id": 72, "x": 9, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 64}], "func_name": "run_event_066_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_072_p1"}]}, {"event_index": 67, "event_id": 72, "x": 44, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 65}], "func_name": "run_event_067_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_067_id_072_p1"}]}, {"event_index": 68, "event_id": 72, "x": 52, "y": 27, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 96}], "func_name": "run_event_068_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_072_p1"}]}, {"event_index": 69, "event_id": 74, "x": 52, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 3, "sprite_file": "obj_03_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 80}], "func_name": "run_event_069_id_074_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 2, "sprite_file": "obj_02.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_074_p1"}]}, {"event_index": 70, "event_id": 72, "x": 34, "y": 29, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 81}], "func_name": "run_event_070_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_072_p1"}]}, {"event_index": 71, "event_id": 72, "x": 19, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 111}], "func_name": "run_event_071_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_072_p1"}]}, {"event_index": 72, "event_id": 82, "x": 63, "y": 42, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 0}], "func_name": "run_event_072_id_082_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 44, "sprite_file": "obj_2C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_082_p1"}]}, {"event_index": 73, "event_id": 73, "x": 24, "y": 26, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 72}], "func_name": "run_event_073_id_073_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_073_p1"}]}, {"event_index": 74, "event_id": 67, "x": 31, "y": 33, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 73}], "func_name": "run_event_074_id_067_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_067_p1"}]}, {"event_index": 75, "event_id": 82, "x": 10, "y": 18, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 7}], "func_name": "run_event_075_id_082_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_082_p1"}]}, {"event_index": 76, "event_id": 99, "x": 5, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 166}], "func_name": "run_event_076_id_099_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_099_p1"}]}, {"event_index": 77, "event_id": 10, "x": 9, "y": 18, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 234}], "func_name": "run_event_077_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_010_p1"}]}, {"event_index": 78, "event_id": 10, "x": 14, "y": 30, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 235}], "func_name": "run_event_078_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 3, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_010_p1"}]}, {"event_index": 79, "event_id": 10, "x": 10, "y": 44, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 238}], "func_name": "run_event_079_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_079_id_010_p1"}]}, {"event_index": 80, "event_id": 10, "x": 14, "y": 35, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 236}], "func_name": "run_event_080_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_080_id_010_p1"}]}, {"event_index": 81, "event_id": 10, "x": 18, "y": 38, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 239}], "func_name": "run_event_081_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_081_id_010_p1"}]}, {"event_index": 82, "event_id": 10, "x": 20, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 240}], "func_name": "run_event_082_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_010_p1"}]}, {"event_index": 83, "event_id": 10, "x": 17, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 241}], "func_name": "run_event_083_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_083_id_010_p1"}]}, {"event_index": 84, "event_id": 10, "x": 19, "y": 13, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 243}], "func_name": "run_event_084_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_084_id_010_p1"}]}, {"event_index": 85, "event_id": 10, "x": 24, "y": 24, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 244}], "func_name": "run_event_085_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_085_id_010_p1"}]}, {"event_index": 86, "event_id": 10, "x": 28, "y": 29, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 245}], "func_name": "run_event_086_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_086_id_010_p1"}]}, {"event_index": 87, "event_id": 10, "x": 33, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 246}], "func_name": "run_event_087_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_087_id_010_p1"}]}, {"event_index": 88, "event_id": 10, "x": 33, "y": 27, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 86}], "func_name": "run_event_088_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_088_id_010_p1"}]}, {"event_index": 89, "event_id": 10, "x": 35, "y": 23, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 247}], "func_name": "run_event_089_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_089_id_010_p1"}]}, {"event_index": 90, "event_id": 10, "x": 37, "y": 43, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 248}], "func_name": "run_event_090_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_090_id_010_p1"}]}, {"event_index": 91, "event_id": 10, "x": 59, "y": 38, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 249}], "func_name": "run_event_091_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_091_id_010_p1"}]}, {"event_index": 92, "event_id": 10, "x": 32, "y": 15, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 250}], "func_name": "run_event_092_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_092_id_010_p1"}]}, {"event_index": 93, "event_id": 10, "x": 35, "y": 13, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 251}], "func_name": "run_event_093_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_093_id_010_p1"}]}, {"event_index": 94, "event_id": 10, "x": 41, "y": 12, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 252}], "func_name": "run_event_094_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_094_id_010_p1"}]}, {"event_index": 95, "event_id": 10, "x": 48, "y": 12, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 253}], "func_name": "run_event_095_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_095_id_010_p1"}]}, {"event_index": 96, "event_id": 10, "x": 46, "y": 15, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 254}], "func_name": "run_event_096_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_096_id_010_p1"}]}, {"event_index": 97, "event_id": 10, "x": 46, "y": 18, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 255}], "func_name": "run_event_097_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_097_id_010_p1"}]}, {"event_index": 98, "event_id": 67, "x": 62, "y": 29, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 74}], "func_name": "run_event_098_id_067_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_098_id_067_p1"}]}, {"event_index": 99, "event_id": 95, "x": 11, "y": 11, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 16}], "func_name": "run_event_099_id_095_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_099_id_095_p1"}]}, {"event_index": 100, "event_id": 73, "x": 59, "y": 11, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 39}], "func_name": "run_event_100_id_073_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_100_id_073_p1"}]}, {"event_index": 101, "event_id": 72, "x": 46, "y": 45, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 40}], "func_name": "run_event_101_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_101_id_072_p1"}]}, {"event_index": 102, "event_id": 73, "x": 43, "y": 14, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 34}], "func_name": "run_event_102_id_073_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_102_id_073_p1"}]}, {"event_index": 103, "event_id": 10, "x": 9, "y": 38, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 1}], "func_name": "run_event_103_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_103_id_010_p1"}]}, {"event_index": 104, "event_id": 10, "x": 41, "y": 23, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 50}], "func_name": "run_event_104_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_104_id_010_p1"}]}, {"event_index": 105, "event_id": 10, "x": 48, "y": 27, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 78}], "func_name": "run_event_105_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_105_id_010_p1"}]}, {"event_index": 106, "event_id": 10, "x": 44, "y": 28, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 97}], "func_name": "run_event_106_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 49, "sprite_file": "obj_31_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_106_id_010_p1"}]}, {"event_index": 107, "event_id": 10, "x": 58, "y": 23, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 136}], "func_name": "run_event_107_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_107_id_010_p1"}]}, {"event_index": 108, "event_id": 10, "x": 48, "y": 35, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_108_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_108_id_010_p1"}]}, {"event_index": 109, "event_id": 10, "x": 46, "y": 32, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 160}], "func_name": "run_event_109_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_109_id_010_p1"}]}, {"event_index": 110, "event_id": 10, "x": 46, "y": 25, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 186}], "func_name": "run_event_110_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_110_id_010_p1"}]}, {"event_index": 111, "event_id": 10, "x": 61, "y": 38, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 192}], "func_name": "run_event_111_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_111_id_010_p1"}]}, {"event_index": 112, "event_id": 10, "x": 57, "y": 18, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 197}], "func_name": "run_event_112_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_112_id_010_p1"}]}, {"event_index": 113, "event_id": 10, "x": 52, "y": 42, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 202}], "func_name": "run_event_113_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_113_id_010_p1"}]}, {"event_index": 114, "event_id": 10, "x": 52, "y": 45, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 209}], "func_name": "run_event_114_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_114_id_010_p1"}]}, {"event_index": 115, "event_id": 10, "x": 58, "y": 42, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 233}], "func_name": "run_event_115_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_115_id_010_p1"}]}, {"event_index": 116, "event_id": 10, "x": 57, "y": 32, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 69}], "func_name": "run_event_116_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_116_id_010_p1"}]}, {"event_index": 117, "event_id": 72, "x": 7, "y": 29, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 109}], "func_name": "run_event_117_id_072_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p1.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_117_id_072_p1"}]}, {"event_index": 118, "event_id": 28, "x": 12, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 35}], "func_name": "run_event_118_id_028_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 68, "sprite_file": "char_builtin_44.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 250, "trigger_dir_mask": 120, "is_ghost": true, "required_item_id": 0, "conditions": [], "func_name": "run_event_118_id_028_p1"}]}]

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
	ScreenFX.set_screen_tint(1, 24, 24, 40)
	await PartyCaterpillar.move_party_to(Vector2i(35, 42))
	PartyCaterpillar.set_leader_facing(0)
	await EventDirector.call_map_event(21, 2)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	await PartyCaterpillar.move_party_to(Vector2i(35, 42))
	PartyCaterpillar.set_leader_facing(0)
	await EventDirector.call_map_event(21, 2)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(1, 24, 24, 40)
	await EventDirector.call_map_event(69, 1)

func run_intro_p3() -> void:
	ScreenFX.set_screen_tint(7, 128, 128, 128)
	await EventDirector.call_map_event(69, 1)

func run_intro_p4() -> void:
	ScreenFX.set_screen_tint(7, 128, 128, 128)

func run_intro_p5() -> void:
	ScreenFX.set_screen_tint(1, 24, 24, 40)
	await EventDirector.call_map_event(69, 2)

func run_intro_p6() -> void:
	ScreenFX.set_screen_tint(1, 24, 24, 40)
	await EventDirector.call_map_event(69, 1)

func run_intro_p7() -> void:
	ScreenFX.set_screen_tint(1, 24, 24, 40)

func run_event_000_id_000_p0() -> void:
	pass

func run_event_000_id_000_p1() -> void:
	await EventDirector.call_map_event(8, 7)

func run_event_000_id_000_p2() -> void:
	await EventDirector.move_active_event(0, 1, 0)
	GameRegistry.set_switch(292, true)
	await EventDirector.call_map_event(0, 2)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(110, true)
	await GameMain.change_map(2, Vector2i(63, 33), 0)

func run_event_001_id_001_p1() -> void:
	await MenuStack.show_message("Unlock office door?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(62, 9)
			GameRegistry.set_switch(3, true)
			await EventDirector.call_map_event(1, 2)
			return
		_:
			pass

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_004_id_004_p0() -> void:
	EventDirector.set_active_event_dir(0)
	await MenuStack.show_message("Nurse:\n  By the way, watch out for\nthe plants.\nTim:\n  The plants?\n\nNurse:\n Yeah, ever since I watered\nthem yesterday they've been\nacting strangely.", 0)

func run_event_004_id_004_p1() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Are you in need of\nassistance, good janitor?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Please heal my wounds", "No."])
	match _branch_0:
		0:
			AudioDirector.play_sfx(76, 10)
			GameRegistry.cure_party_status()
			GameRegistry.change_party_hp(1000)
			GameRegistry.change_party_mp(1000)
			return
		_:
			pass

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Are you in need of\nassistance, good janitor?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Please heal my wounds", "No."])
	match _branch_0:
		0:
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			AudioDirector.play_sfx(76, 10)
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
			return
		_:
			pass

func run_event_004_id_004_p3() -> void:
	await EventDirector.call_map_event(4, 6)

func run_event_004_id_004_p4() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Thank you, janitor.\nYou are a true NSK WARRIOR!", 0)
	await MenuStack.show_message("Tim:\n   NO!\n\nI'm not an NSK WARRIOR yet.", 0)
	await MenuStack.show_message("Nurse Melinda:\n   Well you sure smell like\none.", 0)
	GameRegistry.set_switch(297, true)

func run_event_004_id_004_p5() -> void:
	await MenuStack.show_message("Nurse:\n  The antidote!\nI hope this works-", 0)
	EventDirector.set_active_event_dir(3)
	GameRegistry.add_item(77, -1)
	await ScreenFX.wait_psx_frames(30)
	GameRegistry.set_switch(6, true)
	PartyCaterpillar.set_leader_facing(3)
	await EventDirector.call_map_event(8, 6)

func run_event_004_id_004_p6() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Are you in need of\nassistance, good janitor?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Please heal my wounds", "No."])
	match _branch_0:
		0:
			AudioDirector.play_sfx(76, 10)
			GameRegistry.cure_party_status()
			GameRegistry.change_party_hp(1000)
			GameRegistry.change_party_mp(1000)
			PartyCaterpillar.set_hero_gfx(1, 69, 0)
			return
		_:
			pass

func run_event_004_id_004_p7() -> void:
	await MenuStack.show_message("Nurse:\n  Hurry! Find the antidote!", 0)
	await MenuStack.show_message("Will your journeys take you\nas far as the:\n     HALLWAYS OF NSK?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Nurse Melinda:\n  Then you will need these.", 0)
			AudioDirector.play_sfx(76, 10)
			GameRegistry.add_item(11, 1)
			await MenuStack.show_message("You recieved a pair ugly,\nloose-fitting, translucent,\nnerdy safety glasses ...\nThey are well-used, but\nthey should be helpful.\n\nTim:\n   Thanks nurse.", 0)
			await MenuStack.show_message("Nurse Melinda:\n  You're welcome janitor...\n\n...And Godspeed!", 0)
			GameRegistry.set_switch(19, true)
			return
		_:
			pass

func run_event_004_id_004_p8() -> void:
	await MenuStack.show_message("Nurse:\n  What did he say?", 0)

func run_event_004_id_004_p9() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Oh, you found the\nemergency med-kit. Now this\nman may receive proper\nmedical care.", 0)
	EventDirector.set_active_event_dir(3)
	GameRegistry.add_item(56, -1)
	await ScreenFX.wait_psx_frames(30)
	GameRegistry.set_switch(201, true)
	await EventDirector.call_map_event(8, 3)

func run_event_004_id_004_p10() -> void:
	await MenuStack.show_message("Nurse Melinda:\nIf you want to help, please\nget the Emergency Med-kit\nfrom the Storage Room.", 0)

func run_event_004_id_004_p11() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Lowly janitor, can't you\nsee that I'm busy tending\nthe wounded. Casualties are\nunusually high today.", 0)
	await MenuStack.show_message("Tim:\n   Is there anything that I\ncan do to help?\nNurse Melinda:\n   Are you a licensed\nphysician? Do you have any\nmedical experience?\n\n\nTim:\n   I--\n\nNurse Melinda:\n   NO! All you do is push a\nbroom around this factory\nfor a couple hours a day.\nWhat could you possibly\nknow about saving lives?!\nTim:\n      .....\n\nNurse Melinda:\n   You see this man here?\nHe's dying and there's\nnothing I can do but watch\nhim suffer.\n\nTim:\n  What happened?\n\nNurse:\n  He slipped in some grease\nspilled outside Q.C.\n  Only gauze can help him\nnow.", 0)
	await MenuStack.show_message("Tim:\n   God.\nYou mean only God can help\nhim now.\n\n\nNurse:\n   No, I mean gauze.\nBecause of the increasing\nrate of casualties, I've\nrun short of supplies.\n  This man is covered with\na slimy film of grease. I\nneed the gauze to wipe it\noff.\n   There are emergency\nmedical supplies in the\nstorage room at the other\nend of the Office, but the\ndoor is locked and I don't\nknow how to open it.\n   Besides, I could never\nmake it in this confounded\ndarkness!", 0)
	await MenuStack.show_message("Tim:\n   I'll get the gauze!\n\nNurse:\n  Are you sure you can find\nyour way?\nTim:\n  Where's the light switch?\n\nNurse:\n  Oh, I think it's down by\nthe other office entrance.", 0)
	GameRegistry.set_switch(374, true)

func run_event_005_id_005_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await EventDirector.call_map_event(14, 2)
			return
		_:
			AudioDirector.play_sfx(71, 8)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(71, 7)
			await ScreenFX.wait_psx_frames(5)
			GameRegistry.set_switch(337, true)
			await EventDirector.call_map_event(88, 2)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(4, 22), 0)

func run_event_007_id_007_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(4, 18), 0)

func run_event_007_id_007_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(61, 10)
	await MenuStack.show_message("This door is locked.\nBut it could be pried open\nwith the right item.", 0)

func run_event_008_id_008_p0() -> void:
	pass

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_bgm(32)
	EventDirector.set_active_event_dir(1)
	await MenuStack.show_message("Scientist:\n  Thank you for saving my\nlife. I was poisoned by an\nexperimental type of grease\n There was an accident near\nQ.C. and several gallons of\nit were spilled. I'm afraid\nthe entire plant could\nbecome contaminated.\n  I going back to my lab to\nproduce more of the anti-\ndote. If you need some,\njust come see me there.", 0)
	await EventDirector.move_active_event_to(Vector2i(0, 23), 16)
	EventDirector.set_active_event_dir(3)
	AudioDirector.play_sfx(63, 10)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	AudioDirector.play_bgm(6)
	await EventDirector.move_active_event_to(Vector2i(3, 24), 16)
	GameRegistry.set_switch(299, true)
	await EventDirector.call_map_event(8, 8)

func run_event_008_id_008_p2() -> void:
	AudioDirector.play_sfx(46, 10)
	await EventDirector.move_active_event_to(Vector2i(2, 24), 16)
	await MenuStack.show_message("I'm cured!", 2)
	GameRegistry.add_item(76, -1)
	GameRegistry.revive_and_restore_party()
	await EventDirector.call_map_event(0, 1)

func run_event_008_id_008_p3() -> void:
	await MenuStack.show_message("Oh, the pain", 2)

func run_event_008_id_008_p4() -> void:
	await MenuStack.show_message("Sick man:\n  The...antidote...in...\n                   ...Lab.", 0)
	await MenuStack.show_message("Here-", 2)
	await MenuStack.show_message("He gave you a key.", 0)
	GameRegistry.add_item(76, 1)

func run_event_008_id_008_p5() -> void:
	await MenuStack.show_message("Nurse:\n  Well, I've cleaned the\ngrease off him, but he's\nnot getting better-", 0)
	AudioDirector.play_sfx(74, 0)
	await MenuStack.show_message("Antidote...", 2)
	await EventDirector.call_map_event(4, 4)

func run_event_008_id_008_p6() -> void:
	await MenuStack.show_message("Tim:\n   What happened to you?\n\nSick man:\n   Stay... here...   where\nit...    is...       safe-", 0)

func run_event_008_id_008_p7() -> void:
	await MenuStack.show_message("Oh, the pain", 2)
	GameRegistry.set_switch(199, true)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(35, 42), 0)

func run_event_009_id_009_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(380, true)
	await GameMain.change_map(3, Vector2i(35, 42), 0)

func run_event_010_id_010_p0() -> void:
	pass

func run_event_010_id_010_p1() -> void:
	await MenuStack.show_message("You found a container for\nwatering plants. It has\nsome water left in it.\nWill you drink it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(12, 10)
			await ScreenFX.wait_psx_frames(4)
			AudioDirector.play_sfx(65, 10)
			PartyCaterpillar.set_hero_gfx(1, 47, 0)
			GameRegistry.revive_and_restore_party()
			await MenuStack.show_message("Don't worry. The effects\nwill wear off eventually.", 0)
			return
		_:
			pass

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(8, 14), 0)

func run_event_011_id_011_p1() -> void:
	AudioDirector.play_sfx(3, 17)
	AudioDirector.play_sfx(3, 16)
	AudioDirector.play_sfx(3, 17)
	await MenuStack.show_message("Security clearance code\nrequired to enter\nACCOUNTANT'S OFFICE.", 0)

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	await MenuStack.show_message("Man:\n Did you read the Manager's\nLog?", 0)
	EventDirector.set_active_event_dir(3)
	await MenuStack.show_message(" OSHA? That'll be the least\nof his troubles.\n I'm going to go look for\nthis 'manager.\"", 0)

func run_event_012_id_012_p2() -> void:
	pass

func run_event_013_id_013_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	await GameMain.change_map(1, Vector2i(8, 12), 2)

func run_event_013_id_013_p1() -> void:
	await EventDirector.call_map_event(18, 1)

func run_event_014_id_014_p0() -> void:
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(62, 11)
	await MenuStack.show_message("It's still locked.", 0)

func run_event_014_id_014_p1() -> void:
	await MenuStack.show_message("You found:", 0)
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_3(50, 17)
			match _branch_1:
				0:
					var _branch_2: int = EventDirector.eval_rand_branch_3(33, 33)
					match _branch_2:
						0:
							var _branch_3: int = EventDirector.eval_rand_branch_3(50, 17)
							match _branch_3:
								0:
									AudioDirector.play_sfx(30, 13)
									await MenuStack.show_message("Cheetos", 0)
									GameRegistry.add_item(37, 1)
									return
								1:
									AudioDirector.play_sfx(30, 13)
									await MenuStack.show_message("Trash", 0)
									GameRegistry.add_item(134, 1)
									return
								_:
									AudioDirector.play_sfx(30, 13)
									await MenuStack.show_message("Doritos", 0)
									GameRegistry.add_item(38, 1)
									return
						1:
							AudioDirector.play_sfx(30, 13)
							await MenuStack.show_message("Rubber Bands!", 0)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							GameRegistry.add_item(86, 1)
							return
						_:
							AudioDirector.play_sfx(30, 13)
							await MenuStack.show_message("Funyuns", 0)
							GameRegistry.add_item(6, 1)
							return
				1:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Trash", 0)
					GameRegistry.add_item(134, 1)
					return
				_:
					AudioDirector.play_sfx(30, 13)
					await MenuStack.show_message("Keen Funyuns", 0)
					GameRegistry.add_item(7, 1)
					return
		1:
			AudioDirector.play_sfx(30, 13)
			await MenuStack.show_message("Skittles", 0)
			GameRegistry.add_item(35, 1)
			return
		_:
			AudioDirector.play_sfx(28, 13)
			await MenuStack.show_message("15 loose change", 0)
			GameRegistry.change_currency(15)

func run_event_015_id_015_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(385, true)
	GameRegistry.add_item(43, -1)
	await GameMain.change_map(3, Vector2i(11, 42), 0)

func run_event_015_id_015_p1() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await EventDirector.call_map_event(14, 2)
			return
		_:
			AudioDirector.play_sfx(71, 8)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(71, 7)
			await ScreenFX.wait_psx_frames(5)
			await EventDirector.call_map_event(83, 2)

func run_event_016_id_016_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(386, true)
	GameRegistry.add_item(42, -1)
	await GameMain.change_map(3, Vector2i(50, 42), 0)

func run_event_016_id_016_p1() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await EventDirector.call_map_event(14, 2)
			return
		_:
			AudioDirector.play_sfx(71, 8)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(71, 7)
			await ScreenFX.wait_psx_frames(5)
			await EventDirector.call_map_event(70, 2)

func run_event_017_id_017_p0() -> void:
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(62, 11)
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(204, true)
	await ScreenFX.wait_psx_frames(4)
	PartyCaterpillar.set_leader_facing(2)
	await EventDirector.call_map_event(4, 12)

func run_event_018_id_018_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.change_party_hp(-10)
	await MenuStack.show_message("You have been bitten by the\n'RED STINGING PLANT OF\nFRUSTRATION\".", 0)
	await GameMain.change_map(3, Vector2i(1, 38), 2)

func run_event_019_id_019_p0() -> void:
	await EventDirector.call_map_event(25, 1)

func run_event_020_id_020_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	await EventDirector.move_active_event_to(Vector2i(42, 23), 0)

func run_event_020_id_020_p1() -> void:
	await EventDirector.call_map_event(75, 1)

func run_event_021_id_021_p0() -> void:
	pass

func run_event_021_id_021_p1() -> void:
	pass

func run_event_021_id_021_p2() -> void:
	AudioDirector.play_bgm(12)
	AudioDirector.set_bgm_tempo_index(14)
	await MenuStack.show_message("Man:\n  Good work! You unlocked\nthe Plant Manager's Office.", 0)
	await EventDirector.move_active_event_to(Vector2i(34, 41), 0)
	await EventDirector.move_active_event_to(Vector2i(34, 42), 0)
	EventDirector.set_active_event_dir(3)
	AudioDirector.play_sfx(63, 10)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await EventDirector.move_active_event_to(Vector2i(32, 42), 0)
	EventDirector.set_active_event_gfx("custom_char", 77, "char_custom_4D_840.png", 0)
	await EventDirector.move_active_event_to(Vector2i(31, 45), 0)
	await EventDirector.move_active_event_to(Vector2i(27, 45), 0)
	AudioDirector.play_bgm(6)
	GameRegistry.set_switch(367, true)
	GameRegistry.set_switch(380, false)
	await EventDirector.call_map_event(21, 3)

func run_event_021_id_021_p3() -> void:
	pass

func run_event_022_id_022_p0() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(98, true)

func run_event_023_id_023_p0() -> void:
	await EventDirector.call_map_event(22, 1)

func run_event_024_id_024_p0() -> void:
	pass

func run_event_024_id_024_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.show_message("You took a can of grease.\n\n\nThis should come in handy\nfor lubricating stuff.", 0)
	GameRegistry.add_item(59, 1)

func run_event_025_id_025_p0() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(64, true)

func run_event_026_id_026_p0() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(40, true)

func run_event_027_id_027_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	await EventDirector.move_active_event_to(Vector2i(42, 32), 0)

func run_event_027_id_027_p1() -> void:
	await EventDirector.call_map_event(75, 1)

func run_event_028_id_029_p0() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(11, true)

func run_event_029_id_030_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(30, 20)
	match _branch_0:
		0:
			await EventDirector.call_map_event(30, 3)
			return
		1:
			await MenuStack.run_battle([1, 1, 1, 1, 1, 1], 2, false)
			return
		_:
			await MenuStack.run_battle([2, 2, 2, 2], 2, false)

func run_event_029_id_030_p1() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(30, 20)
	match _branch_0:
		0:
			await MenuStack.run_battle([2, 2, 1], 2, false)
			return
		1:
			await MenuStack.run_battle([2, 1], 2, false)
			return
		_:
			await MenuStack.run_battle([2, 2, 1, 1], 2, false)

func run_event_029_id_030_p2() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(30, 20)
	match _branch_0:
		0:
			await MenuStack.run_battle([2], 2, false)
			return
		1:
			await MenuStack.run_battle([2, 2], 2, false)
			return
		_:
			await MenuStack.run_battle([2, 2, 2], 2, false)

func run_event_029_id_030_p3() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(30, 30)
	match _branch_0:
		0:
			await MenuStack.run_battle([1], 2, false)
			return
		1:
			await MenuStack.run_battle([1, 1, 1], 2, false)
			return
		_:
			await MenuStack.run_battle([1, 1], 2, false)

func run_event_030_id_031_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(32, 42), 0)

func run_event_030_id_031_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 10)
	await MenuStack.show_message("This door is locked.\n\nIt says:  PLANT MANAGER", 0)
	GameRegistry.set_switch(78, true)

func run_event_031_id_032_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			await EventDirector.call_map_event(14, 2)
			return
		_:
			AudioDirector.play_sfx(71, 8)
			await ScreenFX.wait_psx_frames(5)
			AudioDirector.play_sfx(71, 7)
			await ScreenFX.wait_psx_frames(5)
			await EventDirector.call_map_event(31, 2)

func run_event_032_id_034_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(19, 42), 0)

func run_event_033_id_037_p0() -> void:
	pass

func run_event_033_id_037_p1() -> void:
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(26, 14)
	await EventDirector.move_active_event_to(Vector2i(26, 38), 16)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Huh?", 1)
	AudioDirector.play_bgm(6)
	GameRegistry.set_switch(82, true)

func run_event_033_id_037_p2() -> void:
	pass

func run_event_034_id_059_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(19, 38), 0)

func run_event_035_id_060_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(11, 38), 0)

func run_event_036_id_061_p0() -> void:
	await MenuStack.show_message("Light switch.", 0)
	var _branch_0: int = await MenuStack.show_choices(["On", "Off"])
	match _branch_0:
		0:
			return
		_:
			AudioDirector.play_sfx(61, 10)
			EventDirector.set_active_event_gfx("map_object", 5, "obj_05_p2.png", 2)
			ScreenFX.set_screen_tint(3, 24, 24, 40)
			GameRegistry.set_switch(58, false)

func run_event_036_id_061_p1() -> void:
	await MenuStack.show_message("Light switch.", 0)
	var _branch_0: int = await MenuStack.show_choices(["On", "Off"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(61, 10)
			EventDirector.set_active_event_gfx("map_object", 4, "obj_04_p2.png", 2)
			ScreenFX.set_screen_tint(7, 128, 128, 128)
			GameRegistry.set_switch(58, true)
			return
		_:
			pass

func run_event_036_id_061_p2() -> void:
	await MenuStack.show_message("Light switch.", 0)
	var _branch_0: int = await MenuStack.show_choices(["On", "Off"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(61, 10)
			EventDirector.set_active_event_gfx("map_object", 4, "obj_04_p2.png", 2)
			ScreenFX.set_screen_tint(7, 128, 128, 128)
			GameRegistry.set_switch(58, true)
			AudioDirector.play_bgm(15)
			AudioDirector.set_bgm_tempo_index(16)
			AudioDirector.set_bgm_reverb(4, 4)
			PartyCaterpillar.set_leader_facing(1)
			await EventDirector.call_map_event(37, 2)
			return
		_:
			pass

func run_event_037_id_062_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(3, 34), 0)

func run_event_038_id_063_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(7, 34), 0)

func run_event_039_id_064_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(7, 38), 0)

func run_event_040_id_065_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(3, 38), 0)

func run_event_041_id_066_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(4, 42), 0)

func run_event_042_id_068_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(4, 38), 0)

func run_event_043_id_069_p0() -> void:
	await MenuStack.show_message("\n          OFFICE", 4)
	GameRegistry.set_switch(111, false)
	await EventDirector.call_map_event(8, 1)

func run_event_043_id_069_p1() -> void:
	await MenuStack.show_message("\n          OFFICE", 4)
	GameRegistry.set_switch(111, false)

func run_event_044_id_070_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(50, 42), 0)

func run_event_044_id_070_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(63, 10)
	await MenuStack.show_message("This door is locked.\nIt says:\n   'CONFERENCE RM. A\"\nIf I only had the right\nKEY ...", 0)

func run_event_045_id_072_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(24, 18), 0)

func run_event_046_id_073_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(24, 14), 0)

func run_event_047_id_075_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	await EventDirector.move_active_event_to(Vector2i(58, 32), 0)

func run_event_047_id_075_p1() -> void:
	await MenuStack.show_message("The file cabinet seems to\nbe stuck.", 0)

func run_event_048_id_076_p0() -> void:
	await ScreenFX.wait_psx_frames(5)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()

func run_event_048_id_076_p1() -> void:
	await MenuStack.show_message("This door is electronically\nsealed.\n\nThere's probably some kind\nof switch hidden near here\nthat will open it.", 0)

func run_event_049_id_077_p0() -> void:
	await MenuStack.show_message("There is a log book here.\nWill you read it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			EventDirector.set_active_event_gfx("map_object", 12, "obj_0C_p1.png", 1)
			await ScreenFX.fade_screen_tint(7, 48, 48, 48)
			AudioDirector.play_bgm(27)
			await MenuStack.show_message("    - MANAGER'S LOG -\n\n4/12 -\n  'Today I received the\nplans for the 'Device.\" The\ndocuments are very old.\n15th century they tell me.\n   I am anxious to see if\nit can be built.\"\n\n7/20 -\n   'We have made much pro-\ngress over the past few\nmonths interpreting the\nancient documents. The dia-\ngrams and notations are\nvery detailed.\n   I expect a breakthrough\nany day now.\"\n\n8/13 -\n  'Closer yet to our\n'ultimate\" goal.  Computer\nmodels look very promising.\n  Today I gave the final\ngo-ahead.\"\n\n8/27 -\n  'We're in trouble. OSHA\nis coming. I was too dis-\ntracted with the project to\nnotice all the saftey vio-\nlations. I just hope it's\nnot too late to salvage the\nDevice.\"", 3)
			await ScreenFX.fade_screen_tint(7, 128, 128, 128)
			AudioDirector.play_bgm(6)
			return
		_:
			pass

func run_event_050_id_078_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	await EventDirector.move_active_event_to(Vector2i(42, 17), 0)

func run_event_050_id_078_p1() -> void:
	await EventDirector.call_map_event(75, 1)

func run_event_051_id_081_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(8, 18), 0)

func run_event_052_id_083_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(11, 42), 0)

func run_event_052_id_083_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 10)
	await MenuStack.show_message("This door is locked.\nIt says:\n    'CONFERENCE RM. C\"\nIf I only had the right\nKEY ...", 0)

func run_event_053_id_085_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.open_save_menu()
			return
		_:
			pass

func run_event_054_id_087_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(5, Vector2i(1, 37), 0)

func run_event_054_id_087_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(5, Vector2i(1, 37), 0)

func run_event_054_id_087_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	AudioDirector.play_bgm(30)
	AudioDirector.set_bgm_tempo_index(15)
	GameRegistry.add_item(60, -1)
	await ScreenFX.wait_psx_frames(30)
	GameRegistry.set_switch(377, true)
	await GameMain.change_map(5, Vector2i(0, 37), 0)

func run_event_054_id_087_p3() -> void:
	AudioDirector.play_sfx(3, 17)
	AudioDirector.play_sfx(3, 16)
	AudioDirector.play_sfx(3, 17)
	await MenuStack.show_message("Security clearance code\nrequired to enter STORAGE\nROOM.", 0)

func run_event_055_id_088_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(6, Vector2i(62, 61), 0)

func run_event_055_id_088_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(63, 10)
	await MenuStack.show_message("This door is locked.", 0)

func run_event_056_id_089_p0() -> void:
	await MenuStack.show_message("Enter the Screw Machine\nBreakroom?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(63, 10)
			await GameMain.change_map(5, Vector2i(1, 10), 0)
			return
		_:
			pass

func run_event_057_id_090_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	await EventDirector.move_active_event(3, 2, 0)

func run_event_057_id_090_p1() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(100, true)

func run_event_057_id_090_p2() -> void:
	await EventDirector.call_map_event(75, 1)

func run_event_058_id_091_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(110, true)
	await GameMain.change_map(2, Vector2i(63, 37), 0)

func run_event_059_id_092_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(110, true)
	await GameMain.change_map(2, Vector2i(63, 44), 0)

func run_event_059_id_092_p1() -> void:
	await MenuStack.show_message("Unlock office door?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(62, 9)
			GameRegistry.set_switch(60, true)
			await EventDirector.call_map_event(92, 2)
			return
		_:
			pass

func run_event_060_id_097_p0() -> void:
	await MenuStack.show_message("Enter password to override\nsecurity locks?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(30, 5)
			await MenuStack.show_message("Deactivating door locks.", 0)
			GameRegistry.set_switch(62, true)
			return
		_:
			pass

func run_event_060_id_097_p1() -> void:
	await MenuStack.show_message("Enter password to override\nsecurity locks?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(14, 14)
			await ScreenFX.wait_psx_frames(4)
			AudioDirector.play_sfx(14, 14)
			await MenuStack.show_message("You have entered an invalid\npassword.", 0)
			return
		_:
			pass

func run_event_061_id_098_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(3, Vector2i(50, 38), 0)

func run_event_062_id_100_p0() -> void:
	pass

func run_event_063_id_101_p0() -> void:
	await MenuStack.show_message("Do you wish to enter the\nventilation ducts?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await GameMain.change_map(11, Vector2i(40, 63), 0)
			return
		_:
			pass

func run_event_064_id_073_p0() -> void:
	pass

func run_event_064_id_073_p1() -> void:
	AudioDirector.play_sfx(62, 9)
	await EventDirector.call_map_event(14, 1)

func run_event_065_id_072_p0() -> void:
	pass

func run_event_065_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_066_id_072_p0() -> void:
	pass

func run_event_066_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_067_id_072_p0() -> void:
	pass

func run_event_067_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_068_id_072_p0() -> void:
	pass

func run_event_068_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_069_id_074_p0() -> void:
	pass

func run_event_069_id_074_p1() -> void:
	AudioDirector.play_sfx(61, 14)
	EventDirector.set_active_event_gfx("map_object", 3, "obj_03_p1.png", 1)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(35, 10)
	GameRegistry.set_switch(51, true)
	await EventDirector.call_map_event(76, 2)

func run_event_070_id_072_p0() -> void:
	pass

func run_event_070_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_071_id_072_p0() -> void:
	pass

func run_event_071_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_072_id_082_p0() -> void:
	pass

func run_event_072_id_082_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await MenuStack.show_message("You found a file containing\na password!", 0)
	GameRegistry.add_item(60, 1)

func run_event_073_id_073_p0() -> void:
	pass

func run_event_073_id_073_p1() -> void:
	AudioDirector.play_sfx(62, 9)
	await EventDirector.call_map_event(14, 1)

func run_event_074_id_067_p0() -> void:
	pass

func run_event_074_id_067_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You took the\nCONFERENCE RM. 'C\" KEY.", 0)
	GameRegistry.add_item(43, 1)

func run_event_075_id_082_p0() -> void:
	pass

func run_event_075_id_082_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found a hammer for\ncracking open egg shells...\n\n...how seemingly unneces-\nsary.", 0)
	GameRegistry.add_item(51, 1)

func run_event_076_id_099_p0() -> void:
	pass

func run_event_076_id_099_p1() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_077_id_010_p0() -> void:
	pass

func run_event_077_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_078_id_010_p0() -> void:
	pass

func run_event_078_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_079_id_010_p0() -> void:
	pass

func run_event_079_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_080_id_010_p0() -> void:
	pass

func run_event_080_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_081_id_010_p0() -> void:
	pass

func run_event_081_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_082_id_010_p0() -> void:
	pass

func run_event_082_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 2)

func run_event_083_id_010_p0() -> void:
	pass

func run_event_083_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_084_id_010_p0() -> void:
	pass

func run_event_084_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 2)

func run_event_085_id_010_p0() -> void:
	pass

func run_event_085_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_086_id_010_p0() -> void:
	pass

func run_event_086_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_087_id_010_p0() -> void:
	pass

func run_event_087_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_088_id_010_p0() -> void:
	pass

func run_event_088_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_089_id_010_p0() -> void:
	pass

func run_event_089_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 2)

func run_event_090_id_010_p0() -> void:
	pass

func run_event_090_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 2)

func run_event_091_id_010_p0() -> void:
	pass

func run_event_091_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 4)

func run_event_092_id_010_p0() -> void:
	pass

func run_event_092_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_093_id_010_p0() -> void:
	pass

func run_event_093_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_094_id_010_p0() -> void:
	pass

func run_event_094_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 2)

func run_event_095_id_010_p0() -> void:
	pass

func run_event_095_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 2)

func run_event_096_id_010_p0() -> void:
	pass

func run_event_096_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_097_id_010_p0() -> void:
	pass

func run_event_097_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 2)

func run_event_098_id_067_p0() -> void:
	pass

func run_event_098_id_067_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You took the\n  CONFERENCE RM. 'A\" KEY.", 0)
	GameRegistry.add_item(42, 1)

func run_event_099_id_095_p0() -> void:
	pass

func run_event_099_id_095_p1() -> void:
	await MenuStack.show_message("You checked the desk and\nfound:  100 loose change.", 0)
	AudioDirector.play_sfx(28, 13)
	GameRegistry.change_currency(100)

func run_event_100_id_073_p0() -> void:
	pass

func run_event_100_id_073_p1() -> void:
	AudioDirector.play_sfx(62, 9)
	await EventDirector.call_map_event(14, 1)

func run_event_101_id_072_p0() -> void:
	pass

func run_event_101_id_072_p1() -> void:
	await EventDirector.call_map_event(14, 1)

func run_event_102_id_073_p0() -> void:
	pass

func run_event_102_id_073_p1() -> void:
	AudioDirector.play_sfx(62, 9)
	await EventDirector.call_map_event(14, 1)

func run_event_103_id_010_p0() -> void:
	pass

func run_event_103_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_104_id_010_p0() -> void:
	pass

func run_event_104_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_105_id_010_p0() -> void:
	pass

func run_event_105_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 2)

func run_event_106_id_010_p0() -> void:
	pass

func run_event_106_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 2)

func run_event_107_id_010_p0() -> void:
	pass

func run_event_107_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_108_id_010_p0() -> void:
	pass

func run_event_108_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_109_id_010_p0() -> void:
	pass

func run_event_109_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_110_id_010_p0() -> void:
	pass

func run_event_110_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_111_id_010_p0() -> void:
	pass

func run_event_111_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_112_id_010_p0() -> void:
	pass

func run_event_112_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_113_id_010_p0() -> void:
	pass

func run_event_113_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_114_id_010_p0() -> void:
	pass

func run_event_114_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 3)

func run_event_115_id_010_p0() -> void:
	pass

func run_event_115_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 1)

func run_event_116_id_010_p0() -> void:
	pass

func run_event_116_id_010_p1() -> void:
	await EventDirector.call_map_event(30, 4)

func run_event_117_id_072_p0() -> void:
	pass

func run_event_117_id_072_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found a rickety, dried-\nout Wet Mop!", 0)
	GameRegistry.add_item(101, 1)

func run_event_118_id_028_p0() -> void:
	pass

func run_event_118_id_028_p1() -> void:
	await MenuStack.show_message("Imaginary monkey:\n   To find out what\ntreasures are hidden in\ntrash cans like this one,\ncheck them from the top.", 0)
	AudioDirector.play_sfx(77, 10)
