extends Node2D
## Synthetic runtime self-test map exercising modern Godot-native shinbun_runtime APIs.

@export var map_id: int = 1
@export var map_name: String = "Demo"
@export var map_width: int = 8
@export var map_height: int = 6
@export var bgm_id: int = 0
@export var tileset_atlas: String = ""

const INTRO_DEFS: Array = []


func _ready() -> void:
	GameRegistry.current_map_id = map_id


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
