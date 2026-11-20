extends Node2D
## Generated PS1 RPG Maker map script for Map 33: Igloo 4

@export var map_id: int = 33
@export var map_name: String = "Igloo 4"
@export var map_width: int = 27
@export var map_height: int = 27
@export var bgm_id: int = 0
@export var tileset_atlas: String = "tileset_rec_204.png"
@export var encounter_zone: Dictionary = {"sys_index": 30, "map_name": "Igloo 4", "rate": 12, "battle_bg_id": 0, "monster_ids": [5, 24, 3, 19, 21, 42, 18, 12, 1], "monster_names": ["I'm VINEMAN!", "The 'SMELL\"", "Cut-Box", "Red MG-28", "Orange Bat", "SAMUS", "Umm....?", "Steve Huddle", "Mold"], "raw": [0, 0, 3, 7, 5, 24, 3, 19, 21, 24, 0, 0, 0, 0, 0, 3, 42, 18, 12, 1, 3, 33, 25, 20, 0, 0, 0, 0, 3, 4, 2, 21, 6, 13, 2, 7, 0, 0, 0, 0, 0, 0, 0, 3, 19, 9, 4, 8, 7, 26, 27, 0, 0, 0, 0, 0, 3, 20]}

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
