extends Node2D
## Generated PS1 RPG Maker map script for Map 31: Maze left

@export var map_id: int = 31
@export var map_name: String = "Maze left"
@export var bgm_id: int = 34
@export var tileset_atlas: String = "tileset_rec_012.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	pass

func run_event_000_id_000_p0() -> void:
	# RAND_BRANCH_3 (opcode 0x38)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)
	# TELEPORT (opcode 0x01)
	# ELSE_BRANCH (opcode 0x3A)
	# TELEPORT (opcode 0x01)
	pass

func run_event_001_id_001_p0() -> void:
	pass

func run_event_001_id_001_p1() -> void:
	AudioDirector.play_sfx(74, 2)
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	GameRegistry.set_switch(106, true)
