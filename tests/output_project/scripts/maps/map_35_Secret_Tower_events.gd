extends Node2D
## Generated PS1 RPG Maker map script for Map 35: Secret Tower

@export var map_id: int = 35
@export var map_name: String = "Secret Tower"
@export var map_width: int = 27
@export var map_height: int = 40
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_188.png"
@export var encounter_zone: Dictionary = {"sys_index": 32, "map_name": "Secret Tower", "rate": 1, "battle_bg_id": 7, "monster_ids": [3, 7, 1, 19, 26, 9], "monster_names": ["Cut-Box", "Blue Polyrex", "Mold", "Red MG-28", "Fungi", "Griffin"], "raw": [1, 7, 26, 9, 0, 0, 0, 0, 0, 3, 61, 7, 1, 19, 7, 26, 9, 0, 0, 0, 0, 0, 3, 0, 0, 5, 2, 18, 30, 5, 5, 40, 23, 0, 0, 0, 0, 0, 0, 7, 16, 40, 4, 3, 40, 0, 0, 0, 0, 0, 0, 0, 3, 8, 19, 8, 4, 23]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 13, "y": 27, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 103, "sprite_file": "obj_67.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 13, "y": 24, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 15, "y": 20, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 117, "sprite_file": "obj_75_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 14, "y": 19, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 46, "sprite_file": "obj_2E.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}, {"event_index": 4, "event_id": 2, "x": 10, "y": 20, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 32}], "func_name": "run_event_004_id_002_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 31, "sprite_file": "char_builtin_1F_p2.png", "initial_facing": 1, "move_type": 0, "fixed_facing": false, "trigger_kind": "use_item", "trigger_byte": 20, "trigger_dir_mask": 16, "is_ghost": false, "required_item_id": 142, "conditions": [], "func_name": "run_event_004_id_002_p1"}]}]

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
	pass

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	await GameMain.change_map(18, Vector2i(58, 12), 0)

func run_event_002_id_002_p0() -> void:
	pass

func run_event_003_id_003_p0() -> void:
	pass

func run_event_004_id_002_p0() -> void:
	pass

func run_event_004_id_002_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await MenuStack.show_message("Inside the skeleton you\nfound -", 0)
	AudioDirector.play_sfx(51, 7)
	await MenuStack.show_message("\n      a Glass Hook!!", 0)
	GameRegistry.add_item(141, 1)
	await MenuStack.show_message("?", 1)
	await MenuStack.show_message("Colby:\n  But what's with his green\ndress?\nJames:\n  A tunic maybe?\n\nCraig:\n What a fairy this guy was!", 0)
	AudioDirector.play_sfx(77, 10)
