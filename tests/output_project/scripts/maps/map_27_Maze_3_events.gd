extends Node2D
## Generated PS1 RPG Maker map script for Map 27: Maze 3

@export var map_id: int = 27
@export var map_name: String = "Maze 3"
@export var bgm_id: int = 34
@export var tileset_atlas: String = "tileset_rec_012.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	pass

func run_event_000_id_000_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_001_id_001_p0() -> void:
	# RAND_BRANCH_3 (opcode 0x38)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)
	# TELEPORT (opcode 0x01)
	# ELSE_BRANCH (opcode 0x3A)
	# TELEPORT (opcode 0x01)
	pass

func run_event_002_id_002_p0() -> void:
	# RAND_BRANCH_3 (opcode 0x38)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)
	# TELEPORT (opcode 0x01)
	# ELSE_BRANCH (opcode 0x3A)
	# TELEPORT (opcode 0x01)
	pass

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	AudioDirector.play_sfx(74, 2)
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	GameRegistry.set_switch(353, true)

func run_event_004_id_004_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(373, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_004_id_004_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	# SHOW_PORTRAIT (opcode 0x42)
	# CHANGE_HP (opcode 0x24)
	await ScreenFX.wait_psx_frames(5)
	# SET_EVENT_GFX (opcode 0x54)

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass
