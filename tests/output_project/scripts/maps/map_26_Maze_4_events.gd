extends Node2D
## Generated PS1 RPG Maker map script for Map 26: Maze 4

@export var map_id: int = 26
@export var map_name: String = "Maze 4"
@export var map_width: int = 27
@export var map_height: int = 27
@export var bgm_id: int = 34
@export var tileset_atlas: String = "tileset_rec_012.png"
@export var encounter_zone: Dictionary = {"sys_index": 24, "map_name": "Maze 4", "rate": 6, "battle_bg_id": 0, "monster_ids": [4, 20, 24, 3, 21, 17, 10, 1], "monster_names": ["P-3 Box", "HAB Grease", "The 'SMELL\"", "Cut-Box", "Orange Bat", "Horned Whale", "Green Bat", "Mold"], "raw": [6, 21, 14, 1, 4, 20, 24, 0, 0, 0, 0, 0, 3, 21, 17, 10, 1, 3, 20, 0, 0, 0, 0, 0, 0, 3, 21, 29, 10, 1, 3, 20, 0, 0, 0, 0, 0, 0, 3, 34, 22, 12, 1, 3, 33, 25, 20, 0, 0, 0, 0, 3, 40, 26, 13, 1, 0, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 13, "y": 18, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 13, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 18, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 8, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}, {"event_index": 4, "event_id": 4, "x": 10, "y": 11, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p0"}]}, {"event_index": 5, "event_id": 4, "x": 15, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 21, "sprite_file": "obj_15_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_004_p0"}]}]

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
	ScreenFX.set_screen_tint(1, 72, 128, 128)

func run_event_000_id_000_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(26, Vector2i(13, 10), 0)
			return
		1:
			await GameMain.change_map(29, Vector2i(13, 11), 0)
			return
		_:
			await GameMain.change_map(23, Vector2i(25, 12), 0)

func run_event_001_id_001_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(26, Vector2i(13, 17), 0)
			return
		1:
			await GameMain.change_map(28, Vector2i(13, 31), 0)
			return
		_:
			await GameMain.change_map(27, Vector2i(13, 31), 0)

func run_event_002_id_002_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(26, Vector2i(9, 13), 0)
			return
		1:
			await GameMain.change_map(30, Vector2i(10, 14), 0)
			return
		_:
			await GameMain.change_map(28, Vector2i(8, 16), 0)

func run_event_003_id_003_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(26, Vector2i(17, 13), 0)
			return
		1:
			await GameMain.change_map(28, Vector2i(18, 25), 0)
			return
		_:
			await GameMain.change_map(31, Vector2i(16, 14), 0)

func run_event_004_id_004_p0() -> void:
	pass

func run_event_005_id_004_p0() -> void:
	pass
