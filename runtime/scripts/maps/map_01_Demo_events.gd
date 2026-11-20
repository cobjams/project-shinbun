extends Node2D
## Synthetic runtime self-test map exercising all shinbun_runtime autoload APIs.

@export var map_id: int = 1
@export var map_name: String = "Demo"
@export var map_width: int = 8
@export var map_height: int = 6
@export var bgm_id: int = 0
@export var tileset_atlas: String = ""
@export var encounter_zone: Dictionary = {"rate": 0, "battle_bg_id": 1, "monster_ids": []}

const INTRO_DEFS: Array = []
const EVENT_DEFS: Array = [{
	"event_index": 0,
	"event_id": 1,
	"x": 4,
	"y": 3,
	"is_treasure": false,
	"is_overlay": false,
	"pages": [{
		"page_index": 0,
		"sprite_type": "none",
		"sprite_id": 0,
		"sprite_file": "",
		"initial_facing": 2,
		"move_type": 0,
		"fixed_facing": false,
		"trigger_kind": "check",
		"trigger_byte": 2,
		"trigger_dir_mask": 0,
		"is_ghost": false,
		"required_item_id": 0,
		"conditions": [],
		"func_name": "run_event_000_id_001_p0",
	}],
}]


func _ready() -> void:
	GameRegistry.current_map_id = map_id


func get_event_defs() -> Array:
	return EVENT_DEFS


func run_intro() -> void:
	pass


func run_event_000_id_001_p0() -> void:
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(1, 10)
	PartyCaterpillar.set_leader_facing(2)
	await MenuStack.show_message("Synthetic runtime demo event.", 0)
	if EventDirector.eval_rand_branch_2(50) == 1:
		await BattleSystem.run_battle([1], 1, false)
	await MapDirector.change_map(1, Vector2i(3, 3), 0)
