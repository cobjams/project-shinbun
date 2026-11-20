extends Node2D
## Generated PS1 RPG Maker map script for Map 31: Maze left

@export var map_id: int = 31
@export var map_name: String = "Maze left"
@export var map_width: int = 27
@export var map_height: int = 27
@export var bgm_id: int = 34
@export var tileset_atlas: String = "tileset_rec_012.png"
@export var encounter_zone: Dictionary = {"sys_index": 29, "map_name": "Maze left", "rate": 4, "battle_bg_id": 3, "monster_ids": [24, 25, 33, 3, 34, 23, 4, 20, 22], "monster_names": ["The 'SMELL\"", "The 'NOISE\"", "Land Shark", "Cut-Box", "ACME-Gridley", "Mart-eeny", "P-3 Box", "HAB Grease", "Golden Bat"], "raw": [4, 3, 20, 22, 24, 25, 33, 0, 3, 34, 57, 23, 3, 4, 3, 20, 22, 24, 25, 33, 0, 3, 62, 15, 1, 14, 21, 25, 24, 0, 0, 0, 0, 0, 5, 62, 41, 2, 12, 21, 25, 24, 0, 0, 0, 0, 0, 3, 45, 5, 17, 3, 29, 19, 24, 0, 0, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 17, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 11, "y": 13, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 106}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p1"}]}]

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
			await GameMain.change_map(26, Vector2i(9, 13), 0)
			return
		1:
			await GameMain.change_map(28, Vector2i(8, 16), 0)
			return
		_:
			await GameMain.change_map(30, Vector2i(10, 14), 0)

func run_event_001_id_001_p0() -> void:
	pass

func run_event_001_id_001_p1() -> void:
	AudioDirector.play_sfx(74, 2)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([44], 3, false)
	GameRegistry.set_switch(106, true)
