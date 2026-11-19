extends Node2D
## Generated PS1 RPG Maker map script for Map 30: Maze right

@export var map_id: int = 30
@export var map_name: String = "Maze right"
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
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.add_item(56, 1)
	await MenuStack.show_message("You found:\n     a Med-kit!", 0)
