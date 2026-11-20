extends Node2D
## Generated PS1 RPG Maker map script for Map 04: Filter room

@export var map_id: int = 4
@export var map_name: String = "Filter room"
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 6
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 4, "map_name": "Filter room", "rate": 27, "battle_bg_id": 0, "monster_ids": [7, 36, 6, 8, 25, 11], "monster_names": ["Blue Polyrex", "HUDDLE!", "ChevronGreen", "Beard-Wraith", "The 'NOISE\"", "Mutant NSKer"], "raw": [27, 0, 0, 0, 0, 0, 0, 0, 7, 55, 36, 6, 8, 25, 11, 0, 0, 0, 0, 0, 0, 3, 29, 48, 8, 4, 6, 24, 0, 0, 0, 0, 0, 0, 3, 20, 50, 9, 3, 24, 6, 0, 0, 0, 0, 0, 0, 3, 47, 30, 1, 7, 7, 0, 0, 0, 0, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "hero_not_in_party", "hero_id": 1}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 170}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "switch_on", "switch_id": 44}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [{"type": "switch_on", "switch_id": 45}], "func_name": "run_intro_p3"}, {"page_index": 4, "conditions": [{"type": "switch_on", "switch_id": 46}], "func_name": "run_intro_p4"}, {"page_index": 5, "conditions": [], "func_name": "run_intro_p5"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 59, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}, {"type": "has_item", "item_id": 25}], "func_name": "run_event_000_id_000_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_000_id_000_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p3"}]}, {"event_index": 1, "event_id": 1, "x": 42, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}, {"type": "has_item", "item_id": 28}], "func_name": "run_event_001_id_001_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_001_id_001_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p3"}]}, {"event_index": 2, "event_id": 2, "x": 32, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}, {"type": "has_item", "item_id": 27}], "func_name": "run_event_002_id_002_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_002_id_002_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p3"}]}, {"event_index": 3, "event_id": 3, "x": 62, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}, {"type": "has_item", "item_id": 26}], "func_name": "run_event_003_id_003_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_003_id_003_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p4"}]}, {"event_index": 4, "event_id": 4, "x": 63, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_not_in_party", "hero_id": 1}], "func_name": "run_event_004_id_004_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 33}, {"type": "switch_on", "switch_id": 264}], "func_name": "run_event_004_id_004_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 264}, {"type": "has_item", "item_id": 33}], "func_name": "run_event_004_id_004_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "not_has_item", "item_id": 33}, {"type": "switch_on", "switch_id": 264}], "func_name": "run_event_004_id_004_p4"}, {"page_index": 5, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p5"}]}, {"event_index": 5, "event_id": 5, "x": 61, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 324}], "func_name": "run_event_005_id_005_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p1"}]}, {"event_index": 6, "event_id": 6, "x": 28, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p0"}]}, {"event_index": 7, "event_id": 7, "x": 25, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 302}], "func_name": "run_event_007_id_007_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p1"}]}, {"event_index": 8, "event_id": 8, "x": 60, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 302}], "func_name": "run_event_008_id_008_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p1"}]}, {"event_index": 9, "event_id": 9, "x": 24, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 43}], "func_name": "run_event_009_id_009_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "has_item", "item_id": 27}], "func_name": "run_event_009_id_009_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 68, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 26, "conditions": [], "func_name": "run_event_009_id_009_p2"}]}, {"event_index": 10, "event_id": 10, "x": 20, "y": 0, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p0"}]}, {"event_index": 11, "event_id": 11, "x": 31, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p0"}]}, {"event_index": 12, "event_id": 12, "x": 18, "y": 0, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_012_p0"}]}, {"event_index": 13, "event_id": 14, "x": 51, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_014_p0"}]}, {"event_index": 14, "event_id": 15, "x": 18, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 301}], "func_name": "run_event_014_id_015_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_015_p1"}]}, {"event_index": 15, "event_id": 16, "x": 52, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 301}], "func_name": "run_event_015_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_016_p1"}]}, {"event_index": 16, "event_id": 17, "x": 44, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_017_p0"}]}, {"event_index": 17, "event_id": 18, "x": 50, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_018_p0"}]}, {"event_index": 18, "event_id": 19, "x": 51, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_018_id_019_p0"}]}, {"event_index": 19, "event_id": 20, "x": 45, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 303}], "func_name": "run_event_019_id_020_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_019_id_020_p1"}]}, {"event_index": 20, "event_id": 21, "x": 35, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_021_p0"}]}, {"event_index": 21, "event_id": 22, "x": 22, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_022_p0"}]}, {"event_index": 22, "event_id": 23, "x": 10, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 303}], "func_name": "run_event_022_id_023_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_022_id_023_p1"}]}, {"event_index": 23, "event_id": 24, "x": 4, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 304}], "func_name": "run_event_023_id_024_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_024_p1"}]}, {"event_index": 24, "event_id": 35, "x": 34, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 304}], "func_name": "run_event_024_id_035_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_035_p1"}]}, {"event_index": 25, "event_id": 42, "x": 32, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_042_p0"}]}, {"event_index": 26, "event_id": 43, "x": 32, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 325}], "func_name": "run_event_026_id_043_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_043_p1"}]}, {"event_index": 27, "event_id": 44, "x": 32, "y": 64, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 126, "sprite_file": "obj_7E_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 325}], "func_name": "run_event_027_id_044_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_044_p1"}]}, {"event_index": 28, "event_id": 45, "x": 60, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 63, "sprite_file": "obj_3F_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_045_p0"}]}, {"event_index": 29, "event_id": 46, "x": 62, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 111, "sprite_file": "obj_6F_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 264}], "func_name": "run_event_029_id_046_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 109, "sprite_file": "obj_6D_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_029_id_046_p1"}]}, {"event_index": 30, "event_id": 47, "x": 62, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_not_in_party", "hero_id": 1}, {"type": "hero_in_party", "hero_id": 5}, {"type": "has_item", "item_id": 54}], "func_name": "run_event_030_id_047_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 264}, {"type": "has_item", "item_id": 33}], "func_name": "run_event_030_id_047_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 264}], "func_name": "run_event_030_id_047_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_030_id_047_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_047_p4"}]}, {"event_index": 31, "event_id": 50, "x": 60, "y": 64, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 126, "sprite_file": "obj_7E_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 324}], "func_name": "run_event_031_id_050_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_050_p1"}]}, {"event_index": 32, "event_id": 51, "x": 60, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_051_p0"}]}, {"event_index": 33, "event_id": 53, "x": 33, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_053_p0"}]}, {"event_index": 34, "event_id": 58, "x": 23, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_058_p0"}]}, {"event_index": 35, "event_id": 59, "x": 26, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 32, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_035_id_059_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_035_id_059_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_059_p2"}]}, {"event_index": 36, "event_id": 60, "x": 22, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 98, "trigger_dir_mask": 96, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_060_p0"}]}, {"event_index": 37, "event_id": 61, "x": 1, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 350}], "func_name": "run_event_037_id_061_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [], "func_name": "run_event_037_id_061_p1"}]}, {"event_index": 38, "event_id": 62, "x": 5, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_062_p0"}]}, {"event_index": 39, "event_id": 63, "x": 22, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_063_p0"}]}, {"event_index": 40, "event_id": 64, "x": 1, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 351}], "func_name": "run_event_040_id_064_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [], "func_name": "run_event_040_id_064_p1"}]}, {"event_index": 41, "event_id": 65, "x": 15, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 352}], "func_name": "run_event_041_id_065_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [], "func_name": "run_event_041_id_065_p1"}]}, {"event_index": 42, "event_id": 67, "x": 5, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 32}], "func_name": "run_event_042_id_067_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 5, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 215}], "func_name": "run_event_042_id_067_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 36}], "func_name": "run_event_042_id_067_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 298}], "func_name": "run_event_042_id_067_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_067_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 39}], "func_name": "run_event_042_id_067_p5"}, {"page_index": 6, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_067_p6"}]}, {"event_index": 43, "event_id": 72, "x": 61, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 361}], "func_name": "run_event_043_id_072_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_event_043_id_072_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_043_id_072_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_043_id_072_p3"}]}, {"event_index": 44, "event_id": 73, "x": 51, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 362}], "func_name": "run_event_044_id_073_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_event_044_id_073_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 263}], "func_name": "run_event_044_id_073_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_073_p3"}]}, {"event_index": 45, "event_id": 74, "x": 27, "y": 52, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 90}], "func_name": "run_event_045_id_074_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 57, "sprite_file": "obj_39_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "switch_on", "switch_id": 28}], "func_name": "run_event_045_id_074_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_074_p2"}]}, {"event_index": 46, "event_id": 75, "x": 4, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 298}], "func_name": "run_event_046_id_075_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p3.png", "initial_facing": 1, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_075_p1"}]}, {"event_index": 47, "event_id": 76, "x": 13, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 33}], "func_name": "run_event_047_id_076_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_076_p1"}]}, {"event_index": 48, "event_id": 81, "x": 28, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 306}], "func_name": "run_event_048_id_081_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_048_id_081_p1"}]}, {"event_index": 49, "event_id": 85, "x": 22, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 305}], "func_name": "run_event_049_id_085_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_049_id_085_p1"}]}, {"event_index": 50, "event_id": 56, "x": 23, "y": 57, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 70}], "func_name": "run_event_050_id_056_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_050_id_056_p1"}]}, {"event_index": 51, "event_id": 67, "x": 6, "y": 34, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 222}], "func_name": "run_event_051_id_067_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_051_id_067_p1"}]}, {"event_index": 52, "event_id": 75, "x": 21, "y": 15, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 228}], "func_name": "run_event_052_id_075_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 87, "sprite_file": "obj_57_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_075_p1"}]}, {"event_index": 53, "event_id": 65, "x": 8, "y": 51, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 71}], "func_name": "run_event_053_id_065_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_065_p1"}]}, {"event_index": 54, "event_id": 72, "x": 28, "y": 51, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 46}], "func_name": "run_event_054_id_072_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54_p3.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_054_id_072_p1"}]}, {"event_index": 55, "event_id": 66, "x": 2, "y": 30, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 242}], "func_name": "run_event_055_id_066_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p3.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_066_p1"}]}, {"event_index": 56, "event_id": 10, "x": 2, "y": 6, "is_treasure": true, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 164}], "func_name": "run_event_056_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 77, "conditions": [], "func_name": "run_event_056_id_010_p1"}]}, {"event_index": 57, "event_id": 10, "x": 11, "y": 6, "is_treasure": true, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 23}], "func_name": "run_event_057_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 77, "conditions": [], "func_name": "run_event_057_id_010_p1"}]}, {"event_index": 58, "event_id": 10, "x": 16, "y": 6, "is_treasure": true, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 11}], "func_name": "run_event_058_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 77, "conditions": [], "func_name": "run_event_058_id_010_p1"}]}, {"event_index": 59, "event_id": 10, "x": 23, "y": 6, "is_treasure": true, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 226}], "func_name": "run_event_059_id_010_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 116, "sprite_file": "obj_74_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 77, "conditions": [], "func_name": "run_event_059_id_010_p1"}]}, {"event_index": 60, "event_id": 15, "x": 1, "y": 5, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 42}], "func_name": "run_event_060_id_015_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_015_p1"}]}, {"event_index": 61, "event_id": 11, "x": 52, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_061_id_011_p0"}]}, {"event_index": 62, "event_id": 55, "x": 22, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 305}], "func_name": "run_event_062_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_055_p1"}]}, {"event_index": 63, "event_id": 38, "x": 27, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 306}], "func_name": "run_event_063_id_038_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_063_id_038_p1"}]}, {"event_index": 64, "event_id": 38, "x": 28, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 306}], "func_name": "run_event_064_id_038_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_064_id_038_p1"}]}, {"event_index": 65, "event_id": 41, "x": 33, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 325}], "func_name": "run_event_065_id_041_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_065_id_041_p1"}]}, {"event_index": 66, "event_id": 53, "x": 32, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_053_p0"}]}, {"event_index": 67, "event_id": 17, "x": 60, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 324}], "func_name": "run_event_067_id_017_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_067_id_017_p1"}]}, {"event_index": 68, "event_id": 51, "x": 61, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_051_p0"}]}, {"event_index": 69, "event_id": 69, "x": 51, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_069_id_069_p0"}]}, {"event_index": 70, "event_id": 69, "x": 51, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_070_id_069_p0"}]}, {"event_index": 71, "event_id": 69, "x": 52, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_069_p0"}]}, {"event_index": 72, "event_id": 69, "x": 58, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_072_id_069_p0"}]}, {"event_index": 73, "event_id": 69, "x": 42, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_069_p0"}]}, {"event_index": 74, "event_id": 69, "x": 43, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_069_p0"}]}, {"event_index": 75, "event_id": 69, "x": 37, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_069_p0"}]}, {"event_index": 76, "event_id": 69, "x": 35, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_069_p0"}]}, {"event_index": 77, "event_id": 69, "x": 35, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_069_p0"}]}, {"event_index": 78, "event_id": 69, "x": 23, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_069_p0"}]}, {"event_index": 79, "event_id": 69, "x": 27, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_079_id_069_p0"}]}, {"event_index": 80, "event_id": 69, "x": 22, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_080_id_069_p0"}]}, {"event_index": 81, "event_id": 14, "x": 43, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_081_id_014_p0"}]}, {"event_index": 82, "event_id": 14, "x": 43, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_014_p0"}]}, {"event_index": 83, "event_id": 35, "x": 38, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 304}], "func_name": "run_event_083_id_035_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_083_id_035_p1"}]}, {"event_index": 84, "event_id": 21, "x": 38, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_084_id_021_p0"}]}, {"event_index": 85, "event_id": 21, "x": 39, "y": 54, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_085_id_021_p0"}]}, {"event_index": 86, "event_id": 21, "x": 35, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 304}], "func_name": "run_event_086_id_021_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_086_id_021_p1"}]}, {"event_index": 87, "event_id": 21, "x": 35, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 304}], "func_name": "run_event_087_id_021_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_087_id_021_p1"}]}, {"event_index": 88, "event_id": 57, "x": 23, "y": 55, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_088_id_057_p0"}]}, {"event_index": 89, "event_id": 57, "x": 23, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_089_id_057_p0"}]}, {"event_index": 90, "event_id": 124, "x": 42, "y": 58, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 24, "sprite_file": "obj_18.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_090_id_124_p0"}]}, {"event_index": 91, "event_id": 16, "x": 50, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 301}], "func_name": "run_event_091_id_016_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_091_id_016_p1"}]}, {"event_index": 92, "event_id": 8, "x": 57, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 302}], "func_name": "run_event_092_id_008_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_092_id_008_p1"}]}, {"event_index": 93, "event_id": 8, "x": 56, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 302}], "func_name": "run_event_093_id_008_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_093_id_008_p1"}]}, {"event_index": 94, "event_id": 8, "x": 56, "y": 57, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 302}], "func_name": "run_event_094_id_008_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 38, "sprite_file": "obj_26_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_094_id_008_p1"}]}]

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
	ScreenFX.set_screen_tint(1, 64, 144, 72)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 64, 144, 72)
	await EventDirector.call_map_event(67, 1)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(1, 64, 144, 72)
	GameRegistry.set_switch(44, false)
	await EventDirector.call_map_event(2, 1)

func run_intro_p3() -> void:
	ScreenFX.set_screen_tint(1, 64, 144, 72)
	GameRegistry.set_switch(45, false)
	await EventDirector.call_map_event(1, 1)

func run_intro_p4() -> void:
	ScreenFX.set_screen_tint(1, 64, 144, 72)
	GameRegistry.set_switch(46, false)
	await EventDirector.call_map_event(0, 1)

func run_intro_p5() -> void:
	ScreenFX.set_screen_tint(1, 64, 144, 72)

func run_event_000_id_000_p0() -> void:
	pass

func run_event_000_id_000_p1() -> void:
	await MenuStack.show_message("Warp to STORAGE ROOM?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(55, 8)
			EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
			await PartyCaterpillar.step_sequence(0, 1)
			EventDirector.reset_camera()
			PartyCaterpillar.set_hero_visible(false)
			AudioDirector.play_sfx(56, 8)
			EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
			await ScreenFX.wait_psx_frames(10)
			await GameMain.change_map(5, Vector2i(14, 31), 0)
			return
		_:
			pass

func run_event_000_id_000_p2() -> void:
	await MenuStack.show_message("This door won't open.\n\n\nIt has an emblem of a\nwet-mop.", 0)

func run_event_000_id_000_p3() -> void:
	await MenuStack.show_message("\n        FILTER ROOM", 4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 2)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, true)

func run_event_001_id_001_p0() -> void:
	pass

func run_event_001_id_001_p1() -> void:
	await MenuStack.show_message("Warp to SCREW MACHINE?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(55, 8)
			EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
			await PartyCaterpillar.step_sequence(0, 1)
			EventDirector.reset_camera()
			PartyCaterpillar.set_hero_visible(false)
			AudioDirector.play_sfx(56, 8)
			EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
			await ScreenFX.wait_psx_frames(10)
			await GameMain.change_map(8, Vector2i(54, 2), 0)
			return
		_:
			pass

func run_event_001_id_001_p2() -> void:
	await MenuStack.show_message("This door won't open.\n\n\nIt has an emblem of a\nbroom.", 0)

func run_event_001_id_001_p3() -> void:
	await MenuStack.show_message("\n        FILTER ROOM", 4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 2)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, true)

func run_event_002_id_002_p0() -> void:
	pass

func run_event_002_id_002_p1() -> void:
	await MenuStack.show_message("Warp to HEAT-TREAT?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(55, 8)
			EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
			await PartyCaterpillar.step_sequence(0, 1)
			EventDirector.reset_camera()
			PartyCaterpillar.set_hero_visible(false)
			AudioDirector.play_sfx(56, 8)
			EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
			await GameMain.change_map(9, Vector2i(11, 53), 0)
			return
		_:
			pass

func run_event_002_id_002_p2() -> void:
	await MenuStack.show_message("This door won't open.\n\n\nIt has an emblem of a\ndust pan.", 0)

func run_event_002_id_002_p3() -> void:
	await MenuStack.show_message("\n        FILTER ROOM", 4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 4)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, true)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	await MenuStack.show_message("Warp to GRIND?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(55, 8)
			EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
			await PartyCaterpillar.step_sequence(0, 1)
			EventDirector.reset_camera()
			PartyCaterpillar.set_hero_visible(false)
			AudioDirector.play_sfx(56, 8)
			EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
			await PartyCaterpillar.move_party_to(Vector2i(26, 56))
			await PartyCaterpillar.move_party_to(Vector2i(26, 51))
			EventDirector.reset_camera()
			PartyCaterpillar.set_leader_facing(2)
			await EventDirector.call_map_event(59, 1)
			return
		_:
			pass

func run_event_003_id_003_p2() -> void:
	await MenuStack.show_message("This door won't open.\n\n\nIt has an emblem of a\ndust-mop.", 0)

func run_event_003_id_003_p3() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 56), 16)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 3)
	AudioDirector.play_sfx(56, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)

func run_event_003_id_003_p4() -> void:
	await MenuStack.show_message("\n        FILTER ROOM", 4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 3)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, true)

func run_event_004_id_004_p0() -> void:
	pass

func run_event_004_id_004_p1() -> void:
	EventDirector.set_active_event_dir(3)
	await MenuStack.show_message("Cart:\n  Hey guys! Need a lift?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(4, 3)
			return
		_:
			await MenuStack.show_message("Cart:\n  I'll join you anyway.", 0)
			GameRegistry.add_hero_by_id(5)

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("Cart:\n  Hey guys! Need a lift?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await EventDirector.call_map_event(4, 3)
			return
		_:
			pass

func run_event_004_id_004_p3() -> void:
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
	GameRegistry.add_item(33, 1)
	GameRegistry.add_item(24, 1)

func run_event_004_id_004_p4() -> void:
	GameRegistry.add_hero_by_id(2)
	GameRegistry.add_hero_by_id(3)
	GameRegistry.add_hero_by_id(4)
	AudioDirector.adjust_bgm_speed(-10)

func run_event_004_id_004_p5() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	pass

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(44, false)
	GameRegistry.set_switch(45, false)
	GameRegistry.set_switch(46, false)
	GameRegistry.set_switch(126, false)
	await GameMain.change_map(10, Vector2i(4, 3), 0)

func run_event_007_id_007_p0() -> void:
	pass

func run_event_007_id_007_p1() -> void:
	AudioDirector.play_sfx(43, 14)
	PartyCaterpillar.apply_hero_effect(7)
	GameRegistry.revive_and_restore_party()

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(26, 5), 0)

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(26, 5), 0)

func run_event_009_id_009_p0() -> void:
	pass

func run_event_009_id_009_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(43, true)
	await EventDirector.call_map_event(9, 3)

func run_event_009_id_009_p2() -> void:
	AudioDirector.play_sfx(34, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(34, 12)
	await EventDirector.move_active_event_to(Vector2i(27, 52), 16)
	GameRegistry.set_switch(43, true)
	GameRegistry.set_switch(28, true)

func run_event_010_id_010_p0() -> void:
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

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	await GameMain.change_map(4, Vector2i(33, 52), 0)

func run_event_012_id_012_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(4, Vector2i(51, 53), 0)

func run_event_013_id_014_p0() -> void:
	pass

func run_event_014_id_015_p0() -> void:
	pass

func run_event_014_id_015_p1() -> void:
	await EventDirector.call_map_event(7, 1)

func run_event_015_id_016_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(19, 5), 0)

func run_event_015_id_016_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(19, 5), 0)

func run_event_016_id_017_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(11, 3), 0)

func run_event_017_id_018_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(17, 3), 0)

func run_event_018_id_019_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	await GameMain.change_map(4, Vector2i(18, 1), 0)

func run_event_019_id_020_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(10, 6), 0)

func run_event_019_id_020_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(10, 6), 0)

func run_event_020_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(3, 3), 0)

func run_event_021_id_022_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	await GameMain.change_map(5, Vector2i(1, 50), 0)

func run_event_022_id_023_p0() -> void:
	pass

func run_event_022_id_023_p1() -> void:
	await EventDirector.call_map_event(7, 1)

func run_event_023_id_024_p0() -> void:
	pass

func run_event_023_id_024_p1() -> void:
	await EventDirector.call_map_event(7, 1)

func run_event_024_id_035_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(3, 5), 0)

func run_event_024_id_035_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(3, 5), 0)

func run_event_025_id_042_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	await GameMain.change_map(4, Vector2i(32, 15), 0)

func run_event_026_id_043_p0() -> void:
	pass

func run_event_026_id_043_p1() -> void:
	pass

func run_event_027_id_044_p0() -> void:
	pass

func run_event_027_id_044_p1() -> void:
	pass

func run_event_028_id_045_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.open_save_menu()
			return
		_:
			pass

func run_event_029_id_046_p0() -> void:
	pass

func run_event_029_id_046_p1() -> void:
	pass

func run_event_030_id_047_p0() -> void:
	AudioDirector.play_sfx(3, 9)

func run_event_030_id_047_p1() -> void:
	await MenuStack.show_message("Cart:\n  Sorry guys, that passage\nis too small for me.", 0)
	var _branch_0: int = await MenuStack.show_choices(["Exit Jim's Cart", "Don't exit"])
	match _branch_0:
		0:
			GameRegistry.add_hero_by_id(1)
			GameRegistry.set_leader(1)
			GameRegistry.remove_party_member(5)
			GameRegistry.add_item(33, -1)
			GameRegistry.add_item(24, -1)
			await EventDirector.call_map_event(4, 2)
			return
		_:
			pass

func run_event_030_id_047_p2() -> void:
	await GameMain.change_map(2, Vector2i(61, 4), 0)

func run_event_030_id_047_p3() -> void:
	await MenuStack.show_message("Cart:\n I can smash open this gate\nbut that opening is much\ntoo small for me to fit\nthrough.", 0)
	AudioDirector.play_sfx(42, 10)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	AudioDirector.play_sfx(42, 11)
	PartyCaterpillar.set_leader_facing(3)
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_leader_facing(2)
	await ScreenFX.wait_psx_frames(5)
	await ScreenFX.fade_to_black()
	AudioDirector.play_sfx(11, 8)
	GameRegistry.set_switch(264, true)
	await EventDirector.call_map_event(46, 2)

func run_event_030_id_047_p4() -> void:
	await MenuStack.show_message("This gate is locked.", 0)

func run_event_031_id_050_p0() -> void:
	pass

func run_event_031_id_050_p1() -> void:
	pass

func run_event_032_id_051_p0() -> void:
	await GameMain.change_map(10, Vector2i(35, 3), 0)

func run_event_033_id_053_p0() -> void:
	await GameMain.change_map(10, Vector2i(10, 3), 0)

func run_event_034_id_058_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	await GameMain.change_map(5, Vector2i(2, 48), 0)

func run_event_035_id_059_p0() -> void:
	pass

func run_event_035_id_059_p1() -> void:
	await MenuStack.show_message("Step through door?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(55, 8)
			EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
			await PartyCaterpillar.step_sequence(0, 1)
			EventDirector.reset_camera()
			PartyCaterpillar.set_hero_visible(false)
			AudioDirector.play_sfx(56, 8)
			EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
			await PartyCaterpillar.move_party_to(Vector2i(62, 51))
			await PartyCaterpillar.move_party_to(Vector2i(62, 56))
			await EventDirector.call_map_event(3, 2)
			return
		_:
			pass

func run_event_035_id_059_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(26, 51), 16)
	AudioDirector.play_sfx(55, 8)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 3)
	AudioDirector.play_sfx(56, 8)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)

func run_event_036_id_060_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event_to(Vector2i(23, 60), 0)

func run_event_037_id_061_p0() -> void:
	AudioDirector.play_sfx(5, 10)
	await EventDirector.move_active_event_to(Vector2i(1, 35), 0)

func run_event_037_id_061_p1() -> void:
	AudioDirector.play_sfx(15, 8)
	EventDirector.set_active_event_gfx("map_object", 21, "obj_15_p1.png", 1)
	AudioDirector.play_sfx(74, 2)
	await MenuStack.run_battle([44], 3, false)
	GameRegistry.set_switch(350, true)

func run_event_038_id_062_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(170, false)
	await GameMain.change_map(2, Vector2i(12, 2), 0)

func run_event_039_id_063_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(170, true)
	await GameMain.change_map(2, Vector2i(32, 12), 0)

func run_event_040_id_064_p0() -> void:
	AudioDirector.play_sfx(5, 10)
	await EventDirector.move_active_event_to(Vector2i(1, 37), 0)

func run_event_040_id_064_p1() -> void:
	AudioDirector.play_sfx(15, 8)
	EventDirector.set_active_event_gfx("map_object", 21, "obj_15_p1.png", 1)
	AudioDirector.play_sfx(74, 2)
	await MenuStack.run_battle([44], 3, false)
	GameRegistry.set_switch(351, true)

func run_event_041_id_065_p0() -> void:
	AudioDirector.play_sfx(5, 10)
	await EventDirector.move_active_event_to(Vector2i(15, 31), 0)

func run_event_041_id_065_p1() -> void:
	AudioDirector.play_sfx(15, 8)
	EventDirector.set_active_event_gfx("map_object", 21, "obj_15_p1.png", 1)
	AudioDirector.play_sfx(74, 2)
	await MenuStack.run_battle([44], 3, false)
	GameRegistry.set_switch(352, true)

func run_event_042_id_067_p0() -> void:
	pass

func run_event_042_id_067_p1() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Lead the way, Jim", "Follow us, Jim"])
	match _branch_0:
		0:
			return
		_:
			GameRegistry.set_switch(215, false)

func run_event_042_id_067_p2() -> void:
	var _branch_0: int = await MenuStack.show_choices(["Lead the way, Jim", "Follow us, Jim"])
	match _branch_0:
		0:
			GameRegistry.set_switch(215, true)
			return
		_:
			pass

func run_event_042_id_067_p3() -> void:
	await MenuStack.show_message("Tim:\n  Wow, Jim. Thanks!\n\nJim:\n  I think I put my knee out\n...", 0)
	GameRegistry.set_switch(36, true)

func run_event_042_id_067_p4() -> void:
	EventDirector.set_active_event_dir(3)
	await ScreenFX.wait_psx_frames(3)
	await EventDirector.move_active_event_to(Vector2i(5, 40), 16)
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(50, 9)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.revive_and_restore_party()
	AudioDirector.play_sfx(16, 12)
	GameRegistry.set_switch(298, true)
	await EventDirector.call_map_event(75, 2)

func run_event_042_id_067_p5() -> void:
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(75, 1)

func run_event_042_id_067_p6() -> void:
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(39, true)
	await EventDirector.call_map_event(67, 2)

func run_event_043_id_072_p0() -> void:
	pass

func run_event_043_id_072_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(361, true)
	await EventDirector.call_map_event(72, 4)

func run_event_043_id_072_p2() -> void:
	AudioDirector.play_sfx(18, 7)
	await MenuStack.run_battle([14], 3, true)
	AudioDirector.play_sfx(8, 7)
	await GameMain.change_map(7, Vector2i(29, 7), 0)

func run_event_043_id_072_p3() -> void:
	pass

func run_event_044_id_073_p0() -> void:
	pass

func run_event_044_id_073_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(362, true)
	await EventDirector.call_map_event(72, 4)

func run_event_044_id_073_p2() -> void:
	await EventDirector.call_map_event(72, 2)

func run_event_044_id_073_p3() -> void:
	pass

func run_event_045_id_074_p0() -> void:
	pass

func run_event_045_id_074_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(90, true)

func run_event_045_id_074_p2() -> void:
	pass

func run_event_046_id_075_p0() -> void:
	await ScreenFX.wait_psx_frames(7)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(170, false)

func run_event_046_id_075_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(5, 39), 0)
	AudioDirector.play_sfx(74, 2)
	EventDirector.set_active_event_dir(2)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Jim:\n  Woah!\n\nTim, hand me my mop, por\nfavor.", 0)
	await PartyCaterpillar.move_party_to(Vector2i(4, 50))
	PartyCaterpillar.set_leader_facing(1)
	await EventDirector.call_map_event(67, 3)

func run_event_047_id_076_p0() -> void:
	pass

func run_event_047_id_076_p1() -> void:
	AudioDirector.play_sfx(74, 2)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([44], 3, false)
	GameRegistry.set_switch(33, true)

func run_event_048_id_081_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(7, 52), 0)

func run_event_048_id_081_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	GameRegistry.revive_and_restore_party()
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(7, 52), 0)

func run_event_049_id_085_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(1, 53), 0)

func run_event_049_id_085_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	GameRegistry.revive_and_restore_party()
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(1, 53), 0)

func run_event_050_id_056_p0() -> void:
	pass

func run_event_050_id_056_p1() -> void:
	GameRegistry.revive_and_restore_party()
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await EventDirector.call_map_event(85, 1)

func run_event_051_id_067_p0() -> void:
	pass

func run_event_051_id_067_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01.png", 0)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.add_item(30, 1)
	await MenuStack.show_message("You found:\n     a Lava Soap Ring!", 0)

func run_event_052_id_075_p0() -> void:
	pass

func run_event_052_id_075_p1() -> void:
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([45], 2, false)

func run_event_053_id_065_p0() -> void:
	pass

func run_event_053_id_065_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   A new Dust Pan Blade!", 0)
	GameRegistry.add_item(127, 1)

func run_event_054_id_072_p0() -> void:
	pass

func run_event_054_id_072_p1() -> void:
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("You found:\n   A new Broom Handle!", 0)
	GameRegistry.add_item(121, 1)

func run_event_055_id_066_p0() -> void:
	pass

func run_event_055_id_066_p1() -> void:
	AudioDirector.play_sfx(74, 2)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([44], 3, false)

func run_event_056_id_010_p0() -> void:
	pass

func run_event_056_id_010_p1() -> void:
	GameRegistry.set_switch(304, true)
	await EventDirector.call_map_event(10, 1)

func run_event_057_id_010_p0() -> void:
	pass

func run_event_057_id_010_p1() -> void:
	GameRegistry.set_switch(303, true)
	await EventDirector.call_map_event(10, 1)

func run_event_058_id_010_p0() -> void:
	pass

func run_event_058_id_010_p1() -> void:
	GameRegistry.set_switch(301, true)
	await EventDirector.call_map_event(10, 1)

func run_event_059_id_010_p0() -> void:
	pass

func run_event_059_id_010_p1() -> void:
	GameRegistry.set_switch(302, true)
	await EventDirector.call_map_event(10, 1)

func run_event_060_id_015_p0() -> void:
	pass

func run_event_060_id_015_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p2.png", 2)
	AudioDirector.play_sfx(28, 10)
	await MenuStack.show_message("CA-CHING! You found 200 in\nChange!", 0)
	GameRegistry.change_currency(200)

func run_event_061_id_011_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(17, 3), 0)

func run_event_062_id_055_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(1, 53), 0)

func run_event_062_id_055_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	GameRegistry.revive_and_restore_party()
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(1, 53), 0)

func run_event_063_id_038_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(7, 52), 0)

func run_event_063_id_038_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	GameRegistry.revive_and_restore_party()
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(7, 52), 0)

func run_event_064_id_038_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(7, 52), 0)

func run_event_064_id_038_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	GameRegistry.revive_and_restore_party()
	PartyCaterpillar.set_leader_facing(0)
	await GameMain.change_map(5, Vector2i(7, 52), 0)

func run_event_065_id_041_p0() -> void:
	pass

func run_event_065_id_041_p1() -> void:
	pass

func run_event_066_id_053_p0() -> void:
	await GameMain.change_map(10, Vector2i(10, 3), 0)

func run_event_067_id_017_p0() -> void:
	pass

func run_event_067_id_017_p1() -> void:
	pass

func run_event_068_id_051_p0() -> void:
	await GameMain.change_map(10, Vector2i(35, 3), 0)

func run_event_069_id_069_p0() -> void:
	pass

func run_event_070_id_069_p0() -> void:
	pass

func run_event_071_id_069_p0() -> void:
	pass

func run_event_072_id_069_p0() -> void:
	pass

func run_event_073_id_069_p0() -> void:
	pass

func run_event_074_id_069_p0() -> void:
	pass

func run_event_075_id_069_p0() -> void:
	pass

func run_event_076_id_069_p0() -> void:
	pass

func run_event_077_id_069_p0() -> void:
	pass

func run_event_078_id_069_p0() -> void:
	pass

func run_event_079_id_069_p0() -> void:
	pass

func run_event_080_id_069_p0() -> void:
	pass

func run_event_081_id_014_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(11, 3), 0)

func run_event_082_id_014_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(11, 3), 0)

func run_event_083_id_035_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(3, 5), 0)

func run_event_083_id_035_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(3, 5), 0)

func run_event_084_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(3, 3), 0)

func run_event_085_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(3, 3), 0)

func run_event_086_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(3, 5), 0)

func run_event_086_id_021_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(3, 5), 0)

func run_event_087_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(3, 5), 0)

func run_event_087_id_021_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(3, 5), 0)

func run_event_088_id_057_p0() -> void:
	pass

func run_event_089_id_057_p0() -> void:
	pass

func run_event_090_id_124_p0() -> void:
	pass

func run_event_091_id_016_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(19, 5), 0)

func run_event_091_id_016_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(19, 5), 0)

func run_event_092_id_008_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(26, 5), 0)

func run_event_092_id_008_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(26, 5), 0)

func run_event_093_id_008_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(26, 5), 0)

func run_event_093_id_008_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(26, 5), 0)

func run_event_094_id_008_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	await GameMain.change_map(4, Vector2i(26, 5), 0)

func run_event_094_id_008_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.revive_and_restore_party()
	await GameMain.change_map(4, Vector2i(26, 5), 0)
