extends Node2D
## Generated PS1 RPG Maker map script for Map 14: Assembly

@export var map_id: int = 14
@export var map_name: String = "Assembly"
@export var map_width: int = 65
@export var map_height: int = 65
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 16, "map_name": "Assembly", "rate": 14, "battle_bg_id": 0, "monster_ids": [3, 36, 32, 6, 25, 19, 21], "monster_names": ["Cut-Box", "HUDDLE!", "Ferret", "ChevronGreen", "The 'NOISE\"", "Red MG-28", "Orange Bat"], "raw": [14, 19, 7, 0, 0, 0, 0, 0, 0, 3, 36, 32, 6, 3, 25, 19, 21, 0, 0, 0, 0, 0, 3, 35, 39, 1, 9, 19, 7, 0, 0, 0, 0, 0, 0, 5, 39, 41, 4, 7, 31, 32, 25, 0, 0, 0, 0, 0, 11, 39, 52, 4, 6, 31, 21, 0, 0, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 495}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 497}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "hero_in_party", "hero_id": 5}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [{"type": "switch_on", "switch_id": 309}], "func_name": "run_intro_p3"}, {"page_index": 4, "conditions": [{"type": "switch_on", "switch_id": 156}], "func_name": "run_intro_p4"}, {"page_index": 5, "conditions": [{"type": "switch_on", "switch_id": 163}], "func_name": "run_intro_p5"}, {"page_index": 6, "conditions": [], "func_name": "run_intro_p6"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 0, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_000_id_000_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p2"}]}, {"event_index": 1, "event_id": 1, "x": 36, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p1"}]}, {"event_index": 2, "event_id": 2, "x": 32, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 474}], "func_name": "run_event_002_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_002_id_002_p1"}]}, {"event_index": 3, "event_id": 3, "x": 33, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 183}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_003_id_003_p1"}]}, {"event_index": 4, "event_id": 4, "x": 63, "y": 62, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 156}], "func_name": "run_event_004_id_004_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 163}], "func_name": "run_event_004_id_004_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p4"}]}, {"event_index": 5, "event_id": 5, "x": 62, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_005_id_005_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_005_id_005_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p2"}]}, {"event_index": 6, "event_id": 6, "x": 62, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_006_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p1"}]}, {"event_index": 7, "event_id": 7, "x": 5, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_007_p0"}]}, {"event_index": 8, "event_id": 8, "x": 3, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_008_id_008_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 69}], "func_name": "run_event_008_id_008_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 316}], "func_name": "run_event_008_id_008_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_008_p3"}]}, {"event_index": 9, "event_id": 9, "x": 0, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_009_id_009_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_009_id_009_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 18, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 185}], "func_name": "run_event_009_id_009_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 20, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_009_id_009_p3"}]}, {"event_index": 10, "event_id": 10, "x": 0, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_010_id_010_p0"}]}, {"event_index": 11, "event_id": 11, "x": 60, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 308}], "func_name": "run_event_011_id_011_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 308}], "func_name": "run_event_011_id_011_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_011_id_011_p2"}]}, {"event_index": 12, "event_id": 13, "x": 64, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_012_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_012_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_012_id_013_p2"}]}, {"event_index": 13, "event_id": 14, "x": 31, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 106, "trigger_dir_mask": 104, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 254}], "func_name": "run_event_013_id_014_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_013_id_014_p1"}]}, {"event_index": 14, "event_id": 15, "x": 31, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 106, "trigger_dir_mask": 104, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 255}], "func_name": "run_event_014_id_015_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_014_id_015_p1"}]}, {"event_index": 15, "event_id": 16, "x": 62, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_015_id_016_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_015_id_016_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_015_id_016_p2"}]}, {"event_index": 16, "event_id": 17, "x": 48, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_016_id_017_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_016_id_017_p1"}]}, {"event_index": 17, "event_id": 19, "x": 31, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_017_id_019_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_017_id_019_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_017_id_019_p2"}]}, {"event_index": 18, "event_id": 20, "x": 4, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 31, "conditions": [], "func_name": "run_event_018_id_020_p0"}]}, {"event_index": 19, "event_id": 21, "x": 37, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 312}], "func_name": "run_event_019_id_021_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 218}, {"type": "switch_on", "switch_id": 220}], "func_name": "run_event_019_id_021_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 219}], "func_name": "run_event_019_id_021_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_019_id_021_p3"}]}, {"event_index": 20, "event_id": 22, "x": 64, "y": 5, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_020_id_022_p0"}]}, {"event_index": 21, "event_id": 23, "x": 13, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p2.png", "initial_facing": 0, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 316}], "func_name": "run_event_021_id_023_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p2.png", "initial_facing": 0, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 31}], "func_name": "run_event_021_id_023_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p2.png", "initial_facing": 0, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 344}, {"type": "switch_on", "switch_id": 345}, {"type": "switch_on", "switch_id": 346}, {"type": "switch_on", "switch_id": 347}, {"type": "switch_on", "switch_id": 348}, {"type": "switch_on", "switch_id": 349}], "func_name": "run_event_021_id_023_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 310}, {"type": "switch_on", "switch_id": 311}, {"type": "switch_on", "switch_id": 312}, {"type": "switch_on", "switch_id": 313}, {"type": "switch_on", "switch_id": 314}, {"type": "switch_on", "switch_id": 315}], "func_name": "run_event_021_id_023_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p2.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 309}], "func_name": "run_event_021_id_023_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 308}], "func_name": "run_event_021_id_023_p5"}, {"page_index": 6, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 307}], "func_name": "run_event_021_id_023_p6"}, {"page_index": 7, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p2.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_021_id_023_p7"}]}, {"event_index": 22, "event_id": 24, "x": 47, "y": 17, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 312}], "func_name": "run_event_022_id_024_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 219}, {"type": "switch_on", "switch_id": 218}], "func_name": "run_event_022_id_024_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 220}], "func_name": "run_event_022_id_024_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_022_id_024_p3"}]}, {"event_index": 23, "event_id": 25, "x": 32, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 183}], "func_name": "run_event_023_id_025_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_023_id_025_p1"}]}, {"event_index": 24, "event_id": 26, "x": 32, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 253}], "func_name": "run_event_024_id_026_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 27}], "func_name": "run_event_024_id_026_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 116, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 116}], "func_name": "run_event_024_id_026_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 115, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 115}], "func_name": "run_event_024_id_026_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 114, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 114}], "func_name": "run_event_024_id_026_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 113, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 113}], "func_name": "run_event_024_id_026_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_024_id_026_p6"}]}, {"event_index": 25, "event_id": 27, "x": 32, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_025_id_027_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_025_id_027_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_025_id_027_p2"}]}, {"event_index": 26, "event_id": 28, "x": 20, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 257}], "func_name": "run_event_026_id_028_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 27}], "func_name": "run_event_026_id_028_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 116, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 116}], "func_name": "run_event_026_id_028_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 115, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 115}], "func_name": "run_event_026_id_028_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 114, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 114}], "func_name": "run_event_026_id_028_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 113, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 113}], "func_name": "run_event_026_id_028_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_026_id_028_p6"}]}, {"event_index": 27, "event_id": 29, "x": 4, "y": 16, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 344}], "func_name": "run_event_027_id_029_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [{"type": "switch_on", "switch_id": 309}], "func_name": "run_event_027_id_029_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 308}], "func_name": "run_event_027_id_029_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_027_id_029_p3"}]}, {"event_index": 28, "event_id": 30, "x": 62, "y": 39, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_028_id_030_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_030_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_030_p2"}, {"page_index": 3, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_030_p3"}, {"page_index": 4, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_030_p4"}, {"page_index": 5, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_030_p5"}, {"page_index": 6, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_030_p6"}, {"page_index": 7, "sprite_type": "custom_char", "sprite_id": 75, "sprite_file": "char_custom_4B_Craig.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_028_id_030_p7"}, {"page_index": 8, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_in_party", "hero_id": 4}], "func_name": "run_event_028_id_030_p8"}, {"page_index": 9, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_028_id_030_p9"}]}, {"event_index": 29, "event_id": 31, "x": 62, "y": 38, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_029_id_031_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 72, "conditions": [], "func_name": "run_event_029_id_031_p1"}]}, {"event_index": 30, "event_id": 32, "x": 62, "y": 37, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_030_id_032_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_030_id_032_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_030_id_032_p2"}]}, {"event_index": 31, "event_id": 33, "x": 37, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 21, "sprite_file": "char_builtin_15_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 44}], "func_name": "run_event_031_id_033_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 21, "sprite_file": "char_builtin_15_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 311}, {"type": "not_has_item", "item_id": 5}], "func_name": "run_event_031_id_033_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 21, "sprite_file": "char_builtin_15_p1.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_031_id_033_p2"}]}, {"event_index": 32, "event_id": 34, "x": 62, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_032_id_034_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_032_id_034_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_032_id_034_p2"}]}, {"event_index": 33, "event_id": 35, "x": 62, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_033_id_035_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_033_id_035_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_033_id_035_p2"}]}, {"event_index": 34, "event_id": 36, "x": 62, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_034_id_036_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_034_id_036_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_034_id_036_p2"}]}, {"event_index": 35, "event_id": 37, "x": 62, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 206}], "func_name": "run_event_035_id_037_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 78, "sprite_file": "obj_4E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_035_id_037_p1"}]}, {"event_index": 36, "event_id": 39, "x": 20, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 251}], "func_name": "run_event_036_id_039_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 27}], "func_name": "run_event_036_id_039_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 116, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 116}], "func_name": "run_event_036_id_039_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 115, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 115}], "func_name": "run_event_036_id_039_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 114, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 114}], "func_name": "run_event_036_id_039_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 113, "conditions": [{"type": "switch_on", "switch_id": 267}, {"type": "has_item", "item_id": 113}], "func_name": "run_event_036_id_039_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_036_id_039_p6"}]}, {"event_index": 37, "event_id": 40, "x": 14, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 22, "sprite_file": "char_builtin_16_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 312}, {"type": "switch_on", "switch_id": 21}], "func_name": "run_event_037_id_040_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 22, "sprite_file": "char_builtin_16_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 218}, {"type": "switch_on", "switch_id": 219}, {"type": "switch_on", "switch_id": 220}], "func_name": "run_event_037_id_040_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 22, "sprite_file": "char_builtin_16_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_037_id_040_p2"}]}, {"event_index": 38, "event_id": 41, "x": 15, "y": 44, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 237}, {"type": "switch_on", "switch_id": 238}, {"type": "switch_on", "switch_id": 239}], "func_name": "run_event_038_id_041_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 26, "sprite_file": "char_builtin_1A_p2.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_038_id_041_p1"}]}, {"event_index": 39, "event_id": 42, "x": 49, "y": 49, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 21, "sprite_file": "char_builtin_15_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 240}, {"type": "switch_on", "switch_id": 241}, {"type": "switch_on", "switch_id": 242}], "func_name": "run_event_039_id_042_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 21, "sprite_file": "char_builtin_15_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_039_id_042_p1"}]}, {"event_index": 40, "event_id": 44, "x": 58, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 248}], "func_name": "run_event_040_id_044_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 27}], "func_name": "run_event_040_id_044_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 116, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 116}], "func_name": "run_event_040_id_044_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 115, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 115}], "func_name": "run_event_040_id_044_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 114, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 114}], "func_name": "run_event_040_id_044_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 113, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 113}], "func_name": "run_event_040_id_044_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_040_id_044_p6"}]}, {"event_index": 41, "event_id": 45, "x": 61, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_041_id_045_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_041_id_045_p1"}]}, {"event_index": 42, "event_id": 53, "x": 20, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 250}], "func_name": "run_event_042_id_053_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 27, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 27}], "func_name": "run_event_042_id_053_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 116, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 116}], "func_name": "run_event_042_id_053_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 115, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 115}], "func_name": "run_event_042_id_053_p3"}, {"page_index": 4, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 114, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 114}], "func_name": "run_event_042_id_053_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 113, "conditions": [{"type": "switch_on", "switch_id": 46}, {"type": "has_item", "item_id": 113}], "func_name": "run_event_042_id_053_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 53, "sprite_file": "obj_35_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_042_id_053_p6"}]}, {"event_index": 43, "event_id": 55, "x": 49, "y": 43, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 313}], "func_name": "run_event_043_id_055_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 235}, {"type": "switch_on", "switch_id": 234}], "func_name": "run_event_043_id_055_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 236}], "func_name": "run_event_043_id_055_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_043_id_055_p3"}]}, {"event_index": 44, "event_id": 56, "x": 59, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_044_id_056_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_044_id_056_p1"}]}, {"event_index": 45, "event_id": 59, "x": 37, "y": 21, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_045_id_059_p0"}]}, {"event_index": 46, "event_id": 60, "x": 5, "y": 16, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}], "func_name": "run_event_046_id_060_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}, {"type": "has_item", "item_id": 33}], "func_name": "run_event_046_id_060_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}], "func_name": "run_event_046_id_060_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_046_id_060_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 312}], "func_name": "run_event_046_id_060_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_046_id_060_p5"}]}, {"event_index": 47, "event_id": 62, "x": 47, "y": 29, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_047_id_062_p0"}]}, {"event_index": 48, "event_id": 63, "x": 14, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 311}], "func_name": "run_event_048_id_063_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 225}, {"type": "switch_on", "switch_id": 226}], "func_name": "run_event_048_id_063_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 224}], "func_name": "run_event_048_id_063_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_048_id_063_p3"}]}, {"event_index": 49, "event_id": 64, "x": 37, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 311}], "func_name": "run_event_049_id_064_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 224}, {"type": "switch_on", "switch_id": 226}], "func_name": "run_event_049_id_064_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 225}], "func_name": "run_event_049_id_064_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_049_id_064_p3"}]}, {"event_index": 50, "event_id": 65, "x": 47, "y": 25, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 311}], "func_name": "run_event_050_id_065_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 225}, {"type": "switch_on", "switch_id": 224}], "func_name": "run_event_050_id_065_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 226}], "func_name": "run_event_050_id_065_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_050_id_065_p3"}]}, {"event_index": 51, "event_id": 66, "x": 14, "y": 16, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 312}], "func_name": "run_event_051_id_066_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 219}, {"type": "switch_on", "switch_id": 220}], "func_name": "run_event_051_id_066_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 218}], "func_name": "run_event_051_id_066_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_051_id_066_p3"}]}, {"event_index": 52, "event_id": 67, "x": 14, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_067_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_067_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_052_id_067_p2"}]}, {"event_index": 53, "event_id": 68, "x": 21, "y": 28, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_068_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_068_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_068_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_053_id_068_p3"}]}, {"event_index": 54, "event_id": 69, "x": 47, "y": 33, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 310}], "func_name": "run_event_054_id_069_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 232}, {"type": "switch_on", "switch_id": 231}], "func_name": "run_event_054_id_069_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 233}], "func_name": "run_event_054_id_069_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_054_id_069_p3"}]}, {"event_index": 55, "event_id": 70, "x": 37, "y": 29, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_055_id_070_p0"}]}, {"event_index": 56, "event_id": 72, "x": 5, "y": 23, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 318}], "func_name": "run_event_056_id_072_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}, {"type": "has_item", "item_id": 33}], "func_name": "run_event_056_id_072_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 318}], "func_name": "run_event_056_id_072_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_056_id_072_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 311}], "func_name": "run_event_056_id_072_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_056_id_072_p5"}]}, {"event_index": 57, "event_id": 73, "x": 15, "y": 42, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 313}], "func_name": "run_event_057_id_073_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 235}, {"type": "switch_on", "switch_id": 236}], "func_name": "run_event_057_id_073_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 234}], "func_name": "run_event_057_id_073_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_057_id_073_p3"}]}, {"event_index": 58, "event_id": 74, "x": 51, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 207}], "func_name": "run_event_058_id_074_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 2, "move_type": 2, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 258}], "func_name": "run_event_058_id_074_p1"}, {"page_index": 2, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 1, "move_type": 2, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_058_id_074_p2"}]}, {"event_index": 59, "event_id": 75, "x": 49, "y": 47, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 314}], "func_name": "run_event_059_id_075_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 238}, {"type": "switch_on", "switch_id": 237}], "func_name": "run_event_059_id_075_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 239}], "func_name": "run_event_059_id_075_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_059_id_075_p3"}]}, {"event_index": 60, "event_id": 76, "x": 5, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 323}], "func_name": "run_event_060_id_076_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 76, "sprite_file": "char_custom_4C_Cart.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 323}], "func_name": "run_event_060_id_076_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_060_id_076_p2"}]}, {"event_index": 61, "event_id": 77, "x": 15, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 315}], "func_name": "run_event_061_id_077_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 241}, {"type": "switch_on", "switch_id": 242}], "func_name": "run_event_061_id_077_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 240}], "func_name": "run_event_061_id_077_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_061_id_077_p3"}]}, {"event_index": 62, "event_id": 79, "x": 48, "y": 31, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 231}, {"type": "switch_on", "switch_id": 232}, {"type": "switch_on", "switch_id": 233}], "func_name": "run_event_062_id_079_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 20, "sprite_file": "char_builtin_14_p1.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_062_id_079_p1"}]}, {"event_index": 63, "event_id": 80, "x": 37, "y": 51, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 315}], "func_name": "run_event_063_id_080_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 240}, {"type": "switch_on", "switch_id": 242}], "func_name": "run_event_063_id_080_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 241}], "func_name": "run_event_063_id_080_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_063_id_080_p3"}]}, {"event_index": 64, "event_id": 81, "x": 25, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 310}], "func_name": "run_event_064_id_081_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 231}, {"type": "switch_on", "switch_id": 233}], "func_name": "run_event_064_id_081_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 232}], "func_name": "run_event_064_id_081_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_064_id_081_p3"}]}, {"event_index": 65, "event_id": 82, "x": 13, "y": 32, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 310}], "func_name": "run_event_065_id_082_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 232}, {"type": "switch_on", "switch_id": 233}], "func_name": "run_event_065_id_082_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 231}], "func_name": "run_event_065_id_082_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_065_id_082_p3"}]}, {"event_index": 66, "event_id": 84, "x": 5, "y": 30, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 319}], "func_name": "run_event_066_id_084_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "has_item", "item_id": 33}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}, {"type": "switch_on", "switch_id": 318}], "func_name": "run_event_066_id_084_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 319}], "func_name": "run_event_066_id_084_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_066_id_084_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 310}], "func_name": "run_event_066_id_084_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_066_id_084_p5"}]}, {"event_index": 67, "event_id": 85, "x": 37, "y": 43, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 313}], "func_name": "run_event_067_id_085_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 234}, {"type": "switch_on", "switch_id": 236}], "func_name": "run_event_067_id_085_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 235}], "func_name": "run_event_067_id_085_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_067_id_085_p3"}]}, {"event_index": 68, "event_id": 86, "x": 5, "y": 40, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 320}], "func_name": "run_event_068_id_086_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 319}, {"type": "has_item", "item_id": 33}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}, {"type": "switch_on", "switch_id": 318}], "func_name": "run_event_068_id_086_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 320}], "func_name": "run_event_068_id_086_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_068_id_086_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 313}], "func_name": "run_event_068_id_086_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_068_id_086_p5"}]}, {"event_index": 69, "event_id": 87, "x": 37, "y": 47, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 314}], "func_name": "run_event_069_id_087_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 237}, {"type": "switch_on", "switch_id": 239}], "func_name": "run_event_069_id_087_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 238}], "func_name": "run_event_069_id_087_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_069_id_087_p3"}]}, {"event_index": 70, "event_id": 88, "x": 15, "y": 46, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 314}], "func_name": "run_event_070_id_088_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 238}, {"type": "switch_on", "switch_id": 239}], "func_name": "run_event_070_id_088_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 237}], "func_name": "run_event_070_id_088_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_070_id_088_p3"}]}, {"event_index": 71, "event_id": 89, "x": 5, "y": 45, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 321}], "func_name": "run_event_071_id_089_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "has_item", "item_id": 33}, {"type": "switch_on", "switch_id": 322}, {"type": "switch_on", "switch_id": 318}], "func_name": "run_event_071_id_089_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 321}], "func_name": "run_event_071_id_089_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_071_id_089_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 314}], "func_name": "run_event_071_id_089_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_071_id_089_p5"}]}, {"event_index": 72, "event_id": 90, "x": 49, "y": 51, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 315}], "func_name": "run_event_072_id_090_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [{"type": "switch_on", "switch_id": 240}, {"type": "switch_on", "switch_id": 241}], "func_name": "run_event_072_id_090_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 242}], "func_name": "run_event_072_id_090_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_072_id_090_p3"}]}, {"event_index": 73, "event_id": 91, "x": 5, "y": 50, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 322}], "func_name": "run_event_073_id_091_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "has_item", "item_id": 33}, {"type": "switch_on", "switch_id": 318}], "func_name": "run_event_073_id_091_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 322}], "func_name": "run_event_073_id_091_p2"}, {"page_index": 3, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}], "func_name": "run_event_073_id_091_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 315}], "func_name": "run_event_073_id_091_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_073_id_091_p5"}]}, {"event_index": 74, "event_id": 92, "x": 32, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 323}], "func_name": "run_event_074_id_092_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 323}], "func_name": "run_event_074_id_092_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 323}], "func_name": "run_event_074_id_092_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 323}], "func_name": "run_event_074_id_092_p3"}, {"page_index": 4, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 307}], "func_name": "run_event_074_id_092_p4"}, {"page_index": 5, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 307}], "func_name": "run_event_074_id_092_p5"}, {"page_index": 6, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 262}], "func_name": "run_event_074_id_092_p6"}, {"page_index": 7, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_074_id_092_p7"}]}, {"event_index": 75, "event_id": 93, "x": 31, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 308}], "func_name": "run_event_075_id_093_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 308}], "func_name": "run_event_075_id_093_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 308}], "func_name": "run_event_075_id_093_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 307}], "func_name": "run_event_075_id_093_p3"}, {"page_index": 4, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 262}], "func_name": "run_event_075_id_093_p4"}, {"page_index": 5, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 262}], "func_name": "run_event_075_id_093_p5"}, {"page_index": 6, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_075_id_093_p6"}]}, {"event_index": 76, "event_id": 94, "x": 32, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 307}], "func_name": "run_event_076_id_094_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 262}], "func_name": "run_event_076_id_094_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 262}], "func_name": "run_event_076_id_094_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_076_id_094_p3"}]}, {"event_index": 77, "event_id": 95, "x": 32, "y": 33, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 307}], "func_name": "run_event_077_id_095_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 262}], "func_name": "run_event_077_id_095_p1"}, {"page_index": 2, "sprite_type": "builtin_char", "sprite_id": 33, "sprite_file": "char_builtin_21_p2.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 262}], "func_name": "run_event_077_id_095_p2"}, {"page_index": 3, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_077_id_095_p3"}]}, {"event_index": 78, "event_id": 108, "x": 55, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_078_id_108_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_078_id_108_p1"}]}, {"event_index": 79, "event_id": 110, "x": 50, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 90, "trigger_dir_mask": 88, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 258}], "func_name": "run_event_079_id_110_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_079_id_110_p1"}]}, {"event_index": 80, "event_id": 2, "x": 20, "y": 47, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 179}], "func_name": "run_event_080_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_080_id_002_p1"}]}, {"event_index": 81, "event_id": 72, "x": 20, "y": 51, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 185}], "func_name": "run_event_081_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_081_id_072_p1"}]}, {"event_index": 82, "event_id": 18, "x": 57, "y": 25, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 156}], "func_name": "run_event_082_id_018_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_082_id_018_p1"}]}, {"event_index": 83, "event_id": 23, "x": 3, "y": 30, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 208}], "func_name": "run_event_083_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [], "func_name": "run_event_083_id_023_p1"}]}, {"event_index": 84, "event_id": 23, "x": 3, "y": 23, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 219}], "func_name": "run_event_084_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [], "func_name": "run_event_084_id_023_p1"}]}, {"event_index": 85, "event_id": 23, "x": 4, "y": 40, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 223}], "func_name": "run_event_085_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [], "func_name": "run_event_085_id_023_p1"}]}, {"event_index": 86, "event_id": 23, "x": 3, "y": 45, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 227}], "func_name": "run_event_086_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [], "func_name": "run_event_086_id_023_p1"}]}, {"event_index": 87, "event_id": 23, "x": 4, "y": 50, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 207}], "func_name": "run_event_087_id_023_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14_p3.png", "initial_facing": 2, "move_type": 6, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 51, "conditions": [], "func_name": "run_event_087_id_023_p1"}]}, {"event_index": 88, "event_id": 72, "x": 1, "y": 59, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 61}], "func_name": "run_event_088_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_088_id_072_p1"}]}, {"event_index": 89, "event_id": 72, "x": 38, "y": 58, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 67}], "func_name": "run_event_089_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_089_id_072_p1"}]}, {"event_index": 90, "event_id": 72, "x": 6, "y": 16, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 83}], "func_name": "run_event_090_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_090_id_072_p1"}]}, {"event_index": 91, "event_id": 72, "x": 55, "y": 43, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 94}], "func_name": "run_event_091_id_072_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_091_id_072_p1"}]}, {"event_index": 92, "event_id": 32, "x": 59, "y": 37, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 48}], "func_name": "run_event_092_id_032_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 84, "sprite_file": "obj_54.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_092_id_032_p1"}]}, {"event_index": 93, "event_id": 13, "x": 64, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_093_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_093_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_093_id_013_p2"}]}, {"event_index": 94, "event_id": 13, "x": 64, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_094_id_013_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_094_id_013_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 65, "trigger_dir_mask": 64, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_094_id_013_p2"}]}, {"event_index": 95, "event_id": 46, "x": 61, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_095_id_046_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_095_id_046_p1"}]}, {"event_index": 96, "event_id": 46, "x": 61, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_096_id_046_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_096_id_046_p1"}]}, {"event_index": 97, "event_id": 56, "x": 59, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_097_id_056_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_097_id_056_p1"}]}, {"event_index": 98, "event_id": 56, "x": 59, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_098_id_056_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_098_id_056_p1"}]}, {"event_index": 99, "event_id": 108, "x": 54, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_099_id_108_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_099_id_108_p1"}]}, {"event_index": 100, "event_id": 108, "x": 53, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_100_id_108_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_100_id_108_p1"}]}, {"event_index": 101, "event_id": 108, "x": 48, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_101_id_108_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_101_id_108_p1"}]}, {"event_index": 102, "event_id": 108, "x": 47, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_102_id_108_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_102_id_108_p1"}]}, {"event_index": 103, "event_id": 27, "x": 33, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_103_id_027_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 33, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_103_id_027_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_103_id_027_p2"}]}, {"event_index": 104, "event_id": 25, "x": 33, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 183}], "func_name": "run_event_104_id_025_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_104_id_025_p1"}]}, {"event_index": 105, "event_id": 10, "x": 0, "y": 6, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_105_id_010_p0"}]}, {"event_index": 106, "event_id": 10, "x": 0, "y": 7, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_106_id_010_p0"}]}, {"event_index": 107, "event_id": 1, "x": 0, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_107_id_001_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_107_id_001_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_107_id_001_p2"}]}, {"event_index": 108, "event_id": 1, "x": 0, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_108_id_001_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_108_id_001_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_108_id_001_p2"}]}, {"event_index": 109, "event_id": 1, "x": 0, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_109_id_001_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_109_id_001_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 17, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_109_id_001_p2"}]}, {"event_index": 110, "event_id": 19, "x": 32, "y": 60, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 317}, {"type": "switch_on", "switch_id": 318}, {"type": "switch_on", "switch_id": 319}, {"type": "switch_on", "switch_id": 320}, {"type": "switch_on", "switch_id": 321}, {"type": "switch_on", "switch_id": 322}], "func_name": "run_event_110_id_019_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 9, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 33}, {"type": "switch_off", "switch_id": 323}], "func_name": "run_event_110_id_019_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_110_id_019_p2"}]}, {"event_index": 111, "event_id": 38, "x": 63, "y": 34, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_111_id_038_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_111_id_038_p1"}]}, {"event_index": 112, "event_id": 38, "x": 63, "y": 35, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_112_id_038_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_112_id_038_p1"}]}, {"event_index": 113, "event_id": 38, "x": 63, "y": 36, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 24}], "func_name": "run_event_113_id_038_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_113_id_038_p1"}]}, {"event_index": 114, "event_id": 37, "x": 37, "y": 56, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_114_id_037_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_114_id_037_p1"}]}, {"event_index": 115, "event_id": 37, "x": 36, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "has_item", "item_id": 134}], "func_name": "run_event_115_id_037_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_115_id_037_p1"}]}, {"event_index": 116, "event_id": 2, "x": 31, "y": 59, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 474}], "func_name": "run_event_116_id_002_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_116_id_002_p1"}]}, {"event_index": 117, "event_id": 3, "x": 32, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 183}], "func_name": "run_event_117_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 45, "sprite_file": "obj_2D_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 3, "conditions": [], "func_name": "run_event_117_id_003_p1"}]}, {"event_index": 118, "event_id": 48, "x": 14, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 100, "sprite_file": "obj_64_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_118_id_048_p0"}]}, {"event_index": 119, "event_id": 62, "x": 47, "y": 21, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 121, "sprite_file": "obj_79_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_119_id_062_p0"}]}]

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
	GameRegistry.set_switch(495, false)

func run_intro_p1() -> void:
	await EventDirector.call_map_event(67, 3)

func run_intro_p2() -> void:
	AudioDirector.adjust_bgm_speed(10)
	ScreenFX.set_screen_tint(1, 128, 80, 40)
	await EventDirector.call_map_event(4, 2)

func run_intro_p3() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	ScreenFX.set_screen_tint(1, 128, 80, 40)
	await EventDirector.call_map_event(4, 2)

func run_intro_p4() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	ScreenFX.set_screen_tint(1, 128, 80, 40)
	await EventDirector.call_map_event(4, 3)

func run_intro_p5() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	ScreenFX.set_screen_tint(1, 128, 80, 40)
	await EventDirector.call_map_event(4, 2)

func run_intro_p6() -> void:
	AudioDirector.adjust_bgm_speed(-10)
	ScreenFX.set_screen_tint(1, 128, 80, 40)

func run_event_000_id_000_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 27), 0)

func run_event_000_id_000_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_000_id_000_p2() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 27), 0)

func run_event_001_id_001_p0() -> void:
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

func run_event_001_id_001_p1() -> void:
	await MenuStack.show_message("\n     Assembly Dumpster", 0)

func run_event_002_id_002_p0() -> void:
	pass

func run_event_002_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(474, true)
	await EventDirector.call_map_event(2, 2)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(183, true)

func run_event_004_id_004_p0() -> void:
	await MenuStack.show_message("Keep trying!", 0)

func run_event_004_id_004_p1() -> void:
	await MenuStack.show_message("Cardboard collected!\n\n\nNow that the bin has been\nemptied, it should be\neasier to move.", 0)
	GameRegistry.add_item(137, 1)

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("\n         ASSEMBLY", 4)
	await ScreenFX.wait_psx_frames(7)
	await PartyCaterpillar.move_party_to(Vector2i(13, 34))
	PartyCaterpillar.set_leader_facing(0)
	GameRegistry.set_switch(163, false)
	await EventDirector.call_map_event(23, 1)

func run_event_004_id_004_p3() -> void:
	await MenuStack.show_message("\n         ASSEMBLY", 4)
	GameRegistry.set_switch(267, false)
	GameRegistry.set_switch(46, false)
	GameRegistry.set_switch(163, false)

func run_event_004_id_004_p4() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	await GameMain.change_map(14, Vector2i(62, 7), 0)

func run_event_005_id_005_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_005_id_005_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(495, true)
	await GameMain.change_map(14, Vector2i(62, 7), 0)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(495, true)
	await GameMain.change_map(14, Vector2i(62, 11), 0)

func run_event_006_id_006_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("The door is locked.", 0)

func run_event_007_id_007_p0() -> void:
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_008_id_008_p0() -> void:
	pass

func run_event_008_id_008_p1() -> void:
	pass

func run_event_008_id_008_p2() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p1.png", 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found 'Crib Key #5\"!", 0)
	GameRegistry.add_item(69, 1)
	GameRegistry.add_item(31, -1)

func run_event_008_id_008_p3() -> void:
	await MenuStack.show_message("It's too slippery to pull\nwith your hands...", 0)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(185, true)
	await GameMain.change_map(5, Vector2i(47, 27), 0)

func run_event_009_id_009_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_009_id_009_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(185, true)
	await GameMain.change_map(5, Vector2i(47, 27), 0)

func run_event_009_id_009_p3() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(185, true)

func run_event_010_id_010_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(15, Vector2i(37, 6), 0)

func run_event_011_id_011_p0() -> void:
	pass

func run_event_011_id_011_p1() -> void:
	AudioDirector.play_bgm(17)
	await EventDirector.move_active_event_to(Vector2i(33, 35), 16)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("'...Jim's Cart appeared and\ngave those creatures a run\nfor their money!\"", 0)
	await EventDirector.move_active_event_to(Vector2i(31, 35), 16)
	await EventDirector.call_map_event(93, 6)

func run_event_011_id_011_p2() -> void:
	pass

func run_event_012_id_013_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(1, 33), 0)

func run_event_012_id_013_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_012_id_013_p2() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(1, 32), 0)

func run_event_013_id_014_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event(1, 1, 0)

func run_event_013_id_014_p1() -> void:
	await MenuStack.show_message("This bin full of cardboard\nis blocking your path.\n\nWill you battle?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_2(50)
			match _branch_1:
				0:
					await MenuStack.run_battle([3, 3, 4, 4], 2, false)
					await EventDirector.call_map_event(4, 5)
					return
				_:
					await MenuStack.run_battle([3, 3, 3, 4, 4, 4], 2, false)
					AudioDirector.play_sfx(75, 10)
					GameRegistry.set_switch(254, true)
					await EventDirector.call_map_event(4, 4)
					return
		_:
			pass

func run_event_014_id_015_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event(1, 1, 0)

func run_event_014_id_015_p1() -> void:
	await MenuStack.show_message("This bin full of cardboard\nis blocking your path.\n\nWill you battle?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_2(50)
			match _branch_1:
				0:
					var _branch_2: int = EventDirector.eval_rand_branch_2(50)
					match _branch_2:
						0:
							await MenuStack.run_battle([3, 3, 3, 4, 4, 4], 2, false)
							await EventDirector.call_map_event(4, 5)
							return
						_:
							await MenuStack.run_battle([3, 3, 4, 4], 2, false)
							await EventDirector.call_map_event(4, 5)
							return
				_:
					var _branch_3: int = EventDirector.eval_rand_branch_2(50)
					match _branch_3:
						0:
							await MenuStack.run_battle([4, 4, 4, 4, 4], 2, false)
							AudioDirector.play_sfx(75, 10)
							GameRegistry.set_switch(255, true)
							await EventDirector.call_map_event(4, 4)
							return
						_:
							await MenuStack.run_battle([3, 3, 3, 3, 3], 2, false)
							AudioDirector.play_sfx(75, 10)
							GameRegistry.set_switch(255, true)
							await EventDirector.call_map_event(4, 4)
							return
		_:
			pass

func run_event_015_id_016_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(161, true)
	await GameMain.change_map(12, Vector2i(62, 48), 0)

func run_event_015_id_016_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_015_id_016_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(161, true)
	await GameMain.change_map(12, Vector2i(62, 48), 0)

func run_event_016_id_017_p0() -> void:
	pass

func run_event_016_id_017_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_017_id_019_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(161, true)
	await GameMain.change_map(12, Vector2i(29, 48), 0)

func run_event_017_id_019_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_017_id_019_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(30, 48), 0)

func run_event_018_id_020_p0() -> void:
	AudioDirector.play_sfx(42, 9)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(42, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(42, 11)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(17, 10)
	await MenuStack.show_message("You caught a treasure chest\nWill you pull it in?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(51, 9)
			GameRegistry.set_switch(316, true)
			return
		_:
			pass

func run_event_019_id_021_p0() -> void:
	pass

func run_event_019_id_021_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(219, true)
	GameRegistry.set_switch(312, true)

func run_event_019_id_021_p2() -> void:
	pass

func run_event_019_id_021_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(219, true)

func run_event_020_id_022_p0() -> void:
	await GameMain.change_map(10, Vector2i(0, 3), 0)

func run_event_021_id_023_p0() -> void:
	await MenuStack.show_message("GO GET EM!", 2)

func run_event_021_id_023_p1() -> void:
	await MenuStack.show_message("Hap:\n  It's useful for getting\nthings that are out of\nreach.", 0)

func run_event_021_id_023_p2() -> void:
	await MenuStack.show_message("Hap:\n  Nicely done Tim. You've\nstopped those hideous cre-\ntures from producing any\nmore duplicates.\n\nTim:\n But, we still have to con-\ntend with the beasts them-\nselves.\n\n\nHap:\n  Jim's Cart would make\nshort work of them, but\nwithout the No-slip Shoes\nit will be impossible to\nreach it.\nJames:\n Do you know where we can\nfind them?\nHap:\n  Nope.\n\n  However, I can give you\nthis -", 0)
	AudioDirector.play_sfx(9, 12)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(9, 13)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(9, 14)
	await MenuStack.show_message("You got:\n   a Yellow Noose-Thing!", 0)
	await MenuStack.show_message("?", 1)
	GameRegistry.add_item(31, 1)
	await MenuStack.show_message("Hap:\n  I hope it's useful.", 0)

func run_event_021_id_023_p3() -> void:
	await MenuStack.show_message("Hap:\n  Good work boys! Now, go\nsmash those eggs!", 0)

func run_event_021_id_023_p4() -> void:
	await MenuStack.show_message("Hap:\n  Please find some way to\nshut down these machines.\nUse violence if you have\nto.\n\n  But be careful, you're no\nmatch for those beasts in\nyour current state.", 0)
	EventDirector.set_active_event_dir(0)

func run_event_021_id_023_p5() -> void:
	AudioDirector.set_bgm_volume_level(4)
	PartyCaterpillar.set_hero_visible(true)
	await ScreenFX.fade_screen_tint(7, 128, 80, 40)
	ScreenFX.set_screen_tint(6, 128, 128, 128)
	AudioDirector.play_bgm(15)
	AudioDirector.set_bgm_volume_level(9)
	await MenuStack.show_message("...However, the Cart was\ncaptured.\n\nJames:\n  How?\n\nHap:\nBy a fearsome mob wielding\npowerful weapons.\nTim:\n  Hmmm...the stolen Janitor\nWeapons maybe.\nJames:\n  We have reclaimed those\nweapons!\nTim:\nYes, and now we must free\nJim's Cart and put a stop\nto this madness!\n\nWhere is it being held?\nHap:\n  The Cart is imprisoned\nbehind a huge pile of boxes\nin the middle of a grease\nslick. To get to it you'll\nneed the No-slip Shoes.", 0)
	await MenuStack.show_message("But, first things first. If\nyou shut down the machines\nthat are feeding the mon-\nsters, that will distract\nthem. Then, you might be\nable to destroy their eggs.\n  Hmmm... if only you had\nsome kind of 'Egg-smashing\nHammer\"...\n  ...By the way, have you\nseen the cardboard?\n                HOOO-WHEE!", 0)
	EventDirector.set_active_event_dir(0)
	GameRegistry.set_switch(309, true)

func run_event_021_id_023_p6() -> void:
	await MenuStack.show_message("'...Those terrible beasts\ntook control of Assembly\nand trapped us in!\nSome of us put up a fight,\nbut our efforts were in\nvain...    poor Clayton...", 0)
	await ScreenFX.flash_screen()
	await ScreenFX.fade_screen_tint(7, 128, 80, 40)
	ScreenFX.set_screen_tint(6, 128, 128, 128)
	await MenuStack.show_message(" 'Then we were forced to\nfeed the creatures ball-\nbearings.\n  Evidently, this somehow\nenables them to produce\nduplicates...", 0)
	await ScreenFX.flash_screen()
	EventDirector.set_active_event_dir(1)
	GameRegistry.set_switch(308, true)
	await EventDirector.call_map_event(29, 2)

func run_event_021_id_023_p7() -> void:
	EventDirector.set_active_event_dir(2)
	await MenuStack.show_message("Hap Murphy:\n  Hey, How did you boys get\nin here?\nTim:\n  Well I-\n\nHap:\n  Never mind that. It sure\nis good to see you. The\nASSEMBLY has never been in\nsuch a mess.\n\nTim:\n  What is going on?\n\nHap:\n  I'll try to explain it\nthe best I can...", 0)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	PartyCaterpillar.set_hero_visible(false)
	EventDirector.set_active_event_dir(0)
	AudioDirector.play_bgm(26)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.fade_screen_tint(7, 128, 128, 128)
	await MenuStack.show_message("'I was finishing up some\nwork late last night, when,\nall of a sudden there was\na bright flash of light...", 0)
	await ScreenFX.wait_psx_frames(7)
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(7)
	EventDirector.set_active_event_dir(1)
	await MenuStack.show_message("...I turned to look, and I\nsaw the strangest thing...\"", 0)
	GameRegistry.set_switch(262, true)
	await EventDirector.call_map_event(92, 2)

func run_event_022_id_024_p0() -> void:
	pass

func run_event_022_id_024_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(220, true)
	GameRegistry.set_switch(312, true)

func run_event_022_id_024_p2() -> void:
	pass

func run_event_022_id_024_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(220, true)

func run_event_023_id_025_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(495, true)
	await GameMain.change_map(14, Vector2i(32, 12), 0)

func run_event_023_id_025_p1() -> void:
	await EventDirector.call_map_event(7, 1)

func run_event_024_id_026_p0() -> void:
	pass

func run_event_024_id_026_p1() -> void:
	await EventDirector.call_map_event(26, 5)

func run_event_024_id_026_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(30)
	match _branch_0:
		0:
			GameRegistry.set_switch(253, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_024_id_026_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(50)
	match _branch_0:
		0:
			GameRegistry.set_switch(253, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_024_id_026_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(70)
	match _branch_0:
		0:
			GameRegistry.set_switch(253, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_024_id_026_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(90)
	match _branch_0:
		0:
			GameRegistry.set_switch(253, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_024_id_026_p6() -> void:
	await EventDirector.call_map_event(68, 3)

func run_event_025_id_027_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	await GameMain.change_map(14, Vector2i(32, 7), 0)

func run_event_025_id_027_p1() -> void:
	await MenuStack.show_message("Cart:\n We're not finished in here\nyet.", 0)

func run_event_025_id_027_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	await GameMain.change_map(14, Vector2i(32, 7), 0)

func run_event_026_id_028_p0() -> void:
	pass

func run_event_026_id_028_p1() -> void:
	AudioDirector.play_sfx(55, 10)
	GameRegistry.set_switch(257, true)
	GameRegistry.add_item(134, 1)
	await EventDirector.call_map_event(67, 1)

func run_event_026_id_028_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			GameRegistry.set_switch(257, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_026_id_028_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			GameRegistry.set_switch(257, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_026_id_028_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			GameRegistry.set_switch(257, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_026_id_028_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(80)
	match _branch_0:
		0:
			GameRegistry.set_switch(257, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_026_id_028_p6() -> void:
	await EventDirector.call_map_event(68, 2)

func run_event_027_id_029_p0() -> void:
	pass

func run_event_027_id_029_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(344, true)

func run_event_027_id_029_p2() -> void:
	AudioDirector.play_sfx(65, 6)
	await ScreenFX.wait_psx_frames(5)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("  'But, there was a glimmer\nof hope...", 0)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(93, 5)

func run_event_027_id_029_p3() -> void:
	pass

func run_event_028_id_030_p0() -> void:
	pass

func run_event_028_id_030_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 39), 16)
	GameRegistry.add_hero_by_id(4)
	GameRegistry.add_item(72, -1)
	await EventDirector.call_map_event(30, 10)

func run_event_028_id_030_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 33), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(37, 2)

func run_event_028_id_030_p3() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 34), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(36, 3)

func run_event_028_id_030_p4() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 35), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(35, 3)

func run_event_028_id_030_p5() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 36), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(34, 3)

func run_event_028_id_030_p6() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 37), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(32, 3)

func run_event_028_id_030_p7() -> void:
	await EventDirector.move_active_event_to(Vector2i(62, 38), 16)
	EventDirector.turn_active_event(1)
	await EventDirector.call_map_event(31, 2)

func run_event_028_id_030_p8() -> void:
	await MenuStack.show_message("Craig:\n  I suppose you want me to\nclean this up too.", 0)

func run_event_028_id_030_p9() -> void:
	pass

func run_event_029_id_031_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(30, 4)

func run_event_029_id_031_p1() -> void:
	GameRegistry.remove_party_member(4)
	GameRegistry.set_switch(206, true)
	await EventDirector.call_map_event(30, 3)

func run_event_030_id_032_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(30, 5)

func run_event_030_id_032_p1() -> void:
	pass

func run_event_030_id_032_p2() -> void:
	await PartyCaterpillar.step_sequence(2, 1)

func run_event_031_id_033_p0() -> void:
	pass

func run_event_031_id_033_p1() -> void:
	await MenuStack.show_message("NSKer:\n   Thank you, janitors!\n\nHere, you can have this-", 0)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You received a small metal\nrod bent in a 'hook\" shape.", 0)
	GameRegistry.add_item(44, 1)

func run_event_031_id_033_p2() -> void:
	await MenuStack.show_message("NSKer:\n   Please help...", 0)

func run_event_032_id_034_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(30, 6)

func run_event_032_id_034_p1() -> void:
	pass

func run_event_032_id_034_p2() -> void:
	pass

func run_event_033_id_035_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(30, 7)

func run_event_033_id_035_p1() -> void:
	pass

func run_event_033_id_035_p2() -> void:
	pass

func run_event_034_id_036_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(30, 8)

func run_event_034_id_036_p1() -> void:
	pass

func run_event_034_id_036_p2() -> void:
	pass

func run_event_035_id_037_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	await EventDirector.call_map_event(30, 9)

func run_event_035_id_037_p1() -> void:
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_036_id_039_p0() -> void:
	pass

func run_event_036_id_039_p1() -> void:
	await EventDirector.call_map_event(39, 5)

func run_event_036_id_039_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(30)
	match _branch_0:
		0:
			GameRegistry.set_switch(251, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_036_id_039_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(50)
	match _branch_0:
		0:
			GameRegistry.set_switch(251, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_036_id_039_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(70)
	match _branch_0:
		0:
			GameRegistry.set_switch(251, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_036_id_039_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(90)
	match _branch_0:
		0:
			GameRegistry.set_switch(251, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_036_id_039_p6() -> void:
	await EventDirector.call_map_event(68, 3)

func run_event_037_id_040_p0() -> void:
	pass

func run_event_037_id_040_p1() -> void:
	await MenuStack.show_message("NSKer:\n   I promised that I would\ndo anything for you if you\nshut these machines down.\n   Now, what'll it be?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Money", "Food", "Advice"])
	match _branch_0:
		0:
			await MenuStack.show_message("NSKer:\n   Well, I don't have much\nbut here, take this-", 0)
			AudioDirector.play_sfx(28, 10)
			await MenuStack.show_message("You received:\n     400 loose change!", 0)
			GameRegistry.change_currency(400)
			await MenuStack.show_message("Tim:\n   THANKS!", 0)
			GameRegistry.set_switch(21, true)
			return
		1:
			await MenuStack.show_message("NSKer:\n   Well, I don't have much\nbut here, take this-", 0)
			AudioDirector.play_sfx(46, 10)
			await MenuStack.show_message("You received:\n5 bottles of Mountain Dew!", 0)
			GameRegistry.add_item(62, 1)
			GameRegistry.add_item(62, 1)
			GameRegistry.add_item(62, 1)
			GameRegistry.add_item(62, 1)
			GameRegistry.add_item(62, 1)
			await MenuStack.show_message("Tim:\n   THANKS!", 0)
			GameRegistry.set_switch(21, true)
			return
		_:
			await MenuStack.show_message("NSKer:\n   I do have helpful piece\nof info:\n   There is a pair of shoes\nthat will allow you to walk\nover slippery floors. These\nshoes can be found in the\nCRIB, but you'll need a KEY\nto get them. It can be\nfound here in ASSEMBLY.\n\nAlso, I hear that there is\nanother CRIB KEY in the\nGRIND. It will be benefic-\nial for you to find it.", 0)
			await MenuStack.show_message("Tim:\n   THANKS!", 0)
			GameRegistry.set_switch(21, true)

func run_event_037_id_040_p2() -> void:
	await MenuStack.show_message("NSKer:\n  If you can shut down this\nline, I promise I will do\nanything for you.", 0)
	EventDirector.set_active_event_dir(2)

func run_event_038_id_041_p0() -> void:
	await MenuStack.show_message("NSKer:\n  That's a load off!", 0)

func run_event_038_id_041_p1() -> void:
	await MenuStack.show_message("NSKer:\n   I'm being forced to do\nterrible things...", 0)

func run_event_039_id_042_p0() -> void:
	await MenuStack.show_message("Oh, my!", 2)

func run_event_039_id_042_p1() -> void:
	await MenuStack.show_message("NSKer:\n   Are you here to save me?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Oh, my!", 2)
			return
		_:
			await MenuStack.show_message("Oh, my!", 2)

func run_event_040_id_044_p0() -> void:
	pass

func run_event_040_id_044_p1() -> void:
	AudioDirector.play_sfx(55, 10)
	GameRegistry.set_switch(248, true)
	GameRegistry.add_item(134, 1)
	await EventDirector.call_map_event(67, 1)

func run_event_040_id_044_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			GameRegistry.set_switch(248, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_040_id_044_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			GameRegistry.set_switch(248, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_040_id_044_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			GameRegistry.set_switch(248, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_040_id_044_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(80)
	match _branch_0:
		0:
			GameRegistry.set_switch(248, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_040_id_044_p6() -> void:
	await EventDirector.call_map_event(68, 2)

func run_event_041_id_045_p0() -> void:
	pass

func run_event_041_id_045_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_042_id_053_p0() -> void:
	pass

func run_event_042_id_053_p1() -> void:
	AudioDirector.play_sfx(55, 10)
	GameRegistry.set_switch(250, true)
	GameRegistry.add_item(134, 1)
	await EventDirector.call_map_event(67, 1)

func run_event_042_id_053_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(20)
	match _branch_0:
		0:
			GameRegistry.set_switch(250, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_042_id_053_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(40)
	match _branch_0:
		0:
			GameRegistry.set_switch(250, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_042_id_053_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(60)
	match _branch_0:
		0:
			GameRegistry.set_switch(250, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_042_id_053_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	var _branch_0: int = EventDirector.eval_rand_branch_2(80)
	match _branch_0:
		0:
			GameRegistry.set_switch(250, true)
			GameRegistry.add_item(134, 1)
			await EventDirector.call_map_event(67, 1)
			return
		_:
			await EventDirector.call_map_event(68, 1)

func run_event_042_id_053_p6() -> void:
	await EventDirector.call_map_event(68, 2)

func run_event_043_id_055_p0() -> void:
	pass

func run_event_043_id_055_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(236, true)
	GameRegistry.set_switch(313, true)

func run_event_043_id_055_p2() -> void:
	pass

func run_event_043_id_055_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(236, true)

func run_event_044_id_056_p0() -> void:
	pass

func run_event_044_id_056_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_045_id_059_p0() -> void:
	pass

func run_event_046_id_060_p0() -> void:
	pass

func run_event_046_id_060_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(317, true)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	GameRegistry.set_switch(323, true)
	await EventDirector.call_map_event(92, 5)

func run_event_046_id_060_p2() -> void:
	pass

func run_event_046_id_060_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(317, true)
	await EventDirector.call_map_event(60, 4)

func run_event_046_id_060_p4() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_046_id_060_p5() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_047_id_062_p0() -> void:
	pass

func run_event_048_id_063_p0() -> void:
	pass

func run_event_048_id_063_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(224, true)
	GameRegistry.set_switch(311, true)

func run_event_048_id_063_p2() -> void:
	pass

func run_event_048_id_063_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(224, true)

func run_event_049_id_064_p0() -> void:
	pass

func run_event_049_id_064_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(311, true)
	GameRegistry.set_switch(225, true)

func run_event_049_id_064_p2() -> void:
	pass

func run_event_049_id_064_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(225, true)

func run_event_050_id_065_p0() -> void:
	pass

func run_event_050_id_065_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(311, true)
	GameRegistry.set_switch(226, true)

func run_event_050_id_065_p2() -> void:
	pass

func run_event_050_id_065_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(226, true)

func run_event_051_id_066_p0() -> void:
	pass

func run_event_051_id_066_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(312, true)
	GameRegistry.set_switch(218, true)

func run_event_051_id_066_p2() -> void:
	pass

func run_event_051_id_066_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(218, true)

func run_event_052_id_067_p0() -> void:
	await MenuStack.show_message("Tim:\n  We're no match for those\nbeasts without Jim's Cart!", 0)
	GameRegistry.set_switch(497, false)

func run_event_052_id_067_p1() -> void:
	AudioDirector.play_sfx(18, 7)
	await MenuStack.run_battle([14], 3, true)
	AudioDirector.play_sfx(8, 7)
	GameRegistry.set_switch(497, true)
	await GameMain.change_map(14, Vector2i(32, 35), 3)

func run_event_052_id_067_p2() -> void:
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You were victorious!", 0)

func run_event_053_id_068_p0() -> void:
	await MenuStack.show_message("Use something to SCOOP up\nthis trash.", 0)

func run_event_053_id_068_p1() -> void:
	await MenuStack.show_message("You've encountered a pile\nof THOSE PAPER RIBBONS!", 0)
	GameRegistry.set_switch(267, true)
	await EventDirector.call_map_event(68, 4)

func run_event_053_id_068_p2() -> void:
	await MenuStack.show_message("You've encountered a pile\nof THOSE STRINGY THINGS!", 0)
	GameRegistry.set_switch(46, true)
	await EventDirector.call_map_event(68, 4)

func run_event_053_id_068_p3() -> void:
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 9)
	await MenuStack.show_message("You have become severely\nannoyed. HP -10", 0)
	GameRegistry.change_party_hp(-10)

func run_event_054_id_069_p0() -> void:
	pass

func run_event_054_id_069_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(233, true)
	GameRegistry.set_switch(310, true)

func run_event_054_id_069_p2() -> void:
	pass

func run_event_054_id_069_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(233, true)

func run_event_055_id_070_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	AudioDirector.play_sfx(30, 13)
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			var _branch_1: int = EventDirector.eval_rand_branch_3(33, 33)
			match _branch_1:
				0:
					return
				1:
					await MenuStack.show_message("A Keen-Fine Hook!", 0)
					GameRegistry.add_item(129, 1)
					return
				_:
					await MenuStack.show_message("Trash", 0)
					GameRegistry.add_item(134, 1)
					return
		1:
			await MenuStack.show_message("No-Doz", 0)
			GameRegistry.add_item(74, 1)
			return
		_:
			await MenuStack.show_message("Mentos", 0)
			GameRegistry.add_item(88, 1)

func run_event_056_id_072_p0() -> void:
	pass

func run_event_056_id_072_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(318, true)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	GameRegistry.set_switch(323, true)
	await EventDirector.call_map_event(92, 5)

func run_event_056_id_072_p2() -> void:
	pass

func run_event_056_id_072_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(318, true)
	await EventDirector.call_map_event(72, 4)

func run_event_056_id_072_p4() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_056_id_072_p5() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_057_id_073_p0() -> void:
	pass

func run_event_057_id_073_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(234, true)
	GameRegistry.set_switch(313, true)

func run_event_057_id_073_p2() -> void:
	pass

func run_event_057_id_073_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(234, true)

func run_event_058_id_074_p0() -> void:
	await MenuStack.show_message("Cart:\n Now, let's crush those\ndamned beasts!", 0)

func run_event_058_id_074_p1() -> void:
	await ScreenFX.play_screen_effect(5, 76, 1, 0)
	AudioDirector.play_bgm(30)
	GameRegistry.revive_and_restore_party()
	await MenuStack.show_message("Cart:\n   Hey, guys! Have you been\nlooking for me?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.show_message("Cart:\n   Well then, what are you\nwaiting for?\n\n          Hop in!\n\nTim:\n   But, I don't think\nthat's --\nCart:\n   I said HOP IN!", 0)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(56, 10)
			PartyCaterpillar.set_hero_gfx(1, 0, 0)
			GameRegistry.remove_party_member(1)
			GameRegistry.set_leader(2)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(56, 11)
			PartyCaterpillar.set_hero_gfx(2, 0, 0)
			GameRegistry.set_leader(3)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(56, 12)
			PartyCaterpillar.set_hero_gfx(3, 0, 0)
			GameRegistry.set_leader(4)
			await ScreenFX.wait_psx_frames(8)
			AudioDirector.play_sfx(56, 13)
			PartyCaterpillar.set_hero_gfx(4, 0, 0)
			GameRegistry.add_item(33, 1)
			GameRegistry.add_item(24, 1)
			GameRegistry.set_switch(207, true)
			AudioDirector.play_bgm(17)
			AudioDirector.adjust_bgm_speed(10)
			GameRegistry.add_hero_by_id(5)
			GameRegistry.set_leader(5)
			PartyCaterpillar.set_leader_facing(3)
			await EventDirector.call_map_event(74, 3)
			return
		_:
			pass

func run_event_058_id_074_p2() -> void:
	await MenuStack.show_message("HELP!", 2)

func run_event_059_id_075_p0() -> void:
	pass

func run_event_059_id_075_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(239, true)
	GameRegistry.set_switch(314, true)

func run_event_059_id_075_p2() -> void:
	pass

func run_event_059_id_075_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(239, true)

func run_event_060_id_076_p0() -> void:
	await PartyCaterpillar.move_party_to(Vector2i(30, 35))
	await EventDirector.call_map_event(92, 7)

func run_event_060_id_076_p1() -> void:
	await ScreenFX.fade_screen_tint(6, 128, 128, 128)
	await PartyCaterpillar.move_party_to(Vector2i(5, 35))
	PartyCaterpillar.set_leader_facing(1)
	PartyCaterpillar.set_hero_visible(true)
	await EventDirector.call_map_event(76, 3)

func run_event_060_id_076_p2() -> void:
	pass

func run_event_061_id_077_p0() -> void:
	pass

func run_event_061_id_077_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(240, true)
	GameRegistry.set_switch(315, true)

func run_event_061_id_077_p2() -> void:
	pass

func run_event_061_id_077_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(240, true)

func run_event_062_id_079_p0() -> void:
	await MenuStack.show_message("NSKer:\n   Thank you! The yoke of\noppression has been lifted!\nSee ya in the breakroom!", 0)

func run_event_062_id_079_p1() -> void:
	await MenuStack.show_message("NSKer:\n   Help, help! I'm being\nrepressed!", 0)

func run_event_063_id_080_p0() -> void:
	pass

func run_event_063_id_080_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(241, true)
	GameRegistry.set_switch(315, true)

func run_event_063_id_080_p2() -> void:
	pass

func run_event_063_id_080_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(241, true)

func run_event_064_id_081_p0() -> void:
	pass

func run_event_064_id_081_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(232, true)
	GameRegistry.set_switch(310, true)

func run_event_064_id_081_p2() -> void:
	pass

func run_event_064_id_081_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(232, true)

func run_event_065_id_082_p0() -> void:
	pass

func run_event_065_id_082_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(231, true)
	GameRegistry.set_switch(310, true)

func run_event_065_id_082_p2() -> void:
	pass

func run_event_065_id_082_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(231, true)

func run_event_066_id_084_p0() -> void:
	pass

func run_event_066_id_084_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(319, true)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	GameRegistry.set_switch(323, true)
	await EventDirector.call_map_event(92, 5)

func run_event_066_id_084_p2() -> void:
	pass

func run_event_066_id_084_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(319, true)
	await EventDirector.call_map_event(84, 4)

func run_event_066_id_084_p4() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_066_id_084_p5() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_067_id_085_p0() -> void:
	pass

func run_event_067_id_085_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(235, true)
	GameRegistry.set_switch(313, true)

func run_event_067_id_085_p2() -> void:
	pass

func run_event_067_id_085_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(235, true)

func run_event_068_id_086_p0() -> void:
	pass

func run_event_068_id_086_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(320, true)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	GameRegistry.set_switch(323, true)
	await EventDirector.call_map_event(92, 5)

func run_event_068_id_086_p2() -> void:
	pass

func run_event_068_id_086_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(320, true)
	await EventDirector.call_map_event(86, 4)

func run_event_068_id_086_p4() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_068_id_086_p5() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_069_id_087_p0() -> void:
	pass

func run_event_069_id_087_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(238, true)
	GameRegistry.set_switch(314, true)

func run_event_069_id_087_p2() -> void:
	pass

func run_event_069_id_087_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(238, true)

func run_event_070_id_088_p0() -> void:
	pass

func run_event_070_id_088_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(237, true)
	GameRegistry.set_switch(314, true)

func run_event_070_id_088_p2() -> void:
	pass

func run_event_070_id_088_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(237, true)

func run_event_071_id_089_p0() -> void:
	pass

func run_event_071_id_089_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(321, true)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	GameRegistry.set_switch(323, true)
	await EventDirector.call_map_event(92, 5)

func run_event_071_id_089_p2() -> void:
	pass

func run_event_071_id_089_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(321, true)
	await EventDirector.call_map_event(89, 4)

func run_event_071_id_089_p4() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_071_id_089_p5() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_072_id_090_p0() -> void:
	pass

func run_event_072_id_090_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(242, true)
	GameRegistry.set_switch(315, true)

func run_event_072_id_090_p2() -> void:
	pass

func run_event_072_id_090_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.play_screen_effect(0, 16, 1, 0)
	GameRegistry.set_switch(242, true)

func run_event_073_id_091_p0() -> void:
	pass

func run_event_073_id_091_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(322, true)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	GameRegistry.set_switch(323, true)
	await EventDirector.call_map_event(92, 5)

func run_event_073_id_091_p2() -> void:
	pass

func run_event_073_id_091_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(322, true)
	await EventDirector.call_map_event(91, 4)

func run_event_073_id_091_p4() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_073_id_091_p5() -> void:
	await EventDirector.call_map_event(67, 2)

func run_event_074_id_092_p0() -> void:
	pass

func run_event_074_id_092_p1() -> void:
	await MenuStack.show_message("Uh-oh.", 2)
	await EventDirector.move_active_event_to(Vector2i(32, 28), 0)
	PartyCaterpillar.set_leader_facing(0)
	await MenuStack.show_message("Cart:\n  It's...running away.\n\nTim:\n  Looks like it's headed in\nthe direction of the FILTER\nROOM.\n\n\nCart:\n  Strange. Maybe Jim will\nknow what to make of it.\nI'll take you guys back to\nhim.", 0)
	await PartyCaterpillar.move_party_to(Vector2i(62, 35))
	await PartyCaterpillar.move_party_to(Vector2i(62, 59))
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(62, 48), 0)

func run_event_074_id_092_p2() -> void:
	AudioDirector.play_bgm(15)
	await EventDirector.call_map_event(76, 2)

func run_event_074_id_092_p3() -> void:
	await MenuStack.show_message("Cart:\n  That's the last of 'em.\nNow we can get back to-", 0)
	AudioDirector.play_bgm(0)
	ScreenFX.set_screen_tint(7, 0, 0, 0)
	PartyCaterpillar.set_hero_visible(false)
	await PartyCaterpillar.move_party_to(Vector2i(32, 35))
	await EventDirector.move_active_event_to(Vector2i(32, 29), 16)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p2.png", 2)
	ScreenFX.set_screen_tint(7, 128, 80, 40)
	await EventDirector.move_active_event_to(Vector2i(32, 35), 0)
	await EventDirector.call_map_event(92, 6)

func run_event_074_id_092_p4() -> void:
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(23, 2)

func run_event_074_id_092_p5() -> void:
	await ScreenFX.play_screen_effect(9, 12, 1, 0)
	await EventDirector.call_map_event(92, 4)

func run_event_074_id_092_p6() -> void:
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(15)
	await ScreenFX.fade_screen_tint(7, 128, 80, 40)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p2.png", 2)
	AudioDirector.play_sfx(55, 8)
	await ScreenFX.wait_psx_frames(10)
	await EventDirector.call_map_event(94, 2)

func run_event_074_id_092_p7() -> void:
	pass

func run_event_075_id_093_p0() -> void:
	pass

func run_event_075_id_093_p1() -> void:
	EventDirector.set_active_event_dir(1)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	AudioDirector.play_sfx(15, 9)
	await ScreenFX.wait_psx_frames(7)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(23, 3)

func run_event_075_id_093_p2() -> void:
	await EventDirector.move_active_event_to(Vector2i(32, 34), 0)
	await EventDirector.move_active_event_to(Vector2i(31, 35), 0)
	EventDirector.set_active_event_dir(1)
	await MenuStack.show_message("?!", 2)
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(11, 2)

func run_event_075_id_093_p3() -> void:
	pass

func run_event_075_id_093_p4() -> void:
	await EventDirector.move_active_event_to(Vector2i(24, 34), 16)
	await EventDirector.call_map_event(95, 3)

func run_event_075_id_093_p5() -> void:
	AudioDirector.play_sfx(12, 0)
	AudioDirector.play_sfx(12, 18)
	await ScreenFX.wait_psx_frames(7)
	await EventDirector.call_map_event(95, 2)

func run_event_075_id_093_p6() -> void:
	pass

func run_event_076_id_094_p0() -> void:
	pass

func run_event_076_id_094_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(32, 41), 16)
	await EventDirector.call_map_event(93, 3)

func run_event_076_id_094_p2() -> void:
	AudioDirector.play_sfx(12, 0)
	AudioDirector.play_sfx(12, 18)
	await ScreenFX.wait_psx_frames(7)
	await EventDirector.call_map_event(93, 2)

func run_event_076_id_094_p3() -> void:
	pass

func run_event_077_id_095_p0() -> void:
	pass

func run_event_077_id_095_p1() -> void:
	await EventDirector.move_active_event_to(Vector2i(32, 27), 16)
	await ScreenFX.wait_psx_frames(10)
	GameRegistry.set_switch(307, true)
	await EventDirector.call_map_event(92, 3)

func run_event_077_id_095_p2() -> void:
	GameRegistry.revive_and_restore_party()
	AudioDirector.play_sfx(12, 0)
	AudioDirector.play_sfx(12, 18)
	await EventDirector.call_map_event(94, 3)

func run_event_077_id_095_p3() -> void:
	pass

func run_event_078_id_108_p0() -> void:
	pass

func run_event_078_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_079_id_110_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	await EventDirector.move_active_event(2, 1, 0)

func run_event_079_id_110_p1() -> void:
	await MenuStack.show_message("There is a HORDE OF BOXES\nin this bin.\n\nWill you battle?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			await MenuStack.run_battle([35], 3, false)
			AudioDirector.play_sfx(75, 10)
			await MenuStack.show_message("The HORDE OF BOXES has been\nsubdued!", 0)
			GameRegistry.set_switch(258, true)
			await EventDirector.call_map_event(4, 4)
			return
		_:
			pass

func run_event_080_id_002_p0() -> void:
	pass

func run_event_080_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(183, true)

func run_event_081_id_072_p0() -> void:
	pass

func run_event_081_id_072_p1() -> void:
	await EventDirector.call_map_event(70, 1)

func run_event_082_id_018_p0() -> void:
	pass

func run_event_082_id_018_p1() -> void:
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You found Craig's Knife!!", 0)
	GameRegistry.add_item(82, 1)

func run_event_083_id_023_p0() -> void:
	pass

func run_event_083_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(346, true)

func run_event_084_id_023_p0() -> void:
	pass

func run_event_084_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(345, true)

func run_event_085_id_023_p0() -> void:
	pass

func run_event_085_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(347, true)

func run_event_086_id_023_p0() -> void:
	pass

func run_event_086_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(348, true)

func run_event_087_id_023_p0() -> void:
	pass

func run_event_087_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(349, true)

func run_event_088_id_072_p0() -> void:
	pass

func run_event_088_id_072_p1() -> void:
	await EventDirector.call_map_event(70, 1)

func run_event_089_id_072_p0() -> void:
	pass

func run_event_089_id_072_p1() -> void:
	await EventDirector.call_map_event(70, 1)

func run_event_090_id_072_p0() -> void:
	pass

func run_event_090_id_072_p1() -> void:
	await EventDirector.call_map_event(70, 1)

func run_event_091_id_072_p0() -> void:
	pass

func run_event_091_id_072_p1() -> void:
	await EventDirector.call_map_event(70, 1)

func run_event_092_id_032_p0() -> void:
	pass

func run_event_092_id_032_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   A new Dust Mop Grip!", 0)
	GameRegistry.add_item(125, 1)

func run_event_093_id_013_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(1, 33), 0)

func run_event_093_id_013_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_093_id_013_p2() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(1, 32), 0)

func run_event_094_id_013_p0() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(1, 33), 0)

func run_event_094_id_013_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_094_id_013_p2() -> void:
	GameRegistry.set_switch(119, true)
	await GameMain.change_map(10, Vector2i(1, 32), 0)

func run_event_095_id_046_p0() -> void:
	pass

func run_event_095_id_046_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_096_id_046_p0() -> void:
	pass

func run_event_096_id_046_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_097_id_056_p0() -> void:
	pass

func run_event_097_id_056_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_098_id_056_p0() -> void:
	pass

func run_event_098_id_056_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_099_id_108_p0() -> void:
	pass

func run_event_099_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_100_id_108_p0() -> void:
	pass

func run_event_100_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_101_id_108_p0() -> void:
	pass

func run_event_101_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_102_id_108_p0() -> void:
	pass

func run_event_102_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)
	await EventDirector.call_map_event(74, 1)

func run_event_103_id_027_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	await GameMain.change_map(14, Vector2i(32, 7), 0)

func run_event_103_id_027_p1() -> void:
	await MenuStack.show_message("Cart:\n We're not finished in here\nyet.", 0)

func run_event_103_id_027_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	await GameMain.change_map(14, Vector2i(32, 7), 0)

func run_event_104_id_025_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(495, true)
	await GameMain.change_map(14, Vector2i(32, 12), 0)

func run_event_104_id_025_p1() -> void:
	await EventDirector.call_map_event(7, 1)

func run_event_105_id_010_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(15, Vector2i(37, 6), 0)

func run_event_106_id_010_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(15, Vector2i(37, 6), 0)

func run_event_107_id_001_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 27), 0)

func run_event_107_id_001_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_107_id_001_p2() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 27), 0)

func run_event_108_id_001_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 27), 0)

func run_event_108_id_001_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_108_id_001_p2() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 27), 0)

func run_event_109_id_001_p0() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 27), 0)

func run_event_109_id_001_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_109_id_001_p2() -> void:
	GameRegistry.set_switch(162, true)
	await GameMain.change_map(13, Vector2i(63, 27), 0)

func run_event_110_id_019_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(161, true)
	await GameMain.change_map(12, Vector2i(29, 48), 0)

func run_event_110_id_019_p1() -> void:
	await EventDirector.call_map_event(27, 2)

func run_event_110_id_019_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(12, Vector2i(30, 48), 0)

func run_event_111_id_038_p0() -> void:
	pass

func run_event_111_id_038_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_112_id_038_p0() -> void:
	pass

func run_event_112_id_038_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_113_id_038_p0() -> void:
	pass

func run_event_113_id_038_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_114_id_037_p0() -> void:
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

func run_event_114_id_037_p1() -> void:
	await MenuStack.show_message("\n     Assembly Dumpster", 0)

func run_event_115_id_037_p0() -> void:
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

func run_event_115_id_037_p1() -> void:
	await MenuStack.show_message("\n     Assembly Dumpster", 0)

func run_event_116_id_002_p0() -> void:
	pass

func run_event_116_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(474, true)
	await EventDirector.call_map_event(2, 2)

func run_event_117_id_003_p0() -> void:
	pass

func run_event_117_id_003_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(183, true)

func run_event_118_id_048_p0() -> void:
	pass

func run_event_119_id_062_p0() -> void:
	pass
