extends Node2D
## Generated PS1 RPG Maker map script for Map 34: Tower 1-11

@export var map_id: int = 34
@export var map_name: String = "Tower 1-11"
@export var map_width: int = 27
@export var map_height: int = 40
@export var bgm_id: int = 0
@export var tileset_atlas: String = "tileset_rec_179.png"
@export var encounter_zone: Dictionary = {"sys_index": 31, "map_name": "Tower 1-11", "rate": 22, "battle_bg_id": 2, "monster_ids": [19, 3, 23, 35, 15, 7, 24, 25], "monster_names": ["Red MG-28", "Cut-Box", "Mart-eeny", "Box Hordes", "Marty Crabs", "Blue Polyrex", "The 'SMELL\"", "The 'NOISE\""], "raw": [22, 2, 10, 7, 19, 0, 0, 0, 0, 0, 0, 3, 23, 35, 15, 3, 7, 24, 25, 0, 0, 0, 0, 0, 3, 0, 0, 4, 2, 61, 41, 1, 10, 7, 26, 9, 0, 0, 0, 0, 0, 3, 11, 56, 16, 1, 7, 26, 9, 0, 0, 0, 0, 0, 5, 11, 30, 17]}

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
