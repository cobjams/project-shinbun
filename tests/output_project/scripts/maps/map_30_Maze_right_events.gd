extends Node2D
## Generated PS1 RPG Maker map script for Map 30: Maze right

@export var map_id: int = 30
@export var map_name: String = "Maze right"
@export var map_width: int = 27
@export var map_height: int = 27
@export var bgm_id: int = 34
@export var tileset_atlas: String = "tileset_rec_012.png"
@export var encounter_zone: Dictionary = {"sys_index": 28, "map_name": "Maze right", "rate": 12, "battle_bg_id": 3, "monster_ids": [3, 13, 4, 20, 22, 24, 25, 33, 6], "monster_names": ["Cut-Box", "Shelob", "P-3 Box", "HAB Grease", "Golden Bat", "The 'SMELL\"", "The 'NOISE\"", "Land Shark", "ChevronGreen"], "raw": [0, 3, 55, 30, 3, 13, 4, 3, 20, 22, 24, 25, 33, 0, 3, 55, 48, 3, 6, 4, 3, 20, 22, 24, 25, 33, 0, 3, 58, 17, 2, 4, 4, 3, 20, 22, 24, 25, 33, 0, 3, 16, 52, 5, 3, 4, 3, 20, 22, 24, 25, 33, 0, 3, 6, 57, 25, 3]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 9, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 13, "y": 14, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 1, "sprite_file": "obj_01_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 124}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 0, "sprite_file": "obj_00_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p1"}]}]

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
			await GameMain.change_map(26, Vector2i(17, 13), 0)
			return
		1:
			await GameMain.change_map(28, Vector2i(18, 25), 0)
			return
		_:
			await GameMain.change_map(31, Vector2i(16, 14), 0)

func run_event_001_id_001_p0() -> void:
	pass

func run_event_001_id_001_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	EventDirector.set_active_event_gfx("map_object", 1, "obj_01_p3.png", 3)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.add_item(56, 1)
	await MenuStack.show_message("You found:\n     a Med-kit!", 0)
