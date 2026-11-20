extends Node2D
## Generated PS1 RPG Maker map script for Map 36: Tower 1-23

@export var map_id: int = 36
@export var map_name: String = "Tower 1-23"
@export var map_width: int = 27
@export var map_height: int = 40
@export var bgm_id: int = 0
@export var tileset_atlas: String = "tileset_rec_191.png"
@export var encounter_zone: Dictionary = {"sys_index": 33, "map_name": "Tower 1-23", "rate": 12, "battle_bg_id": 0, "monster_ids": [3, 11, 40, 23], "monster_names": ["Cut-Box", "Mutant NSKer", "Nether Fish", "Mart-eeny"], "raw": [0, 0, 0, 0, 0, 0, 0, 3, 11, 49, 3, 3, 40, 23, 0, 0, 0, 0, 0, 0, 3, 25, 20, 6, 3, 23, 0, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]}

const INTRO_DEFS: Array = []
const EVENT_DEFS: Array = []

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
