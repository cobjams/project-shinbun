extends Node2D
## Generated PS1 RPG Maker map script for Map 12: Q.C.

@export var map_id: int = 12
@export var map_name: String = "Q.C."
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 8
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 12, "map_name": "Q.C.", "rate": 12, "battle_bg_id": 0, "monster_ids": [9, 11, 4, 1, 19, 24, 32], "monster_names": ["Griffin", "Mutant NSKer", "P-3 Box", "Mold", "Red MG-28", "The 'SMELL\"", "Ferret"], "raw": [0, 0, 0, 0, 0, 9, 11, 58, 4, 1, 19, 24, 32, 0, 0, 0, 0, 0, 9, 9, 54, 1, 6, 29, 22, 0, 0, 0, 0, 0, 0, 3, 9, 44, 1, 6, 19, 25, 0, 0, 0, 0, 0, 0, 7, 9, 40, 1, 3, 41, 22, 0, 0, 0, 0, 0, 0, 7]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 266}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "switch_on", "switch_id": 161}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [], "func_name": "run_intro_p3"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 41, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 5, "x": 63, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_001_id_005_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_005_p1"}]}, {"event_index": 2, "event_id": 6, "x": 40, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 127}], "func_name": "run_event_002_id_006_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 127}], "func_name": "run_event_002_id_006_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 2, "sprite_file": "char_builtin_02.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 370}], "func_name": "run_event_002_id_006_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_006_p3"}]}, {"event_index": 3, "event_id": 7, "x": 57, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_003_id_007_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 4}], "func_name": "run_event_003_id_007_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_007_p2"}]}, {"event_index": 4, "event_id": 8, "x": 56, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_004_id_008_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 4}], "func_name": "run_event_004_id_008_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_008_p2"}]}, {"event_index": 5, "event_id": 9, "x": 44, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 372}], "func_name": "run_event_005_id_009_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 2}, {"type": "hero_in_party", "hero_id": 3}], "func_name": "run_event_005_id_009_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_009_p2"}]}, {"event_index": 6, "event_id": 12, "x": 43, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_012_p0"}]}, {"event_index": 7, "event_id": 13, "x": 43, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_013_p0"}]}, {"event_index": 8, "event_id": 14, "x": 0, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_014_p0"}]}, {"event_index": 9, "event_id": 15, "x": 40, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 209}], "func_name": "run_event_009_id_015_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 129}], "func_name": "run_event_009_id_015_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 3, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 214}], "func_name": "run_event_009_id_015_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 23}], "func_name": "run_event_009_id_015_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 1, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 127}], "func_name": "run_event_009_id_015_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 77, "sprite_file": "char_custom_4D_840.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 370}], "func_name": "run_event_009_id_015_p5"}, {"page_index": 6, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_009_id_015_p6"}]}, {"event_index": 10, "event_id": 16, "x": 20, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_016_p0"}]}, {"event_index": 11, "event_id": 18, "x": 59, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_011_id_018_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 72}], "func_name": "run_event_011_id_018_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_018_p2"}]}, {"event_index": 12, "event_id": 19, "x": 58, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_012_id_019_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_019_p1"}]}, {"event_index": 13, "event_id": 20, "x": 62, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_020_p0"}]}, {"event_index": 14, "event_id": 21, "x": 38, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 8, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 327}], "func_name": "run_event_014_id_021_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 113, "sprite_file": "obj_71_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 8, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 327}], "func_name": "run_event_014_id_021_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 128}], "func_name": "run_event_014_id_021_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 8, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 128}], "func_name": "run_event_014_id_021_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 8, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_021_p4"}]}, {"event_index": 15, "event_id": 22, "x": 57, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_015_id_022_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 72}], "func_name": "run_event_015_id_022_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_022_p2"}]}, {"event_index": 16, "event_id": 23, "x": 2, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_023_p0"}]}, {"event_index": 17, "event_id": 24, "x": 20, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_024_p0"}]}, {"event_index": 18, "event_id": 25, "x": 58, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_018_id_025_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_025_p1"}]}, {"event_index": 19, "event_id": 27, "x": 29, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 474}], "func_name": "run_event_019_id_027_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_027_p1"}]}, {"event_index": 20, "event_id": 29, "x": 56, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 160}], "func_name": "run_event_020_id_029_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_020_id_029_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_020_id_029_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_020_id_029_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_020_id_029_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_020_id_029_p5"}, {"page_index": 6, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_020_id_029_p6"}, {"page_index": 7, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_020_id_029_p7"}, {"page_index": 8, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_020_id_029_p8"}, {"page_index": 9, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_020_id_029_p9"}, {"page_index": 10, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_029_p10"}]}, {"event_index": 21, "event_id": 30, "x": 58, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_030_p0"}]}, {"event_index": 22, "event_id": 31, "x": 57, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_022_id_031_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 72}], "func_name": "run_event_022_id_031_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_031_p2"}]}, {"event_index": 23, "event_id": 32, "x": 57, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_023_id_032_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_032_p1"}]}, {"event_index": 24, "event_id": 33, "x": 58, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_024_id_033_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_033_p1"}]}, {"event_index": 25, "event_id": 34, "x": 6, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 66, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 161}], "func_name": "run_event_025_id_034_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_034_p1"}]}, {"event_index": 26, "event_id": 35, "x": 1, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 32}], "func_name": "run_event_026_id_035_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 37, "sprite_file": "char_builtin_25.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 247}], "func_name": "run_event_026_id_035_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_035_p2"}]}, {"event_index": 27, "event_id": 36, "x": 22, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_event_027_id_036_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_036_p1"}]}, {"event_index": 28, "event_id": 37, "x": 19, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_037_p0"}]}, {"event_index": 29, "event_id": 38, "x": 19, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 123}], "func_name": "run_event_029_id_038_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_038_p1"}]}, {"event_index": 30, "event_id": 41, "x": 59, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_030_id_041_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_041_p1"}]}, {"event_index": 31, "event_id": 42, "x": 60, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_031_id_042_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_042_p1"}]}, {"event_index": 32, "event_id": 43, "x": 61, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_032_id_043_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_043_p1"}]}, {"event_index": 33, "event_id": 44, "x": 62, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_033_id_044_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_044_p1"}]}, {"event_index": 34, "event_id": 45, "x": 62, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_034_id_045_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_045_p1"}]}, {"event_index": 35, "event_id": 46, "x": 62, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 159}], "func_name": "run_event_035_id_046_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_046_p1"}]}, {"event_index": 36, "event_id": 67, "x": 62, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_036_id_067_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_067_p1"}]}, {"event_index": 37, "event_id": 70, "x": 63, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_037_id_070_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_070_p1"}]}, {"event_index": 38, "event_id": 71, "x": 61, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_038_id_071_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_071_p1"}]}, {"event_index": 39, "event_id": 72, "x": 62, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_072_p0"}]}, {"event_index": 40, "event_id": 73, "x": 37, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_073_p0"}]}, {"event_index": 41, "event_id": 75, "x": 59, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_075_p0"}]}, {"event_index": 42, "event_id": 79, "x": 53, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 194}], "func_name": "run_event_042_id_079_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 20}], "func_name": "run_event_042_id_079_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 182}], "func_name": "run_event_042_id_079_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_079_p3"}]}, {"event_index": 43, "event_id": 81, "x": 38, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 194}], "func_name": "run_event_043_id_081_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 182}], "func_name": "run_event_043_id_081_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_081_p2"}]}, {"event_index": 44, "event_id": 83, "x": 64, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_083_p0"}]}, {"event_index": 45, "event_id": 88, "x": 60, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_045_id_088_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_088_p1"}]}, {"event_index": 46, "event_id": 89, "x": 51, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_089_p0"}]}, {"event_index": 47, "event_id": 90, "x": 51, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_090_p0"}]}, {"event_index": 48, "event_id": 91, "x": 60, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_091_p0"}]}, {"event_index": 49, "event_id": 92, "x": 28, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 246}], "func_name": "run_event_049_id_092_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_092_p1"}]}, {"event_index": 50, "event_id": 94, "x": 10, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_094_p0"}]}, {"event_index": 51, "event_id": 95, "x": 10, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_095_p0"}]}, {"event_index": 52, "event_id": 98, "x": 59, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_098_p0"}]}, {"event_index": 53, "event_id": 99, "x": 48, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_099_p0"}]}, {"event_index": 54, "event_id": 16, "x": 38, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 158}], "func_name": "run_event_054_id_016_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 36, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 83, "conditions": [], "func_name": "run_event_054_id_016_p1"}]}, {"event_index": 55, "event_id": 29, "x": 59, "y": 55, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 36, "sprite_file": "obj_24_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 172}], "func_name": "run_event_055_id_029_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_029_p1"}]}, {"event_index": 56, "event_id": 0, "x": 3, "y": 60, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 199}], "func_name": "run_event_056_id_000_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_000_p1"}]}, {"event_index": 57, "event_id": 72, "x": 54, "y": 61, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 213}], "func_name": "run_event_057_id_072_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 71, "sprite_file": "char_custom_47_Vend.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_057_id_072_p1"}]}, {"event_index": 58, "event_id": 16, "x": 15, "y": 56, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 132}], "func_name": "run_event_058_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_016_p1"}]}, {"event_index": 59, "event_id": 2, "x": 62, "y": 61, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 181}], "func_name": "run_event_059_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 2, "conditions": [], "func_name": "run_event_059_id_002_p1"}]}, {"event_index": 60, "event_id": 14, "x": 0, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_014_p0"}]}, {"event_index": 61, "event_id": 14, "x": 0, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_061_id_014_p0"}]}, {"event_index": 62, "event_id": 14, "x": 0, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_014_p0"}]}, {"event_index": 63, "event_id": 14, "x": 0, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_014_p0"}]}, {"event_index": 64, "event_id": 40, "x": 19, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 123}], "func_name": "run_event_064_id_040_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_064_id_040_p1"}]}, {"event_index": 65, "event_id": 40, "x": 20, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 123}], "func_name": "run_event_065_id_040_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_040_p1"}]}, {"event_index": 66, "event_id": 40, "x": 22, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 123}], "func_name": "run_event_066_id_040_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_040_p1"}]}, {"event_index": 67, "event_id": 25, "x": 61, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_067_id_025_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_067_id_025_p1"}]}, {"event_index": 68, "event_id": 25, "x": 60, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_068_id_025_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_025_p1"}]}, {"event_index": 69, "event_id": 25, "x": 59, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_069_id_025_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_025_p1"}]}, {"event_index": 70, "event_id": 60, "x": 63, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_070_id_060_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_060_p1"}]}, {"event_index": 71, "event_id": 60, "x": 63, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_071_id_060_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_060_p1"}]}, {"event_index": 72, "event_id": 56, "x": 61, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_072_id_056_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_056_p1"}]}, {"event_index": 73, "event_id": 56, "x": 60, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_073_id_056_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_056_p1"}]}, {"event_index": 74, "event_id": 56, "x": 59, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_074_id_056_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_056_p1"}]}, {"event_index": 75, "event_id": 17, "x": 60, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_017_p0"}]}, {"event_index": 76, "event_id": 17, "x": 62, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_017_p0"}]}, {"event_index": 77, "event_id": 17, "x": 63, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_017_p0"}]}, {"event_index": 78, "event_id": 17, "x": 63, "y": 53, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_017_p0"}]}, {"event_index": 79, "event_id": 17, "x": 63, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_079_id_017_p0"}]}, {"event_index": 80, "event_id": 17, "x": 60, "y": 48, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_080_id_017_p0"}]}, {"event_index": 81, "event_id": 83, "x": 64, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_081_id_083_p0"}]}, {"event_index": 82, "event_id": 83, "x": 64, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_083_p0"}]}, {"event_index": 83, "event_id": 83, "x": 64, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_083_id_083_p0"}]}, {"event_index": 84, "event_id": 83, "x": 64, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_084_id_083_p0"}]}, {"event_index": 85, "event_id": 1, "x": 3, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_085_id_001_p0"}]}, {"event_index": 86, "event_id": 1, "x": 30, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 474}], "func_name": "run_event_086_id_001_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_086_id_001_p1"}]}]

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
	await EventDirector.call_map_event(98, 1)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)
	await EventDirector.call_map_event(73, 1)

func run_intro_p3() -> void:
	ScreenFX.set_screen_tint(1, 72, 152, 80)

func run_event_000_id_000_p0() -> void:
	await MenuStack.show_message("There's a desk calendar\nhere. Will you examine it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("It indicates that a 'grease\ninsertion\" was scheduled\nyesterday for 'K.F.B.B.U.P.\n6000\"", 0)
			return
		_:
			pass

func run_event_001_id_005_p0() -> void:
	pass

func run_event_001_id_005_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	GameRegistry.revive_and_restore_party()

func run_event_002_id_006_p0() -> void:
	await EventDirector.call_map_event(15, 3)

func run_event_002_id_006_p1() -> void:
	await MenuStack.show_message("Scurvy:\n  I'll go check it out,\nMolder.", 0)
	await EventDirector.move_active_event_to(Vector2i(44, 58), 16)
	await EventDirector.move_active_event_to(Vector2i(44, 57), 16)
	await EventDirector.move_active_event_to(Vector2i(52, 57), 16)
	await EventDirector.call_map_event(6, 4)

func run_event_002_id_006_p2() -> void:
	await MenuStack.show_message("Scurvy:\n  I believe I've found the\nsource of the contamina-\ntion. It looks as if some-\none deliberately spilled a\nhighly toxic grease outside\nQ.C.", 0)

func run_event_002_id_006_p3() -> void:
	pass

func run_event_003_id_007_p0() -> void:
	pass

func run_event_003_id_007_p1() -> void:
	await MenuStack.show_message("half-a-Craig:\n   Hey Tim, I'm good at\ncleaning up grease.\nLet me get that for you.", 0)
	await PartyCaterpillar.move_party_to(Vector2i(56, 50))
	await PartyCaterpillar.move_party_to(Vector2i(53, 50))
	PartyCaterpillar.set_leader_facing(1)
	GameRegistry.remove_party_member(4)
	GameRegistry.set_switch(159, true)
	await EventDirector.call_map_event(29, 2)

func run_event_003_id_007_p2() -> void:
	pass

func run_event_004_id_008_p0() -> void:
	pass

func run_event_004_id_008_p1() -> void:
	await EventDirector.call_map_event(7, 2)

func run_event_004_id_008_p2() -> void:
	pass

func run_event_005_id_009_p0() -> void:
	pass

func run_event_005_id_009_p1() -> void:
	await EventDirector.call_map_event(21, 1)

func run_event_005_id_009_p2() -> void:
	pass

func run_event_006_id_012_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(43, 52), 0)

func run_event_007_id_013_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(43, 56), 0)

func run_event_008_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 50), 0)

func run_event_009_id_015_p0() -> void:
	AudioDirector.play_bgm(24)
	await ScreenFX.wait_psx_frames(5)
	await MenuStack.show_message("Tim:\n  OH NO! We're being pulled\nin!", 0)
	AudioDirector.play_sfx(5, 10)
	await PartyCaterpillar.move_party_to(Vector2i(38, 58))
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	AudioDirector.play_sfx(5, 10)
	await PartyCaterpillar.move_party_to(Vector2i(38, 60))
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	AudioDirector.play_sfx(5, 10)
	await PartyCaterpillar.move_party_to(Vector2i(38, 61))
	EventDirector.reset_camera()
	AudioDirector.play_sfx(36, 10)
	PartyCaterpillar.set_hero_visible(false)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(7, 8)
	GameRegistry.set_switch(182, true)
	GameRegistry.set_switch(126, true)
	GameRegistry.add_item(83, -1)
	await GameMain.change_map(1, Vector2i(22, 51), 2)

func run_event_009_id_015_p1() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Molder:\n   I knew it! The creation\nof this device has caused\nsmall holes in space-time!\nAnd here's the proof.\n\nWhy is Scurvy never here to\nsee these things?!", 0)
	AudioDirector.play_sfx(26, 13)
	await EventDirector.move_active_event_to(Vector2i(47, 57), 16)
	GameRegistry.set_switch(209, true)
	GameRegistry.set_switch(214, false)
	await EventDirector.call_map_event(15, 7)

func run_event_009_id_015_p2() -> void:
	await MenuStack.show_message("Molder:\n  Hmmm...   who could have\nthe key?", 0)

func run_event_009_id_015_p3() -> void:
	await MenuStack.show_message("Molder:\n   What do you have there?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Show Drawing.", "Don't show it."])
	match _branch_0:
		0:
			await ScreenFX.wait_psx_frames(10)
			await MenuStack.show_message("Molder:\n  Hmmm.  It looks like some\nkind of ball-bearing.", 0)
			await MenuStack.show_message("James:\n   Duh.", 0)
			await MenuStack.show_message("Tim:\n   Yeah.  I could have told\nyou that.", 0)
			await MenuStack.show_message("James:\n   But what could be so\nspecial about this one ball\nbearing?", 0)
			await MenuStack.show_message("Tim:\n   K.F.B.B.U.P.  I wonder\nwhat that stands for.", 0)
			await EventDirector.move_active_event_to(Vector2i(38, 57), 0)
			EventDirector.set_active_event_dir(0)
			await ScreenFX.wait_psx_frames(10)
			EventDirector.set_active_event_dir(1)
			await MenuStack.show_message("Molder:\n   We might be able to find\nout if we could just get\ninto this file cabinet.\nUnfortunately, it's locked.\nDo you know someone who\nmight have a key?", 0)
			GameRegistry.add_item(23, -1)
			GameRegistry.set_switch(214, true)
			await EventDirector.move_active_event_to(Vector2i(40, 57), 0)
			await EventDirector.move_active_event_to(Vector2i(40, 58), 0)
			EventDirector.set_active_event_dir(0)
			return
		_:
			pass

func run_event_009_id_015_p4() -> void:
	await MenuStack.show_message("Molder:\n  You should help Scurvy in\nthe SPINDLE LAB. I'm going\nto stay here and watch for\nspace-time anomalies.\n\nAvoid the toxic grease\nspill outside Q.C. It's the\nsource of the contamination", 0)
	AudioDirector.play_bgm(8)

func run_event_009_id_015_p5() -> void:
	await MenuStack.show_message("Molder:\n  I found a desk calendar\nthat had something sched-\nuled for yesterday called:\n   'Grease Insertion for\n     K.F.B.B.U.P. 6000\"\nWhatever that means...\n\n\nThere might be some helpful\ninformation in the SPINDLE\nLAB.", 0)
	GameRegistry.set_switch(127, true)
	await EventDirector.call_map_event(6, 3)

func run_event_009_id_015_p6() -> void:
	pass

func run_event_010_id_016_p0() -> void:
	await MenuStack.show_message("Enter the GREASE ROOM?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(63, 10)
			await GameMain.change_map(12, Vector2i(20, 56), 0)
			return
		_:
			pass

func run_event_011_id_018_p0() -> void:
	pass

func run_event_011_id_018_p1() -> void:
	await EventDirector.call_map_event(7, 2)

func run_event_011_id_018_p2() -> void:
	await EventDirector.call_map_event(32, 1)

func run_event_012_id_019_p0() -> void:
	pass

func run_event_012_id_019_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)
	await EventDirector.call_map_event(32, 1)

func run_event_013_id_020_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(22, 30), 0)

func run_event_014_id_021_p0() -> void:
	pass

func run_event_014_id_021_p1() -> void:
	AudioDirector.play_sfx(54, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p2.png", 2)
	await EventDirector.move_active_event_to(Vector2i(38, 64), 0)
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.move_active_event_to(Vector2i(25, 64), 16)
	await EventDirector.call_map_event(21, 5)

func run_event_014_id_021_p2() -> void:
	GameRegistry.set_switch(327, true)
	await EventDirector.call_map_event(21, 4)

func run_event_014_id_021_p3() -> void:
	AudioDirector.play_bgm(0)
	AudioDirector.play_sfx(8, 2)
	AudioDirector.play_bgm(15)
	PartyCaterpillar.set_leader_facing(2)
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.call_map_event(15, 6)

func run_event_014_id_021_p4() -> void:
	await ScreenFX.fade_screen_tint(1, 32, 112, 40)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(5, 16)
	await ScreenFX.flash_screen()
	EventDirector.set_active_event_gfx("map_object", 35, "obj_23_p1.png", 1)
	await ScreenFX.wait_psx_frames(15)
	AudioDirector.play_sfx(17, 12)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(17, 9)
	await ScreenFX.flash_screen()
	EventDirector.set_active_event_gfx("map_object", 35, "obj_23_p1.png", 1)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(17, 12)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(17, 9)
	await ScreenFX.flash_screen()
	EventDirector.set_active_event_gfx("map_object", 35, "obj_23_p1.png", 1)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(17, 12)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(17, 9)
	await ScreenFX.flash_screen()
	EventDirector.set_active_event_gfx("map_object", 35, "obj_23_p1.png", 1)
	AudioDirector.play_sfx(17, 12)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.fade_screen_tint(1, 72, 152, 80)
	await MenuStack.show_message("James:\n   Wow! A WORMHOLE!\n\nTim:\n   How do you know?\n\nJames:\n   Trust me. I know a worm-\nhole when I see one. And\nthat's a wormhole.\n\n\nColby:\n    What's a wormhole?", 0)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(372, true)

func run_event_015_id_022_p0() -> void:
	pass

func run_event_015_id_022_p1() -> void:
	await EventDirector.call_map_event(7, 2)

func run_event_015_id_022_p2() -> void:
	await EventDirector.call_map_event(32, 1)

func run_event_016_id_023_p0() -> void:
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_017_id_024_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(20, 52), 0)

func run_event_018_id_025_p0() -> void:
	pass

func run_event_018_id_025_p1() -> void:
	await EventDirector.call_map_event(32, 1)

func run_event_019_id_027_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(14, Vector2i(31, 59), 0)

func run_event_019_id_027_p1() -> void:
	await EventDirector.call_map_event(23, 1)

func run_event_020_id_029_p0() -> void:
	GameRegistry.add_hero_by_id(4)
	await MenuStack.show_message("Tim:\n   Wow! Great job Craig -\ner - half-a-Craig...", 0)
	GameRegistry.revive_and_restore_party()
	await MenuStack.show_message("  ...But we shouldn't have\nshook hands.", 0)

func run_event_020_id_029_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 50), 16)
	await EventDirector.move_active_event_to(Vector2i(56, 50), 16)
	GameRegistry.set_switch(160, true)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(29, 11)

func run_event_020_id_029_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 48), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(46, 2)

func run_event_020_id_029_p3() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 49), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(45, 2)

func run_event_020_id_029_p4() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 50), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(44, 2)

func run_event_020_id_029_p5() -> void:
	await EventDirector.move_active_event_to(Vector2i(61, 50), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(43, 2)

func run_event_020_id_029_p6() -> void:
	await EventDirector.move_active_event_to(Vector2i(60, 50), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(42, 2)

func run_event_020_id_029_p7() -> void:
	await EventDirector.move_active_event_to(Vector2i(59, 50), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(41, 2)

func run_event_020_id_029_p8() -> void:
	await EventDirector.move_active_event_to(Vector2i(58, 50), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(33, 2)

func run_event_020_id_029_p9() -> void:
	await ScreenFX.flash_screen()
	await EventDirector.move_active_event_to(Vector2i(57, 50), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(31, 3)

func run_event_020_id_029_p10() -> void:
	pass

func run_event_021_id_030_p0() -> void:
	pass

func run_event_022_id_031_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(29, 3)

func run_event_022_id_031_p1() -> void:
	await EventDirector.call_map_event(7, 2)

func run_event_022_id_031_p2() -> void:
	await EventDirector.call_map_event(32, 1)

func run_event_023_id_032_p0() -> void:
	pass

func run_event_023_id_032_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(3, 1)
	GameRegistry.revive_and_restore_party()

func run_event_024_id_033_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(29, 4)

func run_event_024_id_033_p1() -> void:
	await EventDirector.call_map_event(32, 1)

func run_event_025_id_034_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(7, 59))
	EventDirector.reset_camera()
	PartyCaterpillar.set_hero_visible(true)
	GameRegistry.set_switch(161, false)

func run_event_025_id_034_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(5, 59))
	EventDirector.reset_camera()
	PartyCaterpillar.set_hero_visible(true)
	GameRegistry.set_switch(161, true)

func run_event_026_id_035_p0() -> void:
	await MenuStack.show_message("Tim:\n  Whoa! I feel kinda funny.", 0)
	GameRegistry.revive_and_restore_party()

func run_event_026_id_035_p1() -> void:
	AudioDirector.play_sfx(78, 11)
	await MenuStack.show_message("Jumbo-Roll:\n  WHO DISTURBS MY SLUMBER!?", 0)
	await EventDirector.move_active_event_to(Vector2i(3, 59), 16)
	await MenuStack.run_battle([30], 30, false)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.add_item(32, 1)
	await EventDirector.call_map_event(35, 3)

func run_event_026_id_035_p2() -> void:
	pass

func run_event_027_id_036_p0() -> void:
	pass

func run_event_027_id_036_p1() -> void:
	await MenuStack.show_message("You found a bucket full of\na strange liquid.\n  Will you drink it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(12, 10)
			await ScreenFX.wait_psx_frames(4)
			AudioDirector.play_sfx(65, 10)
			PartyCaterpillar.set_hero_gfx(1, 30, 0)
			GameRegistry.revive_and_restore_party()
			await MenuStack.show_message("Don't worry. The effects\nwill wear off eventually.", 0)
			return
		_:
			pass

func run_event_028_id_037_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(25, 15)
	match _branch_0:
		0:
			await MenuStack.show_message("You found:\n         GREASE!!", 0)
			await MenuStack.run_battle([6, 6, 6], 2, false)
			return
		1:
			await MenuStack.show_message("You found:\n         GREASE!!", 0)
			await MenuStack.run_battle([7, 7], 2, false)
			await MenuStack.show_message("...And a new Dust Mop Head!", 0)
			AudioDirector.play_sfx(46, 10)
			GameRegistry.add_item(123, 1)
			return
		_:
			AudioDirector.play_sfx(46, 10)
			await MenuStack.show_message("You found:\n    A new Dust Mop Head!", 0)
			GameRegistry.add_item(123, 1)

func run_event_029_id_038_p0() -> void:
	pass

func run_event_029_id_038_p1() -> void:
	await EventDirector.call_map_event(37, 1)

func run_event_030_id_041_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(29, 5)

func run_event_030_id_041_p1() -> void:
	pass

func run_event_031_id_042_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(29, 6)

func run_event_031_id_042_p1() -> void:
	pass

func run_event_032_id_043_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(29, 7)

func run_event_032_id_043_p1() -> void:
	pass

func run_event_033_id_044_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(29, 8)

func run_event_033_id_044_p1() -> void:
	pass

func run_event_034_id_045_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(29, 9)

func run_event_034_id_045_p1() -> void:
	pass

func run_event_035_id_046_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(29, 10)

func run_event_035_id_046_p1() -> void:
	pass

func run_event_036_id_067_p0() -> void:
	pass

func run_event_036_id_067_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_037_id_070_p0() -> void:
	pass

func run_event_037_id_070_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_038_id_071_p0() -> void:
	pass

func run_event_038_id_071_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_039_id_072_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(163, true)
	await GameMain.change_map(14, Vector2i(62, 59), 0)

func run_event_040_id_073_p0() -> void:
	await MenuStack.show_message("\n       QUALITY CONTROL", 4)
	GameRegistry.set_switch(161, false)

func run_event_041_id_075_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(11, Vector2i(27, 47), 0)

func run_event_042_id_079_p0() -> void:
	await EventDirector.call_map_event(79, 1)

func run_event_042_id_079_p1() -> void:
	await MenuStack.show_message("Matt:\n  Well, Tim, Tim, Tim, I\ncan see that our splicing\nDNA hasn't benefited you at\nall. Oh well, no matter,\nlet me expain it to you...\nIt sounds like this\n'Keen- Fine Ball-bearing\nof Ultimate Precision\" is a\nvery strange object indeed.\nIt's based on 'extradimen-\nsional topography\", which\nis a theory that deals with\n5th dimensional objects.\nPut simply, the 'Keen- Fine\nBall-bearing of Ultimate\nPrecision\" is a googleplex-\nahedron - an object posses-\nsing a googleplex of sides\nor facets. Since our uni-\nverse contains less than\nhalf that amount of parti-\ncles, such an object could\nnever exist in our slice of\nspace-time. Instead it oc-\ncupies multiple dimensions\nsimultaneously. In essense\nit is the smoothest object\nin the universe! So smooth\nin fact that it is able to\nslip through holes in\nspace-time and even create\nbaby universes.\nIt's THAT smooth!\n   Is that a sufficient\nexplanation?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Tim:\n   Oh Matt, your wisdom is\nbeyond comprehension.\nMatt:\n   No, no brother Shepherd,\nI am but your humble slave.", 0)
			AudioDirector.play_sfx(58, 8)
			AudioDirector.play_bgm(8)
			await MenuStack.show_message("James:\n   So what did he say?\n\nTim:\n   He basically said that\nthe KEEN-FINE BALL-BEARING\nof ULTIMATE PRECISION is so\nprecise, it can't exist in\nthis universe.\nColby:\n   What about the wormhole?\n\nTim:\n   I guess it was like a\nhole cut in space-time -\nJames:\n   - as a result of the\nspin-test!\nCraig:\n   YEAH!\n\nTim:\n  So, we must have 'fallen\"\ninto another dimention. An\nalternate NSK!\n\n\nColby:\n   Bizzaro NSK!\n\nJames:\n   NETHER-NSK!\n\nCraig:\n   YEAH!", 0)
			await MenuStack.show_message("Tim:\n   I hope we don't have to\ngo there again.", 0)
			GameRegistry.set_switch(194, true)
			return
		_:
			await EventDirector.call_map_event(79, 3)

func run_event_042_id_079_p2() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Save steps?", "Call Matt Olsen"])
	match _branch_0:
		0:
			await MenuStack.open_save_menu()
			return
		_:
			await ScreenFX.wait_psx_frames(20)
			AudioDirector.play_sfx(40, 9)
			await ScreenFX.wait_psx_frames(20)
			AudioDirector.play_sfx(40, 9)
			AudioDirector.play_bgm(26)
			await MenuStack.show_message("Matt:\n   Hello?\n\nTim:\n   Hey Matt, this is Tim.\n\nMatt:\n   Hi, Tim! What can I do\nfor ya.\nTim:\n   I was hoping you could\nexplain some strange things\nhappening to us at NSK.\n\n\nMatt:\n   OK. Like what?\n\nTim:\n   Well, it's like this ...", 0)
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			AudioDirector.set_bgm_tempo_index(20)
			await ScreenFX.wait_psx_frames(70)
			AudioDirector.set_bgm_tempo_index(10)
			await ScreenFX.fade_screen_tint(7, 72, 152, 80)
			ScreenFX.set_screen_tint(6, 128, 128, 128)
			GameRegistry.set_switch(20, true)
			await EventDirector.call_map_event(79, 3)

func run_event_042_id_079_p3() -> void:
	await MenuStack.show_message("Save steps?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.open_save_menu()
			return
		_:
			pass

func run_event_043_id_081_p0() -> void:
	pass

func run_event_043_id_081_p1() -> void:
	await PartyCaterpillar.move_party_to(Vector2i(38, 57))
	PartyCaterpillar.set_leader_facing(2)
	await MenuStack.show_message("Tim:\n   Whoa! What the heck!?\n\nJames:\n   That was wierd.\n\nTim:\n   I can only think of one\nperson who might be able to\nexplain to us what just\nhappened.\n\nColby, James, Tim:\n\n        MATT OLSEN!!\nColby:\n   Let's call him. There's\na phone over there.", 0)

func run_event_043_id_081_p2() -> void:
	pass

func run_event_044_id_083_p0() -> void:
	await GameMain.change_map(6, Vector2i(1, 50), 0)

func run_event_045_id_088_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(60, 52), 0)

func run_event_045_id_088_p1() -> void:
	await MenuStack.show_message("The floor outside this door\nis impassable.", 0)

func run_event_046_id_089_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(51, 52), 0)

func run_event_047_id_090_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(51, 56), 0)

func run_event_048_id_091_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(60, 56), 0)

func run_event_049_id_092_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(2, Vector2i(1, 42), 0)

func run_event_049_id_092_p1() -> void:
	await MenuStack.show_message("Unlock shortcut to the\nCAFETERIA?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(63, 10)
			GameRegistry.set_switch(246, true)
			await GameMain.change_map(2, Vector2i(1, 42), 0)
			return
		_:
			pass

func run_event_050_id_094_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(10, 56), 0)

func run_event_051_id_095_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(10, 52), 0)

func run_event_052_id_098_p0() -> void:
	await PartyCaterpillar.move_party_to(Vector2i(62, 49))
	await PartyCaterpillar.move_party_to(Vector2i(64, 49))
	await GameMain.change_map(6, Vector2i(0, 49), 0)

func run_event_053_id_099_p0() -> void:
	pass

func run_event_054_id_016_p0() -> void:
	pass

func run_event_054_id_016_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("AH-HAH!  In this drawer\nthere is a binder with the\ninitils 'K.F.B.B.U.P.\" on\nthe cover.  This should\nshed some light on things.", 0)
	await MenuStack.show_message("James:\n   What did you find, Tim?", 0)
	await MenuStack.show_message("Tim:\n   It says in here that\nK.F.B.B.U.P. stands for\n'KEEN-FINE BALL-BEARING of\nULTIMATE PRECISION\". Wow!\nCool!", 0)
	await MenuStack.show_message("Colby:\n   Sounds like something I\nwould make up.", 0)
	await MenuStack.show_message("James:\n   What else does it say?", 0)
	await MenuStack.show_message("Tim:\n   Well, it's mostly a lot\nof technical stuff.  There\nis a sort of log here\nthough.  According to this\nthe final testing was\nscheduled for yesterday.", 0)
	PartyCaterpillar.set_leader_facing(1)
	await MenuStack.show_message("Molder:\n   The 'SPIN TEST\"!", 0)
	PartyCaterpillar.set_leader_facing(0)
	await MenuStack.show_message("Tim:\n   There's quite a long\nentry here.  Would you like\nme to read it?", 0)
	await MenuStack.show_message("James:\n   Sure.", 0)
	await MenuStack.show_message("Tim:\n   OK. It says...", 0)
	AudioDirector.play_bgm(27)
	await ScreenFX.fade_screen_tint(7, 48, 48, 48)
	await MenuStack.show_message("   'About one year ago some\ndocuments surfaced in Italy\ndating from the 15th cen-\ntury. They outlined a pro-\ncedure to create a device\nof ultimate precision. The\nfirst ball-bearing!\n   'Despite their age, the\nplans were far more ad-\nvanced than any current\ndesigns. However, It ap-\npears that the scientist\nresponsible for these ino-\nvations was never able to\nactually complete the con-\nstruction of the device. He\nmysteriously vanished one\nday, never to return. His\nname was Milo Grimbaldi.\n   'An attempt is now being\nmade to finish the task\nGrimbaldi set out to accom-\nplish: To create a ball-\nbearing of ultimate preci-\nsion. But if all goes well,\nit will be even more 'keen\"\nand 'fine.\"", 3)
	await ScreenFX.fade_screen_tint(7, 128, 128, 128)
	AudioDirector.play_bgm(8)
	await MenuStack.show_message("Tim:\n   That's all I can read.\nThe rest looks like it's\nwritten in Japanese.", 0)
	GameRegistry.set_switch(128, true)
	await EventDirector.call_map_event(21, 2)

func run_event_055_id_029_p0() -> void:
	pass

func run_event_055_id_029_p1() -> void:
	AudioDirector.play_sfx(51, 6)

func run_event_056_id_000_p0() -> void:
	pass

func run_event_056_id_000_p1() -> void:
	AudioDirector.play_sfx(61, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p2.png", 2)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found:\n   Duane's Cowboy Boots!\n\n  They are quite heavy,\nand there are two strange-\nlooking holes in the left\nheel...", 0)
	GameRegistry.set_switch(247, true)
	await EventDirector.call_map_event(35, 2)

func run_event_057_id_072_p0() -> void:
	pass

func run_event_057_id_072_p1() -> void:
	await MenuStack.show_message("You found:  Cheetos", 0)
	AudioDirector.play_sfx(30, 13)
	GameRegistry.add_item(37, 1)

func run_event_058_id_016_p0() -> void:
	pass

func run_event_058_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found a crappy old,\nbarely usable Dust Mop!", 0)
	GameRegistry.add_item(109, 1)

func run_event_059_id_002_p0() -> void:
	pass

func run_event_059_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(368, true)

func run_event_060_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 50), 0)

func run_event_061_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 50), 0)

func run_event_062_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 50), 0)

func run_event_063_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 50), 0)

func run_event_064_id_040_p0() -> void:
	pass

func run_event_064_id_040_p1() -> void:
	await EventDirector.call_map_event(37, 1)

func run_event_065_id_040_p0() -> void:
	pass

func run_event_065_id_040_p1() -> void:
	await EventDirector.call_map_event(37, 1)

func run_event_066_id_040_p0() -> void:
	pass

func run_event_066_id_040_p1() -> void:
	await EventDirector.call_map_event(37, 1)

func run_event_067_id_025_p0() -> void:
	pass

func run_event_067_id_025_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_068_id_025_p0() -> void:
	pass

func run_event_068_id_025_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_069_id_025_p0() -> void:
	pass

func run_event_069_id_025_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_070_id_060_p0() -> void:
	pass

func run_event_070_id_060_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_071_id_060_p0() -> void:
	pass

func run_event_071_id_060_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_072_id_056_p0() -> void:
	pass

func run_event_072_id_056_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	GameRegistry.revive_and_restore_party()

func run_event_073_id_056_p0() -> void:
	pass

func run_event_073_id_056_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	GameRegistry.revive_and_restore_party()

func run_event_074_id_056_p0() -> void:
	pass

func run_event_074_id_056_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	GameRegistry.revive_and_restore_party()

func run_event_075_id_017_p0() -> void:
	pass

func run_event_076_id_017_p0() -> void:
	pass

func run_event_077_id_017_p0() -> void:
	pass

func run_event_078_id_017_p0() -> void:
	pass

func run_event_079_id_017_p0() -> void:
	pass

func run_event_080_id_017_p0() -> void:
	pass

func run_event_081_id_083_p0() -> void:
	await GameMain.change_map(6, Vector2i(1, 50), 0)

func run_event_082_id_083_p0() -> void:
	await GameMain.change_map(6, Vector2i(1, 50), 0)

func run_event_083_id_083_p0() -> void:
	await GameMain.change_map(6, Vector2i(1, 50), 0)

func run_event_084_id_083_p0() -> void:
	await GameMain.change_map(6, Vector2i(1, 50), 0)

func run_event_085_id_001_p0() -> void:
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_086_id_001_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(14, Vector2i(31, 59), 0)

func run_event_086_id_001_p1() -> void:
	await EventDirector.call_map_event(23, 1)
