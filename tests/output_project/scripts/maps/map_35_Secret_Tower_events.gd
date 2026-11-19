extends Node2D
## Generated PS1 RPG Maker map script for Map 35: Secret Tower

@export var map_id: int = 35
@export var map_name: String = "Secret Tower"
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_188.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	pass

func run_event_000_id_000_p0() -> void:
	pass

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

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
