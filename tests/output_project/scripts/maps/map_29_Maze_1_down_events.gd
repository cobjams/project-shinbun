extends Node2D
## Generated PS1 RPG Maker map script for Map 29: Maze 1 down

@export var map_id: int = 29
@export var map_name: String = "Maze 1 down"
@export var map_width: int = 27
@export var map_height: int = 27
@export var bgm_id: int = 34
@export var tileset_atlas: String = "tileset_rec_012.png"
@export var encounter_zone: Dictionary = {"sys_index": 27, "map_name": "Maze 1 down", "rate": 12, "battle_bg_id": 0, "monster_ids": [3, 20, 39, 1, 12, 22, 33], "monster_names": ["Cut-Box", "HAB Grease", "D4M-ed Fish", "Mold", "Steve Huddle", "Golden Bat", "Land Shark"], "raw": [0, 0, 0, 0, 0, 0, 0, 3, 20, 39, 1, 12, 22, 33, 0, 0, 0, 0, 0, 0, 3, 20, 14, 1, 9, 22, 33, 20, 0, 0, 0, 0, 0, 3, 20, 25, 1, 8, 22, 33, 0, 0, 0, 0, 0, 0, 3, 53, 22, 3, 5, 4, 3, 20, 22, 24, 25, 33]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 13, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 13, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 94, "sprite_file": "obj_5E_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}]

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
			await GameMain.change_map(28, Vector2i(13, 31), 0)
			return
		1:
			await GameMain.change_map(26, Vector2i(13, 17), 0)
			return
		_:
			await GameMain.change_map(27, Vector2i(13, 31), 0)

func run_event_001_id_001_p0() -> void:
	await MenuStack.show_message("Fill empty pail with water?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.add_item(53, -1)
			GameRegistry.add_item(52, 1)
			return
		_:
			pass
