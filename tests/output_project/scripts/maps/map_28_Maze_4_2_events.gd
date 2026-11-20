extends Node2D
## Generated PS1 RPG Maker map script for Map 28: Maze 4-2

@export var map_id: int = 28
@export var map_name: String = "Maze 4-2"
@export var map_width: int = 27
@export var map_height: int = 40
@export var bgm_id: int = 34
@export var tileset_atlas: String = "tileset_rec_012.png"
@export var encounter_zone: Dictionary = {"sys_index": 26, "map_name": "Maze 4-2", "rate": 3, "battle_bg_id": 0, "monster_ids": [8, 25, 24, 22, 3, 31, 13, 10], "monster_names": ["Beard-Wraith", "The 'NOISE\"", "The 'SMELL\"", "Golden Bat", "Cut-Box", "MILICRON C.", "Shelob", "Green Bat"], "raw": [3, 31, 26, 3, 8, 25, 24, 22, 0, 0, 0, 0, 0, 3, 31, 13, 3, 10, 25, 24, 22, 0, 0, 0, 0, 0, 3, 9, 43, 11, 1, 4, 25, 0, 0, 0, 0, 0, 0, 3, 21, 47, 10, 1, 20, 0, 0, 0, 0, 0, 0, 0, 3, 21, 39, 10, 1, 20]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 13, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 19, "y": 25, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 7, "y": 16, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 13, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}]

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
	pass

func run_event_000_id_000_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(28, Vector2i(13, 9), 0)
			return
		1:
			await GameMain.change_map(26, Vector2i(13, 10), 0)
			return
		_:
			await GameMain.change_map(29, Vector2i(13, 11), 0)

func run_event_001_id_001_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(28, Vector2i(8, 16), 0)
			return
		1:
			await GameMain.change_map(26, Vector2i(9, 13), 0)
			return
		_:
			pass

func run_event_002_id_002_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(28, Vector2i(18, 25), 0)
			return
		1:
			await GameMain.change_map(26, Vector2i(17, 13), 0)
			return
		_:
			pass

func run_event_003_id_003_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(28, Vector2i(13, 31), 0)
			return
		1:
			await GameMain.change_map(26, Vector2i(13, 17), 0)
			return
		_:
			await GameMain.change_map(27, Vector2i(13, 31), 0)
