extends Node2D
## Generated PS1 RPG Maker map script for Map 27: Maze 3

@export var map_id: int = 27
@export var map_name: String = "Maze 3"
@export var map_width: int = 27
@export var map_height: int = 40
@export var bgm_id: int = 34
@export var tileset_atlas: String = "tileset_rec_012.png"
@export var encounter_zone: Dictionary = {"sys_index": 25, "map_name": "Maze 3", "rate": 25, "battle_bg_id": 0, "monster_ids": [3, 34, 30, 13, 1, 25, 20], "monster_names": ["Cut-Box", "ACME-Gridley", "Jumbo-Roll", "Shelob", "Mold", "The 'NOISE\"", "HAB Grease"], "raw": [25, 20, 0, 0, 0, 0, 3, 34, 30, 13, 1, 0, 0, 25, 20, 0, 0, 0, 0, 3, 34, 44, 15, 1, 33, 0, 25, 20, 0, 0, 0, 0, 3, 41, 48, 14, 1, 0, 0, 25, 20, 0, 0, 0, 0, 3, 31, 47, 3, 10, 25, 24, 22, 0, 0, 0, 0, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 10, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 16, "y": 8, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 13, "y": 32, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 16, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 353}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 35, "sprite_file": "char_builtin_23_p3.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p1"}]}, {"event_index": 4, "event_id": 4, "x": 10, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 373}], "func_name": "run_event_004_id_004_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p1"}]}, {"event_index": 5, "event_id": 5, "x": 10, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 373}], "func_name": "run_event_005_id_005_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 124, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 52, "conditions": [], "func_name": "run_event_005_id_005_p1"}]}]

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
	await GameMain.change_map(22, Vector2i(13, 16), 0)

func run_event_001_id_001_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(27, Vector2i(13, 31), 0)
			return
		1:
			await GameMain.change_map(26, Vector2i(13, 17), 0)
			return
		_:
			await GameMain.change_map(28, Vector2i(13, 31), 0)

func run_event_002_id_002_p0() -> void:
	var _branch_0: int = EventDirector.eval_rand_branch_3(33, 33)
	match _branch_0:
		0:
			await GameMain.change_map(27, Vector2i(16, 9), 0)
			return
		1:
			await GameMain.change_map(26, Vector2i(13, 10), 0)
			return
		_:
			await GameMain.change_map(28, Vector2i(13, 9), 0)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	AudioDirector.play_sfx(74, 2)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.run_battle([44], 3, false)
	GameRegistry.set_switch(353, true)

func run_event_004_id_004_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(373, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_004_id_004_p1() -> void:
	EventDirector.set_active_event_gfx("map_object", 97, "obj_61.png", 0)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	PartyCaterpillar.apply_hero_effect(5)
	GameRegistry.change_party_hp(-5)
	await ScreenFX.wait_psx_frames(5)
	EventDirector.set_active_event_gfx("none", 0, "", 0)

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	await EventDirector.call_map_event(4, 2)
